local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local store = DataStoreService:GetDataStore(Config.DataStoreName)

local remotes = ReplicatedStorage:FindFirstChild("CityLifeRemotes") or Instance.new("Folder")
remotes.Name = "CityLifeRemotes"
remotes.Parent = ReplicatedStorage

local function getRemote(name)
    local remote = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
    remote.Name = name
    remote.Parent = remotes
    return remote
end

local chooseJob = getRemote("ChooseJob")
local spawnVehicle = getRemote("SpawnVehicle")
local notify = getRemote("Notify")

local vehicleFolder = workspace:FindFirstChild("PlayerVehicles") or Instance.new("Folder")
vehicleFolder.Name = "PlayerVehicles"
vehicleFolder.Parent = workspace

local function makeLeaderstats(player, cash, jobName)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player

    local money = Instance.new("IntValue")
    money.Name = "Argent"
    money.Value = cash
    money.Parent = stats

    local job = Instance.new("StringValue")
    job.Name = "Metier"
    job.Value = jobName
    job.Parent = stats
end

local function savePlayer(player)
    if player:GetAttribute("PlayerDataLoaded") ~= true then return end
    local stats = player:FindFirstChild("leaderstats")
    if not stats then return end
    local money = stats:FindFirstChild("Argent")
    local job = stats:FindFirstChild("Metier")
    if not money or not job then return end

    local data = { cash = money.Value, job = job.Value }
    local success, err = pcall(function()
        store:UpdateAsync("player_" .. player.UserId, function() return data end)
    end)
    if not success then
        warn("Save failed for " .. player.Name .. ": " .. tostring(err))
    end
end

Players.PlayerAdded:Connect(function(player)
    local cash, jobName = Config.StartingCash, "Citoyen"
    player:SetAttribute("PlayerDataLoaded", false)
    local success, data = pcall(function()
        return store:GetAsync("player_" .. player.UserId)
    end)
    if not success then
        warn("Load failed for " .. player.Name .. "; refusing to start with temporary data.")
        player:Kick("Impossible de charger tes données. Réessaie dans quelques instants.")
        return
    end
    if success and type(data) == "table" then
        if type(data.cash) == "number" then cash = math.max(0, math.floor(data.cash)) end
        if type(data.job) == "string" and Config.Jobs[data.job] then jobName = data.job end
    end
    makeLeaderstats(player, cash, jobName)
    player:SetAttribute("PlayerDataLoaded", true)

    task.spawn(function()
        while player.Parent do
            task.wait(Config.PayIntervalSeconds)
            if not player.Parent then break end
            local stats = player:FindFirstChild("leaderstats")
            local money = stats and stats:FindFirstChild("Argent")
            local job = stats and stats:FindFirstChild("Metier")
            local info = job and Config.Jobs[job.Value]
            if money and info and info.salary > 0 then
                money.Value += info.salary
                notify:FireClient(player, "Salaire reçu : +" .. info.salary .. " €")
            end
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    savePlayer(player)
    local vehicle = vehicleFolder:FindFirstChild(tostring(player.UserId))
    if vehicle then vehicle:Destroy() end
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)

chooseJob.OnServerEvent:Connect(function(player, requestedJob)
    if type(requestedJob) ~= "string" or not Config.Jobs[requestedJob] then return end
    local stats = player:FindFirstChild("leaderstats")
    local job = stats and stats:FindFirstChild("Metier")
    if not job then return end
    job.Value = requestedJob
    notify:FireClient(player, "Métier choisi : " .. requestedJob)
end)

local function createStarterCar(player)
    local old = vehicleFolder:FindFirstChild(tostring(player.UserId))
    if old then old:Destroy() end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local model = Instance.new("Model")
    model.Name = tostring(player.UserId)

    local body = Instance.new("Part")
    body.Name = "Carrosserie"
    body.Size = Vector3.new(7, 1.2, 11)
    body.CFrame = root.CFrame * CFrame.new(0, 2, -18)
    body.Color = Color3.fromRGB(25, 85, 160)
    body.Material = Enum.Material.SmoothPlastic
    body.Anchored = false
    body.Parent = model

    local seat = Instance.new("VehicleSeat")
    seat.Name = "Conducteur"
    seat.Size = Vector3.new(2, 0.6, 2)
    seat.Position = body.Position + Vector3.new(0, 1, 0)
    seat.Anchored = false
    seat.MaxSpeed = 75
    seat.Torque = 8000
    seat.Parent = model

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = body
    weld.Part1 = seat
    weld.Parent = body

    local driveHinges = {}
    for _, offset in ipairs({
        Vector3.new(-2.5, -0.55, -3.5), Vector3.new(2.5, -0.55, -3.5),
        Vector3.new(-2.5, -0.55, 3.5), Vector3.new(2.5, -0.55, 3.5)
    }) do
        local wheel = Instance.new("Part")
        wheel.Name = "Roue"
        wheel.Shape = Enum.PartType.Cylinder
        wheel.Size = Vector3.new(1.2, 2, 2)
        wheel.CFrame = body.CFrame * CFrame.new(offset)
        wheel.Color = Color3.fromRGB(25, 25, 25)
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
        hinge.MotorMaxTorque = 30000
        hinge.AngularVelocity = 0
        hinge.Parent = model
        table.insert(driveHinges, hinge)
    end

    model.PrimaryPart = body
    model.Parent = vehicleFolder
    pcall(function() body:SetNetworkOwner(player) end)
    seat:Sit(character:FindFirstChildOfClass("Humanoid"))
    task.spawn(function()
        while model.Parent and seat.Parent do
            local throttle = seat.Occupant and seat.ThrottleFloat or 0
            for _, hinge in ipairs(driveHinges) do
                if hinge.Parent then hinge.AngularVelocity = throttle * 18 end
            end
            task.wait(0.08)
        end
    end)
end

spawnVehicle.OnServerEvent:Connect(function(player)
    createStarterCar(player)
end)

print("CITY LIFE RP FRANCE - systèmes serveur chargés")