shared_script '@ElectronAC/src/include/shared.lua'
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'pn_radial'
author 'Project Nashville'
description 'Polskie, autorskie menu kołowe dla Project Nashville (ESX Legacy)'
version '1.0.15'

ui_page 'html/index.nui.html'

files {
    'html/index.nui.html',
    'html/style.nui.css',
    'html/app.nui.js'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config/config.lua'
}

server_script 'server/diagnostyka_v15.lua'

client_script 'client/radial.lua'

dependencies {
    'es_extended',
    'ox_lib'
}
