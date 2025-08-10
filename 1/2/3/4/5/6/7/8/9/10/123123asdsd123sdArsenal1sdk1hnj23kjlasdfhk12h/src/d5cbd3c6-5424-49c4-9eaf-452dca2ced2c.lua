local State = {}

State.settings = {
    -- Hitbox
    hitboxEnabled = false,
    hitboxSize = 21,
    hitboxTransparency = 6,
    hitboxTeamCheck = "FFA", -- FFA | Team-Based | Everyone
    hitboxNoCollision = false,

    -- AutoFarm
    autoFarm = false,
    autoFarmTimeScale = 12,

    -- Gun Mods
    infiniteAmmo1 = false,
    infiniteAmmo2 = false,
    fastReload = false,
    fastFireRate = false,
    alwaysAuto = false,
    noSpread = false,
    noRecoil = false,

    -- Player
    flyEnabled = false,
    flySpeed = 50,
    customWalkEnabled = false,
    walkMethod = "Velocity", -- Velocity | Vector | CFrame
    walkSpeed = 50,
    infiniteJump = false,
    customJumpEnabled = false,
    jumpMethod = "Velocity", -- Velocity | Vector | CFrame
    jumpPower = 60,
    antiAim = false,
    antiAimSpinSpeed = 10,
    objectMagnetHeal = false,
    objectMagnetAmmo = false,
    timeScale = 1,
    fovValue = 90,
    noclipEnabled = false,
    xrayEnabled = false,

    -- Visuals (arms/gun skins)
    armMaterial = "Plastic",
    armColor = Color3.fromRGB(50, 50, 50),
    armCharms = false,
    gunMaterial = "Plastic",
    gunColor = Color3.fromRGB(50, 50, 50),
    gunCharms = false,
    rainbowGun1 = false,
    rainbowGun2 = false,

    -- ESP (external)
    espEnabled = false,
    espTracers = false,
    espNames = false,
    espBoxes = false,
    espTeamColor = false,
    espTeamMates = false,
    espColor = Color3.fromRGB(255,255,255),

    -- Performance
    antiLag = false,
    fpsBoost = false,
    fullBright = false,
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


