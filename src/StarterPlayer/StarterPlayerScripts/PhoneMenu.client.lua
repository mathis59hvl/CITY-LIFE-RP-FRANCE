-- Interface téléphone mobile RP.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PathfindingService = game:GetService("PathfindingService")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local action = remotes:WaitForChild("PhoneAction")
local update = remotes:WaitForChild("PhoneUpdate")
local gps = remotes:WaitForChild("PhoneGPS")

local gui = Instance.new("ScreenGui")
gui.Name = "CityLifePhone"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(instance, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = instance
end

local open = Instance.new("TextButton")
open.Size = UDim2.fromOffset(58, 58)
open.Position = UDim2.new(1, -72, 1, -82)
open.BackgroundColor3 = Color3.fromRGB(35, 105, 175)
open.Text = "📱"
open.TextScaled = true
open.Parent = gui
corner(open, 18)

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(290, 420)
panel.Position = UDim2.new(1, -302, 1, -510)
panel.BackgroundColor3 = Color3.fromRGB(18, 25, 38)
panel.Visible = false
panel.Parent = gui
corner(panel, 16)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 38)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "📱 MON TÉLÉPHONE"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 32)
close.Position = UDim2.new(1, -40, 0, 7)
close.Text = "X"
close.TextScaled = true
close.Parent = panel
corner(close, 8)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 36)
status.Position = UDim2.fromOffset(10, 44)
status.BackgroundColor3 = Color3.fromRGB(35, 48, 65)
status.TextColor3 = Color3.fromRGB(220, 230, 245)
status.Text = "Choisis une application."
status.TextWrapped = true
status.TextScaled = true
status.Parent = panel
corner(status, 8)

local tabs = Instance.new("Frame")
tabs.Size = UDim2.new(1, -20, 0, 36)
tabs.Position = UDim2.fromOffset(10, 88)
tabs.BackgroundTransparency = 1
tabs.Parent = panel

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -20, 1, -135)
content.Position = UDim2.fromOffset(10, 130)
content.BackgroundColor3 = Color3.fromRGB(27, 37, 53)
content.BorderSizePixel = 0
content.ScrollBarThickness = 5
content.CanvasSize = UDim2.fromOffset(0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = panel
corner(content, 9)
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 8)
pad.Parent = content

local selectedId
local selectedName
local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and child ~= layout and child ~= pad then child:Destroy() end
    end
end

local function addButton(text, callback, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 38)
    b.BackgroundColor3 = color or Color3.fromRGB(42, 105, 165)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.TextScaled = true
    b.Font = Enum.Font.GothamSemibold
    b.Parent = content
    corner(b, 7)
    b.Activated:Connect(callback)
    return b
end

local function addInput(placeholder, multiline)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -4, 0, multiline and 74 or 38)
    box.BackgroundColor3 = Color3.fromRGB(45, 55, 72)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.PlaceholderColor3 = Color3.fromRGB(175, 185, 200)
    box.PlaceholderText = placeholder
    box.Text = ""
    box.ClearTextOnFocus = false
    box.TextWrapped = true
    box.TextScaled = not multiline
    box.TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
    box.MultiLine = multiline or false
    box.Font = Enum.Font.Gotham
    box.Parent = content
    corner(box, 7)
    return box
end

local function showContacts()
    clearContent()
    selectedId, selectedName = nil, nil
    status.Text = "Contacts connectés au serveur."
    action:FireServer("contacts")
end

local function showSMS()
    clearContent()
    if not selectedId then
        status.Text = "Choisis d'abord un contact."
        action:FireServer("contacts")
        return
    end
    status.Text = "SMS vers " .. (selectedName or "contact")
    local box = addInput("Écris ton SMS (180 caractères max)", true)
    addButton("Envoyer le SMS", function()
        if box.Text ~= "" then
            action:FireServer("sms", selectedId, box.Text)
            box.Text = ""
        end
    end)
end

local function showCalls()
    clearContent()
    if not selectedId then
        status.Text = "Choisis d'abord un contact."
        action:FireServer("contacts")
        return
    end
    status.Text = "Appel simulé avec " .. (selectedName or "contact")
    addButton("📞 Appeler", function() action:FireServer("call", selectedId) end, Color3.fromRGB(35, 135, 80))
    addButton("Répondre à l'appel", function() action:FireServer("accept") end)
    addButton("Raccrocher / refuser", function() action:FireServer("hangup") end, Color3.fromRGB(150, 60, 60))
end

local function showGPS()
    clearContent()
    status.Text = "Choisis une destination."
    for _, place in ipairs({"CentreVille", "Banque", "Commissariat", "Hopital", "Garage", "AgenceImmobiliere"}) do
        addButton("📍 " .. place, function() action:FireServer("gps", nil, place) end)
    end
end

