-- Project Nashville | Diagnostyka rzeczywistych plikow zasobu, tylko serwer.
-- Nie wykonuje sprawdzanych plikow, nie zmienia ich i nie wysyla danych.
local pliki = {
    { sciezka = 'config/config.lua', bajty = 1552, suma = 'd54c0ffc', lua = true },
    { sciezka = 'client/radial.lua', bajty = 23687, suma = '4f6d6d4a', lua = true },
    { sciezka = 'html/app.js', bajty = 12013, suma = 'e11e03be', lua = false },
    { sciezka = 'fxmanifest.lua', bajty = 538, suma = '4ad6b31a', lua = true },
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
