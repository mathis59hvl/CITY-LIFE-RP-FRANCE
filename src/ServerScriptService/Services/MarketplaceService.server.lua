-- MarketplaceService.server.lua
-- Petites annonces persistantes : aucune vente/cession automatique pour le moment.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local store = DataStoreService:GetDataStore("CityLifeRP_Marketplace_v1")
local folder = ReplicatedStorage:FindFirstChild("MarketplaceRemotes") or Instance.new("Folder")
folder.Name = "MarketplaceRemotes"
folder.Parent = ReplicatedStorage

local function getRemote(className, name)
    local obj = folder:FindFirstChild(name) or Instance.new(className)
    obj.Name = name
    obj.Parent = folder
    return obj
end

local createAd = getRemote("RemoteFunction", "CreateAd")
local getAds = getRemote("RemoteFunction", "GetAds")
local removeAd = getRemote("RemoteFunction", "RemoveAd")
local categories = { Voiture = true, Logement = true, Objet = true }
local cooldown = {}
local readCooldown = {}
local removeCooldown = {}

local function readAds()
    local ok, data = pcall(function() return store:GetAsync("ads") end)
    if ok and type(data) == "table" then return data end
    return nil
end

local function clean(value, limit)
    if type(value) ~= "string" then return nil end
    value = value:gsub("[%c]", " "):sub(1, limit)
    if value:match("^%s*$") then return nil end
    return value
end

local function mutateAds(callback)
    local result
    local ok = pcall(function()
        store:UpdateAsync("ads", function(old)
            old = type(old) == "table" and old or {}
            result = callback(old)
            return old
        end)
    end)
    return ok, result
end

getAds.OnServerInvoke = function(player)
    local now = os.clock()
    if readCooldown[player.UserId] and now - readCooldown[player.UserId] < 1.5 then
        return {}
    end
    readCooldown[player.UserId] = now
    local ads = readAds()
    if not ads then return {} end
    local safe = {}
    for _, ad in ipairs(ads) do
        table.insert(safe, {
            id = ad.id, seller = ad.seller, userId = ad.userId,
            category = ad.category, title = ad.title,
            description = ad.description, price = ad.price
        })
    end
    return safe
end

createAd.OnServerInvoke = function(player, category, title, description, price)
    local now = os.clock()
    if cooldown[player.UserId] and now - cooldown[player.UserId] < 5 then
        return false, "Patiente quelques secondes."
    end
    cooldown[player.UserId] = now
    if not categories[category] then return false, "Catégorie invalide." end
    title, description = clean(title, 40), clean(description, 160)
    price = tonumber(price)
    if not title or not description or not price or price % 1 ~= 0 or price < 1 or price > 100000000 then
        return false, "Informations invalides. Prix : 1 à 100 000 000 €."
    end
    local id = tostring(player.UserId) .. "-" .. tostring(DateTime.now().UnixTimestampMillis)
    local ok, outcome = mutateAds(function(ads)
        local count = 0
        for _, ad in ipairs(ads) do
            if ad.userId == player.UserId then count += 1 end
        end
        if count >= 3 then return "LIMIT" end
        table.insert(ads, {
            id = id, userId = player.UserId, seller = player.DisplayName,
            category = category, title = title, description = description, price = price
        })
        while #ads > 100 do table.remove(ads, 1) end
        return "OK"
    end)
    if not ok then return false, "Sauvegarde indisponible." end
    if outcome == "LIMIT" then return false, "Maximum 3 annonces actives." end
    return true, "Annonce publiée."
end

removeAd.OnServerInvoke = function(player, id)
    local now = os.clock()
    if removeCooldown[player.UserId] and now - removeCooldown[player.UserId] < 2 then
        return false, "Patiente avant de retirer une autre annonce."
    end
    removeCooldown[player.UserId] = now
    if type(id) ~= "string" then return false, "Annonce invalide." end
    local removed = false
    local ok = mutateAds(function(ads)
        for i = #ads, 1, -1 do
            if ads[i].id == id and ads[i].userId == player.UserId then
                table.remove(ads, i)
                removed = true
                break
            end
        end
        return removed
    end)
    if not ok then return false, "Sauvegarde indisponible." end
    return removed, removed and "Annonce retirée." or "Annonce introuvable."
end

Players.PlayerRemoving:Connect(function(player)
    cooldown[player.UserId] = nil
    readCooldown[player.UserId] = nil
    removeCooldown[player.UserId] = nil
end)
