local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local buyProperty = remotes:WaitForChild("BuyProperty")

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
panel.Size = UDim2.fromOffset(245, 220)
panel.Position = UDim2.new(1, -257, 0, 60)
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
    button.Size = UDim2.new(1, -20, 0, 42)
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
addBuy("🏡 Maison - 6 500 €", 96, "Maison")
addBuy("🏰 Villa - 15 000 €", 144, "Villa")

open.Activated:Connect(function() panel.Visible = not panel.Visible end)
