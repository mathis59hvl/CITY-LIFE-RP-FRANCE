-- GarageService.server.lua
-- Catalogue de véhicules prototype avec paiement vérifié côté serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local DataStoreService = game:GetService("DataStoreService")
local ownershipStore = DataStoreService:GetDataStore("CityLifeRP_VehicleOwnership_v1")

local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local notify = remotes:WaitForChild("Notify")
local request = remotes:FindFirstChild("GarageVehicle") or Instance.new("RemoteEvent")
request.Name = "GarageVehicle"
request.Parent = remotes
local ownedRequest = remotes:FindFirstChild("SpawnOwnedVehicle") or Instance.new("RemoteEvent")
ownedRequest.Name = "SpawnOwnedVehicle"
ownedRequest.Parent = remotes

local folder = Workspace:FindFirstChild("PlayerVehicles") or Instance.new("Folder")
folder.Name = "PlayerVehicles"
folder.Parent = Workspace

local CATALOG = {
    Citadine = { price = 800, size = Vector3.new(6, 1.3, 10), color = Color3.fromRGB(225, 225, 220), wheels = 4, speed = 70 },
    Moto = { price = 500, size = Vector3.new(2.2, 1.1, 5), color = Color3.fromRGB(190, 35, 35), wheels = 2, speed = 85 },
    Camion = { price = 1800, size = Vector3.new(8, 2.2, 17), color = Color3.fromRGB(35, 105, 75), wheels = 6, speed = 55 },
}
local cooldown = {}

local function tell(player, message)
    notify:FireClient(player, message)
end

local function createVehicle(player, vehicleName, info, isOwnedSpawn)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then tell(player, "Impossible de sortir le véhicule : personnage introuvable.") return end

    local old = folder:FindFirstChild("Garage_" .. player.UserId)
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = "Garage_" .. player.UserId
    model:SetAttribute("VehicleType", vehicleName)
    local body = Instance.new("Part")
    body.Name = "Chassis"
    body.Size = info.size
    body.CFrame = root.CFrame * CFrame.new(0, 2.5, -18)
    body.Color = info.color
    body.Material = Enum.Material.SmoothPlastic
    body.Anchored = false
    body.Parent = model
    model.PrimaryPart = body

    local seat = Instance.new("VehicleSeat")
    seat.Name = "Conducteur"
    seat.Size = Vector3.new(math.min(2, info.size.X - 0.4), 0.7, 2)
    seat.CFrame = body.CFrame * CFrame.new(0, info.size.Y / 2 + 0.65, 0)
    seat.Anchored = false
    seat.MaxSpeed = info.speed
    seat.Torque = 10000
    seat.Parent = model
    local seatWeld = Instance.new("WeldConstraint")
    seatWeld.Part0, seatWeld.Part1 = body, seat
    seatWeld.Parent = body

    local wheelPositions
    if vehicleName == "Moto" then
        wheelPositions = { Vector3.new(0, -0.25, -1.7), Vector3.new(0, -0.25, 1.7) }
    elseif vehicleName == "Camion" then
        wheelPositions = {
            Vector3.new(-3.4, -0.8, -6), Vector3.new(3.4, -0.8, -6),
            Vector3.new(-3.4, -0.8, 0), Vector3.new(3.4, -0.8, 0),
            Vector3.new(-3.4, -0.8, 6), Vector3.new(3.4, -0.8, 6),
        }
    else
        wheelPositions = {
            Vector3.new(-2.5, -0.55, -3), Vector3.new(2.5, -0.55, -3),
            Vector3.new(-2.5, -0.55, 3), Vector3.new(2.5, -0.55, 3),
        }
    end

    local driveHinges = {}
    for _, offset in ipairs(wheelPositions) do
        local wheel = Instance.new("Part")
        wheel.Name = "Roue"
        wheel.Shape = Enum.PartType.Cylinder
        wheel.Size = Vector3.new(1.2, vehicleName == "Moto" and 1.25 or 2, vehicleName == "Moto" and 1.25 or 2)
        wheel.CFrame = body.CFrame * CFrame.new(offset)
        wheel.Color = Color3.fromRGB(24, 24, 24)
        wheel.Material = Enum.Material.Rubber
        wheel.Anchored = false
        wheel.Parent = model
        local chassisAttachment = Instance.new("Attachment")
        chassisAttachment.Name = "AxeRoue"
        chassisAttachment.Position = offset
        chassisAttachment.Axis = Vector3.new(1, 0, 0)
        chassisAttachment.Parent = body
        local wheelAttachment = Instance.new("Attachment")
        wheelAttachment.Name = "AxeRoue"
        wheelAttachment.Axis = Vector3.new(1, 0, 0)
        wheelAttachment.Parent = wheel
        local hinge = Instance.new("HingeConstraint")
        hinge.Name = "MoteurRoue"
        hinge.Attachment0 = chassisAttachment
        hinge.Attachment1 = wheelAttachment
        hinge.ActuatorType = Enum.ActuatorType.Motor
        hinge.MotorMaxTorque = vehicleName == "Camion" and 42000 or 26000
        hinge.AngularVelocity = 0
        hinge.Parent = model
        table.insert(driveHinges, hinge)
    end

    if vehicleName == "Camion" then
        local cargo = Instance.new("Part")
        cargo.Name = "Caisson"
        cargo.Size = Vector3.new(7.5, 3.8, 8)
        cargo.CFrame = body.CFrame * CFrame.new(0, 2.8, 3.8)
        cargo.Color = Color3.fromRGB(205, 205, 195)
        cargo.Anchored = false
        cargo.Parent = model
        local weld = Instance.new("WeldConstraint")
        weld.Part0, weld.Part1 = body, cargo
        weld.Parent = body
    end

    model.Parent = folder
    pcall(function() body:SetNetworkOwner(player) end)
    seat:Sit(character:FindFirstChildOfClass("Humanoid"))
    task.spawn(function()
        while model.Parent and seat.Parent do
            local throttle = seat.Occupant and seat.ThrottleFloat or 0
            local target = throttle * (vehicleName == "Moto" and 24 or (vehicleName == "Camion" and 15 or 19))
            for _, hinge in ipairs(driveHinges) do
                if hinge.Parent then
                    hinge.AngularVelocity = target
                    hinge.MotorMaxTorque = math.abs(throttle) > 0.05 and 32000 or 9000
                end
            end
            task.wait(0.08)
        end
    end)
    tell(player, vehicleName .. (isOwnedSpawn and " personnel sorti du garage." or " acheté et sorti du garage. Coût : " .. info.price .. " €."))
