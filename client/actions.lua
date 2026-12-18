-- Project Nashville | Wbudowane funkcje menu
-- Możesz usuwać, przestawiać i dodawać opcje przez PN.DodajOpcje / eksporty.

local function wpis(id, rodzic, etykieta, ikona, opis, kolejnosc, dodatkowe)
    local opcja = {
        id = id,
        rodzic = rodzic,
        etykieta = etykieta,
        ikona = ikona,
        opis = opis,
        kolejnosc = kolejnosc
    }
    for klucz, wartosc in pairs(dodatkowe or {}) do opcja[klucz] = wartosc end
    PN.DodajOpcje(opcja)
end

local function odtworzAnimacje(slownik, nazwa, flaga)
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        PN.Powiadom('Wyjdź z pojazdu, aby wykonać animację.', 'error')
        return
    end
    if IsEntityPlayingAnim(ped, slownik, nazwa, 3) then
        ClearPedSecondaryTask(ped)
        ClearPedTasks(ped)
        PN.Powiadom('Zakończono animację.', 'inform')
        return
    end

    RequestAnimDict(slownik)
    local czas = GetGameTimer() + 4000
    while not HasAnimDictLoaded(slownik) and GetGameTimer() < czas do Wait(0) end
    if not HasAnimDictLoaded(slownik) then
        PN.Powiadom('Nie udało się załadować animacji.', 'error')
        return
    end
    ClearPedTasks(ped)
    TaskPlayAnim(ped, slownik, nazwa, 8.0, -8.0, -1, flaga or 49, 0.0, false, false, false)
    RemoveAnimDict(slownik)
end

local function najblizszyGracz()
    local mnie = PlayerPedId()
    local pozycja = GetEntityCoords(mnie)
    local najmniejszy = Config.DystansPokazywaniaID
    local znaleziony = nil
    for _, gracz in ipairs(GetActivePlayers()) do
        if gracz ~= PlayerId() then
            local ped = GetPlayerPed(gracz)
            if ped ~= 0 and DoesEntityExist(ped) then
                local dystans = #(pozycja - GetEntityCoords(ped))
                if dystans <= najmniejszy then
                    znaleziony, najmniejszy = gracz, dystans
                end
            end
        end
    end
    return znaleziony
end

local function przejmijKontrole(pojazd)
    if not DoesEntityExist(pojazd) then return false end
    if not NetworkGetEntityIsNetworked(pojazd) then return true end
    if NetworkHasControlOfEntity(pojazd) then return true end
    local koniec = GetGameTimer() + 450
    repeat
        NetworkRequestControlOfEntity(pojazd)
        Wait(0)
    until NetworkHasControlOfEntity(pojazd) or GetGameTimer() > koniec
    return NetworkHasControlOfEntity(pojazd)
end

local function dostepnyPojazd()
    local pojazd = PN.PobierzPojazd()
    if not pojazd then
        PN.Powiadom('Nie ma pojazdu wystarczająco blisko.', 'error')
        return nil
    end
    if not IsPedInVehicle(PlayerPedId(), pojazd, false) then
        local blokada = GetVehicleDoorLockStatus(pojazd)
        if blokada ~= 0 and blokada ~= 1 then
            PN.Powiadom('Pojazd jest zamknięty.', 'error')
            return nil
        end
    end
    if not przejmijKontrole(pojazd) then
        PN.Powiadom('Brak kontroli nad pojazdem. Spróbuj ponownie.', 'error')
        return nil
    end
    return pojazd
end

local function przelaczDrzwi(indeks, nazwa)
    local pojazd = dostepnyPojazd()
    if not pojazd then return end
    if IsVehicleDoorDamaged(pojazd, indeks) then
        PN.Powiadom('Te drzwi są uszkodzone.', 'error')
        return
    end
    if GetVehicleDoorAngleRatio(pojazd, indeks) > 0.1 then
        SetVehicleDoorShut(pojazd, indeks, false)
        PN.Powiadom(('Zamknięto: %s.'):format(nazwa), 'success')
    else
        SetVehicleDoorOpen(pojazd, indeks, false, false)
        PN.Powiadom(('Otwarto: %s.'):format(nazwa), 'success')
    end
end

