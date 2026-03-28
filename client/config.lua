Config = {}

-- Defines which emotes can be browsed through per category
Config.inventory = {
    actions = {
        -- {
        --     id = "test_emote",
        --     dict = "toasts_mp_generic",
        --     image = "toast_mp_standalone_sp",
        --     name = "TEST_EMOTE_NAME",
        --     description = "TEST_EMOTE_DESCRIPTION",
        -- },
    },
    antagonize = {},
    reactions = {},
    greet = {},
}

-- Defines the currently selected index per category
Config.indeces = {
    actions = 0,
    antagonize = 0,
    reactions = 0,
    greet = 0,
}

-- Defines the favorite emotes per category
Config.favorites = {
    actions = nil,
    antagonize = nil,
    reactions = nil,
    greet = nil,
}

-- Make Config globally available
_G.Config = Config
