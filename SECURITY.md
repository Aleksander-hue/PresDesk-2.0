Polityka prywatności i informacja o prawach autorskich — PresDesk
Ostatnia aktualizacja: grudzień 2026 r.

1. Postanowienia ogólne i zakaz kopiowania
Niniejszy dokument określa zasady przetwarzania danych oraz ochrony praw autorskich dla aplikacji webowej PresDesk (dalej: „Aplikacja”), udostępnianej pod adresem na GitHub Pages i wykorzystywanej na potrzeby redakcyjne oraz organizacyjne (w tym współpracy z redakcją SektorZ).

Zakaz kopiowania i rozpowszechniania: Wszelkie prawa do Aplikacji — w tym kod źródłowy (index.html, skrypty, style), układ interfejsu, grafiki, ikony, struktura dokumentacji oraz autorskie opracowania terminarzy, opisów i zestawień — podlegają ochronie prawnej (w szczególności ustawy o prawie autorskim i prawach pokrewnych).

Bez uprzedniej, wyraźnej zgody administratora/autora zabrania się:

kopiowania, powielania, modyfikowania lub odsprzedawania całości albo fragmentów Aplikacji,

pobierania i ponownego publikowania treści redakcyjnych, notatek, baz linków oraz danych akredytacyjnych poza dozwolonym użytkiem wewnętrznym zespołu,

obchodzenia mechanizmów uwierzytelniania lub kontroli dostępu (w tym polityk Row Level Security).

Znak słowno-graficzny, nazwy własne klubów, rozgrywek oraz materiały podmiotów trzecich (np. zdjęcia, herby, materiały prasowe) pozostają własnością ich uprawnionych właścicieli i są prezentowane wyłącznie w celach informacyjnych/redakcyjnych.

2. Administrator danych i charakter Aplikacji
Aplikacja ma charakter narzędzia roboczego dla uprawnionych członków zespołu / redakcji, a nie otwartego serwisu społecznościowego.

Kontakt w sprawach związanych z prywatnością, dostępem oraz naruszeniami praw autorskich: Aleksander Leon Kopijka (a-fotos / [https://a-fotos.myportfolio.com/](https://a-fotos.myportfolio.com/)).

3. Jakie dane są przetwarzane
Dane uwierzytelniania: adres e-mail oraz identyfikator sesji obsługiwane przez Supabase Auth (niezbędne do zalogowania i weryfikacji uprawnień).

Dane robocze panelu: zawartość przechowywana w bazie Supabase (tabela public.app_data, rekord id = 1, kolumna jsonb), obejmująca m.in. terminarz spotkań (fixtures), statusy akredytacji, dane legitymacji prasowej oraz linki redakcyjne.

Dane lokalne w przeglądarce (localStorage / pamięć podręczna): preferencje interfejsu (np. język PL/EN, wybrany widok listy/kalendarza) oraz ewentualny stan trybu lokalnego/offline, gdy brakuje aktywnej sesji lub połączenia z chmurą.

Dane techniczne hostingu: standardowe logi połączeń (np. adres IP, user-agent) mogą być przetwarzane przez infrastrukturę hostingową (GitHub Pages) oraz dostawcę bazy danych (Supabase) w celu zapewnienia bezpieczeństwa i działania usługi.

4. Cele i podstawy przetwarzania
Dane są przetwarzane wyłącznie w celu:

zapewnienia logowania, autoryzacji oraz ochrony zapisów przed nieuprawnionym dostępem (RLS),

synchronizacji terminarza meczowego, akredytacji, legitymacji i linków między urządzeniami zespołu,

utrzymania ciągłości pracy (w tym bezpiecznego przejścia w tryb lokalny bez nieautoryzowanych zapisów do chmury).

5. Odbiorcy danych i transfer poza EOG
Supabase (baza PostgreSQL, Auth, przechowywanie danych roboczych),

GitHub / GitHub Pages (hosting statycznych plików frontendowych).

Korzystanie z zewnętrznej infrastruktury chmurowej może wiązać się z przetwarzaniem danych technicznych poza Europejskim Obszarem Gospodarczym — zgodnie z mechanizmami ochrony stosowanymi przez tych dostawców.

6. Okres przechowywania i bezpieczeństwo
Dane konta i rekordy robocze w app_data są przechowywane tak długo, jak trwa współpraca redakcyjna lub do czasu ich usunięcia/aktualizacji przez uprawnioną osobę.

Dostęp do odczytu i zapisu w chmurze powinien być ograniczony politykami RLS (zapisy INSERT/UPDATE/UPSERT wyłącznie dla uwierzytelnionych sesji).

Dane lokalne w przeglądarce możesz usunąć w dowolnym momencie, czyszcząc pamięć przeglądarki dla domeny Aplikacji.

7. Prawa osób, których dane dotyczą
Osobom, których dane dotyczą, przysługuje — w zakresie przewidzianym przepisami o ochronie danych osobowych — prawo dostępu do danych, ich sprostowania, usunięcia, ograniczenia przetwarzania oraz wniesienia sprzeciwu lub skargi do właściwego organu nadzorczego.

8. Zmiany dokumentu
Treść polityki prywatności i informacji o zakazie kopiowania może być aktualizowana wraz z rozwojem Aplikacji (np. przy dodawaniu nowych integracji, eksportów .ics lub mechanizmów powiadomień). Aktualna wersja obowiązuje od dnia jej opublikowania w repozytorium lub Aplikacji.
