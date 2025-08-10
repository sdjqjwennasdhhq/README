return function(Services, State)
    local Sell = {}

    local RunService = Services.RunService
    local Players = Services.Players
    local ReplicatedStorage = Services.ReplicatedStorage

    local sellItemsConn
    local sellPetsConn
    local openChestsConn

    local function getRemote(path)
        local node = ReplicatedStorage
        for _, name in ipairs(path) do
            node = node and node:FindFirstChild(name) or nil
            if not node then return nil end
        end
        return node
    end

    local function isItemRarityAllowed(rarityNum)
        local map = {
            ["1"] = "sellItemRarityCommon",
            ["2"] = "sellItemRarityUncommon",
            ["3"] = "sellItemRarityRare",
            ["4"] = "sellItemRarityEpic",
            ["5"] = "sellItemRarityLegendary",
            ["6"] = "sellItemRarityMythic",
        }
        local key = map[tostring(rarityNum)]
        return key and State.get(key) == true
    end

    local function isPetRarityAllowed(rarityNum)
        local map = {
            ["1"] = "sellPetRarityCommon",
            ["2"] = "sellPetRarityUncommon",
            ["3"] = "sellPetRarityRare",
            ["4"] = "sellPetRarityEpic",
            ["5"] = "sellPetRarityLegendary",
            ["6"] = "sellPetRarityMythic",
        }
        local key = map[tostring(rarityNum)]
        return key and State.get(key) == true
    end

    function Sell.startAutoSellItems()
        Sell.stopAutoSellItems()
        local accum = 0
        sellItemsConn = RunService.Heartbeat:Connect(function(dt)
            if not State.get("autoSellItems") then return end
            accum += dt
            if accum < 0.1 then return end
            accum = 0

            local player = Players.LocalPlayer
            local gui = player and player:FindFirstChild("PlayerGui")
            local profile = gui and gui:FindFirstChild("Profile")
            local inventory = profile and profile:FindFirstChild("Inventory")
            if not inventory then return end

            local itemsToSell = {}
            for _, item in ipairs(inventory:GetChildren()) do
                local rarity = item:FindFirstChild("Rarity")
                if rarity and isItemRarityAllowed(rarity.Value) then
                    table.insert(itemsToSell, item)
                end
            end

            if #itemsToSell > 0 then
                local r = getRemote({"Systems", "ItemSelling", "SellItem"})
                if r and r:IsA("RemoteEvent") then
                    pcall(function()
                        r:FireServer(itemsToSell, {})
                    end)
                end
            end
        end)
    end

    function Sell.stopAutoSellItems()
        if sellItemsConn then sellItemsConn:Disconnect(); sellItemsConn = nil end
    end

    function Sell.startAutoSellPets()
        Sell.stopAutoSellPets()
        local accum = 0
        sellPetsConn = RunService.Heartbeat:Connect(function(dt)
            if not State.get("autoSellPets") then return end
            accum += dt
            if accum < 0.1 then return end
            accum = 0

            local player = Players.LocalPlayer
            local gui = player and player:FindFirstChild("PlayerGui")
            local profile = gui and gui:FindFirstChild("Profile")
            local petsFolder = profile and profile:FindFirstChild("Pets")
            if not petsFolder then return end

            local petsToSell = {}
            for _, pet in ipairs(petsFolder:GetChildren()) do
                local rarity = pet:FindFirstChild("Rarity")
                if rarity and isPetRarityAllowed(rarity.Value) then
                    table.insert(petsToSell, pet)
                end
            end

            if #petsToSell > 0 then
                local r = getRemote({"Systems", "ItemSelling", "SellItem"})
                if r and r:IsA("RemoteEvent") then
                    pcall(function()
                        r:FireServer(petsToSell, {})
                    end)
                end
            end
        end)
    end

    function Sell.stopAutoSellPets()
        if sellPetsConn then sellPetsConn:Disconnect(); sellPetsConn = nil end
    end

    function Sell.startOpenPetChests()
        Sell.stopOpenPetChests()
        local accum = 0
        openChestsConn = RunService.Heartbeat:Connect(function(dt)
            if not State.get("openAllPetChests") then return end
            accum += dt
            if accum < 0.1 then return end
            accum = 0

            local player = Players.LocalPlayer
            local gui = player and player:FindFirstChild("PlayerGui")
            local profile = gui and gui:FindFirstChild("Profile")
            local inventory = profile and profile:FindFirstChild("Inventory")
            if not inventory then return end

            local r = getRemote({"Systems", "Pets", "OpenPetChest"})
            if not (r and r:IsA("RemoteEvent")) then return end

            for _, chest in ipairs(inventory:GetChildren()) do
                local count = chest:FindFirstChild("Count")
                if count then
                    pcall(function()
                        r:FireServer(chest, 1)
                    end)
                end
            end
        end)
    end

    function Sell.stopOpenPetChests()
        if openChestsConn then openChestsConn:Disconnect(); openChestsConn = nil end
    end

    return Sell
end


