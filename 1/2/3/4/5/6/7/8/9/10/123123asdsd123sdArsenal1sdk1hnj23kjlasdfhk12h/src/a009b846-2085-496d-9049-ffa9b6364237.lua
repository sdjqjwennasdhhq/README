return function(Services, State)
    local AutoFarm = {}

    local Players = Services.Players
    local ReplicatedStorage = Services.ReplicatedStorage
    local RunService = Services.RunService

    local conn
    local mouseDown = false

    local function getClosestEnemy()
        local lp = Players.LocalPlayer
        local closest, bestDist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and plr.TeamColor ~= lp.TeamColor and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 and hrp.Position.Y >= 0 then
                    local dist = (lp.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                    if dist < bestDist then bestDist, closest = dist, plr end
                end
            end
        end
        return closest
    end

    local function pressMouse()
        if not mouseDown and mouse1press then mouse1press(); mouseDown = true end
    end
    local function releaseMouse()
        if mouseDown and mouse1release then mouse1release(); mouseDown = false end
    end

    function AutoFarm.start()
        AutoFarm.stop()
        local wk = ReplicatedStorage:FindFirstChild("wkspc")
        if wk and wk:FindFirstChild("TimeScale") then wk.TimeScale.Value = tonumber(State.get("autoFarmTimeScale")) or 12 end
        conn = RunService.Stepped:Connect(function()
            if not State.get("autoFarm") then releaseMouse(); return end
            local lp = Players.LocalPlayer
            if not lp or not lp.Character then releaseMouse(); return end
            local target = getClosestEnemy()
            if target and lp.Character:FindFirstChild("HumanoidRootPart") then
                local hrp = lp.Character.HumanoidRootPart
                local pos = target.Character.HumanoidRootPart.Position + Vector3.new(0, 0, -4)
                hrp.CFrame = CFrame.new(pos)
                workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, target.Character.Head.Position)
                pressMouse()
            else
                releaseMouse()
            end
        end)
    end

    function AutoFarm.stop()
        if conn then conn:Disconnect(); conn = nil end
        local wk = ReplicatedStorage:FindFirstChild("wkspc")
        if wk and wk:FindFirstChild("TimeScale") then wk.TimeScale.Value = 1 end
        local curse = ReplicatedStorage:FindFirstChild("wkspc") and ReplicatedStorage.wkspc:FindFirstChild("CurrentCurse")
        if curse and curse.Value == "Infinite Ammo" and not State.get("infiniteAmmo1") then curse.Value = "" end
        releaseMouse()
    end

    return AutoFarm
end


