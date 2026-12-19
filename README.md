# PN Radial — Project Nashville v1.0.15

W paczce są wyłącznie opcje przeniesione z konfiguracji Nashville. Nie ma sekcji Postać, Praca ani Narzędzia z wersji bazowej. Pojazd i menu konkretnych zawodów pochodzą ze starej konfiguracji.

## Instalacja

1. Zastąp cały folder `pn_radial` (nie scalaj ze starym). Jeśli modyfikowałeś konfigurację, przenieś potrzebne ustawienia do nowego `config/config.lua`.
2. Uruchom `pn_radial` po `ox_lib`, `es_extended` i `ox_inventory`. Wyłącz poprzedni radial, jeśli też otwiera się pod F1.
3. W konsoli serwera wpisz `restart pn_radial`. W grze otwórz menu przez F1 lub `/radial`.

Ta wersja ładuje `html/index.nui.html`, `html/style.nui.css` i `html/app.nui.js`. Stare `index.html`, `style.css` i `app.js` nie są już referencjonowane, więc resztki po nadpisaniu bez obcięcia pliku nie uruchomią drugiego menu.

F1 korzysta z własnej komendy `pn_radial_open`, a `/radial` pozostaje aliasem. Jeśli w ustawieniach gry istnieje stary bind `radial` pod F1, usuń go lub przypisz go do innego klawisza — inaczej stary zasób może nadal otwierać drugie menu.

`/radialzamknij` zamyka menu. `/radialopcje` wypisuje w F8 wersję i widoczne pozycje ze wszystkich stron. Kliknięcie środka wraca o poziom wyżej lub zamyka menu główne.

## Zmiany w 1.0.15 — naprawa nadpisywania plików

- Odtworzono dokładnie obie sumy kontrolne z serwera, symulując kolejne nadpisania plików 1.0.11 → 1.0.12 → 1.0.13 → 1.0.14 bez skracania starej zawartości. Uszkodzone pliki zachowały końcówki starszej wersji.
- Nowe ścieżki ładowane przez manifest: `config/config.lua`, `client/radial.lua` oraz `server/diagnostyka_v15.lua`. Stare `config.lua` i `client/main.lua` nie są ładowane. Nie ma zmiany nazwy zasobu, komend ani eksportów.
- Instalacja: `stop pn_radial`, usuń stary folder (zachowaj kopię ustawień), wgraj cały folder z ZIP, `ensure pn_radial`. Jeżeli panel nie usunie starych plików, nowy manifest i tak ich nie ładuje. Nie nadpisuj nowego manifestu starym.
- Konfiguracja od tej wersji znajduje się w `config/config.lua`. Zachowano wszystkie wartości z 1.0.14 oraz istniejącą integrację ElectronAC, obsługę 11 telefonów i brak kategorii dokumentów.
- Diagnostyka na starcie i polecenie serwerowe `pn_radial_diag` sprawdzają nowe ścieżki. Celowa edycja pliku zmieni jego sumę, ale poprawny plik nadal musi wyświetlać `Lua: OK`.
- Testy lokalne składni i symulacja wadliwego nadpisania; test w grze nadal wymagany.

## Zmiany w 1.0.14 — diagnostyka plików uruchamianych przez FiveM

- Zachowano poprawnie kompilujące się pliki `config.lua` i `client/main.lua` z ZIP 1.0.13. W archiwum mają odpowiednio 50 i 654 linie; błędy z konsoli dotyczyły linii 52 i 666.
- Dodano serwerową, lokalną kontrolę plików odczytywanych przez `LoadResourceFile`: ścieżka zasobu, liczba linii, suma kontrolna Adler-32, zgodność z ZIP i składnia Lua. Kontrola uruchamia się na starcie; można powtórzyć ją wyłącznie w konsoli serwera komendą `pn_radial_diag` (bez ukośnika).
- `ZMIENIONY WZGLEDEM ZIP` oznacza różne bajty (również celowa edycja konfiguracji lub zmiana końców linii); `Lua: OK` potwierdza jedynie składnię surowego pliku. Jeżeli pliki są zgodne, a FiveM nadal zgłasza błędy, trzeba sprawdzić mechanizmy modyfikujące kod przy ładowaniu. Nie wyłączono ElectronAC ani nie zmieniono jego konfiguracji.
- Nie wprowadzono nowych bindów, zależności ani zmian funkcjonalnych w menu. Wszystkie 11 telefonów i usunięcie dokumentów zachowane.
- Test lokalny nie zastępuje testu na serwerze FiveM.

