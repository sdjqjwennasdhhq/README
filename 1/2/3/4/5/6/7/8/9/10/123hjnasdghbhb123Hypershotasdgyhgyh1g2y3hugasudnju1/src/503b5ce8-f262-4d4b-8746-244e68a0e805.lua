return function(Services, State)
    local Visuals = {}

    local Lighting = Services.Lighting
    local Workspace = workspace
    local RunService = Services.RunService

    local fbOriginal
    local fpsOriginal = {}
    local aspectConn

    function Visuals.toggleFullBright(on)
        if on then
            if not fbOriginal then
                fbOriginal = {
                    Brightness = Lighting.Brightness,
                    ClockTime = Lighting.ClockTime,
                    FogEnd = Lighting.FogEnd,
                    GlobalShadows = Lighting.GlobalShadows,
                    Ambient = Lighting.Ambient,
                }
            end
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.new(1,1,1)
        else
            if fbOriginal then
                Lighting.Brightness = fbOriginal.Brightness
                Lighting.ClockTime = fbOriginal.ClockTime
                Lighting.FogEnd = fbOriginal.FogEnd
                Lighting.GlobalShadows = fbOriginal.GlobalShadows
                Lighting.Ambient = fbOriginal.Ambient
            end
        end
    end

    function Visuals.toggleFpsBoost(on)
        if on then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Decal") or obj:IsA("Texture") then
                    pcall(function() obj:Destroy() end)
                elseif obj:IsA("BasePart") then
                    if not fpsOriginal[obj] then
                        fpsOriginal[obj] = { Material = obj.Material, Reflectance = obj.Reflectance }
                    end
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = 0
                end
            end
        else
            for obj, data in pairs(fpsOriginal) do
                if obj and obj.Parent then
                    obj.Material = data.Material
                    obj.Reflectance = data.Reflectance
                end
            end
            fpsOriginal = {}
        end
    end

    function Visuals.applyAspect()
        if aspectConn then aspectConn:Disconnect(); aspectConn = nil end
        aspectConn = RunService.RenderStepped:Connect(function()
            local cam = Workspace.CurrentCamera
            local scale = tonumber(State.get("aspectRatio")) or 1.0
            cam.CFrame = cam.CFrame * CFrame.new(0,0,0, 1,0,0, 0,scale,0, 0,0,1)
        end)
    end

    -- Chams are applied in UI tick to arms/weapon models
    function Visuals.applyChams()
        local arms = Workspace:FindFirstChild("IgnoreThese") and Workspace.IgnoreThese:FindFirstChild("MyArms")
        if not arms then return end
        if State.get("chamsArms") then
            local block = arms:FindFirstChild("BlockArms")
            if block then
                local col = State.get("chamsArmsColor")
                local mat = Enum.Material[State.get("chamsArmsMaterial") or "ForceField"]
                for _, name in ipairs({"Left Arm","Right Arm"}) do
                    local part = block:FindFirstChild(name)
                    if part and part:IsA("BasePart") then
                        part.Color = col
                        part.Material = mat
                        part.Reflectance = 0
                    end
                end
            end
        end
        if State.get("chamsWeapon") then
            local wmodel = arms:FindFirstChild("WModel")
            if wmodel then
                local col = State.get("chamsWeaponColor")
                local mat = Enum.Material[State.get("chamsWeaponMaterial") or "Neon"]
                for _, obj in ipairs(wmodel:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        obj.Color = col
                        obj.Material = mat
                        obj.Reflectance = 0
                    end
                end
            end
        end
    end

    return Visuals
end


