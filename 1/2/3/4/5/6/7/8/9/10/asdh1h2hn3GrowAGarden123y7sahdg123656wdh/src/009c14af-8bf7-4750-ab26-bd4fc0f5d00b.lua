return function(Services, State)
    local Shop = {}

    local ReplicatedStorage = Services.ReplicatedStorage
    local Players = Services.Players
    local RunService = Services.RunService

    local function getSeedsFromGui()
        local gui = Players.LocalPlayer.PlayerGui:FindFirstChild("Seed_Shop")
        local list = {}
        if gui and gui:FindFirstChild("Frame") and gui.Frame:FindFirstChild("ScrollingFrame") then
            for _, item in ipairs(gui.Frame.ScrollingFrame:GetChildren()) do
                if item:FindFirstChild("Main_Frame") then table.insert(list, item.Name) end
            end
        end
        return list
    end

    local function getGearsFromGui()
        local gui = Players.LocalPlayer.PlayerGui:FindFirstChild("Gear_Shop")
        local list = {}
        if gui and gui:FindFirstChild("Frame") and gui.Frame:FindFirstChild("ScrollingFrame") then
            for _, item in ipairs(gui.Frame.ScrollingFrame:GetChildren()) do
                if item:FindFirstChild("Main_Frame") then table.insert(list, item.Name) end
            end
        end
        return list
    end

    local function getEasterFromGui()
        local gui = Players.LocalPlayer.PlayerGui:FindFirstChild("Easter_Shop")
        local list = {}
        if gui and gui:FindFirstChild("Frame") and gui.Frame:FindFirstChild("ScrollingFrame") then
            for _, item in ipairs(gui.Frame.ScrollingFrame:GetChildren()) do
                if item:FindFirstChild("Main_Frame") then table.insert(list, item.Name) end
            end
        end
        return list
    end

    local seedsConn
    function Shop.startAutoBuySeeds()
        Shop.stopAutoBuySeeds()
        seedsConn = RunService.Heartbeat:Connect(function()
            if not State.get("autoBuySeeds") then return end
            for _, name in ipairs(State.get("selectedSeeds") or {}) do
                pcall(function()
                    ReplicatedStorage:WaitForChild("GameEvents", 9e9):WaitForChild("BuySeedStock", 9e9):FireServer(name)
                end)
            end
            task.wait(1)
        end)
    end

    function Shop.stopAutoBuySeeds()
        if seedsConn then seedsConn:Disconnect(); seedsConn = nil end
    end

    local gearConn
    function Shop.startAutoBuyGears()
        Shop.stopAutoBuyGears()
        gearConn = RunService.Heartbeat:Connect(function()
            if not State.get("autoBuyGears") then return end
            for _, name in ipairs(State.get("selectedGears") or {}) do
                pcall(function()
                    if name == "WateringCan" then
                        ReplicatedStorage:WaitForChild("GameEvents", 9e9):WaitForChild("BuySeedStock", 9e9):FireServer(name, 10)
                    else
                        ReplicatedStorage:WaitForChild("GameEvents", 9e9):WaitForChild("BuySeedStock", 9e9):FireServer(name, 0)
                    end
                end)
            end
            task.wait(1)
        end)
    end

    function Shop.stopAutoBuyGears()
        if gearConn then gearConn:Disconnect(); gearConn = nil end
    end

    local easterConn
    function Shop.startAutoBuyEasterSeeds()
        Shop.stopAutoBuyEasterSeeds()
        easterConn = RunService.Heartbeat:Connect(function()
            if not State.get("autoBuyEasterSeeds") then return end
            for _, name in ipairs(State.get("selectedEasterSeeds") or {}) do
                pcall(function()
                    ReplicatedStorage:WaitForChild("GameEvents", 9e9):WaitForChild("BuyEasterStock", 9e9):FireServer(name)
                end)
            end
            task.wait(1)
        end)
    end

    function Shop.stopAutoBuyEasterSeeds()
        if easterConn then easterConn:Disconnect(); easterConn = nil end
    end

    Shop.getSeedsFromGui = getSeedsFromGui
    Shop.getGearsFromGui = getGearsFromGui
    Shop.getEasterFromGui = getEasterFromGui

    return Shop
end


