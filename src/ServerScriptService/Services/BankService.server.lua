-- Banque persistante : solde séparé de l'argent liquide.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local bankStore = DataStoreService:GetDataStore("CityLifeRPFrance_Bank_v1")
local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local action = remotes:FindFirstChild("BankAction") or Instance.new("RemoteEvent")
action.Name = "BankAction"
action.Parent = remotes
local notify = remotes:WaitForChild("Notify")

local lastAction = {}
local allowedAmounts = { [100] = true, [500] = true, [1000] = true }

local function getBalances(player)
    local stats = player:FindFirstChild("leaderstats")
    if not stats then return nil, nil end
    return stats:FindFirstChild("Argent"), stats:FindFirstChild("Banque")
end

local function saveBank(player)
    local _, bank = getBalances(player)
    if not bank or player:GetAttribute("BankLoaded") ~= true then return end
    local ok, err = pcall(function()
        bankStore:SetAsync("bank_" .. player.UserId, math.max(0, math.floor(bank.Value)))
    end)
    if not ok then warn("Bank save failed for " .. player.Name .. ": " .. tostring(err)) end
end

Players.PlayerAdded:Connect(function(player)
    local stats = player:WaitForChild("leaderstats", 30)
    if not stats then return end
    local bank = Instance.new("IntValue")
    bank.Name = "Banque"
    bank.Value = 0
    bank.Parent = stats

    local ok, value = pcall(function()
        return bankStore:GetAsync("bank_" .. player.UserId)
    end)
    if ok then
        if type(value) == "number" then bank.Value = math.max(0, math.floor(value)) end
        player:SetAttribute("BankLoaded", true)
    else
        warn("Bank load failed for " .. player.Name .. "; bank actions disabled this session")
        player:SetAttribute("BankLoaded", false)
    end
end)

action.OnServerEvent:Connect(function(player, operation, amount)
    if player:GetAttribute("BankLoaded") ~= true then
        notify:FireClient(player, "Banque indisponible : chargement des données échoué.")
        return
    end
    if operation ~= "deposit" and operation ~= "withdraw" then return end
    if type(amount) ~= "number" or not allowedAmounts[amount] then return end

    local now = os.clock()
    if lastAction[player] and now - lastAction[player] < 0.8 then return end
    lastAction[player] = now

    local cash, bank = getBalances(player)
    if not cash or not bank then return end

    if operation == "deposit" then
        if cash.Value < amount then
            notify:FireClient(player, "Pas assez d'argent liquide.")
            return
        end
        cash.Value -= amount
        bank.Value += amount
        notify:FireClient(player, "Dépôt effectué : " .. amount .. " €")
    else
        if bank.Value < amount then
            notify:FireClient(player, "Solde bancaire insuffisant.")
            return
        end
        bank.Value -= amount
        cash.Value += amount
        notify:FireClient(player, "Retrait effectué : " .. amount .. " €")
    end
end)

Players.PlayerRemoving:Connect(function(player)
    saveBank(player)
    lastAction[player] = nil
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do saveBank(player) end
end)
