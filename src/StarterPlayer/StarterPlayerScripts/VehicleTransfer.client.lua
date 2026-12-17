-- VehicleTransfer.client.lua
-- Commande mobile/PC : /ventevoiture NomJoueur Type Prix
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local transfer = ReplicatedStorage:WaitForChild("CityLifeRemotes"):WaitForChild("TransferVehicle")

player.Chatted:Connect(function(message)
    if message:sub(1, 13):lower() ~= "/ventevoiture" then return end
    local parts = {}
    for part in (message:sub(15) .. "|"):gmatch("(.-)|") do
        table.insert(parts, part:match("^%s*(.-)%s*$"))
    end
    if #parts ~= 3 then
        warn("Format : /ventevoiture NomJoueur | Citadine/Moto/Camion | Prix")
        return
    end
    local ok, success, result = pcall(function()
        return transfer:InvokeServer(parts[1], parts[2], tonumber(parts[3]))
    end)
    warn(ok and tostring(result) or "Erreur pendant la vente.")
end)
