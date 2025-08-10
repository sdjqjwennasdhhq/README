return function(Services, State)
    local HUD = {}

    local Players = Services.Players
    local RunService = Services.RunService

    local screenGui
    local container
    local title
    local body
    local heartbeatConn

    local function ensureGui()
        if screenGui and container and body and title then return end
        local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "ValorHubHUD_DH"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.Parent = pg

        container = Instance.new("Frame")
        container.Name = "Container"
        container.Parent = screenGui
        container.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
        container.BackgroundTransparency = 0.2
        container.BorderSizePixel = 0
        container.Position = UDim2.new(0, 12, 0, 12)
        container.Size = UDim2.new(0, 260, 0, 160)

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = container

        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1
        stroke.Color = Color3.fromRGB(80, 120, 255)
        stroke.Transparency = 0.2
        stroke.Parent = container

        local grad = Instance.new("UIGradient")
        grad.Rotation = 90
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(24,24,28)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(10,10,12))
        })
        grad.Parent = container

        title = Instance.new("TextLabel")
        title.Name = "Title"
        title.Parent = container
        title.BackgroundTransparency = 1
        title.Text = "Valor Hub — Status"
        title.Font = Enum.Font.Ubuntu
        title.TextSize = 16
        title.TextColor3 = Color3.fromRGB(220, 230, 255)
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Position = UDim2.new(0, 12, 0, 10)
        title.Size = UDim2.new(1, -24, 0, 20)

        body = Instance.new("TextLabel")
        body.Name = "Body"
        body.Parent = container
        body.BackgroundTransparency = 1
        body.Font = Enum.Font.Ubuntu
        body.TextSize = 14
        body.TextColor3 = Color3.fromRGB(235, 235, 245)
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.Position = UDim2.new(0, 12, 0, 34)
        body.Size = UDim2.new(1, -24, 1, -44)
        body.TextWrapped = false
        body.Text = ""
    end

    local function boolIcon(on)
        return on and "●" or "○"
    end

    local function buildLines()
        local lines = {}
        table.insert(lines, string.format("%s Kill Aura", boolIcon(State.get("killAura"))))
        table.insert(lines, string.format("%s Auto Start | %s Play Again", boolIcon(State.get("autoStartDungeon")), boolIcon(State.get("autoPlayAgain"))))
        table.insert(lines, string.format("%s Auto Farm", boolIcon(State.get("autoFarm"))))
        table.insert(lines, string.format("%s Auto Skill", boolIcon(State.get("autoSkillEnabled"))))
        table.insert(lines, string.format("%s Auto Sell Items | %s Pets", boolIcon(State.get("autoSellItems")), boolIcon(State.get("autoSellPets"))))
        table.insert(lines, string.format("%s Open Pet Chests | %s Anti-AFK", boolIcon(State.get("openAllPetChests")), boolIcon(State.get("antiAfk"))))

        local fps = State.get("superMaxFpsBoost") and "Super" or (State.get("maxFpsBoost") and "Max" or (State.get("fpsBoost") and "On" or "Off"))
        table.insert(lines, "FPS Mode: " .. fps)

        local d = State.get("selectedDungeon") or "-"
        local diffIdx = State.get("selectedDifficulty") or 1
        local diffName = ({"Normal","Medium","Hard","Insane"})[diffIdx] or tostring(diffIdx)
        local pl = State.get("selectedPlayers") or 1
        table.insert(lines, string.format("Dungeon: %s [%s] x%d", tostring(d), tostring(diffName), tonumber(pl) or 1))

        return table.concat(lines, "\n")
    end

    function HUD.start()
        HUD.stop()
        ensureGui()
        heartbeatConn = RunService.RenderStepped:Connect(function()
            local enabled = State.get("hudEnabled") ~= false
            if screenGui then screenGui.Enabled = enabled end
            if not enabled then return end
            body.Text = buildLines()
        end)
    end

    function HUD.stop()
        if heartbeatConn then heartbeatConn:Disconnect(); heartbeatConn = nil end
        if screenGui then screenGui.Enabled = false end
    end

    return HUD
end


