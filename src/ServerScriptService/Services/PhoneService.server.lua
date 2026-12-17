-- Téléphone RP : SMS, appels simulés, contacts en ligne et GPS.
-- Les SMS/appels sont limités aux joueurs connectés ; aucune voix réelle n'est transmise.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local function getRemote(name)
    local remote = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = remotes
    return remote
end
local actionRemote = getRemote("PhoneAction")
local updateRemote = getRemote("PhoneUpdate")
local gpsRemote = getRemote("PhoneGPS")
local notify = remotes:WaitForChild("Notify")

local destinations = {
    Banque = Vector3.new(35, 3, 0),
    Commissariat = Vector3.new(-80, 3, 0),
    Hopital = Vector3.new(0, 3, 100),
    Garage = Vector3.new(80, 3, 0),
    AgenceImmobiliere = Vector3.new(145, 3, -25),
    CentreVille = Vector3.new(0, 3, 0),
}
local calls = {}
local lastAction = {}

local function send(player, data)
    if player and player.Parent then updateRemote:FireClient(player, data) end
end

local function getTarget(userId)
    if type(userId) ~= "number" then return nil end
    return Players:GetPlayerByUserId(math.floor(userId))
end

local function clearCall(userId)
    local otherId = calls[userId]
    calls[userId] = nil
    if otherId then
        calls[otherId] = nil
        local other = Players:GetPlayerByUserId(otherId)
        if other then send(other, {type = "call_ended"}) end
    end
end

actionRemote.OnServerEvent:Connect(function(player, action, targetUserId, payload)
    if type(action) ~= "string" then return end
    local now = os.clock()
    if lastAction[player.UserId] and now - lastAction[player.UserId] < 0.65 then return end
    lastAction[player.UserId] = now

    if action == "contacts" then
        local contacts = {}
        for _, other in ipairs(Players:GetPlayers()) do
            if other ~= player then
                table.insert(contacts, {userId = other.UserId, name = other.DisplayName .. " (@" .. other.Name .. ")"})
            end
        end
        send(player, {type = "contacts", contacts = contacts})
        return
    end

    if action == "gps" then
        if type(payload) ~= "string" or not destinations[payload] then return end
        gpsRemote:FireClient(player, payload, destinations[payload])
        notify:FireClient(player, "GPS réglé : " .. payload)
        return
    end

    if action == "sms" then
        local target = getTarget(targetUserId)
        if not target or target == player or type(payload) ~= "string" then return end
        local message = payload:sub(1, 180)
        if message:match("^%s*$") then return end
        send(target, {type = "sms", from = player.DisplayName, message = message})
        send(player, {type = "sent", to = target.DisplayName, message = message})
        return
    end

    if action == "call" then
        local target = getTarget(targetUserId)
        if not target or target == player or calls[player.UserId] or calls[target.UserId] then
            notify:FireClient(player, "Appel impossible : joueur indisponible ou déjà en appel.")
            return
        end
        calls[player.UserId] = target.UserId
        calls[target.UserId] = player.UserId
        send(target, {type = "incoming_call", fromId = player.UserId, from = player.DisplayName})
        send(player, {type = "calling", to = target.DisplayName})
        return
    end

    if action == "accept" then
        local otherId = calls[player.UserId]
        local other = otherId and Players:GetPlayerByUserId(otherId)
        if other then
            send(player, {type = "call_connected", with = other.DisplayName})
            send(other, {type = "call_connected", with = player.DisplayName})
        end
        return
    end

    if action == "decline" or action == "hangup" then
        clearCall(player.UserId)
        send(player, {type = "call_ended"})
    end
end)

Players.PlayerRemoving:Connect(function(player)
    clearCall(player.UserId)
    lastAction[player.UserId] = nil
end)

print("CITY LIFE RP - téléphone RP chargé")
