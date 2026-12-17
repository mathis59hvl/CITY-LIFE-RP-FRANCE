local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local chooseJob = remotes:WaitForChild("ChooseJob")
local spawnVehicle = remotes:WaitForChild("SpawnVehicle")
local spawnEmergency = remotes:WaitForChild("SpawnEmergencyVehicle")
local garageVehicle = remotes:WaitForChild("GarageVehicle")
local notify = remotes:WaitForChild("Notify")

local gui = Instance.new("ScreenGui")
gui.Name = "CityLifeMobileMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Menu"
panel.Size = UDim2.fromOffset(220, 435)
panel.Position = UDim2.new(0, 12, 0.5, -217)
panel.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
panel.BackgroundTransparency = 0.08
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 38)
title.Position = UDim2.fromOffset(6, 4)
title.BackgroundTransparency = 1
title.Text = "🇫🇷 CITY LIFE RP"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = panel

local function addButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 36)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = Color3.fromRGB(38, 105, 170)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextScaled = true
    button.Font = Enum.Font.GothamSemibold
    button.Parent = panel
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = button
    button.Activated:Connect(callback)
end

addButton("🚗 Sortir une voiture", 48, function()
    spawnVehicle:FireServer()
end)
addButton("👮 Métier : Policier", 90, function()
    chooseJob:FireServer("Policier")
end)
addButton("🚒 Métier : Pompier", 132, function()
    chooseJob:FireServer("Pompier")
end)
addButton("🔧 Métier : Mécanicien", 174, function()
    chooseJob:FireServer("Mecanicien")
end)
addButton("🧑 Métier : Citoyen", 216, function()
    chooseJob:FireServer("Citoyen")
end)
addButton("🚨 Véhicule Police / Pompiers", 258, function()
    spawnEmergency:FireServer()
end)
addButton("🚘 Citadine - 800 €", 300, function()
    garageVehicle:FireServer("Citadine")
end)
addButton("🏍️ Moto - 500 €", 342, function()
    garageVehicle:FireServer("Moto")
end)
addButton("🚚 Camion - 1 800 €", 384, function()
    garageVehicle:FireServer("Camion")
end)

notify.OnClientEvent:Connect(function(message)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "CITY LIFE RP",
        Text = tostring(message),
        Duration = 4
    })
end)