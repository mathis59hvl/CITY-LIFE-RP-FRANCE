-- Logements persistants, intérieurs visitables et clés partageables.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local ownershipStore = DataStoreService:GetDataStore("CityLifeRPFrance_Houses_v1")
local keysStore = DataStoreService:GetDataStore("CityLifeRPFrance_HouseKeys_v1")
local catalog = {
    Appartement = { price = 2500, position = Vector3.new(145, 2, 0), interior = Vector3.new(0, 250, 0), color = Color3.fromRGB(180, 190, 205) },
    Maison = { price = 6500, position = Vector3.new(185, 2, 0), interior = Vector3.new(100, 250, 0), color = Color3.fromRGB(220, 190, 150) },
    Villa = { price = 15000, position = Vector3.new(230, 2, 0), interior = Vector3.new(200, 250, 0), color = Color3.fromRGB(225, 225, 215) },
}
local playerHomes, properties, accessLists = {}, {}, {}
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local function getRemote(name)
    local remote = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = remotes
    return remote
end
local buyRemote = getRemote("BuyProperty")
local keyRemote = getRemote("ShareHouseKey")
local notify = remotes:WaitForChild("Notify")
local folder = workspace:FindFirstChild("PlayerProperties") or Instance.new("Folder")
folder.Name = "PlayerProperties"
folder.Parent = workspace

local function makePart(parent, name, size, position, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Parent = parent
    return part
end

local function hasAccess(propertyId, player)
    if properties[propertyId] == player.UserId then return true end
    return accessLists[propertyId] and accessLists[propertyId][player.UserId] == true
end

local function teleportTo(player, position)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        notify:FireClient(player, "Personnage introuvable, réessaie.")
        return
    end
    root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
end

local function buildInterior(propertyId, info)
    local model = Instance.new("Model")
    model.Name = propertyId .. "_Interieur"
    model.Parent = folder
    local p = info.interior
    local wall = Color3.fromRGB(225, 222, 210)
    makePart(model, "Sol", Vector3.new(24, 1, 20), p, Color3.fromRGB(135, 125, 110), Enum.Material.WoodPlanks)
    makePart(model, "Plafond", Vector3.new(24, 1, 20), p + Vector3.new(0, 9, 0), wall)
    makePart(model, "MurFond", Vector3.new(24, 9, 1), p + Vector3.new(0, 4.5, -10), wall)
    makePart(model, "MurGauche", Vector3.new(1, 9, 20), p + Vector3.new(-12, 4.5, 0), wall)
    makePart(model, "MurDroite", Vector3.new(1, 9, 20), p + Vector3.new(12, 4.5, 0), wall)
    makePart(model, "MurAvantGauche", Vector3.new(8, 9, 1), p + Vector3.new(-8, 4.5, 10), wall)
    makePart(model, "MurAvantDroite", Vector3.new(8, 9, 1), p + Vector3.new(8, 4.5, 10), wall)
    makePart(model, "Canape", Vector3.new(7, 2, 2), p + Vector3.new(-5, 1.5, -5), Color3.fromRGB(55, 95, 125))
    makePart(model, "Table", Vector3.new(4, 1, 3), p + Vector3.new(0, 1, -3), Color3.fromRGB(105, 70, 45), Enum.Material.Wood)
    makePart(model, "Lit", Vector3.new(6, 1.2, 8), p + Vector3.new(6, 1.1, 4), Color3.fromRGB(235, 235, 240))
    local exit = makePart(model, "Sortie", Vector3.new(3, 5, 0.5), p + Vector3.new(0, 2.5, 9.5), Color3.fromRGB(90, 55, 35))
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Sortir"
    prompt.ObjectText = "Porte d'entrée"
    prompt.HoldDuration = 0.4
    prompt.MaxActivationDistance = 10
    prompt.Parent = exit
    prompt.Triggered:Connect(function(player)
        if hasAccess(propertyId, player) then
            teleportTo(player, info.position + Vector3.new(0, 0, 14))
        else
            notify:FireClient(player, "Tu n'as pas les clés de ce logement.")
        end
    end)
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

for id, info in pairs(catalog) do
    local model = Instance.new("Model")
    model.Name = id
    model:SetAttribute("PropertyId", id)
    model.Parent = folder
    local base = makePart(model, "Maison", Vector3.new(22, 10, 18), info.position + Vector3.new(0, 5, 0), info.color, Enum.Material.Brick)
    makePart(model, "Toit", Vector3.new(24, 1, 20), info.position + Vector3.new(0, 10.5, 0), Color3.fromRGB(75, 55, 50))
    local door = makePart(model, "Porte", Vector3.new(3, 6, 0.5), info.position + Vector3.new(0, 3, 9.25), Color3.fromRGB(90, 55, 35))
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Entrer"
    prompt.ObjectText = id
    prompt.HoldDuration = 0.4
    prompt.MaxActivationDistance = 10
    prompt.Parent = door
    prompt.Triggered:Connect(function(player)
        if hasAccess(id, player) then
            teleportTo(player, info.interior)
        else
            notify:FireClient(player, "Logement privé : il te faut une clé.")
        end
    end)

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

    model:SetAttribute("Price", info.price)
    model:SetAttribute("OwnerUserId", 0)
    model.PrimaryPart = base
    properties[id] = nil
    accessLists[id] = {}
    buildInterior(id, info)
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
            local keysOk, ids = pcall(function()
                return keysStore:GetAsync("keys_" .. propertyId)
            end)
            if keysOk and type(ids) == "table" then
                for _, id in ipairs(ids) do
                    local numericId = tonumber(id)
                    if numericId and numericId ~= player.UserId then accessLists[propertyId][numericId] = true end
                end
            end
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

keyRemote.OnServerEvent:Connect(function(player, targetName)
    if type(targetName) ~= "string" or #targetName < 3 or #targetName > 20 or not targetName:match("^[%w_]+$") then return end
    local propertyId = playerHomes[player.UserId]
    if not propertyId or properties[propertyId] ~= player.UserId then
        notify:FireClient(player, "Tu dois posséder un logement pour partager ses clés.")
        return
    end
    local ok, targetId = pcall(function()
        return Players:GetUserIdFromNameAsync(targetName)
    end)
    if not ok or type(targetId) ~= "number" then
        notify:FireClient(player, "Nom Roblox introuvable.")
        return
    end
    if targetId == player.UserId then
        notify:FireClient(player, "Tu possèdes déjà les clés.")
        return
    end
    local targetPlayer = Players:GetPlayerByUserId(targetId)
    if not targetPlayer then
        notify:FireClient(player, "Le joueur doit être connecté pour recevoir les clés.")
        return
    end
    local ids = {}
    for id in pairs(accessLists[propertyId]) do table.insert(ids, tostring(id)) end
    accessLists[propertyId][targetId] = true
    table.insert(ids, tostring(targetId))
    local saveOk = pcall(function()
        keysStore:SetAsync("keys_" .. propertyId, ids)
    end)
    if not saveOk then
        accessLists[propertyId][targetId] = nil
        notify:FireClient(player, "Impossible de sauvegarder les clés.")
        return
    end
    notify:FireClient(player, "Clés partagées avec " .. targetName .. ".")
    notify:FireClient(targetPlayer, "Tu as reçu les clés du logement de " .. player.Name .. ".")
end)

print("CITY LIFE RP - logements, intérieurs et clés chargés")
