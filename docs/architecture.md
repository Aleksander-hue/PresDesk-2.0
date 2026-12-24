# Architektura

## Stos technologiczny

- HTML5 i vanilla JavaScript
- Tailwind CSS ładowany z CDN
- Supabase Auth
- PostgreSQL z Row Level Security
- Supabase Storage dla prywatnych plików
- Supabase Edge Functions dla operacji zaproszeń
- GitHub Pages jako hosting statycznego frontendu
- GitHub Actions do walidacji i publikacji

## Model danych

PressDesk stosuje model hybrydowy:

**Dane prywatne użytkownika**
- profil,
- legitymacja prasowa,
- akredytacje.

**Dane wspólne workspace**
- terminarz wydarzeń,
- linki redakcyjne,
- członkostwo i role.

## Granice zaufania

Frontend korzysta z publicznego klucza Supabase (anon/publishable). Klucz service-role i sekrety Edge Functions nie mogą trafiać do kodu przeglądarki ani repozytorium.

RLS i funkcje backendowe odpowiadają za autoryzację. Tabela legacy `public.app_data` nie powinna otrzymywać szerokich uprawnień tylko po to, aby usunąć błąd dostępu.

## Synchronizacja

Synchronizacja danych workspace jest realizowana przez Supabase. Obecny model synchronizacji może nie rozwiązywać konfliktów równoczesnej edycji (last-write-wins). Nie traktuj go jako systemu z pełnym versioningiem.

## Środowiska

- Frontend: GitHub Pages.
- Backend: projekt Supabase wskazany w konfiguracji aplikacji.
- Testy: lokalne walidacje i GitHub Actions.

Zmiany schematu powinny być opisane migracjami SQL w `supabase/migrations/`. Nie należy ręcznie zmieniać historii migracji produkcyjnej.
