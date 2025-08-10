return function(Services, State)
    local ESPB = {}

    local esp, esp_renderstep, framework
    function ESPB.load()
        local ok, e1, e2 = pcall(function()
            esp, esp_renderstep, framework = loadstring(game:HttpGet("https://raw.githubusercontent.com/GhostDuckyy/ESP-Library/refs/heads/main/nomercy.rip/source.lua"))()
        end)
        if not ok then return false end
        return true
    end

    function ESPB.applyDefaults()
        if not esp then return end
        esp.Settings.Enabled = State.get("espEnabled")
        esp.Settings.Team_Check = State.get("espTeamCheck")
        esp.Settings.Bold_Text = State.get("espBoldText") or false
        esp.Settings.Maximal_Distance = State.get("espMaxDistance") or 500
    end

    function ESPB.linkPlayers()
        if not esp then return end
        local Players = Services.Players
        local LocalPlayer = Players.LocalPlayer
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then esp:Player(p) end end
        Players.PlayerAdded:Connect(function(p) if p ~= LocalPlayer then esp:Player(p) end end)
        Players.PlayerRemoving:Connect(function(p) local obj = esp:GetObject(p); if obj then obj:Destroy() end end)
        local addedBots = {}
        Services.RunService.Heartbeat:Connect(function()
            local mobs = workspace:FindFirstChild("Mobs")
            if mobs then
                for _, mob in ipairs(mobs:GetChildren()) do
                    if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and not addedBots[mob] then
                        addedBots[mob] = true
                        local fake = { Name = mob.Name, Character = mob, GetAttribute = function() return nil end, IsA = function(_,c) return c=="Player" end, Parent = game }
                        esp:Player(fake, { Color = Color3.fromRGB(255,50,50), Transparency = 1, Outline = true })
                        mob.AncestryChanged:Connect(function()
                            if not mob:IsDescendantOf(game) then
                                local obj = esp:GetObject(fake); if obj then obj:Destroy() end
                                addedBots[mob] = nil
                            end
                        end)
                    end
                end
            end
        end)
    end

    return ESPB
end


