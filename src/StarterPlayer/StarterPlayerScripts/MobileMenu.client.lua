local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local chooseJob = remotes:WaitForChild("ChooseJob")
local spawnVehicle = remotes:WaitForChild("SpawnVehicle")
local spawnEmergency = remotes:WaitForChild("SpawnEmergencyVehicle")
local garageVehicle = remotes:WaitForChild("GarageVehicle")
local bankAction = remotes:WaitForChild("BankAction")
local notify = remotes:WaitForChild("Notify")

local gui = Instance.new("ScreenGui")
gui.Name = "CityLifeMobileMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Menu"
panel.Size = UDim2.fromOffset(220, 478)
panel.Position = UDim2.new(0, 12, 0.5, -239)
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

local function styleButton(button, text)
    button.BackgroundColor3 = Color3.fromRGB(38, 105, 170)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextScaled = true
    button.Font = Enum.Font.GothamSemibold
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = button
end

local function addButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 36)
    button.Position = UDim2.fromOffset(10, y)
    styleButton(button, text)
    button.Parent = panel
    button.Activated:Connect(callback)
    return button
end

addButton("🚗 Sortir une voiture", 48, function() spawnVehicle:FireServer() end)
addButton("👮 Métier : Policier", 90, function() chooseJob:FireServer("Policier") end)
addButton("🚒 Métier : Pompier", 132, function() chooseJob:FireServer("Pompier") end)
addButton("🔧 Métier : Mécanicien", 174, function() chooseJob:FireServer("Mecanicien") end)
addButton("🧑 Métier : Citoyen", 216, function() chooseJob:FireServer("Citoyen") end)
addButton("🚨 Véhicule Police / Pompiers", 258, function() spawnEmergency:FireServer() end)
addButton("🚘 Citadine - 800 €", 300, function() garageVehicle:FireServer("Citadine") end)
addButton("🏍️ Moto - 500 €", 342, function() garageVehicle:FireServer("Moto") end)
addButton("🚚 Camion - 1 800 €", 384, function() garageVehicle:FireServer("Camion") end)

local bankPanel = Instance.new("Frame")
bankPanel.Name = "BankPanel"
bankPanel.Size = UDim2.fromOffset(250, 250)
bankPanel.Position = UDim2.new(0.5, -125, 0.5, -125)
bankPanel.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
bankPanel.Visible = false
bankPanel.Parent = gui
local bankCorner = Instance.new("UICorner")
bankCorner.CornerRadius = UDim.new(0, 12)
bankCorner.Parent = bankPanel

local bankTitle = Instance.new("TextLabel")
bankTitle.Size = UDim2.new(1, -16, 0, 42)
bankTitle.Position = UDim2.fromOffset(8, 5)
bankTitle.BackgroundTransparency = 1
bankTitle.Text = "🏦 BANQUE"
bankTitle.TextColor3 = Color3.new(1, 1, 1)
bankTitle.Font = Enum.Font.GothamBold
bankTitle.TextScaled = true
bankTitle.Parent = bankPanel

local balance = Instance.new("TextLabel")
balance.Size = UDim2.new(1, -16, 0, 30)
balance.Position = UDim2.fromOffset(8, 45)
balance.BackgroundTransparency = 1
balance.TextColor3 = Color3.fromRGB(180, 220, 255)
balance.Font = Enum.Font.Gotham
balance.TextScaled = true
balance.Parent = bankPanel

local function refreshBalance()
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Argent")
    local bank = stats and stats:FindFirstChild("Banque")
    balance.Text = "Liquide : " .. (cash and cash.Value or 0) .. " €  |  Banque : " .. (bank and bank.Value or 0) .. " €"
end

local function bankButton(text, y, callback, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 34)
    button.Position = UDim2.fromOffset(12, y)
    styleButton(button, text)
    if color then button.BackgroundColor3 = color end
    button.Parent = bankPanel
    button.Activated:Connect(callback)
end

bankButton("Déposer 100 €", 82, function() bankAction:FireServer("deposit", 100) end)
bankButton("Déposer 500 €", 121, function() bankAction:FireServer("deposit", 500) end)
bankButton("Retirer 100 €", 160, function() bankAction:FireServer("withdraw", 100) end)
bankButton("Retirer 500 €", 199, function() bankAction:FireServer("withdraw", 500) end)

local closeBank = Instance.new("TextButton")
closeBank.Size = UDim2.fromOffset(30, 30)
closeBank.Position = UDim2.new(1, -35, 0, 5)
styleButton(closeBank, "X")
closeBank.Parent = bankPanel
closeBank.Activated:Connect(function() bankPanel.Visible = false end)

addButton("🏦 Ouvrir la banque", 426, function()
    refreshBalance()
    bankPanel.Visible = not bankPanel.Visible
end)

local stats = player:WaitForChild("leaderstats", 30)
if stats then
    local cash = stats:WaitForChild("Argent", 10)
    local bank = stats:WaitForChild("Banque", 30)
    if cash then cash.Changed:Connect(refreshBalance) end
    if bank then bank.Changed:Connect(refreshBalance) end
end

notify.OnClientEvent:Connect(function(message)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "CITY LIFE RP",
            Text = tostring(message),
            Duration = 4
        })
    end)
    refreshBalance()
end)
