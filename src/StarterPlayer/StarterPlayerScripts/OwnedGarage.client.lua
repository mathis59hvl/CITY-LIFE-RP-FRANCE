-- Garage personnel mobile : sortie gratuite des catégories déjà possédées.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("CityLifeRemotes"):WaitForChild("SpawnOwnedVehicle")

local gui = Instance.new("ScreenGui")
gui.Name = "CityLifeOwnedGarage"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local open = Instance.new("TextButton")
open.Name = "OpenOwnedGarage"
open.Size = UDim2.fromOffset(54, 54)
open.Position = UDim2.new(0, 12, 1, -70)
open.BackgroundColor3 = Color3.fromRGB(28, 115, 82)
open.TextColor3 = Color3.new(1,1,1)
open.Text = "🚘"
open.TextScaled = true
open.Font = Enum.Font.GothamBold
open.Parent = gui
Instance.new("UICorner", open).CornerRadius = UDim.new(0, 14)

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(220, 190)
panel.Position = UDim2.new(0, 74, 1, -210)
panel.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 36)
title.Position = UDim2.fromOffset(6, 4)
title.BackgroundTransparency = 1
title.Text = "MON GARAGE"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = panel

local function add(text, y, category)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 38)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = Color3.fromRGB(40, 105, 155)
    button.TextColor3 = Color3.new(1,1,1)
    button.Text = text
    button.TextScaled = true
    button.Font = Enum.Font.GothamSemibold
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    button.Activated:Connect(function() remote:FireServer(category) end)
end
add("🚗 Sortir ma citadine", 46, "Citadine")
add("🏍️ Sortir ma moto", 89, "Moto")
add("🚚 Sortir mon camion", 132, "Camion")
open.Activated:Connect(function() panel.Visible = not panel.Visible end)
