fx_version 'cerulean'
game 'gta5'

name 'fridge'
description 'Système de frigo avec conservation'
author 'Xam42'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'ox_inventory',
    'ox_target'
}