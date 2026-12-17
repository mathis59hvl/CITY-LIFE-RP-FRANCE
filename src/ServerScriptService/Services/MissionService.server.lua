-- Missions simples et réelles : accepter auprès d'un donneur, rejoindre le point indiqué, valider sur place.
-- Toute la validation et les récompenses restent côté serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local notify = remotes:WaitForChild("Notify")
local folder = Workspace:FindFirstChild("CityLifeMissions") or Instance.new("Folder")
folder.Name = "CityLifeMissions"
folder.Parent = Workspace
folder:ClearAllChildren()

local missions = {
    {name="Livraison au garage", giver=Vector3.new(35,2,70), target=Vector3.new(155,2,35), reward=180, description="Apporte le colis au garage."},
    {name="Document à la mairie", giver=Vector3.new(-65,2,35), target=Vector3.new(85,2,155), reward=140, description="Dépose le document à la mairie."},
    {name="Aide au parc", giver=Vector3.new(115,2,115), target=Vector3.new(195,2,185), reward=110, description="Rejoins le point d'aide dans le parc."},
}
local active = {}
local lastCompleted = {}
local function makePoint(name, position, color, actionText)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = Vector3.new(7,1,7)
    part.Position = position
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Color = color
    part.Transparency = 0.25
    part.Parent = folder
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = actionText
    prompt.ObjectText = name
    prompt.HoldDuration = 0.5
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = part
    return part, prompt
end

for index, data in ipairs(missions) do
    local giver, acceptPrompt = makePoint("Mission_"..index.."_Depart", data.giver, Color3.fromRGB(40,150,255), "Prendre la mission")
    local target, finishPrompt = makePoint("Mission_"..index.."_Destination", data.target, Color3.fromRGB(60,220,130), "Valider la mission")
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromOffset(180,45)
    billboard.StudsOffset = Vector3.new(0,4,0)
    billboard.AlwaysOnTop = true
    billboard.Parent = giver
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1,1)
    label.BackgroundTransparency = 1
    label.Text = "📋 "..data.name
    label.TextColor3 = Color3.new(1,1,1)
    label.TextStrokeTransparency = 0.25
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard

    acceptPrompt.Triggered:Connect(function(player)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or (root.Position-giver.Position).Magnitude > 15 then return end
        if active[player] then
            notify:FireClient(player, "Termine d'abord ta mission actuelle.")
            return
        end
        if lastCompleted[player] and os.clock()-lastCompleted[player] < 30 then
            notify:FireClient(player, "Patiente 30 secondes avant une nouvelle mission.")
            return
        end
        active[player] = index
        target:SetAttribute("MissionForUserId", player.UserId)
        notify:FireClient(player, "Mission acceptée : "..data.description.." Récompense : "..data.reward.." €.")
    end)

    finishPrompt.Triggered:Connect(function(player)
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not root or (root.Position-target.Position).Magnitude > 15 then return end
        if active[player] ~= index then
            notify:FireClient(player, "Tu n'as pas accepté cette mission.")
            return
        end
        local stats = player:FindFirstChild("leaderstats")
        local cash = stats and stats:FindFirstChild("Argent")
        if not cash then return end
        cash.Value += data.reward
        active[player] = nil
        lastCompleted[player] = os.clock()
        notify:FireClient(player, "Mission terminée : +"..data.reward.." €.")
    end)
end

Players.PlayerRemoving:Connect(function(player)
    active[player] = nil
    lastCompleted[player] = nil
end)
print("CITY LIFE RP - missions de livraison et d'aide chargées")
