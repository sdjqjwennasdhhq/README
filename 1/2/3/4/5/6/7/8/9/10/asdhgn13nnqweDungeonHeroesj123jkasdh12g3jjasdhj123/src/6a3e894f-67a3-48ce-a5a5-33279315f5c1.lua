return function(Services, State)
    local AntiAfk = {}

    local antiAfkThread

    function AntiAfk.start()
        AntiAfk.stop()
        antiAfkThread = task.spawn(function()
            while State.get("antiAfk") do
                local vu = game:GetService("VirtualUser")
                pcall(function()
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new())
                end)
                task.wait(10)
            end
        end)
    end

    function AntiAfk.stop()
        -- loop observes state; will naturally exit
    end

    return AntiAfk
end


