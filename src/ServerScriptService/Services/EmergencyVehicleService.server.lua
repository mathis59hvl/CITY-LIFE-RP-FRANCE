-- EmergencyVehicleService.server.lua
-- Véhicule de service simple avec rampe lumineuse fonctionnelle.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local spawnEmergency = remotes:FindFirstChild("SpawnEmergencyVehicle") or Instance.new("RemoteEvent")
spawnEmergency.Name = "SpawnEmergencyVehicle"
spawnEmergency.Parent = remotes

local vehicles = Workspace:WaitForChild("PlayerVehicles")
local cooldown = {}

local function notify(player, message)
    local event = remotes:FindFirstChild("Notify")
    if event then event:FireClient(player, message) end
end

local function createEmergencyCar(player)
    local stats = player:FindFirstChild("leaderstats")
    local job = stats and stats:FindFirstChild("Metier")
    if not job or (job.Value ~= "Policier" and job.Value ~= "Pompier") then
        notify(player, "Véhicule réservé à la Police et aux Pompiers.")
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local old = vehicles:FindFirstChild("Emergency_" .. player.UserId)
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = "Emergency_" .. player.UserId
    local body = Instance.new("Part")
    body.Name = "Carrosserie"
    body.Size = Vector3.new(7, 1.4, 12)
    body.CFrame = root.CFrame * CFrame.new(0, 2, -16)
    body.Color = job.Value == "Policier" and Color3.fromRGB(20, 45, 110) or Color3.fromRGB(190, 35, 35)
    body.Material = Enum.Material.SmoothPlastic
    body.Anchored = false
    body.Parent = model
    model.PrimaryPart = body

    local seat = Instance.new("VehicleSeat")
    seat.Name = "Conducteur"
    seat.Size = Vector3.new(2, 0.6, 2)
    seat.CFrame = body.CFrame * CFrame.new(0, 1.1, 0)
    seat.Anchored = false
    seat.MaxSpeed = 90
    seat.Torque = 12000
    seat.Parent = model
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = body
    weld.Part1 = seat
    weld.Parent = body

    local driveHinges = {}
    for _, offset in ipairs({
        Vector3.new(-3.1, -0.5, -3.8), Vector3.new(3.1, -0.5, -3.8),
        Vector3.new(-3.1, -0.5, 3.8), Vector3.new(3.1, -0.5, 3.8)
    }) do
        local wheel = Instance.new("Part")
        wheel.Name = "Roue"
        wheel.Shape = Enum.PartType.Cylinder
        wheel.Size = Vector3.new(1.2, 2, 2)
        wheel.CFrame = body.CFrame * CFrame.new(offset)
        wheel.Color = Color3.fromRGB(22, 22, 22)
        wheel.Material = Enum.Material.Rubber
        wheel.Anchored = false
        wheel.Parent = model
        local chassisAttachment = Instance.new("Attachment")
        chassisAttachment.Position = offset
        chassisAttachment.Axis = Vector3.new(1, 0, 0)
        chassisAttachment.Parent = body
        local wheelAttachment = Instance.new("Attachment")
        wheelAttachment.Axis = Vector3.new(1, 0, 0)
        wheelAttachment.Parent = wheel
        local hinge = Instance.new("HingeConstraint")
        hinge.Attachment0 = chassisAttachment
        hinge.Attachment1 = wheelAttachment
        hinge.ActuatorType = Enum.ActuatorType.Motor
        hinge.MotorMaxTorque = 36000
        hinge.AngularVelocity = 0
        hinge.Parent = model
        table.insert(driveHinges, hinge)
    end

    local bar = Instance.new("Part")
    bar.Name = "RampeLumineuse"
    bar.Size = Vector3.new(3.2, 0.35, 0.8)
    bar.CFrame = body.CFrame * CFrame.new(0, 1.05, 0)
    bar.Anchored = false
    bar.CanCollide = false
    bar.Material = Enum.Material.Neon
    bar.Parent = model
    local barWeld = Instance.new("WeldConstraint")
    barWeld.Part0 = body
    barWeld.Part1 = bar
    barWeld.Parent = body

    local left = Instance.new("PointLight")
    left.Name = "FlashBleu"
    left.Color = Color3.fromRGB(30, 100, 255)
    left.Range = 22
    left.Brightness = 3
    left.Parent = bar
    local right = Instance.new("PointLight")
    right.Name = "FlashRouge"
    right.Color = Color3.fromRGB(255, 35, 35)
    right.Range = 22
    right.Brightness = 0
    right.Parent = bar

    model.Parent = vehicles
    pcall(function() body:SetNetworkOwner(player) end)
    task.spawn(function()
        while model.Parent do
            left.Brightness, right.Brightness = 3, 0
            bar.Color = Color3.fromRGB(30, 100, 255)
            task.wait(0.35)
            left.Brightness, right.Brightness = 0, 3
            bar.Color = Color3.fromRGB(255, 35, 35)
            task.wait(0.35)
        end
    end)

    seat:Sit(character:FindFirstChildOfClass("Humanoid"))
    task.spawn(function()
        while model.Parent and seat.Parent do
            local throttle = seat.Occupant and seat.ThrottleFloat or 0
            for _, hinge in ipairs(driveHinges) do
                if hinge.Parent then hinge.AngularVelocity = throttle * 20 end
            end
            task.wait(0.08)
        end
    end)
    notify(player, "Véhicule de service sorti. Rampe lumineuse activée.")
end

spawnEmergency.OnServerEvent:Connect(function(player)
    local now = os.clock()
    if cooldown[player] and now - cooldown[player] < 5 then return end
    cooldown[player] = now
    createEmergencyCar(player)
end)
Players.PlayerRemoving:Connect(function(player)
    cooldown[player] = nil
    local old = vehicles:FindFirstChild("Emergency_" .. player.UserId)
    if old then old:Destroy() end
end)

print("CITY LIFE RP FRANCE - véhicules de service chargés")
