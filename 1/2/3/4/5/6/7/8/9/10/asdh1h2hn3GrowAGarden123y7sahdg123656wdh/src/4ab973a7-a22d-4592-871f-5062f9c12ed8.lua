return function(Services, State)
    local Event = {}

    local Players = Services.Players
    local ReplicatedStorage = Services.ReplicatedStorage
    local RunService = Services.RunService

    local function submitGoldToolsInBackpack()
        local lp = Players.LocalPlayer
        local bp = lp and lp.Backpack
        if not bp then return end
        local char = lp.Character
        for _, tool in ipairs(bp:GetChildren()) do
            if string.find(tool.Name, "Gold") then
                local prev = char and char:FindFirstChildOfClass("Tool")
                if prev then prev.Parent = bp end
                tool.Parent = char
                pcall(function()
                    ReplicatedStorage:WaitForChild("GameEvents", 9e9):WaitForChild("EasterShopService", 9e9):FireServer("SubmitHeldPlant")
                end)
                task.wait(0.01)
                if prev then prev.Parent = char end
            end
        end
    end

    local childConn
    local loopConn
    function Event.start()
        Event.stop()
        if State.get("autoGiveGoldPlants") then
            childConn = Players.LocalPlayer.Backpack.ChildAdded:Connect(function(child)
                if string.find(child.Name, "Gold") and State.get("autoGiveGoldPlants") then
                    submitGoldToolsInBackpack()
                end
            end)
        end
        if State.get("autoDupeBuySupers") then
            loopConn = RunService.Heartbeat:Connect(function()
                for i = 1, 5 do
                    pcall(function()
                        ReplicatedStorage:WaitForChild("GameEvents", 9e9):WaitForChild("EasterShopService", 9e9):FireServer("PurchaseSeed", i)
                    end)
                end
                task.wait(1)
            end)
        end
    end

    function Event.stop()
        if childConn then childConn:Disconnect(); childConn = nil end
        if loopConn then loopConn:Disconnect(); loopConn = nil end
    end

    function Event.submitOnce()
        submitGoldToolsInBackpack()
    end

    return Event
end


