# Współtworzenie PressDesk

Dziękujemy za zainteresowanie rozwojem PressDesk. Projekt jest rozwijany jako narzędzie redakcyjne; zmiany powinny być małe, czytelne i możliwe do zweryfikowania.

## Zasady pracy

1. Nie pracuj bezpośrednio na `main`.
2. Utwórz gałąź od aktualnego `main`, np. `feat/team-panel`, `fix/mobile-navigation` lub `docs/readme-update`.
3. Opisz cel i zakres zmiany w Pull Requeście.
4. Nie dodawaj kluczy prywatnych, tokenów, haseł ani danych osobowych do repozytorium.
5. Nie zmieniaj schematu Supabase bez migracji SQL i opisu wpływu na RLS.
6. Nie obchodź testów CI. Jeśli test nie przechodzi, dołącz log i opisz przyczynę.

## Kontrola przed PR

- [ ] Aplikacja działa lokalnie.
- [ ] Zmiana została sprawdzona na desktopie i telefonie.
- [ ] Nie wprowadzono sekretów ani rzeczywistych danych użytkowników.
- [ ] Zaktualizowano dokumentację, jeśli zmieniło się zachowanie aplikacji.
- [ ] Testy i walidacje przechodzą albo PR wyjaśnia znane ograniczenia.

## Konwencja commitów

Preferuj krótkie komunikaty w stylu:

- `feat: add team management view`
- `fix: correct mobile navigation`
- `docs: describe workspace roles`
- `chore: update validation workflow`

## Przegląd i uprawnienia

Właściciel repozytorium zatwierdza zmiany w `main`. Plik `.github/CODEOWNERS` wskazuje właściciela kodu i dokumentacji. Wymuszanie przeglądu przez CODEOWNERS wymaga włączenia odpowiedniej reguły ochrony gałęzi w ustawieniach GitHub.

Szczegóły architektury i uprawnień aplikacji opisano w katalogu [docs](docs/).
