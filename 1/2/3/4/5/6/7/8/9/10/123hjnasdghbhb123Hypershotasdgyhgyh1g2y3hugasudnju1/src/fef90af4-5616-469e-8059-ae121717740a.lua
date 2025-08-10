local Services = {}

local function get(service)
    return game:GetService(service)
end

Services.RunService = get("RunService")
Services.Players = get("Players")
Services.UserInputService = get("UserInputService")
Services.TweenService = get("TweenService")
Services.Lighting = get("Lighting")
Services.ReplicatedStorage = get("ReplicatedStorage")
Services.HttpService = get("HttpService")
Services.CoreGui = get("CoreGui")
Services.Stats = get("Stats")

return Services


