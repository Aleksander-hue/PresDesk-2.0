# Struktura repozytorium

| Ścieżka | Opis | Kto powinien zmieniać |
|---|---|---|
| `index.html` | Główny frontend aplikacji | Maintainer; PR wymagany |
| `assets/css/pressdesk.css` | Style i tokeny wyglądu | Frontend maintainer |
| `assets/js/theme.js` | Motyw i preferencje wyglądu | Frontend maintainer |
| `supabase/migrations/*.sql` | Zmiany schematu i polityk bazy | Backend maintainer; wymagany przegląd |
| `.github/workflows/*.yml` | CI i publikacja | Maintainer CI |
| `tests/e2e/` | Testy przeglądarkowe | Współtwórcy + przegląd |
| `scripts/` | Skrypty walidacyjne | Współtwórcy + przegląd |
| `docs/` | Dokumentacja projektu | Współtwórcy + przegląd |
| `README.md` | Strona główna repozytorium | Maintainer / dokumentacja |
| `SECURITY.md` | Zasady zgłaszania podatności | Owner |

## Zasady nazewnictwa

- Pliki i katalogi: małe litery, kebab-case, bez spacji i polskich znaków.
- Migracje: prefiks wersji czasowej oraz krótka nazwa snake_case zgodna z konwencją Supabase.
- Testy: nazwa opisująca testowany obszar, np. `pressdesk.spec.js`.
- Dokumentacja: nazwy opisowe, np. `USER-GUIDE.md`, `ARCHITECTURE.md`.

## Kto może edytować?

Repozytorium jest publiczne, więc każdy może je przeglądać i forkować. Zmiany bezpośrednio w repozytorium mogą wysyłać osoby z uprawnieniami Write/Maintain/Admin. Pozostali proponują zmiany przez fork i Pull Request.

CODEOWNERS wskazuje osobę odpowiedzialną za przegląd. Faktyczne ograniczenia zapisu ustawia się w GitHub → Settings → Collaborators and teams oraz Rules → Rulesets / Branch protection. Sam CODEOWNERS nie blokuje zapisu.
