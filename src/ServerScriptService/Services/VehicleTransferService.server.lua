-- VehicleTransferService.server.lua
-- Vente de véhicule avec offre et acceptation explicite de l'acheteur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local ownershipStore = DataStoreService:GetDataStore("CityLifeRP_VehicleOwnership_v1")
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local notify = remotes:WaitForChild("Notify")
local offerRemote = remotes:FindFirstChild("VehicleTransferOffer") or Instance.new("RemoteEvent")
offerRemote.Name = "VehicleTransferOffer"
offerRemote.Parent = remotes
local requestOffer = remotes:FindFirstChild("TransferVehicle") or Instance.new("RemoteFunction")
requestOffer.Name = "TransferVehicle"
requestOffer.Parent = remotes
local acceptOffer = remotes:FindFirstChild("AcceptVehicleTransfer") or Instance.new("RemoteFunction")
acceptOffer.Name = "AcceptVehicleTransfer"
acceptOffer.Parent = remotes

local allowed = {Citadine=true, Moto=true, Camion=true}
local pending, busy, lastRequest = {}, {}, {}
local OFFER_LIFETIME = 30

local function tell(player, message)
    if player and player.Parent then notify:FireClient(player, message) end
end

local function findPlayer(name)
    if type(name) ~= "string" then return nil end
    local needle = name:lower()
    for _, candidate in ipairs(Players:GetPlayers()) do
        if candidate.Name:lower() == needle or candidate.DisplayName:lower() == needle then
            return candidate
        end
    end
end

requestOffer.OnServerInvoke = function(seller, targetName, vehicleName, price)
    if type(targetName) ~= "string" or not allowed[vehicleName] then
        return false, "Nom du joueur ou véhicule invalide."
    end
    price = tonumber(price)
    if not price or price % 1 ~= 0 or price < 1 or price > 10000000 then
        return false, "Prix invalide (1 à 10 000 000 €)."
    end
    local now = os.clock()
    if lastRequest[seller.UserId] and now-lastRequest[seller.UserId] < 3 then
        return false, "Patiente avant de proposer une autre vente."
    end
    lastRequest[seller.UserId] = now
    local buyer = findPlayer(targetName)
    if not buyer or buyer == seller then return false, "Acheteur introuvable." end
    local sRoot = seller.Character and seller.Character:FindFirstChild("HumanoidRootPart")
    local bRoot = buyer.Character and buyer.Character:FindFirstChild("HumanoidRootPart")
    if not sRoot or not bRoot or (sRoot.Position-bRoot.Position).Magnitude > 25 then
        return false, "L'acheteur doit être à moins de 25 mètres."
    end
    if pending[buyer.UserId] and os.clock() > pending[buyer.UserId].expires then
        pending[buyer.UserId] = nil
    end
    if pending[buyer.UserId] then return false, "Ce joueur a déjà une offre en attente." end
    pending[buyer.UserId] = {
        sellerId=seller.UserId, buyerId=buyer.UserId, vehicle=vehicleName,
        price=price, expires=now+OFFER_LIFETIME
    }
    offerRemote:FireClient(buyer, seller.DisplayName, vehicleName, price, OFFER_LIFETIME)
    tell(seller, "Offre envoyée à "..buyer.DisplayName..". Il doit l'accepter dans les 30 secondes.")
    return true, "Offre envoyée. La vente n'est pas encore effectuée."
end

acceptOffer.OnServerInvoke = function(buyer, decision)
    local offer = pending[buyer.UserId]
    if not offer then return false, "Aucune offre de véhicule en attente." end
    pending[buyer.UserId] = nil
    if decision ~= true then
        tell(Players:GetPlayerByUserId(offer.sellerId), buyer.DisplayName.." a refusé ton offre.")
        return true, "Offre refusée."
    end
    if os.clock() > offer.expires then return false, "Cette offre a expiré." end
    local seller = Players:GetPlayerByUserId(offer.sellerId)
    if not seller or not buyer.Parent then return false, "Le vendeur n'est plus disponible." end
    local sRoot = seller.Character and seller.Character:FindFirstChild("HumanoidRootPart")
    local bRoot = buyer.Character and buyer.Character:FindFirstChild("HumanoidRootPart")
    if not sRoot or not bRoot or (sRoot.Position-bRoot.Position).Magnitude > 25 then
        return false, "Vous devez toujours être à moins de 25 mètres."
    end
    if busy[seller.UserId] or busy[buyer.UserId] then return false, "Transaction déjà en cours." end
    local sStats, bStats = seller:FindFirstChild("leaderstats"), buyer:FindFirstChild("leaderstats")
    local sCash, bCash = sStats and sStats:FindFirstChild("Argent"), bStats and bStats:FindFirstChild("Argent")
    if not sCash or not bCash or bCash.Value < offer.price then return false, "Fonds insuffisants chez l'acheteur." end
    busy[seller.UserId], busy[buyer.UserId] = true, true

    local removed = false
    local removeOk = pcall(function()
        ownershipStore:UpdateAsync("user_"..seller.UserId, function(old)
            old = type(old)=="table" and old or {}
            local count = tonumber(old[offer.vehicle]) or 0
            if count < 1 then return old end
            old[offer.vehicle] = count-1
            removed = true
            return old
        end)
    end)
    if not removeOk or not removed then
        busy[seller.UserId], busy[buyer.UserId] = nil, nil
        return false, removeOk and "Le vendeur ne possède pas ce véhicule." or "Sauvegarde vendeur indisponible."
    end

    local added = false
    local addOk = pcall(function()
        ownershipStore:UpdateAsync("user_"..buyer.UserId, function(old)
            old = type(old)=="table" and old or {}
            old[offer.vehicle] = (tonumber(old[offer.vehicle]) or 0)+1
            added = true
            return old
        end)
    end)
    if not addOk or not added then
        local rollbackOk = pcall(function()
            ownershipStore:UpdateAsync("user_"..seller.UserId, function(old)
                old = type(old)=="table" and old or {}
                old[offer.vehicle] = (tonumber(old[offer.vehicle]) or 0)+1
                return old
            end)
        end)
        busy[seller.UserId], busy[buyer.UserId] = nil, nil
        if not rollbackOk then warn("CRITICAL: vehicle transfer rollback failed for seller "..seller.UserId) end
        return false, "Transfert annulé : sauvegarde acheteur indisponible."
    end

    local playerVehicles = workspace:FindFirstChild("PlayerVehicles")
    local sellerVehicle = playerVehicles and playerVehicles:FindFirstChild("Garage_" .. seller.UserId)
    if sellerVehicle and sellerVehicle:GetAttribute("VehicleType") == offer.vehicle then
        sellerVehicle:Destroy()
    end
    bCash.Value -= offer.price
    sCash.Value += offer.price
    busy[seller.UserId], busy[buyer.UserId] = nil, nil
    tell(seller, "Véhicule vendu à "..buyer.DisplayName.." pour "..offer.price.." €.")
    tell(buyer, "Tu as acheté "..offer.vehicle.." à "..seller.DisplayName.." pour "..offer.price.." €.")
    return true, "Achat confirmé et véhicule transféré."
end

Players.PlayerRemoving:Connect(function(player)
    pending[player.UserId] = nil
    for buyerId, offer in pairs(pending) do
        if offer.sellerId == player.UserId then pending[buyerId] = nil end
    end
    busy[player.UserId], lastRequest[player.UserId] = nil, nil
end)
