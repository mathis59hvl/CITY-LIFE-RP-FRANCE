-- PNJ piétons de démonstration dans le parc central.
local Players = game:GetService("Players")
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
local names = {"Habitant", "Passant", "Promeneur"}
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
