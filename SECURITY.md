# Polityka bezpieczeństwa / Security Policy

## Wspierana wersja / Supported version

Obsługiwana jest aktualna wersja gałęzi `main`. Zgłoszenia dotyczące starszych wersji mogą wymagać odtworzenia błędu na aktualnym wydaniu.

The current `main` branch is supported. Reports affecting older versions may need to be reproduced on the latest release.

## Zgłaszanie podatności / Reporting a vulnerability

**Nie publikuj podatności w GitHub Issues ani Discussions.** Jeśli na stronie repozytorium jest dostępny przycisk **Report a vulnerability**, użyj prywatnego zgłoszenia GitHub Security Advisories. Jeśli nie, skontaktuj się prywatnie z właścicielem repozytorium przez GitHub i poproś o bezpieczny kanał przekazania szczegółów.

**Do not disclose vulnerabilities in public Issues or Discussions.** If the repository offers **Report a vulnerability**, use a private GitHub Security Advisory. Otherwise, contact the repository owner privately through GitHub and request a secure way to share details.

Podaj dotkniętą wersję lub commit, kroki odtworzenia, możliwy wpływ i minimalny dowód działania. Testuj wyłącznie na własnych kontach i danych. Nie pobieraj ani nie zmieniaj danych innych osób, nie zakłócaj działania usługi i nie publikuj sekretów.

Include the affected version or commit, reproduction steps, potential impact, and minimal proof. Test only with accounts and data you own. Do not access or modify other people's data, disrupt the service, or publish secrets.

## Zakres zabezpieczeń / Security controls

PressDesk korzysta z Supabase Auth, PostgreSQL Row Level Security, prywatnego Storage oraz funkcji Edge dla operacji serwerowych. Dane profilu, legitymacji i akredytacji są prywatne dla konta; zasoby workspace są dostępne członkom w zakresie ich ról. Interfejs użytkownika nie jest granicą autoryzacji.

PressDesk uses Supabase Auth, PostgreSQL Row Level Security, private Storage, and Edge Functions for server-side workflows. Profiles, press-card information, and accreditations are private to each account; workspace resources are available to members according to their roles. The UI is not an authorization boundary.

## Bezpieczne obchodzenie się z danymi / Safe handling of data

Nie umieszczaj w repozytorium, logach, zgłoszeniach ani dyskusjach: kluczy service-role, haseł, tokenów, danych logowania, zrzutów bazy, prywatnych danych użytkowników ani rzeczywistych dokumentów akredytacyjnych. Klucz publiczny Supabase może być używany w przeglądarce tylko razem z poprawnymi politykami RLS.

Do not put service-role keys, passwords, tokens, login details, database dumps, private user data, or real accreditation documents in the repository, logs, issues, or discussions. A public Supabase key may be used in the browser only with correct RLS policies.

## Odpowiedź / Response

Maintainer potwierdzi przyjęcie zgłoszenia i oceni jego zakres, gdy będzie to możliwe. Nie ma gwarantowanego czasu odpowiedzi ani programu nagród za błędy.

The maintainer will acknowledge and assess a report when possible. There is no guaranteed response time or bug bounty program.
