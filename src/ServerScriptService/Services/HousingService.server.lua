-- Logements persistants : une propriété maximum par joueur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local ownershipStore = DataStoreService:GetDataStore("CityLifeRPFrance_Houses_v1")
local catalog = {
    Appartement = { price = 2500, position = Vector3.new(145, 2, 0), color = Color3.fromRGB(180, 190, 205) },
    Maison = { price = 6500, position = Vector3.new(185, 2, 0), color = Color3.fromRGB(220, 190, 150) },
    Villa = { price = 15000, position = Vector3.new(230, 2, 0), color = Color3.fromRGB(225, 225, 215) },
}
local playerHomes = {}
local properties = {}
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local buyRemote = remotes:FindFirstChild("BuyProperty") or Instance.new("RemoteEvent")
buyRemote.Name = "BuyProperty"
buyRemote.Parent = remotes
local notify = remotes:WaitForChild("Notify")

local folder = workspace:FindFirstChild("PlayerProperties") or Instance.new("Folder")
folder.Name = "PlayerProperties"
folder.Parent = workspace

local function makePart(parent, name, size, position, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color
    part.Material = Enum.Material.SmoothPlastic
    part.Parent = parent
    return part
end

local function updateSign(sign, ownerName)
    sign.SurfaceGui.Label.Text = ownerName or "À VENDRE"
end

for id, info in pairs(catalog) do
    local model = Instance.new("Model")
    model.Name = id
    model:SetAttribute("PropertyId", id)
    model.Parent = folder

    local base = makePart(model, "Maison", Vector3.new(22, 10, 18), info.position + Vector3.new(0, 5, 0), info.color)
    base.Material = Enum.Material.Brick
    makePart(model, "Toit", Vector3.new(24, 1, 20), info.position + Vector3.new(0, 10.5, 0), Color3.fromRGB(75, 55, 50))
    local door = makePart(model, "Porte", Vector3.new(3, 6, 0.5), info.position + Vector3.new(0, 3, 9.25), Color3.fromRGB(90, 55, 35))
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Ouvrir / fermer"
    prompt.ObjectText = id
    prompt.HoldDuration = 0.4
    prompt.MaxActivationDistance = 10
    prompt.Parent = door

    local signPart = makePart(model, "Panneau", Vector3.new(7, 3, 0.4), info.position + Vector3.new(0, 3, -9.3), Color3.fromRGB(30, 45, 60))
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.Parent = signPart
    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "À VENDRE"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui

    local inside = false
    prompt.Triggered:Connect(function(player)
        if properties[id] ~= player.UserId then
            notify:FireClient(player, "Cette propriété ne t'appartient pas.")
            return
        end
        inside = not inside
        door.CanCollide = not inside
        door.Transparency = inside and 0.55 or 0
        notify:FireClient(player, inside and "Porte déverrouillée." or "Porte verrouillée.")
    end)

    properties[id] = nil
    model:SetAttribute("Price", info.price)
    model:SetAttribute("OwnerUserId", 0)
    model:SetAttribute("BasePosition", info.position)
    model.PrimaryPart = base
end

local function setOwner(propertyId, userId, name)
    properties[propertyId] = userId
    local model = folder:FindFirstChild(propertyId)
    if not model then return end
    model:SetAttribute("OwnerUserId", userId)
    local sign = model:FindFirstChild("Panneau")
    local surface = sign and sign:FindFirstChildOfClass("SurfaceGui")
    local label = surface and surface:FindFirstChild("Label")
    if label then label.Text = name end
end

Players.PlayerAdded:Connect(function(player)
    local ok, propertyId = pcall(function()
        return ownershipStore:GetAsync("player_" .. player.UserId)
    end)
    if ok and type(propertyId) == "string" and catalog[propertyId] then
        local ownerOk, ownerId = pcall(function()
            return ownershipStore:GetAsync("property_" .. propertyId)
        end)
        if ownerOk and (ownerId == player.UserId or ownerId == tostring(player.UserId)) then
            playerHomes[player.UserId] = propertyId
            setOwner(propertyId, player.UserId, player.Name)
        else
            warn("Property ownership mismatch for " .. player.Name)
        end
    elseif not ok then
        warn("House data load failed for " .. player.Name)
    end
end)

buyRemote.OnServerEvent:Connect(function(player, propertyId)
    local info = catalog[propertyId]
    if not info then return end
    if playerHomes[player.UserId] then
        notify:FireClient(player, "Tu possèdes déjà un logement.")
        return
    end
    if properties[propertyId] then
        notify:FireClient(player, "Ce logement est déjà vendu.")
        return
    end
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Argent")
    if not cash or cash.Value < info.price then
        notify:FireClient(player, "Pas assez d'argent liquide pour cet achat.")
        return
    end

    local claimOk, claimedOwner = pcall(function()
        return ownershipStore:UpdateAsync("property_" .. propertyId, function(old)
            if old == nil or old == 0 or old == "0" then return player.UserId end
            return old
        end)
    end)
    if not claimOk or (claimedOwner ~= player.UserId and claimedOwner ~= tostring(player.UserId)) then
        notify:FireClient(player, "Impossible d'acheter : logement indisponible.")
        return
    end

    local saveOk = pcall(function()
        ownershipStore:SetAsync("player_" .. player.UserId, propertyId)
    end)
    if not saveOk then
        pcall(function()
            ownershipStore:UpdateAsync("property_" .. propertyId, function(old)
                if old == player.UserId then return nil end
                return old
            end)
        end)
        notify:FireClient(player, "Erreur de sauvegarde : achat annulé.")
        return
    end

    cash.Value -= info.price
    playerHomes[player.UserId] = propertyId
    setOwner(propertyId, player.UserId, player.Name)
    notify:FireClient(player, "Félicitations ! Tu as acheté : " .. propertyId .. ".")
end)

print("CITY LIFE RP - logements persistants chargés")
