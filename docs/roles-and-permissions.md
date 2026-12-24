# Role i uprawnienia workspace

Uprawnienia są egzekwowane po stronie Supabase przez Row Level Security i funkcje bazodanowe. Ukrycie przycisku w interfejsie nie jest zabezpieczeniem.

| Rola | Terminarz i linki | Członkowie | Centrum wydarzeń | Dane osobiste |
|---|---|---|---|---|
| Owner | Odczyt i pełna edycja | Pełne zarządzanie i transfer własności | Zarządzanie przydziałami, checklistami, zadaniami, raportami i publikacjami | Własny profil, legitymacja i akredytacje |
| Admin | Odczyt i edycja | Zarządzanie w granicach polityki | Zarządzanie operacjami wydarzenia | Własny profil, legitymacja i akredytacje |
| Editor | Odczyt i edycja | Bez zarządzania | Zarządzanie operacjami wydarzenia | Własny profil, legitymacja i akredytacje |
| Photographer | Odczyt | Bez zarządzania | Odczyt; aktualizacja własnych zadań i checklisty | Własny profil, legitymacja i akredytacje |
| Commentator | Odczyt | Bez zarządzania | Odczyt; aktualizacja własnych zadań i checklisty | Własny profil, legitymacja i akredytacje |
| Viewer | Odczyt | Bez zarządzania | Odczyt; aktualizacja własnych zadań i checklisty | Odczyt własnych danych zgodnie z politykami |

## Zasady zarządzania

- Tylko owner/admin może zarządzać członkami; ograniczenia administratora są egzekwowane w backendzie.
- Admin nie może nadać roli admin ani zarządzać innym adminem.
- Przekazanie własności jest operacją ownera.
- Zaproszenia są obsługiwane przez Supabase Edge Functions, a nie przez bezpośredni zapis klienta do tabeli zaproszeń.
- Rola nie daje automatycznie dostępu do prywatnych danych innych użytkowników.
- W Centrum wydarzeń każdy członek może pracować w granicach swojej roli, m.in. aktualizować checklistę i status przypisanego mu zadania.

Tabela opisuje model aplikacji. Szczegóły autoryzacji znajdują się w migracjach Supabase i testach RLS; przed wdrożeniem zmian należy zweryfikować zachowanie na aktualnym schemacie.
