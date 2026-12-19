-- Project Nashville | Centralna obsługa menu radialnego
-- Domyślnie F1 otwiera menu (mapowanie FiveM), komendy i eksporty nadal działają.

PN = PN or {}

local rejestr = {}
local otwarte = false
local nuiGotowe = false
local przejetyFokus = false
local sesjaSterowania = 0
local danePracyZdarzenie, pracaZeZdarzenia = false, nil
local aktualneMenu = 'root'
local historia = {}
local aktualnaStrona = 1
local widoczneOpcje = {}
local ostatniaSygnatura = nil

local function powiadom(tekst, typ)
    lib.notify({
        title = 'Project Nashville',
        description = tostring(tekst or ''),
        type = typ or 'inform',
        duration = 3700,
        position = 'top-right'
    })
end
PN.Powiadom = powiadom

local function pojazdGracza()
    local ped = PlayerPedId()
    local obecny = GetVehiclePedIsIn(ped, false)
    if obecny and obecny ~= 0 and DoesEntityExist(obecny) then
        return obecny
    end

    local pozycja = GetEntityCoords(ped)
    local najlepszy, odleglosc = nil, Config.DystansPojazdu

    for _, pojazd in ipairs(GetGamePool('CVehicle')) do
        if DoesEntityExist(pojazd) then
            local dystans = #(pozycja - GetEntityCoords(pojazd))
            if dystans < odleglosc then
                najlepszy, odleglosc = pojazd, dystans
            end
        end
    end
    return najlepszy
end
PN.PobierzPojazd = pojazdGracza

function PN.WPojedzie()
    return GetVehiclePedIsIn(PlayerPedId(), false) ~= 0
end

function PN.JestKierowca()
    local pojazd = GetVehiclePedIsIn(PlayerPedId(), false)
    return pojazd ~= 0 and GetPedInVehicleSeat(pojazd, -1) == PlayerPedId()
end

local function pobierzESX()
    if ESX and ESX.GetPlayerData then return ESX end
    if GetResourceState('es_extended') ~= 'started' then return nil end
    local sukces, obiekt = pcall(function() return exports.es_extended:getSharedObject() end)
    return sukces and obiekt or nil
end

function PN.PobierzPrace()
    if danePracyZdarzenie then return pracaZeZdarzenia end
    local obiekt = pobierzESX()
    if not obiekt then return nil end
    local dane = obiekt.GetPlayerData and obiekt.GetPlayerData() or obiekt.PlayerData
    return dane and dane.job or nil
end

local function odczytaj(wartosc, domyslna)
    if type(wartosc) ~= 'function' then
        return wartosc == nil and domyslna or wartosc
    end
    local sukces, wynik = pcall(wartosc)
    if not sukces then
        print(('[pn_radial] Błąd obliczania etykiety: %s'):format(tostring(wynik)))
        return domyslna
    end
    return wynik == nil and domyslna or wynik
end

local function poprawnaPraca(wymaganie)
    if not wymaganie then return true end
    local dane = PN.PobierzPrace()
    local nazwa = dane and dane.name or ''
    if type(wymaganie) == 'string' then return nazwa == wymaganie end
    if type(wymaganie) == 'table' then
        for _, praca in ipairs(wymaganie) do
            if praca == nazwa then return true end
        end
    end
    return false
end

local function czyWidoczna(opcja)
    if not poprawnaPraca(opcja.praca) then return false end
    if opcja.wPojedzie and not PN.WPojedzie() then return false end
    if opcja.kierowca and not PN.JestKierowca() then return false end
    if opcja.bliskoPojazdu and not PN.PobierzPojazd() then return false end

    if type(opcja.warunek) == 'function' then
        local sukces, wynik = pcall(opcja.warunek)
        if not sukces then
            print(('[pn_radial] Błąd warunku opcji %s: %s'):format(opcja.id, tostring(wynik)))
            return false
        end
        return wynik == true
    end
    return true
end