## Zmiany w 1.0.13 — diagnostyka składni i NUI

- Usunięto komentarze końcowe z problematycznych ustawień i uproszczono rejestrację komendy `radialopcje`.
- NUI rozpoznaje puste odpowiedzi Lua i ogranicza powtarzanie identycznych komunikatów błędu; nie traktuje błędnej odpowiedzi jako sukcesu.
- Zachowano wszystkie 11 telefonów, brak kategorii dokumentów, dotychczasowe opcje i sterowanie.
- Archiwum 1.0.12 i nową paczkę sprawdzono prawdziwym parserem Lua 5.4. Błędy z logu nie występowały w lokalnym archiwum 1.0.12. Jeśli po czystej instalacji problem wróci, porównaj faktycznie ładowane pliki z ZIP-em i sprawdź, czy nie są modyfikowane po instalacji. Zachowano istniejącą integrację ElectronAC.
- Weryfikacja lokalna nie zastępuje testu na FiveM.

## Zmiany w 1.0.12 — dokumenty

- Usunięto kategorię Dokumenty wraz z opcjami Dowód, Wizytówka i Menu dokumentów oraz odpowiadające im ustawienia.
- Nie zmieniono zewnętrznych zasobów ani komend dokumentów. Zachowano wszystkie 11 modeli telefonów, istniejące sterowanie i pozostałe opcje.

## Zmiany w 1.0.11 — telefony

- Dodano obsługę wszystkich 11 modeli oxPhone/oxSung podanych w `config.lua`.
- Jeden dowolny model wystarczy, aby wyświetlić pojedynczą opcję Telefon. Po utracie ostatniego telefonu opcja znika.
- Menu odświeża się po zmianie ekwipunku oraz zachowuje dotychczasowe okresowe odświeżanie. Warunek jest też sprawdzany przed wykonaniem akcji.
- Zachowano dotychczasową komendę otwierania `phone` (ustawienie `Config.KomendyZewnetrzne.telefon`). Jeżeli telefon korzysta z innej komendy, wpisz jej faktyczną nazwę bez `/`. Paczka nie zawiera zasobu telefonu, więc jego komenda wymaga sprawdzenia na serwerze.
- `Config.Integracje.PrzedmiotTelefonu` przyjmuje listę nazw itemów lub pojedynczą nazwę (zgodność wsteczna). Pusta lista ukrywa opcję.
- Nie dodano nowych bindów ani zależności. Istniejące sterowanie, pozostałe opcje i eksporty pozostają bez zmian.

Przykładowa kolejność w `server.cfg` (zachowaj wcześniejsze wymagane zasoby i istniejące wpisy):

```cfg
ensure ox_lib
ensure es_extended
ensure ox_inventory
ensure pn_radial
```

Wymagany test w grze: bez telefonu, z każdym z 11 modeli osobno, z kilkoma modelami jednocześnie, po usunięciu ostatniego modelu oraz po kliknięciu opcji Telefon. Jeżeli opcja jest widoczna, ale telefon się nie otwiera, sprawdź konfigurację komendy telefonu.

## Zmiany w 1.0.9

- Usunięto Reputację i tuning, także akcję tuningu z menu mechanika.
- Menu zawodów wymagają pasującego ID pracy w ESX; zachowano oryginalne warunki służby. Zmiana pracy odświeża otwarte koło i cofa do menu głównego, jeśli otwarta kategoria przestała być dostępna.
- Podczas korzystania z koła możesz chodzić (WASD). Celowanie, strzelanie, obrót kamery i sterowanie pojazdem są blokowane. Po zamknięciu lub zatrzymaniu zasobu wraca zwykłe sterowanie.

## Opcje

