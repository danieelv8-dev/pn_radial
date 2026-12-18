-- Przykład do wklejenia do INNEGO zasobu w jego client.lua.
-- NIE jest automatycznie wykonywany przez pn_radial.
-- Nie wymaga przypisania żadnego klawisza.

local function dodajWlasneOpcje()
    if GetResourceState('pn_radial') ~= 'started' then return end

    exports['pn_radial']:DodajOpcje({
        id = 'moja_akcja_nashville',
        rodzic = 'root',        -- 'root' lub ID istniejącego podmenu
        etykieta = 'Moja akcja',
        opis = 'Przykładowa akcja innego zasobu',
        ikona = 'newspaper',
        kolejnosc = 60,
        akcja = function()
            lib.notify({
                title = 'Project Nashville',
                description = 'Uruchomiono akcję dodatku!',
                type = 'success'
            })
        end
    })

    -- Podmenu: dodaj najpierw rodzica, potem opcje potomne.
    exports['pn_radial']:DodajOpcje({
        id = 'nashville_dodatki',
        rodzic = 'root',
        etykieta = 'Dodatki',
        opis = 'Własne interakcje serwera',
        ikona = 'layout-grid',
        kolejnosc = 80,
        podmenu = true
    })

    exports['pn_radial']:DodajOpcje({
        id = 'nashville_test',
        rodzic = 'nashville_dodatki',
        etykieta = 'Test',
        ikona = 'badge-check',
        opis = 'Działa także w podmenu',
        akcja = function()
            print('[Project Nashville] Działa przykładowa akcja!')
        end
    })
end

-- Zarejestruj opcje przy starcie własnego skryptu i po restarcie pn_radial.
CreateThread(function()
    Wait(500)
    dodajWlasneOpcje()
end)

AddEventHandler('onClientResourceStart', function(nazwa)
    if nazwa == 'pn_radial' then
        Wait(500)
        dodajWlasneOpcje()
    end
end)
