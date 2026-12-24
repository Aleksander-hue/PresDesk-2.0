# Centrum wydarzeń — projekt bazy danych

Status: opisuje zaimplementowany model i jego testy. Plik jest dokumentacją; źródłem zmian schematu pozostają migracje SQL w `supabase/migrations/`. Przed wdrożeniem sprawdź stan docelowego projektu Supabase.

## Założenia modelu

- Wydarzenia istnieją w `public.workspace_fixtures`.
- Stabilny identyfikator wydarzenia to para `(workspace_id, record_key)`, a nie UUID techniczny wiersza.
- Kontrola członkostwa i ról korzysta z istniejących funkcji `private.is_workspace_member(uuid)` i `private.has_workspace_role(uuid, text[])`.
- Role zarządzające: `owner`, `admin`, `editor`.
- Dane akredytacji pozostają prywatne. Nowa funkcja przechowuje wyłącznie dobrowolnie udostępniony status.
- Nowe tabele nie mogą być dopinane do `syncCollection()`, ponieważ ta funkcja usuwa rekordy nieobecne w pełnej kolekcji.

Audyt odczytowy produkcyjnej bazy (23.12.2026) potwierdził 66 rekordów, 0 wartości NULL w `record_key` i 0 zduplikowanych par `(workspace_id, record_key)`. Istnieje unikalny indeks `workspace_fixtures_workspace_record_key_uidx` na tej parze, który może być celem złożonego FK. Przed migracją należy ponownie sprawdzić te warunki.

## Model danych

Wszystkie tabele mają UUID jako klucz techniczny, `workspace_id`, znaczniki czasu tam, gdzie są potrzebne, RLS oraz FK do workspace. Każda tabela zależna od wydarzenia używa `(workspace_id, fixture_key)` i FK do `workspace_fixtures(workspace_id, record_key)`.

### 1. workspace_event_assignments

- `id uuid primary key default gen_random_uuid()`
- `workspace_id uuid not null references workspaces(id)`
- `fixture_key text not null`
- `user_id uuid not null references auth.users(id)`
- `event_role text not null check in ('photographer','commentator','editor')`
- `notes text null` (limit 1000 znaków)
- `created_by uuid not null references auth.users(id)`
- `created_at timestamptz not null default now()`
- Unikalność: `(workspace_id, fixture_key, user_id, event_role)`
- Indeksy: `(workspace_id, fixture_key)`, `(user_id)`.

Jedna osoba może mieć wiele funkcji na jednym wydarzeniu; wiele osób może pełnić tę samą funkcję.

### 2. workspace_event_checklist_templates

Każdy rekord jest jednym punktem domyślnego szablonu workspace.

- `id uuid primary key default gen_random_uuid()`
- `workspace_id uuid not null references workspaces(id)`
- `title text not null` (1–240 znaków)
- `sort_order integer not null default 0`
- `is_active boolean not null default true`
- `created_by uuid not null references auth.users(id)`
- `created_at timestamptz not null default now()`
- Indeks: `(workspace_id, is_active, sort_order)`.

### 3. workspace_event_checklist_items

Punkty checklisty skopiowane do konkretnego wydarzenia; późniejsza edycja szablonu nie zmienia już istniejących checklist.

- `id uuid primary key default gen_random_uuid()`
- `workspace_id uuid not null`
- `fixture_key text not null`
- `title text not null` (1–240 znaków)
- `is_completed boolean not null default false`
- `completed_by uuid null references auth.users(id)`
- `completed_at timestamptz null`
- `sort_order integer not null default 0`
- `created_at timestamptz not null default now()`
- FK `(workspace_id, fixture_key)` do wydarzenia.
- Indeks: `(workspace_id, fixture_key, sort_order)`.

Trigger ustawia `completed_by/completed_at` na podstawie `auth.uid()` przy zmianie statusu; klient nie dostaje uprawnień do bezpośredniej edycji tych kolumn.

### 4. workspace_event_tasks

