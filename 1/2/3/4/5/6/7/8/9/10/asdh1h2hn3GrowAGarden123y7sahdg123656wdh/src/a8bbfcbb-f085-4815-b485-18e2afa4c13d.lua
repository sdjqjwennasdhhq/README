return function(Services, State)
    local Sell = {}

    local Players = Services.Players
    local ReplicatedStorage = Services.ReplicatedStorage
    local RunService = Services.RunService

    local sellCFrame = CFrame.new(61.5890846, 2.99999976, 0.426792741, -0.00227507902, 8.04493325e-08, -0.999997437, -3.3761197e-12, 1, 8.04495528e-08, 0.999997437, 1.86405197e-10, -0.00227507902)

    local function listSellables()
        local list = {}
        local lp = Players.LocalPlayer
        local backpack = lp and lp.Backpack
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if string.find(tool.Name, "kg") and not tool:GetAttribute("Favorite") then
                    table.insert(list, tool)
                end
            end
        end
        local current = lp and lp.Character and lp.Character:FindFirstChildOfClass("Tool")
        if current and string.find(current.Name, "kg") and not current:GetAttribute("Favorite") then
            table.insert(list, current)
        end
        return list
    end

    local function doSellLoop()
        local lp = Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local old = hrp.CFrame
        while #listSellables() > 0 do
            hrp.CFrame = sellCFrame
            if State.get("saleFocus") then hrp.CFrame = sellCFrame end
            pcall(function()
                ReplicatedStorage:WaitForChild("GameEvents", 9e9):WaitForChild("Sell_Inventory", 9e9):FireServer()
            end)
            RunService.Heartbeat:Wait()
        end
        hrp.CFrame = old
    end

    local conn
    function Sell.start()
        Sell.stop()
        conn = RunService.Heartbeat:Connect(function()
            if not State.get("autoSell") then return end
            local count = #listSellables()
            local threshold = tonumber(State.get("sellOnFruits")) or 0
            if threshold > 0 and count >= threshold then
                doSellLoop()
            end
        end)
    end

    function Sell.stop()
        if conn then conn:Disconnect(); conn = nil end
    end

    function Sell.sellOnce()
        doSellLoop()
    end

    return Sell
end


