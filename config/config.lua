Config = {}

-- Komenda do otwierania menu i domyślny klawisz (FiveM Key Mapping).
Config.Komenda = 'radial'
Config.KomendaZamknij = 'radialzamknij'
Config.KlawiszRadial = 'F1'

Config.Marka = 'PROJECT NASHVILLE'
Config.Podpis = 'INTERAKCJE POSTACI'
Config.Kolor = '#d7f36b'

-- W jednym okręgu mieści się maksymalnie 8 kafelków.
-- Dłuższe listy otrzymują strony z przyciskami Poprzednia / Następna.
Config.MaksymalnaLiczbaOpcji = 8

-- Opcjonalne integracje: wpisz tutaj ISTNIEJĄCE komendy innych skryptów,
-- bez ukośnika. Puste wartości ukrywają opcje.
-- Np. telefon = 'telefon' tylko wtedy, gdy naprawdę masz /telefon.
Config.KomendyZewnetrzne = {
    telefon = 'phone',
    animacje = 'emotemenu'
}

-- Spójny limit szukania pojazdu w pobliżu.
Config.DystansPojazdu = 4.5

-- Częstotliwość odświeżania otwartego menu, np. po wejściu do pojazdu.
Config.OdswiezanieMs = 700

-- Integracje przeniesione ze starego radial menu.
-- Wszystkie przeniesione akcje są domyślnie włączone.
Config.Integracje = {
    Radio = false,
    -- Wystarczy jeden dowolny przedmiot z listy (alternatywa, nie wszystkie naraz).
    PrzedmiotTelefonu = {
        'oxphoneduo_white',
        'oxphone18pm_burgundy',
        'oxphone18pm_black',
        'oxphone18pm_silver',
        'oxphone18pm_blue',
        'oxsung_s29u_violet',
        'oxsung_s29u_black',
        'oxsung_s29u_silver',
        'oxphoneduo_night',
        'oxphoneduo_rose',
        'oxphoneduo_blue',
    },
    KomendaUbran = 'مـ',
    PracaBudowy = 'construcion',
}
