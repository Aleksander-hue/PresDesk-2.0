# Model workspace PressDesk

## Model danych

- `profiles`: prywatny profil i informacje o legitymacji, powiązane z kontem.
- `user_accreditations`: prywatne wnioski akredytacyjne użytkownika.
- `workspaces` i `workspace_members`: workspace redakcji, członkostwo i role.
- `workspace_fixtures` i `workspace_links`: wspólny terminarz wydarzeń i linki redakcyjne.
- Tabele Centrum wydarzeń: przydziały, checklisty, zadania, raporty i publikacje.
- Prywatny Supabase Storage przechowuje obrazy legitymacji.
- Supabase Edge Functions obsługują zaproszenia workspace.

Autoryzację egzekwują polityki Row Level Security i funkcje backendowe. Widoczność przycisku w aplikacji nie jest kontrolą dostępu.

## Migracje i utrzymanie

Pliki w `supabase/migrations/` są wersjonowanym źródłem zmian bazy. Każda zmiana schematu lub RLS powinna mieć migrację, odpowiednie testy SQL i opis wpływu. Przed zastosowaniem migracji sprawdź historię migracji w docelowym projekcie Supabase. Nie zmieniaj ręcznie historii produkcyjnej i nie przywracaj szerokich praw do starej tabeli `public.app_data`.

## Frontend

Aplikacja działa jako statyczny frontend hostowany w GitHub Pages. Uwierzytelnianie, dane i prywatne pliki obsługuje Supabase. Klient przeglądarkowy może korzystać wyłącznie z publicznego klucza; klucze service-role i sekrety Edge Functions pozostają po stronie serwera.

Synchronizacja danych workspace używa stabilnych kluczy rekordów i operacji ograniczonych uprawnieniami. Zmiany równoczesne nie mają pełnego systemu rozwiązywania konfliktów, dlatego w ważnych przypadkach użytkownicy powinni odświeżyć widok i sprawdzić wynik zapisu.

## Weryfikacja

CI uruchamia walidację frontendu oraz testy bazy danych i RLS dla obszaru Centrum wydarzeń. Zielone CI nie zastępuje testu ręcznego logowania, zaproszeń, uploadu prywatnych plików i pracy na kontach o różnych rolach w docelowym środowisku.

Przed wdrożeniem większej zmiany sprawdź:
- czy użytkownik nie odczytuje prywatnego profilu ani akredytacji innego konta;
- czy osoby spoza workspace nie widzą jego danych;
- czy role ograniczają zapis zgodnie z dokumentacją;
- czy prywatne pliki Storage nie są publicznie dostępne;
- czy workflow zaproszenia działa od wysłania do przyjęcia.
