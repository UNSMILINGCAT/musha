require("stategraphs/commonstates")

local actionhandlers = {
}

local events = {
}

local states = {
    State {
        name = "idle",
        tags = { "idle" },

        onenter = function()
        end,
    },
}

return StateGraph("musha_sewing_mannequin", states, events, "idle", actionhandlers)

