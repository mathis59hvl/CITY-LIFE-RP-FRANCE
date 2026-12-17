local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local buyProperty = remotes:WaitForChild("BuyProperty")
local shareKey = remotes:WaitForChild("ShareHouseKey")
local revokeKey = remotes:WaitForChild("RevokeHouseKey")

local gui = Instance.new("ScreenGui")
gui.Name = "CityLifeHousingMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local open = Instance.new("TextButton")
open.Name = "OpenHousing"
open.Size = UDim2.fromOffset(150, 38)
open.Position = UDim2.new(1, -162, 0, 14)
open.BackgroundColor3 = Color3.fromRGB(38, 105, 170)
open.TextColor3 = Color3.new(1, 1, 1)
open.Text = "🏠 Logements"
open.TextScaled = true
open.Font = Enum.Font.GothamBold
open.Parent = gui
Instance.new("UICorner", open).CornerRadius = UDim.new(0, 9)

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(260, 355)
panel.Position = UDim2.new(1, -272, 0, 60)
panel.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 38)
title.Position = UDim2.fromOffset(6, 4)
title.BackgroundTransparency = 1
title.Text = "🏠 AGENCE IMMOBILIÈRE"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = panel

local function addBuy(text, y, id)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 38)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = Color3.fromRGB(45, 125, 90)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.TextScaled = true
    button.Font = Enum.Font.GothamSemibold
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    button.Activated:Connect(function() buyProperty:FireServer(id) end)
end

addBuy("🏢 Appartement - 2 500 €", 48, "Appartement")
addBuy("🏡 Maison - 6 500 €", 92, "Maison")
addBuy("🏰 Villa - 15 000 €", 136, "Villa")

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -16, 0, 34)
hint.Position = UDim2.fromOffset(8, 180)
hint.BackgroundTransparency = 1
hint.Text = "Partager ou retirer les clés d'un ami connecté :"
hint.TextColor3 = Color3.fromRGB(220, 225, 235)
hint.TextWrapped = true
hint.TextScaled = true
hint.Font = Enum.Font.Gotham
hint.Parent = panel

local username = Instance.new("TextBox")
username.Size = UDim2.new(1, -20, 0, 34)
username.Position = UDim2.fromOffset(10, 218)
username.BackgroundColor3 = Color3.fromRGB(40, 50, 65)
username.TextColor3 = Color3.new(1, 1, 1)
username.PlaceholderText = "Nom Roblox exact"
username.Text = ""
username.ClearTextOnFocus = false
username.TextScaled = true
username.Font = Enum.Font.Gotham
username.Parent = panel
Instance.new("UICorner", username).CornerRadius = UDim.new(0, 7)

local send = Instance.new("TextButton")
send.Size = UDim2.new(1, -20, 0, 38)
send.Position = UDim2.fromOffset(10, 260)
send.BackgroundColor3 = Color3.fromRGB(38, 105, 170)
send.TextColor3 = Color3.new(1, 1, 1)
send.Text = "🔑 Partager les clés"
send.TextScaled = true
send.Font = Enum.Font.GothamBold
send.Parent = panel
Instance.new("UICorner", send).CornerRadius = UDim.new(0, 8)
send.Activated:Connect(function()
    if username.Text ~= "" then
        shareKey:FireServer(username.Text)
        username.Text = ""
    end
end)

local revoke = Instance.new("TextButton")
revoke.Size = UDim2.new(1, -20, 0, 38)
revoke.Position = UDim2.fromOffset(10, 304)
revoke.BackgroundColor3 = Color3.fromRGB(150, 65, 65)
revoke.TextColor3 = Color3.new(1, 1, 1)
revoke.Text = "🚫 Retirer les clés"
revoke.TextScaled = true
revoke.Font = Enum.Font.GothamBold
revoke.Parent = panel
Instance.new("UICorner", revoke).CornerRadius = UDim.new(0, 8)
revoke.Activated:Connect(function()
    if username.Text ~= "" then
        revokeKey:FireServer(username.Text)
        username.Text = ""
    end
end)

open.Activated:Connect(function() panel.Visible = not panel.Visible end)
