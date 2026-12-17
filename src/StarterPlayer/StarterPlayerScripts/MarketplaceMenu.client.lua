-- MarketplaceMenu.client.lua
-- Interface mobile des petites annonces. Publication via /annonce dans le chat.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("MarketplaceRemotes")
local createAd = remotes:WaitForChild("CreateAd")
local getAds = remotes:WaitForChild("GetAds")
local removeAd = remotes:WaitForChild("RemoveAd")
local StarterGui = game:GetService("StarterGui")

local function showNotice(message)
    local ok = pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "CITY LIFE RP - Annonces",
            Text = tostring(message),
            Duration = 5
        })
    end)
    if not ok then warn(tostring(message)) end
end

local gui = Instance.new("ScreenGui")
gui.Name = "MarketplaceMenu"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(155, 42)
open.Position = UDim2.new(1, -165, 0, 62)
open.Text = "🛒 Annonces"
open.TextScaled = true
open.Parent = gui

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0.9, 0, 0.72, 0)
panel.Position = UDim2.new(0.05, 0, 0.16, 0)
panel.BackgroundColor3 = Color3.fromRGB(24, 31, 43)
panel.Visible = false
panel.Parent = gui

local heading = Instance.new("TextLabel")
heading.Size = UDim2.new(1, -50, 0, 42)
heading.Text = "PETITES ANNONCES"
heading.TextScaled = true
heading.TextColor3 = Color3.new(1, 1, 1)
heading.BackgroundTransparency = 1
heading.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(42, 38)
close.Position = UDim2.new(1, -45, 0, 2)
close.Text = "X"
close.Parent = panel

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -16, 0, 42)
hint.Position = UDim2.fromOffset(8, 42)
hint.Text = "Publier : /annonce Voiture | Titre | Description | Prix"
hint.TextWrapped = true
hint.TextColor3 = Color3.new(1, 1, 1)
hint.BackgroundTransparency = 1
hint.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -92)
scroll.Position = UDim2.fromOffset(8, 86)
scroll.CanvasSize = UDim2.fromOffset(0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollBarThickness = 8
scroll.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = scroll

local function refresh()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    local ok, ads = pcall(function() return getAds:InvokeServer() end)
    if not ok or type(ads) ~= "table" then return end
    for _, ad in ipairs(ads) do
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, -8, 0, 100)
        card.BackgroundColor3 = Color3.fromRGB(42, 52, 68)
        card.Parent = scroll
        local info = Instance.new("TextLabel")
        info.Size = UDim2.new(1, -12, 1, -8)
        info.Position = UDim2.fromOffset(6, 4)
        info.BackgroundTransparency = 1
        info.TextColor3 = Color3.new(1, 1, 1)
        info.TextWrapped = true
        info.TextXAlignment = Enum.TextXAlignment.Left
        info.TextYAlignment = Enum.TextYAlignment.Top
        info.Text = string.format("[%s] %s — %d €\n%s\nVendeur : %s", ad.category, ad.title, ad.price, ad.description, ad.seller)
        info.Parent = card
        if ad.userId == player.UserId then
            local del = Instance.new("TextButton")
            del.Size = UDim2.fromOffset(76, 25)
            del.Position = UDim2.new(1, -82, 1, -29)
            del.Text = "Retirer"
            del.Parent = card
            del.MouseButton1Click:Connect(function()
                pcall(function() removeAd:InvokeServer(ad.id) end)
                refresh()
            end)
        end
    end
end

open.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
    if panel.Visible then refresh() end
end)
close.MouseButton1Click:Connect(function() panel.Visible = false end)

player.Chatted:Connect(function(message)
    if message:sub(1, 8) ~= "/annonce" then return end
    local parts = {}
    for part in (message:sub(10) .. "|"):gmatch("(.-)|") do
        table.insert(parts, part:match("^%s*(.-)%s*$"))
    end
    if #parts == 4 then
        local ok, success, result = pcall(function()
            return createAd:InvokeServer(parts[1], parts[2], parts[3], tonumber(parts[4]))
        end)
        showNotice(ok and tostring(result) or "Erreur marketplace.")
        if panel.Visible then refresh() end
    else
        showNotice("Format : /annonce Voiture | Titre | Description | Prix")
    end
end)