- `id uuid primary key default gen_random_uuid()`
- `workspace_id uuid not null`
- `fixture_key text not null`
- `title text not null` (1–240 znaków)
- `description text null` (limit 5000 znaków)
- `assigned_to uuid null references auth.users(id)`
- `due_at timestamptz null`
- `priority text not null default 'normal' check in ('low','normal','high')`
- `status text not null default 'todo' check in ('todo','in_progress','done')`
- `created_by uuid not null references auth.users(id)`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`
- FK `(workspace_id, fixture_key)` do wydarzenia.
- Indeksy: `(workspace_id, fixture_key)`, `(assigned_to, status)`, `(workspace_id, due_at)`.

Zwykły członek może aktualizować wyłącznie kolumnę `status`, wyłącznie w zadaniu przypisanym do niego. Menedżerowie mogą zarządzać całym rekordem. Trigger aktualizuje `updated_at`.

### 5. workspace_event_reports

Jeden raport na wydarzenie.

- `id uuid primary key default gen_random_uuid()`
- `workspace_id uuid not null`
- `fixture_key text not null`
- `summary text null` (limit 10000 znaków)
- `execution_status text not null default 'pending' check in ('pending','completed','partially_completed','cancelled')`
- `team_summary text null` (limit 5000 znaków)
- `notes text null` (limit 10000 znaków)
- `created_by uuid not null references auth.users(id)`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`
- Unikalność: `(workspace_id, fixture_key)` oraz `(id, workspace_id)` (druga para umożliwia bezpieczny FK publikacji).
- FK `(workspace_id, fixture_key)` do wydarzenia.

### 6. workspace_event_report_publications

- `id uuid primary key default gen_random_uuid()`
- `workspace_id uuid not null`
- `report_id uuid not null`
- `title text not null` (1–240 znaków)
- `url text not null` (walidacja schematu http/https)
- `publication_type text not null default 'other' check in ('article','social','other')`
- `created_at timestamptz not null default now()`
- FK `(report_id, workspace_id)` do unikalnej pary w `workspace_event_reports`.
- Indeks: `(workspace_id, report_id)`.

### 7. workspace_event_accreditation_shares

W tabeli nie ma dokumentów, treści wniosków, danych kontaktowych ani innych prywatnych pól akredytacji. Statusy są zgodne z istniejącym słownikiem aplikacji: `pending`, `accepted`, `rejected`.

- `id uuid primary key default gen_random_uuid()`
- `workspace_id uuid not null`
- `fixture_key text not null`
- `user_id uuid not null references auth.users(id)`
- `status text not null check in ('draft','submitted','approved','rejected','cancelled')`
- `shared_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`
- Unikalność: `(workspace_id, fixture_key, user_id)`
- FK `(workspace_id, fixture_key)` do wydarzenia.

Wstawienie rekordu oznacza dobrowolne udostępnienie statusu. Wycofanie udostępnienia to usunięcie własnego rekordu. Każdy członek workspace widzi wyłącznie istniejące, udostępnione rekordy.

## Uprawnienia i RLS

Nie przyznawać żadnych uprawnień roli `anon`. Włączyć RLS na wszystkich siedmiu tabelach. Jawnie odebrać domyślne uprawnienia `PUBLIC` i `anon`, a następnie nadać wyłącznie wymagane uprawnienia `authenticated`.

| Tabela | Odczyt | Zapis |
|---|---|---|
| assignments | wszyscy członkowie workspace | owner/admin/editor |
| checklist_templates | wszyscy członkowie workspace | owner/admin/editor |
| checklist_items | wszyscy członkowie workspace | owner/admin/editor pełna edycja; członkowie tylko `is_completed` |
| tasks | wszyscy członkowie workspace | owner/admin/editor pełna edycja; przypisany użytkownik tylko `status` własnego zadania |
| reports | wszyscy członkowie workspace | owner/admin/editor |
| report_publications | wszyscy członkowie workspace | owner/admin/editor |
| accreditation_shares | wszyscy członkowie workspace widzą udostępnione wiersze | użytkownik zarządza wyłącznie własnym wierszem |

### Ważne ograniczenia implementacyjne