local function tab(text, x, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.2, -4, 1, 0)
    b.Position = UDim2.new(x, 0, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(42, 105, 165)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.TextScaled = true
    b.Parent = tabs
    corner(b, 6)
    b.Activated:Connect(callback)
end

tab("Contacts", 0, showContacts)
tab("SMS", 0.2, showSMS)
tab("Appels", 0.4, showCalls)
tab("GPS", 0.6, showGPS)
tab("Hist.", 0.8, function()
    clearContent()
    status.Text = "Historique sauvegardé (60 dernières entrées)."
    action:FireServer("history")
end)

local function openContactsFromResponse(contacts)
    clearContent()
    if #contacts == 0 then
        status.Text = "Aucun autre joueur connecté."
        return
    end
    status.Text = "Sélectionne un contact, puis SMS ou Appels."
    for _, contact in ipairs(contacts) do
        addButton(contact.name, function()
            selectedId = contact.userId
            selectedName = contact.name
            status.Text = "Contact choisi : " .. contact.name
        end)
    end
end

update.OnClientEvent:Connect(function(data)
    if type(data) ~= "table" then return end
    if data.type == "contacts" then
        openContactsFromResponse(data.contacts or {})
    elseif data.type == "sms" then
        status.Text = "SMS de " .. tostring(data.from) .. " : " .. tostring(data.message)
    elseif data.type == "sent" then
        status.Text = "SMS envoyé à " .. tostring(data.to)
    elseif data.type == "incoming_call" then
        status.Text = "Appel entrant de " .. tostring(data.from) .. " : onglet Appels > Répondre."
        selectedId = data.fromId
        selectedName = data.from
    elseif data.type == "calling" then
        status.Text = "Appel en cours vers " .. tostring(data.to)
    elseif data.type == "call_connected" then
        status.Text = "Appel connecté avec " .. tostring(data.with) .. " (simulation)."
    elseif data.type == "call_ended" then
        status.Text = "Appel terminé."
    elseif data.type == "history" then
        clearContent()
        local entries = data.entries or {}
        if #entries == 0 then status.Text = "Aucun historique pour le moment." return end
        status.Text = "Historique récent :"
        for _, entry in ipairs(entries) do
            local dateText = os.date("%d/%m %H:%M", tonumber(entry.at) or os.time())
            local line = tostring(entry.kind or "Événement") .. " • " .. tostring(entry.withName or "") .. " • " .. dateText
            if entry.message then line ..= " : " .. tostring(entry.message) end
            addButton(line, function() status.Text = line end, Color3.fromRGB(55, 75, 100))
        end
    end
end)

gps.OnClientEvent:Connect(function(place, position)
    local folderName = "CityLifeGPS_" .. player.UserId
    local old = workspace:FindFirstChild(folderName)
    if old then old:Destroy() end
    local routeFolder = Instance.new("Folder")
    routeFolder.Name = folderName
    routeFolder.Parent = workspace

    local marker = Instance.new("Part")
    marker.Name = "Destination"
    marker.Shape = Enum.PartType.Ball
    marker.Size = Vector3.new(3, 3, 3)
    marker.Position = position + Vector3.new(0, 4, 0)
    marker.Anchored = true
    marker.CanCollide = false
    marker.Material = Enum.Material.Neon
    marker.Color = Color3.fromRGB(40, 180, 255)
    marker.Parent = routeFolder

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromOffset(180, 42)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = marker
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "GPS : " .. tostring(place)
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0
    label.TextScaled = true
    label.Parent = billboard

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local pathObject = PathfindingService:CreatePath({
        AgentRadius = 3, AgentHeight = 5, AgentCanJump = true,
        WaypointSpacing = 10
    })
    local ok = pcall(function()
        pathObject:ComputeAsync(root.Position, position)
    end)
    local points = {}
    if ok and pathObject.Status == Enum.PathStatus.Success then
        for _, waypoint in ipairs(pathObject:GetWaypoints()) do
            table.insert(points, waypoint.Position + Vector3.new(0, 0.6, 0))
        end
    else
        table.insert(points, root.Position + Vector3.new(0, 0.6, 0))
        table.insert(points, position + Vector3.new(0, 0.6, 0))
        status.Text = "GPS : itinéraire direct provisoire vers " .. tostring(place)
    end
    for i = 1, #points - 1 do
        local a, b = points[i], points[i + 1]
        local delta = b - a
        local segment = Instance.new("Part")
        segment.Name = "RouteGPS"
        segment.Anchored = true
        segment.CanCollide = false
        segment.Material = Enum.Material.Neon
        segment.Color = Color3.fromRGB(35, 155, 255)
        segment.Size = Vector3.new(0.45, 0.18, delta.Magnitude)
        segment.CFrame = CFrame.lookAt((a + b) / 2, b)
        segment.Parent = routeFolder
    end
end)

open.Activated:Connect(function()
    panel.Visible = not panel.Visible
    if panel.Visible then showContacts() end
end)
close.Activated:Connect(function() panel.Visible = false end)