Na kole są Menu ubrań, Animacje oraz Radio (jeśli włączone w konfiguracji). Garaż pojawia się w pobliżu aktywnego garażu `vertex_garage`, Telefon wymaga dowolnego modelu z listy `Config.Integracje.PrzedmiotTelefonu` w `ox_inventory`, a Pojazd pojawia się po wejściu do pojazdu i zawiera tylko Menu pojazdu oraz Radio samochodowe. Menu LSPD, EMS, mechanika, DOJ, FIB, urzędu, UwU Cafe i budowy zależą od pracy i statusu służby jak dotychczas. Jeżeli jest więcej opcji, wybierz „Następna”.

Zewnętrzne komendy i zdarzenia nadal wymagają swoich zasobów. Warunki w menu nie zastępują autoryzacji po stronie tych zasobów. Ustawienia integracji są w `Config.Integracje`. Zachowano oryginalne wartości `KomendaUbran = 'مـ'` i `PracaBudowy = 'construcion'`. Definicje akcji są na końcu `client/radial.lua`.

## Eksporty — tylko po stronie klienta

```lua
exports['pn_radial']:OtworzMenu()              -- otwarcie od menu głównego
exports['pn_radial']:OtworzMenu('stare:pojazd')      -- otwarcie wybranej kategorii
exports['pn_radial']:ZamknijMenu()              -- zamknięcie
exports['pn_radial']:PrzelaczMenu()             -- otwarcie/zamknięcie
exports['pn_radial']:OdswiezMenu()              -- odświeżenie widocznych opcji

exports['pn_radial']:DodajOpcje({
    id = 'moj_przycisk',                        -- wymagane, unikalne ID
    rodzic = 'root',                           -- wymagane, kategoria nadrzędna
    etykieta = 'Mój przycisk',
    opis = 'Opis widoczny po najechaniu',
    ikona = 'newspaper',
    kolejnosc = 55,
    akcja = function()
        print('Akcja działa!')
    end
})

exports['pn_radial']:UsunOpcje('moj_przycisk')
```

Dostępne są też angielskie aliasy: `OpenRadial`, `CloseRadial`, `AddRadialOption`, `RemoveRadialOption`. Zarejestrowane opcje pozostają po stronie **klienta**. Przykładowy plik znajduje się w `przyklady/dodawanie-opcji.lua`.

### Pola opcji

| Pole | Zastosowanie |
|---|---|
| `id` | Unikalny identyfikator (`a-z`, cyfry, `_`, `-`, `:`). |
| `rodzic` | ID menu nadrzędnego (`root` to poziom pierwszy). |
| `etykieta` | Tekst lub funkcja zwracająca tekst. |
| `opis` | Tekst lub funkcja zwracająca tekst. |
| `ikona` | Nazwa ikony w `html/app.nui.js` (domyślnie `circle`). |
| `kolejnosc` | Liczba; niższa = wcześniej. |
| `podmenu` | `true` dla kategorii posiadającej kolejne opcje. |
| `akcja` | Funkcja wykonywana po kliknięciu (dla zwykłej opcji). |
| `warunek` | Funkcja zwracająca `true` gdy opcja ma być widoczna. |
| `praca` | Nazwa pracy ESX lub tabela nazw: `{ 'police', 'sheriff' }`. |
| `wPojedzie` | `true` = opcja widoczna tylko w pojeździe. |
| `kierowca` | `true` = opcja widoczna tylko kierowcy. |
| `bliskoPojazdu` | `true` = opcja widoczna w zasięgu `Config.DystansPojazdu`. |

Przykład dodatkowej kategorii z własnymi akcjami jest w folderze `przyklady`. Zasób obsługuje stronicowanie po przekroczeniu 8 opcji na jednym kole.


## Integracja Multi Job (1.0.10)

Dodano export klienta `DodajOpcjeZdarzenie`, który przyjmuje nazwę zdarzenia
bez przekazywania funkcji `akcja` między zasobami. Poprzedni `DodajOpcje`
pozostaje bez zmian, aby zachować inne integracje.

```lua
local powodzenie = exports['pn_radial']:DodajOpcjeZdarzenie({
    id = 'pn_multijob_zmien_prace',
    rodzic = 'root',
    etykieta = 'Zmień pracę',
    ikona = 'briefcase',
    kolejnosc = 60,
    zdarzenie = 'pn_multijob:przelaczPraceKlient'
})
```

`zdarzenie` jest zdarzeniem klienta, wywoływanym po naciśnięciu przycisku.
Ta wersja nie zmienia sterowania ani istniejących opcji radiala.