- Sama polityka RLS `UPDATE` nie ogranicza kolumn. Dla checklist i zadań trzeba zastosować uprawnienia kolumnowe lub wąskie RPC, a nie ogólne `GRANT UPDATE`.
- Preferować funkcje `SECURITY INVOKER`; jeśli konkretna operacja wymaga `SECURITY DEFINER`, umieścić ją w schemacie `private`, ustawić bezpieczny `search_path`, ograniczyć `EXECUTE` i udokumentować powód.
- Funkcje wywoływane z klienta muszą walidować członkostwo i rolę; nie ufać `workspace_id` ani `user_id` dostarczonym przez klienta.
- Nie ujawniać prywatnych danych z `user_accreditations`.
- Nie zmieniać globalnej roli członka przez przydział wydarzenia.
- Nie używać funkcji synchronizacji pełnych kolekcji dla nowych tabel.
- Wszystkie FK i indeksy powinny być jawne; FK do fixture musi wskazywać istniejący klucz unikalny `(workspace_id, record_key)`.

## Inicjalizacja checklisty

Przy tworzeniu wydarzenia aplikacja pobiera aktywne pozycje szablonu i kopiuje je do `workspace_event_checklist_items`. Operacja musi być idempotentna (nie tworzyć duplikatów po ponowieniu) i dostępna wyłącznie dla członka workspace. Dla workspace bez szablonu aplikacja może użyć zestawu startowego, ale nie może automatycznie tworzyć go ponownie przy każdym odświeżeniu.

## Plan wdrożenia

1. Zweryfikować constraint `workspace_fixtures(workspace_id, record_key)`, istniejące funkcje członkostwa i domyślne granty.
2. Przygotować migrację lokalnie przez `supabase migration new event_center_foundation`.
3. Dodać siedem tabel, FK, indeksy, polityki, uprawnienia kolumnowe i ograniczone funkcje.
4. Uruchomić testy migracji na bazie lokalnej/preview, w tym testy dostępu między workspace, próby modyfikacji cudzych zadań i checklist oraz anon.
5. Otworzyć PR. Nie scalać, dopóki kontrola CI i zachowanie Supabase GitHub Integration nie zostaną sprawdzone.
6. Po wdrożeniu zweryfikować strukturę i RLS odczytowo.

## Kryteria akceptacji

- Użytkownik spoza workspace nie widzi żadnych danych.
- `anon` nie ma dostępu do nowych tabel ani funkcji.
- Członek widzi dane swojego workspace.
- Członek może oznaczyć punkt checklisty, ale nie zmienić jego tytułu ani przypisać go do innego wydarzenia.
- Członek może zmienić status wyłącznie własnego zadania.
- Menedżerowie mogą zarządzać przydziałami, checklistami, zadaniami i raportami.
- Akredytacje pozostają prywatne, dopóki użytkownik nie udostępni statusu.
- Usunięcie lub zmiana rekordu w jednej nowej tabeli nie może usuwać wydarzeń ani danych z innych tabel.


## Roboczy SQL i ochrona danych

Finalna migracja znajduje się w `supabase/migrations/20261223224248_event_center_foundation.sql`. Jej nazwa została wygenerowana poleceniem `supabase migration new event_center_foundation` w CI, a jej treść została przetestowana na lokalnym stosie Supabase przed zapisaniem do repozytorium.

Wersja robocza doprecyzowuje kilka zabezpieczeń:
- FK do `workspace_fixtures(workspace_id, record_key)` używa `ON DELETE RESTRICT`, nie `CASCADE`, aby przypadkowe usunięcie wydarzenia nie kasowało danych redakcyjnych.
- `get_workspace_event_fixture_keys_in_use` zwraca klucze wydarzeń posiadających dane w module. Istniejąca funkcja `syncCollection()` powinna pomijać te klucze podczas czyszczenia rekordów nieobecnych w lokalnej kolekcji.
- Domyślna checklista jest tworzona idempotentnie przy pierwszym wywołaniu `initialize_workspace_event_checklist`; kolejne wywołania nie duplikują punktów.
- Członkowie aktualizują tylko kolumnę statusu checklisty/zadania/udostępnienia. Edycja pozostałych pól checklisty i zadania odbywa się przez wąskie funkcje z walidacją roli.
- Funkcje z podwyższonymi uprawnieniami są w schemacie `private`, mają `search_path = ''`, sprawdzają `auth.uid()` i rolę; publiczne wrappery mają `SECURITY INVOKER`.