local function zmienMiejsce(indeks, opis)
    local ped = PlayerPedId()
    local pojazd = GetVehiclePedIsIn(ped, false)
    if pojazd == 0 then
        PN.Powiadom('Musisz siedzieć w pojeździe.', 'error')
        return
    end
    if indeks >= 0 and indeks >= GetVehicleMaxNumberOfPassengers(pojazd) then
        PN.Powiadom('Ten pojazd nie ma takiego miejsca.', 'error')
        return
    end
    if GetPedInVehicleSeat(pojazd, indeks) == ped then
        PN.Powiadom('Już siedzisz w tym miejscu.', 'inform')
        return
    end
    if not IsVehicleSeatFree(pojazd, indeks) then
        PN.Powiadom('To miejsce jest zajęte.', 'error')
        return
    end
    TaskWarpPedIntoVehicle(ped, pojazd, indeks)
    PN.Powiadom(('Przesiadasz się: %s.'):format(opis), 'success')
end

local function zmienSzyby(otworz)
    if not PN.JestKierowca() then
        PN.Powiadom('Tą funkcją steruje kierowca.', 'error')
        return
    end
    local pojazd = dostepnyPojazd()
    if not pojazd then return end
    for i = 0, 3 do
        if otworz then RollDownWindow(pojazd, i) else RollUpWindow(pojazd, i) end
    end
    PN.Powiadom(otworz and 'Opuszczono szyby.' or 'Podniesiono szyby.', 'success')
end

-- POZIOM 1
if Config.Sekcje.postac then
    wpis('postac', 'root', 'Postać', 'user', 'Animacje i identyfikacja', 10, { podmenu = true })
end
if Config.Sekcje.pojazd then
    wpis('pojazd', 'root', 'Pojazd', 'car', 'Interakcje z pojazdem', 20, {
        podmenu = true,
        bliskoPojazdu = true
    })
end
if Config.Sekcje.praca then
    wpis('praca', 'root', 'Praca', 'briefcase', 'Informacje o zatrudnieniu', 30, { podmenu = true })
end
if Config.Sekcje.narzedzia then
    wpis('narzedzia', 'root', 'Narzędzia', 'layout-grid', 'Ekwipunek i ustawienia', 40, { podmenu = true })
end

-- POSTAĆ
wpis('rece', 'postac', 'Ręce w górę', 'hand', 'Podnieś lub opuść ręce', 10, {
    akcja = function()
        odtworzAnimacje('missminuteman_1ig_2', 'handsup_base', 49)
    end
})
wpis('kleknij', 'postac', 'Na kolana', 'user-round', 'Klęknij lub wstań', 20, {
    akcja = function()
        odtworzAnimacje('random@arrests@busted', 'idle_a', 1)
    end
})
wpis('wyczysc_anim', 'postac', 'Przerwij animację', 'x-circle', 'Przerwij aktualną animację', 30, {
    akcja = function()
        ClearPedTasks(PlayerPedId())
        PN.Powiadom('Przerwano animację.', 'inform')
    end
})
wpis('moje_id', 'postac', 'Moje ID', 'id-card', 'Sprawdź identyfikator sesji', 40, {
    akcja = function()
        PN.Powiadom(('Twój numer ID: %s'):format(GetPlayerServerId(PlayerId())), 'inform')
    end
})
wpis('pokaz_id', 'postac', 'Pokaż ID', 'contact', 'Pokaż swój numer ID pobliskiej osobie', 50, {
    akcja = function()
        local gracz = najblizszyGracz()
        if not gracz then
            PN.Powiadom('W pobliżu nie ma żadnej osoby.', 'error')
            return
        end
        TriggerServerEvent('pn_radial:server:pokazId', GetPlayerServerId(gracz))
    end
})

-- POJAZD
wpis('silnik', 'pojazd', 'Silnik', 'power', 'Włącz lub wyłącz silnik', 10, {
    kierowca = true,
    akcja = function()
        local pojazd = dostepnyPojazd()
        if not pojazd or not PN.JestKierowca() then return end
        local nowyStan = not GetIsVehicleEngineRunning(pojazd)
        SetVehicleEngineOn(pojazd, nowyStan, false, true)
        PN.Powiadom(nowyStan and 'Uruchomiono silnik.' or 'Wyłączono silnik.', 'success')
    end
})
wpis('drzwi', 'pojazd', 'Drzwi', 'door-open', 'Otwieranie drzwi i klap', 20, { podmenu = true })
wpis('szyby', 'pojazd', 'Szyby', 'panels-top-left', 'Sterowanie szybami', 30, {
    podmenu = true,
    kierowca = true
})
wpis('siedzenia', 'pojazd', 'Miejsca', 'armchair', 'Przesiądź się w pojeździe', 40, {
    podmenu = true,
    wPojedzie = true
})
wpis('stan_pojazdu', 'pojazd', 'Stan pojazdu', 'gauge', 'Sprawdź kondycję pojazdu', 50, {
    akcja = function()
        local pojazd = PN.PobierzPojazd()
        if not pojazd then return end
        local silnik = math.max(0, math.floor(GetVehicleEngineHealth(pojazd) / 10 + 0.5))
        local karoseria = math.max(0, math.floor(GetVehicleBodyHealth(pojazd) / 10 + 0.5))
        PN.Powiadom(('Silnik: %s%% | Karoseria: %s%%'):format(silnik, karoseria), 'inform')
    end
})

