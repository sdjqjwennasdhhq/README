return function(Services, State)
    local Hitbox = {}

    local Players = Services.Players
    local RunService = Services.RunService

    local defaultBodyParts = { "UpperTorso", "Head", "HumanoidRootPart" }
    local original = {}
    local updateConn

    local function savePart(plr, part)
        original[plr] = original[plr] or {}
        if not original[plr][part.Name] then
            original[plr][part.Name] = { CanCollide = part.CanCollide, Transparency = part.Transparency, Size = part.Size }
        end
    end

    local function restorePlayer(plr)
        local data = original[plr]
        if not data then return end
        for name, props in pairs(data) do
            local part = plr.Character and plr.Character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                part.CanCollide = props.CanCollide
                part.Transparency = props.Transparency
                part.Size = props.Size
            end
        end
    end

    local function isEnemy(plr)
        local mode = State.get("hitboxTeamCheck")
        if mode == "FFA" or mode == "Everyone" then return true end
        local lp = Players.LocalPlayer
        return lp and plr.Team ~= lp.Team
    end

    local function findClosestPart(plr, partName)
        if not plr.Character then return nil end
        for _, p in ipairs(plr.Character:GetChildren()) do
            if p:IsA("BasePart") and string.find(string.lower(p.Name), string.lower(partName)) then
                return p
            end
        end
        return nil
    end

    local function apply()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Players.LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                if isEnemy(plr) and State.get("hitboxEnabled") then
                    for _, name in ipairs(defaultBodyParts) do
                        local part = plr.Character:FindFirstChild(name) or findClosestPart(plr, name)
                        if part and part:IsA("BasePart") then
                            savePart(plr, part)
                            part.CanCollide = not State.get("hitboxNoCollision")
                            part.Transparency = (tonumber(State.get("hitboxTransparency")) or 6) / 10
                            local s = tonumber(State.get("hitboxSize")) or 21
                            part.Size = Vector3.new(s, s, s)
                        end
                    end
                else
                    restorePlayer(plr)
                    original[plr] = nil
                end
            end
        end
    end

    function Hitbox.start()
        Hitbox.stop()
        updateConn = RunService.Heartbeat:Connect(function()
            apply()
        end)
    end

    function Hitbox.stop()
        if updateConn then updateConn:Disconnect(); updateConn = nil end
        for _, plr in ipairs(Players:GetPlayers()) do restorePlayer(plr) end
        original = {}
    end

    return Hitbox
end


