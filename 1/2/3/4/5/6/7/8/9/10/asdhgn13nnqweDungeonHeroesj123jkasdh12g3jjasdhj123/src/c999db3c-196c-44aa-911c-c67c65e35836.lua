return function(Services, State)
    local Dungeon = {}

    local RunService = Services.RunService
    local TweenService = Services.TweenService
    local Players = Services.Players
    local ReplicatedStorage = Services.ReplicatedStorage

    local autoStartConn
    local playAgainConn
    local autoFarmThread

    local function getRemote(path)
        local node = ReplicatedStorage
        for _, name in ipairs(path) do
            node = node and node:FindFirstChild(name) or nil
            if not node then return nil end
        end
        return node
    end

    local function getLocalHRP()
        local character = Players.LocalPlayer and Players.LocalPlayer.Character
        return character and character:FindFirstChild("HumanoidRootPart") or nil
    end

    local function getClosestMob()
        local folder = workspace:FindFirstChild("Mobs")
        if not folder then return nil end
        local lp = Players.LocalPlayer
        if not lp or not lp.Character then return nil end
        local origin = lp.Character:GetPivot().Position
        local best, bestDist = nil, math.huge
        for _, mob in ipairs(folder:GetChildren()) do
            local hpAttr = mob:GetAttribute("HP")
            local ownerAttr = mob:GetAttribute("Owner")
            if (ownerAttr == nil or ownerAttr == false) and (type(hpAttr) ~= "number" or hpAttr > 0) and mob.Name ~= "Side Room Rune Disabled" and mob.Name ~= "TargetDummy" then
                local pos = mob:GetPivot().Position
                local dist = (pos - origin).Magnitude
                if dist < bestDist then
                    best, bestDist = mob, dist
                end
            end
        end
        return best
    end

    function Dungeon.startAutoStart()
        Dungeon.stopAutoStart()
        local accum = 0
        autoStartConn = RunService.Heartbeat:Connect(function(dt)
            if not State.get("autoStartDungeon") then return end
            accum += dt
            if accum < 0.1 then return end
            accum = 0
            local r = getRemote({"Systems", "Dungeons", "TriggerStartDungeon"})
            if r and r:IsA("RemoteEvent") then
                pcall(function() r:FireServer() end)
            end
        end)
    end

    function Dungeon.stopAutoStart()
        if autoStartConn then autoStartConn:Disconnect(); autoStartConn = nil end
    end

    function Dungeon.startPlayAgain()
        Dungeon.stopPlayAgain()
        local accum = 0
        playAgainConn = RunService.Heartbeat:Connect(function(dt)
            if not State.get("autoPlayAgain") then return end
            accum += dt
            if accum < 0.1 then return end
            accum = 0
            local r = getRemote({"Systems", "Dungeons", "SetExitChoice"})
            if r and r:IsA("RemoteEvent") then
                pcall(function() r:FireServer("GoAgain") end)
            end
        end)
    end

    function Dungeon.stopPlayAgain()
        if playAgainConn then playAgainConn:Disconnect(); playAgainConn = nil end
    end

    function Dungeon.enterDungeon()
        local r = getRemote({"Systems", "Parties", "SetSettings"})
        if not r or not r:IsA("RemoteEvent") then return end
        local dungeon = State.get("selectedDungeon")
        local diff = State.get("selectedDifficulty") or 1
        local players = State.get("selectedPlayers") or 1
        pcall(function()
            r:FireServer(dungeon, diff, players, false)
        end)
    end

    function Dungeon.returnToLobby()
        local r = getRemote({"Systems", "Dungeons", "ExitDungeon"})
        if r and r:IsA("RemoteEvent") then
            pcall(function() r:FireServer() end)
        end
    end

    function Dungeon.startAutoFarm()
        Dungeon.stopAutoFarm()
        autoFarmThread = task.spawn(function()
            while State.get("autoFarm") do
                local mob = getClosestMob()
                local hrp = getLocalHRP()
                if mob and hrp then
                    local to = mob:GetPivot().Position
                    local y = State.get("farmYOffset") or 50
                    local speed = State.get("tweenSpeed") or 200
                    local distance = (to - hrp.Position).Magnitude
                    local tween = TweenService:Create(hrp, TweenInfo.new(math.max(0.05, distance / speed), Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
                        CFrame = CFrame.new(to + Vector3.new(0, y, 0))
                    })
                    local zeroConn
                    zeroConn = RunService.Heartbeat:Connect(function()
                        if hrp then
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                        end
                    end)
                    tween:Play()
                    tween.Completed:Wait()
                    if zeroConn then zeroConn:Disconnect() end
                end
                task.wait()
            end
        end)
    end

    function Dungeon.stopAutoFarm()
        -- The loop observes State.get("autoFarm"); stopping is handled by toggling the state
        -- Nothing to disconnect here except waiting thread naturally exits.
        -- Intentionally left blank.
    end

    return Dungeon
end


