return function(Services, State)
    local Combat = {}

    local RunService = Services.RunService
    local ReplicatedStorage = Services.ReplicatedStorage

    local killAuraConn

    local function getRemote(path)
        local node = ReplicatedStorage
        for _, name in ipairs(path) do
            node = node and node:FindFirstChild(name) or nil
            if not node then return nil end
        end
        return node
    end

    function Combat.startKillAura()
        Combat.stopKillAura()
        local accum = 0
        killAuraConn = RunService.Heartbeat:Connect(function(dt)
            if not State.get("killAura") then return end
            accum += dt
            local tickSec = tonumber(State.get("killAuraTickSec")) or 0.3
            if tickSec < 0.2 then tickSec = 0.2 end
            local jitter = (math.random() * 0.04) - 0.02
            local target = math.max(0.2, tickSec + jitter)
            if accum < target then return end
            accum = 0

            local mobsFolder = workspace:FindFirstChild("Mobs")
            if not mobsFolder then return end
            local mobs = {}
            for _, child in ipairs(mobsFolder:GetChildren()) do
                table.insert(mobs, child)
            end
            if #mobs == 0 then return end

            local remote = getRemote({"Systems", "Combat", "PlayerAttack"})
            if remote and remote:IsA("RemoteEvent") then
                pcall(function()
                    remote:FireServer(mobs)
                end)
            end
        end)
    end

    function Combat.stopKillAura()
        if killAuraConn then killAuraConn:Disconnect(); killAuraConn = nil end
    end

    return Combat
end


