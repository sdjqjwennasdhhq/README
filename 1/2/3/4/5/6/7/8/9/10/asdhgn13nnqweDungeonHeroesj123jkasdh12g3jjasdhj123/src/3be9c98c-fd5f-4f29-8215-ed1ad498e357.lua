local State = {}

State.settings = {
    -- Combat
    killAura = false,
    killAuraTickSec = 0.3,

    -- Dungeon flow
    autoStartDungeon = false,
    autoPlayAgain = false,
    autoFarm = false,
    tweenSpeed = 200,
    farmYOffset = 50,
    selectedDungeon = "AstralDungeon",
    selectedDifficulty = 1, -- 1..4 (Normal..Insane)
    selectedPlayers = 1,    -- 1..5

    -- Selling
    autoSellItems = false,
    autoSellPets = false,
    -- item rarity filters
    sellItemRarityCommon = true,
    sellItemRarityUncommon = true,
    sellItemRarityRare = false,
    sellItemRarityEpic = false,
    sellItemRarityLegendary = false,
    sellItemRarityMythic = false,
    -- pet rarity filters
    sellPetRarityCommon = true,
    sellPetRarityUncommon = true,
    sellPetRarityRare = false,
    sellPetRarityEpic = false,
    sellPetRarityLegendary = false,
    sellPetRarityMythic = false,

    -- Pets
    openAllPetChests = false,

    -- Anti AFK / HUD
    antiAfk = false,
    hudEnabled = true,

    -- Performance
    fpsBoost = false,
    maxFpsBoost = false,
    superMaxFpsBoost = false,

    -- Skills
    autoSkillEnabled = false,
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


