return function(Services, State)
    local SkillsMod = {}

    local Players = Services.Players
    local ReplicatedStorage = Services.ReplicatedStorage
    local RunService = Services.RunService

    local skillsRemote
    local skillAttackRemote

    local function getRemote(path)
        local node = ReplicatedStorage
        for _, name in ipairs(path) do
            node = node and node:FindFirstChild(name) or nil
            if not node then return nil end
        end
        return node
    end

    local Character
    local HRP
    local function refreshChar()
        local lp = Players.LocalPlayer
        if not lp then return end
        Character = lp.Character or lp.CharacterAdded:Wait()
        HRP = Character:WaitForChild("HumanoidRootPart")
    end

    if Players.LocalPlayer.Character then refreshChar() end
    Players.LocalPlayer.CharacterAdded:Connect(refreshChar)

    local skillList = {
        "Whirlwind","FerociousRoar","Rumble","PiercingWave","Fireball","DrillStrike","FireBreath","FrenziedStrike","Eruption","SerpentStrike","Cannonball","Skybreaker","Eviscerate","Thunderclap","HammerStorm"
    }

    local selectedSkills = {}
    for _, name in ipairs(skillList) do selectedSkills[name] = true end

    local lastUse = {}
    local defaultCooldown = 2

    local function useSkill(skillName)
        skillsRemote = skillsRemote or getRemote({"Systems","Skills","UseSkill"})
        if not skillsRemote or not HRP then return end
        pcall(function() skillsRemote:FireServer(skillName, 1) end)
        task.wait(0.1)
        skillAttackRemote = skillAttackRemote or getRemote({"Systems","Combat","PlayerSkillAttack"})
        if skillAttackRemote then
            pcall(function() skillAttackRemote:FireServer({}, skillName, 1) end)
        end
    end

    function SkillsMod.setSkillEnabled(skillName, enabled)
        selectedSkills[skillName] = enabled and true or false
    end

    function SkillsMod.start()
        if SkillsMod._conn then SkillsMod._conn:Disconnect(); SkillsMod._conn = nil end
        SkillsMod._conn = RunService.Heartbeat:Connect(function()
            if not State.get("autoSkillEnabled") then return end
            local now = tick()
            for name, enabled in pairs(selectedSkills) do
                if enabled then
                    local lu = lastUse[name] or 0
                    if now - lu >= defaultCooldown then
                        useSkill(name)
                        lastUse[name] = now
                    end
                end
            end
        end)
    end

    function SkillsMod.stop()
        if SkillsMod._conn then SkillsMod._conn:Disconnect(); SkillsMod._conn = nil end
    end

    return SkillsMod
end


