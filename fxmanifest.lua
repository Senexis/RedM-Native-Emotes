fx_version "cerulean"
rdr3_warning "I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships."
game "rdr3"

name "Native Emotes"
author "Senexis <https://github.com/Senexis>"
description "A full implementation of the truly native emotes UI"
version "1.0.0"
repository "https://github.com/Senexis/RedM-Native-Emotes"
license "GNU GPL v3"

client_scripts {
    'client/dataview.lua',
    'client/config.lua',
    'client/databinding.lua',
    'client/emotes.lua',
    'client/debug.lua',
}
