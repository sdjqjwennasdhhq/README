return function(Services, State)
    local FPS = {}

    local Lighting = Services.Lighting
    local Workspace = workspace

    local originalCastShadows = {}
    local originalTransparency = {}
    local originalParticleState = {}
    local originalMaterial = {}

    local maxConn
    local superConn

    local function safe(pfn)
        local ok, _ = pcall(pfn)
        return ok
    end

    local function enableBase()
        safe(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            settings().Rendering.TextureQuality = Enum.TextureQuality.Level01
            settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Low
            Lighting.GlobalShadows = false
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("Texture") or v:IsA("Decal") then
                    v.Transparency = 1
                end
            end
        end)
    end

    local function disableBase()
        safe(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
            settings().Rendering.TextureQuality = Enum.TextureQuality.Automatic
            settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Automatic
            Lighting.GlobalShadows = true
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("Texture") or v:IsA("Decal") then
                    v.Transparency = 0
                end
            end
        end)
    end

    local function enableMax()
        enableBase()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                if originalCastShadows[obj] == nil then originalCastShadows[obj] = obj.CastShadow end
                if originalMaterial[obj] == nil then originalMaterial[obj] = obj.Material end
                safe(function()
                    obj.CastShadow = false
                    obj.Material = Enum.Material.SmoothPlastic
                end)
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") then
                if originalParticleState[obj] == nil then originalParticleState[obj] = obj.Enabled end
                safe(function() obj.Enabled = false end)
            end
        end
        if maxConn then maxConn:Disconnect() end
        maxConn = Workspace.DescendantAdded:Connect(function(obj)
            if obj:IsA("BasePart") then
                if originalCastShadows[obj] == nil then originalCastShadows[obj] = obj.CastShadow end
                if originalMaterial[obj] == nil then originalMaterial[obj] = obj.Material end
                safe(function()
                    obj.CastShadow = false
                    obj.Material = Enum.Material.SmoothPlastic
                end)
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") then
                if originalParticleState[obj] == nil then originalParticleState[obj] = obj.Enabled end
                safe(function() obj.Enabled = false end)
            end
        end)
    end

    local whitelistNames = {
        "Mobs","QuestNPCs","Ores","MobPortals","FishingSpots","Dungeon","Drops","CraftingStations","Characters","BossRoom","BossArenas"
    }

    local function isWhitelisted(obj)
        for _, name in ipairs(whitelistNames) do
            local folder = Workspace:FindFirstChild(name)
            if folder and obj:IsDescendantOf(folder) then
                return true
            end
        end
        return false
    end

    local function enableSuper()
        enableMax()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                if not isWhitelisted(obj) then
                    if originalTransparency[obj] == nil then originalTransparency[obj] = obj.Transparency end
                    safe(function() obj.Transparency = 1 end)
                else
                    safe(function() obj.CanCollide = false end)
                end
            elseif obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") or obj:IsA("Adornment") then
                if not isWhitelisted(obj) then safe(function() obj.Enabled = false end) end
            end
        end
        if superConn then superConn:Disconnect() end
        superConn = Workspace.DescendantAdded:Connect(function(obj)
            if obj:IsA("BasePart") then
                if not isWhitelisted(obj) then
                    if originalTransparency[obj] == nil then originalTransparency[obj] = obj.Transparency end
                    safe(function() obj.Transparency = 1 end)
                else
                    safe(function() obj.CanCollide = false end)
                end
            elseif obj:IsA("SurfaceGui") or obj:IsA("BillboardGui") or obj:IsA("Adornment") then
                if not isWhitelisted(obj) then safe(function() obj.Enabled = false end) end
            end
        end)
    end

    local function disableAll()
        if maxConn then maxConn:Disconnect(); maxConn = nil end
        if superConn then superConn:Disconnect(); superConn = nil end
        for obj, val in pairs(originalCastShadows) do
            if obj and obj.Parent and obj:IsA("BasePart") then safe(function() obj.CastShadow = val end) end
        end
        for obj, val in pairs(originalMaterial) do
            if obj and obj.Parent and obj:IsA("BasePart") then safe(function() obj.Material = val end) end
        end
        for obj, val in pairs(originalParticleState) do
            if obj and obj.Parent and (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke")) then safe(function() obj.Enabled = val end) end
        end
        for obj, val in pairs(originalTransparency) do
            if obj and obj.Parent and obj:IsA("BasePart") then safe(function() obj.Transparency = val end) end
        end
        originalCastShadows = {}
        originalMaterial = {}
        originalParticleState = {}
        originalTransparency = {}
        disableBase()
    end

    function FPS.apply()
        disableAll()
        if State.get("superMaxFpsBoost") then
            enableSuper()
        elseif State.get("maxFpsBoost") then
            enableMax()
        elseif State.get("fpsBoost") then
            enableBase()
        else
            disableBase()
        end
    end

    function FPS.reset()
        disableAll()
    end

    return FPS
end


