-- Project Nashville | Diagnostyka rzeczywistych plikow zasobu, tylko serwer.
-- Nie wykonuje sprawdzanych plikow, nie zmienia ich i nie wysyla danych.
local pliki = {
    { sciezka = 'config/config.lua', bajty = 1616, suma = 'db332ad8', lua = true },
    { sciezka = 'client/radial.lua', bajty = 24563, suma = 'db6997e0', lua = true },
    { sciezka = 'html/app.nui.js', bajty = 12484, suma = '271071d3', lua = false },
    { sciezka = 'html/style.nui.css', bajty = 4840, suma = '4dbffbf6', lua = false },
    { sciezka = 'html/index.nui.html', bajty = 1237, suma = 'f94084e8', lua = false },
    { sciezka = 'fxmanifest.lua', bajty = 554, suma = '5d54b902', lua = true },
}
local function sumaKontrolna(dane)
    local a, b = 1, 0
    for i = 1, #dane do
        a = (a + dane:byte(i)) % 65521
        b = (b + a) % 65521
    end
    return ('%08x'):format(b * 65536 + a)
end

local function sprawdz()
    local zasob = GetCurrentResourceName()
    print(('[pn_radial] DIAGNOSTYKA 1.0.15 | %s'):format(GetResourcePath(zasob) or '?'))
    for _, plik in ipairs(pliki) do
        local dane = LoadResourceFile(zasob, plik.sciezka)
        if not dane then
            print(('[pn_radial] %s | BRAK PLIKU'):format(plik.sciezka))
        else
            local suma = sumaKontrolna(dane)
            local _, noweLinie = dane:gsub('\n', '')
            local linie = noweLinie + ((#dane > 0 and dane:sub(-1) ~= '\n') and 1 or 0)
            local zgodnosc = (#dane == plik.bajty and suma == plik.suma) and 'ZGODNY Z ZIP' or 'ZMIENIONY WZGLEDEM ZIP'
            print(('[pn_radial] %s | %s | %d linii | %d bajtow | suma %s (ZIP %s)'):format(plik.sciezka, zgodnosc, linie, #dane, suma, plik.suma))
            if plik.lua then
                local funkcja, blad = load(dane, '@' .. zasob .. '/' .. plik.sciezka, 't', {})
                print(('[pn_radial] %s | Lua: %s'):format(plik.sciezka, funkcja and 'OK' or tostring(blad)))
            end
        end
    end
end

-- Komenda tylko z konsoli serwera; brak eventow dostepnych dla graczy.
RegisterCommand('pn_radial_diag', function(zrodlo)
    if zrodlo == 0 then sprawdz() end
end, true)
sprawdz()