### Status weryfikacji

- [x] Schemat istniejących tabel i funkcji sprawdzony odczytowo.
- [x] 66 wydarzeń; 0 pustych kluczy `record_key`; 0 duplikatów pary `(workspace_id, record_key)`.
- [x] Unikalny indeks `workspace_fixtures_workspace_record_key_uidx` potwierdzony.
- [x] Migracja wygenerowana przez Supabase CLI i zapisana w `supabase/migrations/`.
- [x] 18 testów pgTAP zaliczonych na lokalnym Supabase/PostgreSQL 17.
- [x] Testy RLS: anon, członek workspace, menedżer, użytkownik spoza workspace.
- [x] Integracja ochrony usuwania w `syncCollection()` — wydarzenia z danymi redakcyjnymi są zachowywane.
- [x] Podłączenie szczegółów wydarzenia do nowych tabel.
- [x] Operacje menedżerskie: przydziały, checklisty, zadania, raporty i publikacje.
- [x] Automatyczne utworzenie standardowej checklisty po dodaniu wydarzenia; ręczna inicjalizacja dostępna dla starszych wydarzeń.
- [ ] Zastosowanie migracji na produkcji po pełnej integracji, testach użytkownika i osobnej kontroli.


### Dodatkowe zasady cyklu życia użytkowników

- Przydziały i udostępnienia akredytacji są powiązane z członkostwem przez złożony FK `(workspace_id, user_id)` do `workspace_members`; usunięcie członka usuwa jego przydziały i udostępnienia.
- Usunięcie członka automatycznie czyści `assigned_to` w jego zadaniach, ale nie usuwa samych zadań.
- Pola audytowe `created_by` i `completed_by` mogą zostać wyzerowane po usunięciu konta; treść raportów i checklist nie znika z tego powodu.
- Publikacje są komponentem raportu i znikają razem z usuniętym raportem. Usunięcie raportu pozostaje operacją menedżerską.

### Testy SQL

Plik `supabase/tests/event_center_foundation_test.sql` zawiera 21 asercji pgTAP obejmujących brak dostępu anon, odczyt członka i blokadę obcego workspace, status własnego zadania, ograniczenia kolumn checklisty/zadania, udostępnianie akredytacji, operacje menedżerskie oraz idempotencję checklisty. Workflow `.github/workflows/validate-event-center-sql.yml` uruchamia lokalny stos Supabase, stosuje zapisaną migrację i wykonuje testy pgTAP. Dwie historyczne zależności środowiska produkcyjnego (`public.rls_auto_enable()` i legacy `public.app_data`) są pomijane wyłącznie w kopiach plików na runnerze CI, ponieważ nie istnieją w czystej lokalnej bazie. Oryginalne migracje w repozytorium pozostają niezmienione.


### Katalog członków workspace

Aplikacja nie może odczytywać cudzych rekordów z `profiles`, ponieważ ich RLS jest celowo prywatne. Migracja dodaje więc wąskie RPC `get_workspace_event_member_directory`, które sprawdza członkostwo i zwraca wyłącznie `user_id`, `display_name` oraz `workspace_role`. Nie udostępnia numerów legitymacji ani ścieżek zdjęć legitymacji.


### Integracja interfejsu

Widok szczegółów pobiera wszystkie powiązane dane z Supabase. Menedżerowie mogą dodawać/edytować/usuwać przydziały, punkty checklisty i zadania, tworzyć/edytować raport oraz dodawać i usuwać publikacje. Członkowie mogą oznaczać checklistę, zmieniać status wyłącznie własnych zadań i dobrowolnie udostępniać lub wycofywać status akredytacji.