end

request.OnServerEvent:Connect(function(player, vehicleName)
    if type(vehicleName) ~= "string" or not CATALOG[vehicleName] then return end
    local now = os.clock()
    if cooldown[player] and now - cooldown[player] < 3 then return end
    cooldown[player] = now

    local stats = player:FindFirstChild("leaderstats")
    local money = stats and stats:FindFirstChild("Argent")
    if not money then return end
    local info = CATALOG[vehicleName]
    if money.Value < info.price then
        tell(player, "Fonds insuffisants. Il faut " .. info.price .. " €.")
        return
    end
    -- Enregistrer la propriété avant de débiter le joueur.
    local saveOk = pcall(function()
        ownershipStore:UpdateAsync("user_" .. player.UserId, function(old)
            old = type(old) == "table" and old or {}
            old[vehicleName] = (tonumber(old[vehicleName]) or 0) + 1
            return old
        end)
    end)
    if not saveOk then
        tell(player, "Achat impossible : sauvegarde des véhicules indisponible.")
        return
    end
    money.Value -= info.price
    createVehicle(player, vehicleName, info, false)
end)

ownedRequest.OnServerEvent:Connect(function(player, vehicleName)
    if type(vehicleName) ~= "string" or not CATALOG[vehicleName] then return end
    local now = os.clock()
    if cooldown[player] and now - cooldown[player] < 3 then return end
    cooldown[player] = now
    local ok, owned = pcall(function()
        return ownershipStore:GetAsync("user_" .. player.UserId)
    end)
    if not ok then
        tell(player, "Garage indisponible : impossible de vérifier tes véhicules.")
        return
    end
    if type(owned) ~= "table" or (tonumber(owned[vehicleName]) or 0) < 1 then
        tell(player, "Tu ne possèdes pas de " .. vehicleName .. ".")
        return
    end
    createVehicle(player, vehicleName, CATALOG[vehicleName], true)
end)

Players.PlayerRemoving:Connect(function(player)
    cooldown[player] = nil
    local old = folder:FindFirstChild("Garage_" .. player.UserId)
    if old then old:Destroy() end
end)

print("CITY LIFE RP FRANCE - garage prototype chargé")
