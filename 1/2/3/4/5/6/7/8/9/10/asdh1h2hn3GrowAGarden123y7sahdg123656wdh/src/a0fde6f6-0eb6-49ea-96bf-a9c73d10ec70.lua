return function(Services, State)
    local Collector = {}

    local Players = Services.Players
    local RunService = Services.RunService

    local function getGarden()
        local farm = workspace:FindFirstChild("Farm")
        if not farm then return nil end
        local lp = Players.LocalPlayer
        for _, plot in ipairs(farm:GetChildren()) do
            local imp = plot:FindFirstChild("Important")
            local owner = imp and imp:FindFirstChild("Data") and imp.Data:FindFirstChild("Owner")
            if owner and owner.Value == lp.Name then
                return plot
            end
        end
        return nil
    end

    local function collectInRange(plot, range)
        if not plot then return end
        local plants = plot:FindFirstChild("Important") and plot.Important:FindFirstChild("Plants_Physical")
        if not plants then return end
        local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        for _, obj in ipairs(plants:GetDescendants()) do
            if obj:IsA("BasePart") then
                local pp = obj:FindFirstChildOfClass("ProximityPrompt")
                if pp then
                    local dist = (obj.Position - hrp.Position).Magnitude
                    if dist <= range then
                        pcall(function() fireproximityprompt(pp) end)
                    end
                end
            end
        end
    end

    local conn
    function Collector.start()
        Collector.stop()
        local lastTp = 0
        conn = RunService.Heartbeat:Connect(function()
            if not State.get("autoCollect") then return end
            local rate = (tonumber(State.get("collectRateMs")) or 500) / 1000
            if tick() - lastTp < rate then return end
            lastTp = tick()

            local plot = getGarden()
            if not plot then return end

            if State.get("tpCollect") then
                local plants = plot:FindFirstChild("Important") and plot.Important:FindFirstChild("Plants_Physical")
                if not plants then return end
                local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local old = hrp.CFrame
                for _, obj in ipairs(plants:GetDescendants()) do
                    if obj:IsA("BasePart") and obj:FindFirstChildOfClass("ProximityPrompt") then
                        hrp.CFrame = obj.CFrame
                        task.wait((tonumber(State.get("tpRateMs")) or 10) / 1000)
                        collectInRange(plot, 17)
                        task.wait((tonumber(State.get("tpRateMs")) or 10) / 1000)
                        hrp.CFrame = old
                    end
                end
            else
                collectInRange(plot, 17)
            end
        end)
    end

    function Collector.stop()
        if conn then conn:Disconnect(); conn = nil end
    end

    return Collector
end