-- DRZWI (GTA/FiveM: 0–3 drzwi, 4 maska, 5 bagażnik)
for _, dane in ipairs({
    { 'drzwi_pl', 'Przód lewy', 'door-open', 0 },
    { 'drzwi_pp', 'Przód prawy', 'door-open', 1 },
    { 'drzwi_tl', 'Tył lewy', 'door-open', 2 },
    { 'drzwi_tp', 'Tył prawy', 'door-open', 3 },
    { 'maska', 'Maska', 'wrench', 4 },
    { 'bagaznik', 'Bagażnik', 'package', 5 }
}) do
    local id, etykieta, ikona, indeks = dane[1], dane[2], dane[3], dane[4]
    wpis(id, 'drzwi', etykieta, ikona, 'Otwórz albo zamknij', indeks * 10, {
        akcja = function() przelaczDrzwi(indeks, etykieta) end
    })
end

wpis('szyby_dol', 'szyby', 'Opuść szyby', 'arrow-down', 'Opuść wszystkie szyby', 10, {
    akcja = function() zmienSzyby(true) end
})
wpis('szyby_gora', 'szyby', 'Podnieś szyby', 'arrow-up', 'Podnieś wszystkie szyby', 20, {
    akcja = function() zmienSzyby(false) end
})

for _, dane in ipairs({
    { 'miejsce_kierowca', 'Kierowca', 'steering', -1 },
    { 'miejsce_przod', 'Pasażer', 'armchair', 0 },
    { 'miejsce_tl', 'Lewy tył', 'armchair', 1 },
    { 'miejsce_tp', 'Prawy tył', 'armchair', 2 }
}) do
    local id, etykieta, ikona, indeks = dane[1], dane[2], dane[3], dane[4]
    wpis(id, 'siedzenia', etykieta, ikona, 'Zmień miejsce w pojeździe', (indeks + 2) * 10, {
        wPojedzie = true,
        akcja = function() zmienMiejsce(indeks, etykieta) end
    })
end

-- PRACA
wpis('informacje_praca', 'praca', 'Moja praca', 'badge-check', 'Nazwa zawodu i stopień ESX', 10, {
    akcja = function()
        local praca = PN.PobierzPrace()
        if not praca then
            PN.Powiadom('Brak danych o zatrudnieniu.', 'error')
            return
        end
        PN.Powiadom(('Praca: %s | Stopień: %s'):format(praca.label or praca.name or 'Brak', praca.grade_label or praca.grade or 'Brak'), 'inform')
    end
})
wpis('sluzba_info', 'praca', 'Moja służba', 'shield', 'Informacje o przydziale służbowym', 20, {
    warunek = function()
        local praca = PN.PobierzPrace()
        return praca ~= nil and Config.PraceSluzbowe[praca.name] ~= nil
    end,
    akcja = function()
        local praca = PN.PobierzPrace()
        if not praca then return end
        PN.Powiadom(('%s | %s'):format(Config.PraceSluzbowe[praca.name] or praca.label or 'Służba', praca.grade_label or 'Funkcjonariusz'), 'inform')
    end
})

-- NARZĘDZIA
wpis('ekwipunek', 'narzedzia', 'Ekwipunek', 'backpack', 'Otwórz ox_inventory', 10, {
    warunek = function() return GetResourceState('ox_inventory') == 'started' end,
    akcja = function()
        if GetResourceState('ox_inventory') ~= 'started' then return end
        local sukces = pcall(function() exports.ox_inventory:openInventory('player') end)
        if not sukces then PN.Powiadom('Nie udało się otworzyć ekwipunku.', 'error') end
    end
})
local widocznyRadar = true
wpis('radar', 'narzedzia', function()
    return widocznyRadar and 'Ukryj radar' or 'Pokaż radar'
end, 'map', 'Zmień widoczność minimapy', 20, {
    akcja = function()
        widocznyRadar = not widocznyRadar
        DisplayRadar(widocznyRadar)
        PN.Powiadom(widocznyRadar and 'Radar jest widoczny.' or 'Radar został ukryty.', 'inform')
    end
})

