-- VehicleTransferService.server.lua
-- Vente entre joueurs : proximité, consentement par commande, prix contrôlé côté serveur.
-- Les véhicules possédés sont stockés par utilisateur dans le même DataStore que le garage.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local ownershipStore = DataStoreService:GetDataStore("CityLifeRP_VehicleOwnership_v1")
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local notify = remotes:WaitForChild("Notify")
local transfer = remotes:FindFirstChild("TransferVehicle") or Instance.new("RemoteFunction")
transfer.Name = "TransferVehicle"
transfer.Parent = remotes

local allowed = { Citadine = true, Moto = true, Camion = true }
local busy = {}

local function tell(player, message)
    notify:FireClient(player, message)
end

local function findPlayer(fragment)
    if type(fragment) ~= "string" then return nil end
    local needle = fragment:lower()
    for _, candidate in ipairs(Players:GetPlayers()) do
        if candidate.Name:lower() == needle or candidate.DisplayName:lower() == needle then
            return candidate
        end
    end
end

transfer.OnServerInvoke = function(seller, targetName, vehicleName, price)
    if type(targetName) ~= "string" or not allowed[vehicleName] then
        return false, "Nom du joueur ou véhicule invalide."
    end
    price = tonumber(price)
    if not price or price % 1 ~= 0 or price < 1 or price > 10000000 then
        return false, "Prix invalide (1 à 10 000 000 €)."
    end
    local buyer = findPlayer(targetName)
    if not buyer or buyer == seller then return false, "Acheteur introuvable." end
    local sChar, bChar = seller.Character, buyer.Character
    local sRoot = sChar and sChar:FindFirstChild("HumanoidRootPart")
    local bRoot = bChar and bChar:FindFirstChild("HumanoidRootPart")
    if not sRoot or not bRoot or (sRoot.Position - bRoot.Position).Magnitude > 25 then
        return false, "L'acheteur doit être à moins de 25 mètres."
    end
    if busy[seller.UserId] or busy[buyer.UserId] then return false, "Transaction déjà en cours." end

    local buyerStats = buyer:FindFirstChild("leaderstats")
    local sellerStats = seller:FindFirstChild("leaderstats")
    local buyerCash = buyerStats and buyerStats:FindFirstChild("Argent")
    local sellerCash = sellerStats and sellerStats:FindFirstChild("Argent")
    if not buyerCash or not sellerCash or buyerCash.Value < price then
        return false, "L'acheteur n'a pas assez d'argent liquide."
    end

    busy[seller.UserId], busy[buyer.UserId] = true, true
    local removed = false
    local removeOk, removeErr = pcall(function()
        ownershipStore:UpdateAsync("user_" .. seller.UserId, function(old)
            old = type(old) == "table" and old or {}
            local count = tonumber(old[vehicleName]) or 0
            if count < 1 then return old end
            old[vehicleName] = count - 1
            removed = true
            return old
        end)
    end)
    if not removeOk or not removed then
        busy[seller.UserId], busy[buyer.UserId] = nil, nil
        return false, removeOk and "Tu ne possèdes pas ce véhicule." or "Sauvegarde vendeur indisponible."
    end

    local added = false
    local addOk = pcall(function()
        ownershipStore:UpdateAsync("user_" .. buyer.UserId, function(old)
            old = type(old) == "table" and old or {}
            old[vehicleName] = (tonumber(old[vehicleName]) or 0) + 1
            added = true
            return old
        end)
    end)
    if not addOk or not added then
        pcall(function()
            ownershipStore:UpdateAsync("user_" .. seller.UserId, function(old)
                old = type(old) == "table" and old or {}
                old[vehicleName] = (tonumber(old[vehicleName]) or 0) + 1
                return old
            end)
        end)
        busy[seller.UserId], busy[buyer.UserId] = nil, nil
        return false, "Transfert annulé : sauvegarde acheteur indisponible."
    end

    buyerCash.Value -= price
    sellerCash.Value += price
    busy[seller.UserId], busy[buyer.UserId] = nil, nil
    tell(seller, "Véhicule vendu à " .. buyer.DisplayName .. " pour " .. price .. " €.")
    tell(buyer, "Tu as acheté " .. vehicleName .. " à " .. seller.DisplayName .. " pour " .. price .. " €.")
    return true, "Vente effectuée et propriété transférée."
end

Players.PlayerRemoving:Connect(function(player)
    busy[player.UserId] = nil
end)
