return function(Services, State)
    local PlayerMod = {}

    local Players = Services.Players
    local RunService = Services.RunService

    local flyBV, flyBAV, flyConn
    local buttons = { W=false, A=false, S=false, D=false, Moving=false }

    local function onInput(input, down)
        local map = { W=Enum.KeyCode.W, A=Enum.KeyCode.A, S=Enum.KeyCode.S, D=Enum.KeyCode.D }
        for k, kc in pairs(map) do if input.KeyCode == kc then buttons[k] = down; buttons.Moving = buttons.W or buttons.A or buttons.S or buttons.D end end
    end

    function PlayerMod.startFly()
        PlayerMod.stopFly()
        local lp = Players.LocalPlayer; if not lp or not lp.Character then return end
        local head = lp.Character:FindFirstChild("Head"); local hum = lp.Character:FindFirstChildOfClass("Humanoid")
        if not head or not hum then return end
        hum.PlatformStand = true
        flyBV = Instance.new("BodyVelocity"); flyBAV = Instance.new("BodyAngularVelocity")
        flyBV.Velocity = Vector3.new(); flyBV.MaxForce = Vector3.new(1e4,1e4,1e4); flyBV.P=1000
        flyBAV.AngularVelocity = Vector3.new(); flyBAV.MaxTorque = Vector3.new(1e4,1e4,1e4); flyBAV.P=1000
        flyBV.Parent = head; flyBAV.Parent = head
        flyConn = RunService.Heartbeat:Connect(function(step)
            local c = workspace.CurrentCamera
            if not c or not lp.Character then return end
            if buttons.Moving then
                local dir = Vector3.new()
                if buttons.W then dir += c.CFrame.LookVector end
                if buttons.S then dir -= c.CFrame.LookVector end
                if buttons.A then dir -= c.CFrame.RightVector end
                if buttons.D then dir += c.CFrame.RightVector end
                flyBV.Velocity = dir * (State.get("flySpeed") or 50)
            else
                flyBV.Velocity = Vector3.new()
            end
        end)
        Services.UserInputService.InputBegan:Connect(function(i,g) if g then return end onInput(i, true) end)
        Services.UserInputService.InputEnded:Connect(function(i) onInput(i, false) end)
    end

    function PlayerMod.stopFly()
        if flyConn then flyConn:Disconnect(); flyConn=nil end
        if flyBV then flyBV:Destroy(); flyBV=nil end
        if flyBAV then flyBAV:Destroy(); flyBAV=nil end
        local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end

    function PlayerMod.applyWalk(deltaTime)
        if not State.get("customWalkEnabled") then return end
        local lp = Players.LocalPlayer; local char = lp and lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end
        local vs = hum.MoveDirection * (tonumber(State.get("walkSpeed")) or 50)
        local method = State.get("walkMethod") or "Velocity"
        if method == "Velocity" then
            root.Velocity = Vector3.new(vs.X, root.Velocity.Y, vs.Z)
        elseif method == "Vector" then
            root.CFrame = root.CFrame + (vs * deltaTime * 0.0001)
        elseif method == "CFrame" then
            root.CFrame = root.CFrame + (hum.MoveDirection * (tonumber(State.get("walkSpeed")) or 50) * deltaTime * 0.0001)
        else
            hum.WalkSpeed = tonumber(State.get("walkSpeed")) or 50
        end
    end

    function PlayerMod.enableInfiniteJump(on)
        if PlayerMod._ijConn then PlayerMod._ijConn:Disconnect(); PlayerMod._ijConn=nil end
        if on then
            PlayerMod._ijConn = Services.UserInputService.JumpRequest:Connect(function()
                local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass('Humanoid')
                if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end)
        end
    end

    function PlayerMod.applyJump()
        -- handled in slider callback in UI; here we rely on state
    end

    function PlayerMod.setTimeScale(value)
        local wk = Services.ReplicatedStorage:FindFirstChild("wkspc")
        if wk and wk:FindFirstChild("TimeScale") then wk.TimeScale.Value = value end
    end

    function PlayerMod.applyFOV()
        local p = Players.LocalPlayer
        if p and p:FindFirstChild("Settings") and p.Settings:FindFirstChild("FOV") then
            p.Settings.FOV.Value = tonumber(State.get("fovValue")) or 90
        end
    end

    function PlayerMod.noclip(on)
        if PlayerMod._ncConn then PlayerMod._ncConn:Disconnect(); PlayerMod._ncConn=nil end
        if on then
            PlayerMod._ncConn = RunService.Stepped:Connect(function()
                local char = Players.LocalPlayer.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        end
    end

    return PlayerMod
end


