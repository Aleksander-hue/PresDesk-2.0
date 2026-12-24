# Role i uprawnienia workspace

Uprawnienia są egzekwowane po stronie Supabase (Row Level Security i funkcje bazodanowe). Ukrycie przycisku w interfejsie nie jest zabezpieczeniem.

| Rola | Terminarz i linki | Członkowie | Własny profil i akredytacje |
|---|---|---|---|
| Owner | Odczyt i pełna edycja | Pełne zarządzanie i transfer własności | Zarządzanie |
| Admin | Odczyt i edycja | Zarządzanie członkami w granicach polityki | Zarządzanie |
| Editor | Odczyt i edycja | Bez zarządzania | Zarządzanie |
| Photographer | Odczyt | Bez zarządzania | Zarządzanie |
| Commentator | Odczyt | Bez zarządzania | Zarządzanie |
| Viewer | Odczyt | Bez zarządzania | Odczyt własnych danych zgodnie z politykami |

## Zasady zarządzania

- Tylko owner/admin może zarządzać członkami; ograniczenia admina są egzekwowane w backendzie.
- Admin nie może nadać roli admin ani zarządzać innym adminem.
- Przekazanie własności jest operacją ownera.
- Zaproszenia są obsługiwane przez Supabase Edge Functions, a nie przez bezpośredni dostęp do tabeli zaproszeń.
- Rola nie daje automatycznie dostępu do prywatnych danych innych użytkowników.

Tabela opisuje zamierzony model uprawnień. Przed użyciem produkcyjnym każdą ścieżkę należy potwierdzić testami z kontami o różnych rolach.