-- Sprawdza całą ścieżkę, również przy otwieraniu podmenu przez eksport.
local function sciezkaMenu(id)
    local sciezka, sprawdzone = {}, {}
    while id ~= 'root' do
        local wpis = rejestr[id]
        if not wpis or not wpis.podmenu or sprawdzone[id] or #sciezka >= 10
            or not czyWidoczna(wpis) then return nil end
        sprawdzone[id] = true
        id = wpis.rodzic
        table.insert(sciezka, 1, id)
    end
    return sciezka
end

local function dodajOpcje(opcja)
    if type(opcja) ~= 'table' or type(opcja.id) ~= 'string'
        or not opcja.id:match('^[%w_:%-]+$') or #opcja.id > 64
        or type(opcja.rodzic) ~= 'string' or #opcja.rodzic > 64
        or (opcja.rodzic == opcja.id) then
        print('[pn_radial] Pominięto opcję o niepoprawnym ID lub rodzicu.')
        return false
    end
    if opcja.id == 'root' or opcja.id:sub(1, 2) == '__' then return false end
    if type(opcja.akcja) ~= 'nil' and type(opcja.akcja) ~= 'function' then
        print(('[pn_radial] Opcja %s wymaga funkcji w polu akcja.'):format(opcja.id))
        return false
    end

    rejestr[opcja.id] = opcja
    ostatniaSygnatura = nil
    return true
end
PN.DodajOpcje = dodajOpcje

local function usunOpcje(id)
    if type(id) ~= 'string' or not rejestr[id] then return false end
    rejestr[id] = nil
    ostatniaSygnatura = nil
    return true
end
PN.UsunOpcje = usunOpcje

