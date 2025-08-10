local State = {}

State.settings = {
    -- Silent Aim
    silentAim = false,
    saUseFov = true,
    saFov = 200,
    saShowFov = true,
    saShowLine = true,
    saTeamCheck = true,
    saVisibilityCheck = true,
    saBone = "Head",

    -- ESP basic flags (delegated to external library)
    espEnabled = false,
    espTeamCheck = false,
    espBoldText = false,
    espMaxDistance = 500,

    -- Visuals
    fullBright = false,
    fpsBoost = false,
    aspectRatio = 1.0,
    chamsArms = false,
    chamsArmsColor = Color3.fromRGB(255,0,0),
    chamsArmsMaterial = "ForceField",
    chamsWeapon = false,
    chamsWeaponColor = Color3.fromRGB(0,255,255),
    chamsWeaponMaterial = "Neon",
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


