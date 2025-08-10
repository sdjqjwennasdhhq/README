return function(Services, State)
    local SA = {}

    local Players = Services.Players
    local Workspace = workspace
    local RunService = Services.RunService

    local camera = Workspace.CurrentCamera
    local DrawingLib = Drawing

    local FOVCircle = DrawingLib and DrawingLib.new("Circle")
    local TargetLine = DrawingLib and DrawingLib.new("Line")

    if FOVCircle then
        FOVCircle.Visible = false
        FOVCircle.Thickness = 2
        FOVCircle.Filled = false
        FOVCircle.Transparency = 0.5
    end
    if TargetLine then
        TargetLine.Visible = false
        TargetLine.Thickness = 2
    end

    local function isEnemy(player)
        if not State.get("saTeamCheck") then return true end
        local lp = Players.LocalPlayer
        return (player:GetAttribute("Team") or -1) ~= (lp:GetAttribute("Team") or -1)
    end

    local function isVisible(targetPart)
        if not State.get("saVisibilityCheck") then return true end
        local origin = camera.CFrame.Position
        local direction = (targetPart.Position - origin).Unit * 1000
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = { Players.LocalPlayer.Character }
        params.FilterType = Enum.RaycastFilterType.Blacklist
        local result = Workspace:Raycast(origin, direction, params)
        if result then
            return result.Instance:IsDescendantOf(targetPart.Parent)
        end
        return true
    end

    local function worldToScreen(pos)
        local vp, on = camera:WorldToViewportPoint(pos)
        return Vector2.new(vp.X, vp.Y), on
    end

    local function closestTarget()
        local mousePos = Services.UserInputService:GetMouseLocation()
        local shortest = State.get("saFov") or 200
        local best
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Players.LocalPlayer and plr.Character and plr.Character:FindFirstChild(State.get("saBone") or "Head") then
                if not isEnemy(plr) then continue end
                local bone = plr.Character:FindFirstChild(State.get("saBone") or "Head")
                local screen, on = worldToScreen(bone.Position)
                if on and isVisible(bone) then
                    local dist = (mousePos - screen).Magnitude
                    if (State.get("saUseFov") and dist < shortest) or (not State.get("saUseFov")) then
                        shortest = dist
                        best = bone
                    end
                end
            end
        end
        local mobs = Workspace:FindFirstChild("Mobs")
        if mobs then
            for _, mob in ipairs(mobs:GetChildren()) do
                local bone = mob:FindFirstChild(State.get("saBone") or "Head")
                if bone then
                    local screen, on = worldToScreen(bone.Position)
                    if on and isVisible(bone) then
                        local dist = (mousePos - screen).Magnitude
                        if (State.get("saUseFov") and dist < shortest) or (not State.get("saUseFov")) then
                            shortest = dist
                            best = bone
                        end
                    end
                end
            end
        end
        return best
    end

    function SA.start()
        if SA._rsConn then SA._rsConn:Disconnect(); SA._rsConn=nil end
        SA._rsConn = RunService.RenderStepped:Connect(function()
            if not State.get("silentAim") then
                if FOVCircle then FOVCircle.Visible=false end
                if TargetLine then TargetLine.Visible=false end
                return
            end
            if FOVCircle then
                FOVCircle.Visible = State.get("saShowFov")
                FOVCircle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
                FOVCircle.Radius = State.get("saFov") or 200
            end
            local target = closestTarget()
            SA._target = target
            if TargetLine then
                if target and State.get("saShowLine") then
                    local sp = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
                    local tp, on = worldToScreen(target.Position)
                    if on then
                        TargetLine.Visible = true
                        TargetLine.From = sp
                        TargetLine.To = tp
                    else
                        TargetLine.Visible = false
                    end
                else
                    TargetLine.Visible = false
                end
            end
        end)

        if not SA._hooked and hookmetamethod then
            SA._hooked = true
            local oldNamecall
            oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                local args = { ... }
                if not checkcaller() and self == Workspace and method == "Raycast" and State.get("silentAim") and SA._target then
                    local origin = args[1]
                    local dir = (SA._target.Position - origin).Unit * 1000
                    args[2] = dir
                    return oldNamecall(self, unpack(args))
                end
                return oldNamecall(self, ...)
            end)
        end
    end

    function SA.stop()
        if SA._rsConn then SA._rsConn:Disconnect(); SA._rsConn=nil end
        if FOVCircle then FOVCircle.Visible=false end
        if TargetLine then TargetLine.Visible=false end
    end

    return SA
end


