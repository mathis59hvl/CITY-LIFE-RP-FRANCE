-- Vente avec confirmation obligatoire de l'acheteur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local transfer = remotes:WaitForChild("TransferVehicle")
local accept = remotes:WaitForChild("AcceptVehicleTransfer")
local offer = remotes:WaitForChild("VehicleTransferOffer")
local StarterGui = game:GetService("StarterGui")

local function showNotice(message)
    local ok = pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "CITY LIFE RP - Vente",
            Text = tostring(message),
            Duration = 6
        })
    end)
    if not ok then warn(tostring(message)) end
end

player.Chatted:Connect(function(message)
    local lower = message:lower()
    if lower:sub(1,13) == "/ventevoiture" then
        local parts = {}
        for part in (message:sub(15).."|"):gmatch("(.-)|") do
            table.insert(parts, part:match("^%s*(.-)%s*$"))
        end
        if #parts ~= 3 then
            warn("Format : /ventevoiture NomJoueur | Citadine/Moto/Camion | Prix")
            return
        end
        local ok, success, result = pcall(function()
            return transfer:InvokeServer(parts[1], parts[2], tonumber(parts[3]))
        end)
        showNotice(ok and tostring(result) or "Erreur pendant l'envoi de l'offre.")
    elseif lower == "/acceptervente" then
        local ok, success, result = pcall(function() return accept:InvokeServer(true) end)
        showNotice(ok and tostring(result) or "Erreur pendant l'acceptation.")
    elseif lower == "/refuservente" then
        local ok, success, result = pcall(function() return accept:InvokeServer(false) end)
        showNotice(ok and tostring(result) or "Erreur pendant le refus.")
    end
end)

offer.OnClientEvent:Connect(function(sellerName, vehicleName, price, seconds)
    showNotice(sellerName.." propose "..vehicleName.." pour "..price.." €. Tape /acceptervente ou /refuservente dans le chat sous "..seconds.." secondes.")
end)
