local ostatniaProsba = {}

local function wyslijPowiadomienie(gracz, opis, typ)
    TriggerClientEvent('pn_radial:client:powiadomienie', gracz, opis, typ or 'inform')
end

RegisterNetEvent('pn_radial:server:pokazId', function(cel)
    local zrodlo = source
    cel = tonumber(cel)

    if not cel or cel < 1 or cel == zrodlo or cel % 1 ~= 0 then return end
    if not GetPlayerName(zrodlo) or not GetPlayerName(cel) then return end

    local teraz = GetGameTimer()
    if ostatniaProsba[zrodlo] and teraz - ostatniaProsba[zrodlo] < 2500 then return end
    ostatniaProsba[zrodlo] = teraz

    -- Kontrola po stronie serwera: klient nie może pokazać ID komuś z daleka.
    local pedNadawcy = GetPlayerPed(zrodlo)
    local pedOdbiorcy = GetPlayerPed(cel)
    if pedNadawcy == 0 or pedOdbiorcy == 0 then return end

    local pozycjaNadawcy = GetEntityCoords(pedNadawcy)
    local pozycjaOdbiorcy = GetEntityCoords(pedOdbiorcy)
    if #(pozycjaNadawcy - pozycjaOdbiorcy) > Config.DystansPokazywaniaID then
        wyslijPowiadomienie(zrodlo, 'Ta osoba jest zbyt daleko.', 'error')
        return
    end

    -- Wyświetlamy wyłącznie identyfikator sesji (source), bez danych osobowych.
    TriggerClientEvent('pn_radial:client:otrzymajId', cel, zrodlo)
    wyslijPowiadomienie(zrodlo, ('Pokazano ID %s pobliskiej osobie.'):format(zrodlo), 'success')
end)

AddEventHandler('playerDropped', function()
    ostatniaProsba[source] = nil
end)
