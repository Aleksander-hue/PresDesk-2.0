# Struktura repozytorium

| Ścieżka | Opis | Kto powinien zmieniać |
|---|---|---|
| `index.html` | Główny frontend aplikacji | Maintainer; PR wymagany |
| `assets/css/pressdesk.css` | Style i tokeny wyglądu | Frontend maintainer |
| `assets/js/theme.js` | Motyw i preferencje wyglądu | Frontend maintainer |
| `supabase/migrations/*.sql` | Zmiany schematu i polityk bazy | Backend maintainer; wymagany przegląd |
| `supabase/functions/` | Operacje backendowe, m.in. zaproszenia | Backend maintainer |
| `.github/workflows/*.yml` | CI i publikacja | Maintainer CI |
| `.github/ISSUE_TEMPLATE/` | Formularze zgłoszeń | Maintainer repozytorium |
| `tests/e2e/` | Testy przeglądarkowe | Współtwórcy + przegląd |
| `scripts/` | Skrypty walidacyjne | Współtwórcy + przegląd |
| `docs/` | Dokumentacja projektu | Współtwórcy + przegląd |
| `README.md` | Strona główna repozytorium | Maintainer / dokumentacja |
| `SECURITY.md` | Zasady zgłaszania podatności | Owner |

## Zasady nazewnictwa

- Pliki i katalogi: małe litery, kebab-case, bez spacji i polskich znaków.
- Migracje: prefiks wersji czasowej oraz krótka nazwa snake_case zgodna z konwencją Supabase.
- Testy: nazwa opisująca testowany obszar, np. `pressdesk.spec.js`.
- Dokumentacja: opisowe nazwy małymi literami, np. `user-guide.md`, `architecture.md`. Pliki wymagane przez GitHub zachowują standardowe nazwy wielkimi literami, np. `README.md`, `SECURITY.md`, `CONTRIBUTING.md`.

## Kto może edytować?

Repozytorium jest publiczne, więc każdy może je przeglądać i forkować. Zmiany bezpośrednio w repozytorium mogą wysyłać osoby z uprawnieniami Write/Maintain/Admin. Pozostali proponują zmiany przez fork i Pull Request.

CODEOWNERS wskazuje osobę odpowiedzialną za przegląd. Faktyczne ograniczenia zapisu ustawia się w GitHub → Settings → Collaborators and teams oraz Rules → Rulesets / Branch protection. Sam CODEOWNERS nie blokuje zapisu.