local function ulozOpcje(menu)
    local znalezione = {}
    for _, opcja in pairs(rejestr) do
        if opcja.rodzic == menu and czyWidoczna(opcja) then
            znalezione[#znalezione + 1] = opcja
        end
    end
    table.sort(znalezione, function(a, b)
        local x, y = tonumber(a.kolejnosc) or 100, tonumber(b.kolejnosc) or 100
        if x ~= y then return x < y end
        return a.id < b.id
    end)
    return znalezione
end

local function pozycjeDoWyswietlenia()
    local dostepne = ulozOpcje(aktualneMenu)
    local limit = math.max(4, math.min(8, math.floor(tonumber(Config.MaksymalnaLiczbaOpcji) or 8)))
    local ileStron = #dostepne <= limit and 1
        or 2 + math.max(0, math.ceil((#dostepne - 2 * (limit - 1)) / (limit - 2)))
    local strony = ileStron > 1
    aktualnaStrona = math.max(1, math.min(aktualnaStrona, ileStron))

    local wynik = {}
    if strony and aktualnaStrona > 1 then
        wynik[#wynik + 1] = { id = '__poprzednia', label = 'Poprzednia', opis = 'Wróć do poprzedniej strony', icon = 'arrow-left', specjalna = true }
    end

    local start = aktualnaStrona == 1 and 1
        or limit + (aktualnaStrona - 2) * (limit - 2)
    local wielkosc = limit - (aktualnaStrona > 1 and 1 or 0)
        - (aktualnaStrona < ileStron and 1 or 0)
    for i = start, math.min(start + wielkosc - 1, #dostepne) do
        local opcja = dostepne[i]
        wynik[#wynik + 1] = {
            id = opcja.id,
            label = tostring(odczytaj(opcja.etykieta, opcja.id)),
            opis = tostring(odczytaj(opcja.opis, 'Wybierz opcję')),
            icon = type(opcja.ikona) == 'string' and opcja.ikona or 'circle',
            podmenu = opcja.podmenu == true,
            specjalna = false
        }
    end

    if strony and aktualnaStrona < ileStron then
        wynik[#wynik + 1] = { id = '__nastepna', label = 'Następna', opis = 'Zobacz kolejne opcje', icon = 'arrow-right', specjalna = true }
    end
    return wynik, ileStron
end

local function odswiezMenu()
    if not otwarte or not nuiGotowe then return nil end
    if not sciezkaMenu(aktualneMenu) then
        aktualneMenu, historia, aktualnaStrona = 'root', {}, 1
    end
    local pozycje, ileStron = pozycjeDoWyswietlenia()
    widoczneOpcje = {}
    for _, w in ipairs(pozycje) do widoczneOpcje[w.id] = true end

    local tytul = aktualneMenu == 'root' and 'Menu główne'
        or tostring(odczytaj(rejestr[aktualneMenu] and rejestr[aktualneMenu].etykieta, 'Menu'))

    local pakiet = {
        action = 'pn_radial:stan',
        otwarte = true,
        brand = Config.Marka,
        subtitle = Config.Podpis,
        accent = Config.Kolor,
        menu = aktualneMenu,
        title = tytul,
        items = pozycje,
        canGoBack = #historia > 0,
        page = aktualnaStrona,
        pages = ileStron
    }

    local sygnatura = json.encode(pakiet)
    if sygnatura ~= ostatniaSygnatura then
        ostatniaSygnatura = sygnatura
        SendNUIMessage(pakiet)
    end
    -- Return the same packet for the NUI readiness response. This avoids
    -- replaying a queued open message while the page is still starting.
    return pakiet
end
PN.OdswiezMenu = odswiezMenu

-- Zmiany ekwipunku odświeżają otwarte menu; zamknięte nie wykonuje wyszukiwania.
AddEventHandler('ox_inventory:updateInventory', function()
    odswiezMenu()
end)

local function zapiszPrace(praca)
    danePracyZdarzenie = true
    pracaZeZdarzenia = type(praca) == 'table' and praca or nil
    odswiezMenu()
end

RegisterNetEvent('esx:playerLoaded', function(dane)
    zapiszPrace(type(dane) == 'table' and dane.job or nil)
end)
RegisterNetEvent('esx:setJob', zapiszPrace)
RegisterNetEvent('esx:onPlayerLogout', function() zapiszPrace(nil) end)

local function zamknijMenu()
    -- Always dismiss NUI, even if its state was already out of sync.
    otwarte = false
    widoczneOpcje = {}
    ostatniaSygnatura = nil
    if przejetyFokus then
        przejetyFokus = false
        sesjaSterowania = sesjaSterowania + 1
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
    end
    if nuiGotowe then SendNUIMessage({ action = 'pn_radial:stan', otwarte = false }) end
end
PN.ZamknijMenu = zamknijMenu

-- NUI zachowuje kursor, ale do gry przepuszczamy wyłącznie osie ruchu pieszo.
local function filtrujSterowanie()
    DisableAllControlActions(0)
    DisableAllControlActions(2)
    if not PN.WPojedzie() then
        for kontrolka = 30, 35 do
            EnableControlAction(0, kontrolka, true)
        end
    end
end

-- Fokus otrzymuje wyłącznie otwarte menu z gotowym NUI.
local function pokazMenu()
    if not otwarte or not nuiGotowe then return nil end
    if not przejetyFokus then
        SetNuiFocus(true, true)
        przejetyFokus = true
        SetNuiFocusKeepInput(true)
        sesjaSterowania = sesjaSterowania + 1
        local sesja = sesjaSterowania
        filtrujSterowanie()
        CreateThread(function()
            while przejetyFokus and sesja == sesjaSterowania do
                filtrujSterowanie()
                Wait(0)
            end
        end)
    end
    return odswiezMenu()
end

local function otworzMenu(id)
    if otwarte then return false end
    if IsPauseMenuActive() or IsEntityDead(PlayerPedId()) then return false end

    local cel = type(id) == 'string' and id or 'root'
    local sciezka = sciezkaMenu(cel)
    if not sciezka then return false end
    aktualneMenu, historia = cel, sciezka
    aktualnaStrona = 1
    ostatniaSygnatura = nil
    otwarte = true

    pokazMenu()
    return true
end
PN.OtworzMenu = otworzMenu

local function przelaczMenu()
    if otwarte then zamknijMenu() else otworzMenu() end
end
PN.PrzelaczMenu = przelaczMenu

local function otworzZKomendy()
    -- Both entry points only open. A repeated key event must not toggle the
    -- menu into a second open/close state; Escape closes it as well.
    otworzMenu()
end

-- Keep the compatibility command, but do not let another radial own F1 by
-- registering the same generic command name.
RegisterCommand(Config.Komenda, otworzZKomendy, false)
RegisterCommand('pn_radial_open', otworzZKomendy, false)

-- Natywne przypisanie klawisza FiveM; użytkownik może zmienić je w ustawieniach gry.
RegisterKeyMapping('pn_radial_open', 'Project Nashville - menu kołowe', 'keyboard', Config.KlawiszRadial or 'F1')

RegisterCommand(Config.KomendaZamknij, function()
    zamknijMenu()
end, false)

RegisterNUICallback('gotowe', function(_, cb)
    nuiGotowe = true
    ostatniaSygnatura = nil
    local stan
    if not otwarte or IsPauseMenuActive() or IsEntityDead(PlayerPedId()) then
        -- The page can be loaded before the first key press. Explicitly keep it hidden.
        zamknijMenu()
    else
        -- Include the current packet in the response so the page never has to
        -- replay an open message received before its JavaScript was ready.
        stan = pokazMenu()
    end
    cb({ ok = true, otwarte = otwarte, stan = stan })
end)

RegisterNUICallback('zamknij', function(_, cb)
    zamknijMenu()
    cb({ ok = true })
end)

RegisterNUICallback('wroc', function(_, cb)
    if otwarte and #historia > 0 then
        aktualneMenu = table.remove(historia)
        aktualnaStrona = 1
        ostatniaSygnatura = nil
        odswiezMenu()
    end
    cb({ ok = true })
end)

RegisterNUICallback('wybierz', function(dane, cb)
    if not otwarte or type(dane) ~= 'table' or type(dane.id) ~= 'string'
        or not widoczneOpcje[dane.id] then
        cb({ ok = false })
        return
    end

    if not sciezkaMenu(aktualneMenu) then
        odswiezMenu()
        cb({ ok = false })
        return
    end

    local id = dane.id
    if id == '__poprzednia' then
        aktualnaStrona = math.max(1, aktualnaStrona - 1)
        ostatniaSygnatura = nil
        odswiezMenu()
        cb({ ok = true })
        return
    elseif id == '__nastepna' then
        aktualnaStrona = aktualnaStrona + 1
        ostatniaSygnatura = nil
        odswiezMenu()
        cb({ ok = true })
        return
    end

    local opcja = rejestr[id]
    if not opcja or opcja.rodzic ~= aktualneMenu or not czyWidoczna(opcja) then
        cb({ ok = false })
        odswiezMenu()
        return
    end

    if opcja.podmenu then
        if #historia >= 10 then
            cb({ ok = false })
            return
        end
        historia[#historia + 1] = aktualneMenu
        aktualneMenu = id
        aktualnaStrona = 1
        ostatniaSygnatura = nil
        odswiezMenu()
        cb({ ok = true })
        return
    end

    zamknijMenu()
    cb({ ok = true })
    if type(opcja.akcja) == 'function' then
        local sukces, blad = pcall(opcja.akcja)
        if not sukces then
            print(('[pn_radial] Błąd działania opcji %s: %s'):format(id, tostring(blad)))
            powiadom('Nie udało się wykonać tej akcji.', 'error')
        end
    end
end)

CreateThread(function()
    while true do
        if otwarte then
            if IsPauseMenuActive() or IsEntityDead(PlayerPedId()) then
                zamknijMenu()
            else
                odswiezMenu()
            end
            Wait(Config.OdswiezanieMs or 700)
        else
            Wait(900)
        end
    end
end)

AddEventHandler('onClientResourceStop', function(nazwa)
    if nazwa ~= GetCurrentResourceName() then return end
    zamknijMenu()
end)

-- Dla integracji z innymi zasobami: nazwa zdarzenia jest zwykłym tekstem,
-- a funkcja `akcja` powstaje lokalnie w pn_radial. Nie przekazujemy funkcji
-- w tabeli pomiedzy zasobami FiveM.
local function dodajOpcjeZdarzenie(opcja)
    if type(opcja) ~= 'table' then return false end
    local zdarzenie = opcja.zdarzenie
    if type(zdarzenie) ~= 'string' or #zdarzenie > 128
        or not zdarzenie:match('^[%w_:%-]+$') then
        print('[pn_radial] Pominięto opcję o niepoprawnym zdarzeniu.')
        return false
    end

    local nowaOpcja = {}
    for klucz, wartosc in pairs(opcja) do
        if klucz ~= 'zdarzenie' and klucz ~= 'akcja' then
            nowaOpcja[klucz] = wartosc
        end
    end
    nowaOpcja.akcja = function()
        TriggerEvent(zdarzenie)
    end
    return dodajOpcje(nowaOpcja)
end

-- Publiczne eksporty dostępne dla INNYCH zasobów (po stronie klienta):
exports('OtworzMenu', otworzMenu)
exports('ZamknijMenu', zamknijMenu)
exports('PrzelaczMenu', przelaczMenu)
exports('DodajOpcje', dodajOpcje)
exports('DodajOpcjeZdarzenie', dodajOpcjeZdarzenie)
exports('UsunOpcje', usunOpcje)
exports('OdswiezMenu', odswiezMenu)

-- Alternatywne nazwy dla integracji spoza polskojęzycznych skryptów.
exports('OpenRadial', otworzMenu)
exports('CloseRadial', zamknijMenu)
exports('AddRadialOption', dodajOpcje)
exports('RemoveRadialOption', usunOpcje)

-- Opcje Nashville rejestrowane razem z głównym klientem.
do
    -- Project Nashville | Migracja opcji z poprzedniego menu
    local ustawienia = {
        Radio = true,
        PrzedmiotTelefonu = 'phone', KomendaUbran = 'مـ', PracaBudowy = 'construcion'
    }
    if type(Config.Integracje) == 'table' then
        for klucz, wartosc in pairs(Config.Integracje) do
            if klucz == 'PrzedmiotTelefonu' then
                -- Obsługa nowej listy oraz starej konfiguracji z jednym itemem.
                if type(wartosc) == 'table' or type(wartosc) == 'string' then
                    ustawienia[klucz] = wartosc
                end
            elseif ustawienia[klucz] ~= nil and type(wartosc) == type(ustawienia[klucz]) then
                ustawienia[klucz] = wartosc
            end
        end
    end
    local function wpis(id, rodzic, nazwa, ikona, kolejnosc, warunek, typ, akcja)
        local wykonaj
        if typ == 'client' then
            wykonaj = function() TriggerEvent(akcja) end
        elseif typ == 'server' then
            wykonaj = function() TriggerServerEvent(akcja) end
        elseif typ == 'command' then
            wykonaj = function() ExecuteCommand(akcja) end
        end
        assert(dodajOpcje({
            id = 'stare:' .. id, rodzic = rodzic, etykieta = nazwa, ikona = ikona,
            kolejnosc = kolejnosc, warunek = warunek, podmenu = not typ, akcja = wykonaj
        }), 'Nie można zarejestrować opcji: ' .. id)
    end

    local function bliskoGarazu()
        if GetResourceState('vertex_garage') ~= 'started' then return false end
        local ok, blisko = pcall(function() return exports['vertex_garage']:IsNearGarage() end)
        return ok and blisko == true
    end

    -- Jedno wyszukiwanie w lokalnym ekwipunku, bez zapytań do serwera.
    local przedmiotyTelefonu = ustawienia.PrzedmiotTelefonu
    if type(przedmiotyTelefonu) == 'string' then
        przedmiotyTelefonu = { przedmiotyTelefonu }
    end
    local modeleTelefonu = {}
    for _, item in ipairs(przedmiotyTelefonu) do
        if type(item) == 'string' and item:match('%S') then
            modeleTelefonu[#modeleTelefonu + 1] = item
        end
    end

    local function maTelefon()
        if #modeleTelefonu == 0 or GetResourceState('ox_inventory') ~= 'started' then return false end
        local ok, wynik = pcall(function()
            return exports.ox_inventory:Search('count', modeleTelefonu)
        end)
        if not ok then return false end
        -- ox_inventory może zwrócić liczbę dla jednego modelu lub tabelę liczników.
        if type(wynik) == 'number' then return wynik > 0 end
        if type(wynik) ~= 'table' then return false end
        for _, item in ipairs(modeleTelefonu) do
            local liczba = wynik[item]
            if type(liczba) == 'number' and liczba > 0 then return true end
        end
        return false
    end

    local function opcja(id, rodzic, nazwa, ikona, kolejnosc, typ, akcja, warunek)
        wpis(id, rodzic, nazwa, ikona, kolejnosc, warunek, typ, akcja)
    end

    opcja('garaz', 'root', 'Garaż', 'car', 1, 'client', 'vertex_garage:open', bliskoGarazu)
    local komendy = type(Config.KomendyZewnetrzne) == 'table' and Config.KomendyZewnetrzne or {}
    local function komenda(klucz)
        local wartosc = komendy[klucz]
        return type(wartosc) == 'string' and wartosc:match('%S') and wartosc or nil
    end
    opcja('telefon', 'root', 'Telefon', 'smartphone', 2, komenda('telefon') and 'command' or 'client',
        komenda('telefon') or 'piotreq_phone:OpenPhone', maTelefon)
    opcja('ubrania', 'root', 'Menu ubrań', 'shirt', 4, 'command', ustawienia.KomendaUbran,
        function() return type(ustawienia.KomendaUbran) == 'string' and ustawienia.KomendaUbran:match('%S') ~= nil end)
    opcja('animacje', 'root', 'Animacje', 'smile', 5, 'command', komenda('animacje') or 'animacje')

    local function radioWlaczone() return ustawienia.Radio == true end
    wpis('radio', 'root', 'Radio', 'radio', 6, radioWlaczone)
    opcja('radio:czestotliwosc', 'stare:radio', 'Zmień częstotliwość', 'radio', 10, 'client', 'fiveplay-radio:changeRadioFrequence', radioWlaczone)
    opcja('radio:nick', 'stare:radio', 'Zmień nick na radiu', 'user', 20, 'client', 'fiveplay-radio:changeRadioNick', radioWlaczone)

    do
        wpis('pojazd', 'root', 'Pojazd', 'car', 10, PN.WPojedzie)
        opcja('pojazd:menu', 'stare:pojazd', 'Menu pojazdu', 'car', 1, 'client', 'bablo-hud:openVehicleControl', PN.WPojedzie)
        opcja('pojazd:radio', 'stare:pojazd', 'Radio samochodowe', 'radio', 2, 'client', 'nyxenszef:otwierajcarradio', PN.WPojedzie)
    end

    local function warunekPracy(nazwy, sluzba)
        return function()
            local praca = PN.PobierzPrace()
            if not praca or not nazwy[praca.name] then return false end
            if sluzba == nil then return true end
            -- Zachowujemy stare warunki: duty ~= true obejmuje także brak pola duty.
            return (praca.duty == true) == sluzba
        end
    end

    local function menuPracy(id, etykieta, warunek, pozycje)
        wpis(id, 'root', etykieta, 'briefcase', 3, warunek)
        for i, pozycja in ipairs(pozycje) do
            opcja(id .. ':' .. pozycja[1], 'stare:' .. id, pozycja[2], pozycja[3], i * 10,
                pozycja[4], pozycja[5], function()
                    return warunek() and (not pozycja[6] or pozycja[6]())
                end)
        end
    end

    do
        menuPracy('lspd', 'Menu pracy LSPD', warunekPracy({police = true}, false), {
            {'tablet', 'Otwórz tablet', 'tablet', 'client', 'p_mdt/openMDT'},
            {'obiekty', 'Obiekty do postawienia', 'package', 'command', 'openObjectMenu'},
            {'mandat', 'Wydaj mandat', 'id-card', 'client', 'p_policejob:client:openTickets'},
            {'alarm', 'Przycisk alarmowy', 'bell', 'client', 'p_policejob:client:triggerPanic'},
            {'odznaka', 'Odznaka', 'badge-check', 'command', 'badge'},
        })
        menuPracy('ems', 'Menu pracy EMS', warunekPracy({ambulance = true}, false), {
            {'tablet', 'Otwórz tablet', 'tablet', 'client', 'qf_mdt_ems:openTablet'},
            {'legitymacja', 'Legitymacja', 'id-card', 'command', 'legitymacja'},
        })
        menuPracy('mechanik', 'Menu pracy mechanika', warunekPracy({mechanic = true, bennys = true}, false), {
            {'tablet', 'Otwórz tablet', 'tablet', 'client', 'knut:lscmdt'},
            {'odznaka', 'Odznaka', 'badge-check', 'command', 'legitymacja'},
        })
        for _, sluzba in ipairs({'doj', 'fib'}) do
            local nazwy = {[sluzba] = true}
            local naSluzbie, pozaSluzba = warunekPracy(nazwy, true), warunekPracy(nazwy, false)
            menuPracy(sluzba, 'Menu pracy ' .. sluzba:upper(), warunekPracy(nazwy), {
                {'start', 'Wejdź na służbę', 'power', 'server', 'esx_duty:server:onoff', pozaSluzba},
                {'koniec', 'Zejdź ze służby', 'power', 'server', 'esx_duty:server:onoff', naSluzbie},
                {'tablet', 'Otwórz tablet', 'tablet', 'command', 'mdt', naSluzbie},
                {'odznaka', 'Odznaka', 'badge-check', 'command', 'odznaka', naSluzbie},
            })
        end
        menuPracy('urzad', 'Menu pracy urzędu', warunekPracy({government = true}, false), {
            {'tablet', 'Otwórz tablet', 'tablet', 'command', 'government'},
            {'odznaka', 'Odznaka', 'badge-check', 'command', 'legitymacja'},
        })
        menuPracy('uwu', 'Menu pracy UwU Cafe', warunekPracy({uwucafe = true}, false), {
            {'tablet', 'Otwórz tablet', 'tablet', 'client', 'z_uwucafe:client:openEmployeeTablet'},
            {'sluzba', 'Zmień status pracy', 'power', 'client', 'z_uwucafe_duty'},
        })
        menuPracy('budowa', 'Menu pracy budowy', warunekPracy({[ustawienia.PracaBudowy] = true}, false), {
            {'tablet', 'Otwórz tablet', 'tablet', 'command', 'government'},
        })
    end
end

local function wypiszOpcjeRadial()
    local wersja = GetResourceMetadata(GetCurrentResourceName(), 'version', 0) or '?'
    local ile = 0
    for id in pairs(rejestr) do
        if id:sub(1, 6) == 'stare:' then ile = ile + 1 end
    end
    print(('[pn_radial] Wersja %s | zarejestrowane wpisy Nashville: %d'):format(wersja, ile))
    local widoczne = {}
    for _, opcja in ipairs(ulozOpcje('root')) do
        widoczne[#widoczne + 1] = tostring(odczytaj(opcja.etykieta, opcja.id))
    end
    print('[pn_radial] Menu główne (wszystkie strony): ' .. table.concat(widoczne, ', '))
    powiadom(('Radial %s • %d wpisów Nashville. Lista dostępnych opcji w F8.'):format(wersja, ile))
end

RegisterCommand('radialopcje', wypiszOpcjeRadial, false)
