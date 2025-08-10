local State = {}

State.settings = {
    -- Collector
    autoCollect = false,
    collectRateMs = 500,
    tpCollect = false,
    tpRateMs = 10,

    -- Seed/Gear buy
    autoBuySeeds = false,
    selectedSeeds = {},
    autoBuyGears = false,
    selectedGears = {},

    -- Sell
    autoSell = false,
    sellOnFruits = 50,
    saleFocus = false,

    -- Easter
    autoGiveGoldPlants = false,
    autoDupeBuySupers = false,
    autoBuyEasterSeeds = false,
    selectedEasterSeeds = {},

    -- UI utils
    uiBlur = false,
}

function State.update(partial)
    for k, v in pairs(partial) do
        State.settings[k] = v
    end
end

function State.get(key)
    return State.settings[key]
end

return State


