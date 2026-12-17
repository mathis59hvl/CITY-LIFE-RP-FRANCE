-- PNJ piétons de démonstration dans le parc central.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PathfindingService = game:GetService("PathfindingService")
local Workspace = game:GetService("Workspace")

local folder = Workspace:FindFirstChild("CityLifePedestrians") or Instance.new("Folder")
folder.Name = "CityLifePedestrians"
folder.Parent = Workspace
folder:ClearAllChildren()

local route = {
    Vector3.new(125, 3, 145),
    Vector3.new(145, 3, 195),
    Vector3.new(195, 3, 175),
    Vector3.new(180, 3, 125),
}
local names = {"Habitant", "Commerçant", "Promeneur"}
local dialogue = {"Bonjour ! Tu peux aider les habitants en ville.", "Salut ! Merci de donner un coup de main au quartier.", "Belle journée ! Le parc a besoin de bénévoles."}
local rewards = {35, 45, 30}
local cooldowns = {}
local offsets = {Vector3.new(0,0,0), Vector3.new(8,0,4), Vector3.new(-7,0,-5)}

local function createPedestrian(index)
    local description = Instance.new("HumanoidDescription")
    local model
    local ok, result = pcall(function()
        return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
    end)
    description:Destroy()
    if not ok or not result then
        warn("Impossible de créer le PNJ " .. index .. " : " .. tostring(result))
        return
    end
    model = result
    model.Name = names[index] or ("Passant_" .. index)
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then model:Destroy() return end
    humanoid.DisplayName = names[index] or "Habitant"
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    humanoid.WalkSpeed = 8
    humanoid.MaxHealth = 100
    humanoid.Health = 100
    model:PivotTo(CFrame.new(route[index] + offsets[index]))
    model.Parent = folder

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "ParlerAuPNJ"
    prompt.ActionText = "Parler"
    prompt.ObjectText = names[index] or "Habitant"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.HoldDuration = 0.3
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = root
    prompt.Triggered:Connect(function(player)
        local playerRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not playerRoot or (playerRoot.Position - root.Position).Magnitude > 13 then return end
        local key = tostring(player.UserId) .. "_" .. tostring(index)
        local now = os.clock()
        if cooldowns[key] and now - cooldowns[key] < 300 then
            local notify = ReplicatedStorage:WaitForChild("CityLifeRemotes"):WaitForChild("Notify")
            notify:FireClient(player, "Merci ! Tu as déjà aidé cette personne récemment.")
            return
        end
        local stats = player:FindFirstChild("leaderstats")
        local cash = stats and stats:FindFirstChild("Argent")
        if not cash then return end
        cooldowns[key] = now
        cash.Value += rewards[index] or 30
        local notify = ReplicatedStorage:WaitForChild("CityLifeRemotes"):WaitForChild("Notify")
        notify:FireClient(player, dialogue[index] .. " Récompense : +" .. tostring(rewards[index] or 30) .. " €.")
    end)

    task.spawn(function()
        local waypointIndex = index
        while model.Parent and humanoid.Health > 0 do
            waypointIndex = waypointIndex % #route + 1
            local destination = route[waypointIndex] + offsets[index]
            local pathObject = PathfindingService:CreatePath({
                AgentRadius = 2, AgentHeight = 5, AgentCanJump = true,
                WaypointSpacing = 6
            })
            local pathOk = pcall(function()
                pathObject:ComputeAsync(root.Position, destination)
            end)
            if pathOk and pathObject.Status == Enum.PathStatus.Success then
                for _, waypoint in ipairs(pathObject:GetWaypoints()) do
                    if not model.Parent then break end
                    if waypoint.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end
                    humanoid:MoveTo(waypoint.Position)
                    local reached = humanoid.MoveToFinished:Wait()
                    if not reached then break end
                end
            else
                humanoid:MoveTo(destination)
                humanoid.MoveToFinished:Wait(8)
            end
            task.wait(2 + index)
        end
    end)
end

for i = 1, 3 do
    task.spawn(createPedestrian, i)
    task.wait(2)
end
print("CITY LIFE RP - PNJ piétons du parc chargés")
