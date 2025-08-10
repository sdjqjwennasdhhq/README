return function(Services, State)
    local GunMods = {}

    local ReplicatedStorage = Services.ReplicatedStorage
    local Players = Services.Players
    local RunService = Services.RunService

    local originals = {
        FireRate = {}, ReloadTime = {}, EReloadTime = {}, Auto = {}, Spread = {}, Recoil = {}
    }

    local function eachWeapon(cb)
        local weps = ReplicatedStorage:FindFirstChild("Weapons")
        if not weps then return end
        for _, v in ipairs(weps:GetDescendants()) do cb(v) end
    end

    local function applyFastReload(on)
        eachWeapon(function(v)
            if v.Name == "ReloadTime" then
                if on then originals.ReloadTime[v] = originals.ReloadTime[v] or v.Value; v.Value = 0.01
                elseif originals.ReloadTime[v] then v.Value = originals.ReloadTime[v] end
            elseif v.Name == "EReloadTime" then
                if on then originals.EReloadTime[v] = originals.EReloadTime[v] or v.Value; v.Value = 0.01
                elseif originals.EReloadTime[v] then v.Value = originals.EReloadTime[v] end
            end
        end)
    end

    local function applyFastFireRate(on)
        eachWeapon(function(v)
            if v.Name == "FireRate" or v.Name == "BFireRate" then
                if on then originals.FireRate[v] = originals.FireRate[v] or v.Value; v.Value = 0.02
                elseif originals.FireRate[v] then v.Value = originals.FireRate[v] end
            end
        end)
    end

    local function applyAlwaysAuto(on)
        local names = { Auto=true, AutoFire=true, Automatic=true, AutoShoot=true, AutoGun=true }
        eachWeapon(function(v)
            if names[v.Name] then
                if on then originals.Auto[v] = originals.Auto[v] or v.Value; v.Value = true
                elseif originals.Auto[v] ~= nil then v.Value = originals.Auto[v] end
            end
        end)
    end

    local function applyNoSpread(on)
        local names = { MaxSpread=true, Spread=true, SpreadControl=true }
        eachWeapon(function(v)
            if names[v.Name] then
                if on then originals.Spread[v] = originals.Spread[v] or v.Value; v.Value = 0
                elseif originals.Spread[v] ~= nil then v.Value = originals.Spread[v] end
            end
        end)
    end

    local function applyNoRecoil(on)
        local names = { RecoilControl=true, Recoil=true }
        eachWeapon(function(v)
            if names[v.Name] then
                if on then originals.Recoil[v] = originals.Recoil[v] or v.Value; v.Value = 0
                elseif originals.Recoil[v] ~= nil then v.Value = originals.Recoil[v] end
            end
        end)
    end

    function GunMods.apply()
        applyFastReload(State.get("fastReload"))
        applyFastFireRate(State.get("fastFireRate"))
        applyAlwaysAuto(State.get("alwaysAuto"))
        applyNoSpread(State.get("noSpread"))
        applyNoRecoil(State.get("noRecoil"))
        local curse = ReplicatedStorage:FindFirstChild("wkspc") and ReplicatedStorage.wkspc:FindFirstChild("CurrentCurse")
        if curse then curse.Value = State.get("infiniteAmmo1") and "Infinite Ammo" or "" end
        if State.get("infiniteAmmo2") then
            local pg = Players.LocalPlayer.PlayerGui
            local vars = pg and pg:FindFirstChild("GUI") and pg.GUI:FindFirstChild("Client") and pg.GUI.Client:FindFirstChild("Variables")
            if vars then
                vars.ammocount.Value = 99; vars.ammocount2.Value = 99
            end
        end
    end

    return GunMods
end


