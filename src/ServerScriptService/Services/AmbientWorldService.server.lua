-- Ambiance de ville : cycle jour/nuit, météo, feux tricolores et trafic décoratif.
-- Le trafic est visuel (véhicules ancrés) : il ne remplace pas encore une IA de conduite.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local world = Workspace:FindFirstChild("CityLifeAmbience") or Instance.new("Folder")
world.Name = "CityLifeAmbience"
world.Parent = Workspace
world:ClearAllChildren()

local atmosphere = Lighting:FindFirstChild("CityLifeAtmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "CityLifeAtmosphere"
atmosphere.Density = 0.28
atmosphere.Offset = 0.1
atmosphere.Parent = Lighting

local rainAnchor = Instance.new("Part")
rainAnchor.Name = "RainEmitterAnchor"
rainAnchor.Size = Vector3.new(650, 1, 650)
rainAnchor.Position = Vector3.new(0, 115, 0)
rainAnchor.Anchored = true
rainAnchor.Transparency = 1
rainAnchor.CanCollide = false
rainAnchor.Parent = world
local rain = Instance.new("ParticleEmitter")
rain.Name = "Rain"
rain.Texture = "rbxasset://textures/particles/sparkles_main.dds"
rain.Color = ColorSequence.new(Color3.fromRGB(180, 205, 230))
rain.Size = NumberSequence.new(0.08)
rain.Transparency = NumberSequence.new(0.35)
rain.Lifetime = NumberRange.new(1.8, 2.5)
rain.Speed = NumberRange.new(75, 95)
rain.Acceleration = Vector3.new(0, -35, 0)
rain.SpreadAngle = Vector2.new(8, 8)
rain.Rate = 0
rain.EmissionDirection = Enum.NormalId.Bottom
rain.Parent = rainAnchor

local function makeLight(name, position)
    local pole = Instance.new("Part")
    pole.Name = name .. "_Poteau"
    pole.Size = Vector3.new(0.6, 8, 0.6)
    pole.Position = position + Vector3.new(0, 4, 0)
    pole.Anchored = true
    pole.Color = Color3.fromRGB(55, 55, 55)
    pole.Parent = world
    local housing = Instance.new("Part")
    housing.Name = name .. "_Boitier"
    housing.Size = Vector3.new(1.2, 3.2, 1)
    housing.Position = position + Vector3.new(0, 7.5, 0)
    housing.Anchored = true
    housing.Color = Color3.fromRGB(25, 25, 25)
    housing.Parent = world
    local lamps = {}
    for i, color in ipairs({Color3.fromRGB(235, 45, 40), Color3.fromRGB(245, 180, 35), Color3.fromRGB(40, 210, 80)}) do
        local lamp = Instance.new("Part")
        lamp.Name = name .. "_Feu" .. i
        lamp.Shape = Enum.PartType.Ball
        lamp.Size = Vector3.new(0.65, 0.65, 0.35)
        lamp.Position = housing.Position + Vector3.new(0, 1.05 - (i - 1) * 1.05, -0.65)
        lamp.Anchored = true
        lamp.Material = Enum.Material.Neon
        lamp.Color = color
        lamp.Parent = world
        local light = Instance.new("PointLight")
        light.Color = color
        light.Range = 8
        light.Brightness = 0
        light.Parent = lamp
        lamps[i] = {part = lamp, light = light}
    end
    return lamps
end

local northSouth = makeLight("Feu_NS", Vector3.new(-24, 0, -24))
local eastWest = makeLight("Feu_EO", Vector3.new(24, 0, 24))
local function setSignal(lamps, active)
    for i, item in ipairs(lamps) do
        local on = i == active
        item.part.Transparency = on and 0 or 0.72
        item.light.Brightness = on and 1.5 or 0
    end
end

local function makeTrafficCar(index, color, zLane, direction)
    local car = Instance.new("Model")
    car.Name = "TraficDecoratif_" .. index
    local body = Instance.new("Part")
    body.Name = "Carrosserie"
    body.Size = Vector3.new(5, 1.5, 8)
    body.Color = color
    body.Anchored = true
    body.CanCollide = false
    local yaw = direction == 1 and -90 or 90
    body.CFrame = CFrame.new(direction == 1 and -350 or 350, 1.2, zLane) * CFrame.Angles(0, math.rad(yaw), 0)
    body.Parent = car
    local roof = Instance.new("Part")
    roof.Name = "Toit"
    roof.Size = Vector3.new(4, 1.1, 3.5)
    roof.Color = color:Lerp(Color3.new(1,1,1), 0.25)
    roof.Anchored = true
    roof.CanCollide = false
    roof.CFrame = body.CFrame * CFrame.new(0, 1.2, 0)
    roof.Parent = car
    car.PrimaryPart = body
    car.Parent = world
    task.spawn(function()
        while car.Parent do
            local startX = direction == 1 and -350 or 350
            local endX = -startX
            body.CFrame = CFrame.new(startX, 1.2, zLane) * CFrame.Angles(0, math.rad(yaw), 0)
            roof.CFrame = body.CFrame * CFrame.new(0, 1.2, 0)
            local duration = 42 + (index % 3) * 8
            local tween = TweenService:Create(body, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(endX, 1.2, zLane) * CFrame.Angles(0, math.rad(yaw), 0)})
            tween:Play()
            local roofTween = TweenService:Create(roof, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(endX, 2.4, zLane) * CFrame.Angles(0, math.rad(yaw), 0)})
            roofTween:Play()
            tween.Completed:Wait()
            task.wait(1)
        end
    end)
end

makeTrafficCar(1, Color3.fromRGB(190, 45, 45), -12, 1)
makeTrafficCar(2, Color3.fromRGB(40, 90, 180), 12, -1)
makeTrafficCar(3, Color3.fromRGB(220, 220, 210), -18, 1)
makeTrafficCar(4, Color3.fromRGB(45, 45, 50), 18, -1)

task.spawn(function()
    local hour = 8
    while true do
        Lighting.ClockTime = hour
        Lighting.Brightness = (hour >= 7 and hour <= 18) and 2 or 1
        hour = (hour + 0.08) % 24
        task.wait(8)
    end
end)

task.spawn(function()
    while true do
        setSignal(northSouth, 3)
        setSignal(eastWest, 1)
        task.wait(18)
        setSignal(northSouth, 2)
        setSignal(eastWest, 2)
        task.wait(3)
        setSignal(northSouth, 1)
        setSignal(eastWest, 3)
        task.wait(18)
        setSignal(northSouth, 2)
        setSignal(eastWest, 2)
        task.wait(3)
    end
end)

task.spawn(function()
    local weather = {"Soleil", "Nuageux", "Pluie"}
    local index = 1
    while true do
        local current = weather[index]
        rain.Rate = current == "Pluie" and 950 or 0
        Lighting.Brightness = current == "Nuageux" and 1.35 or 2
        atmosphere.Density = current == "Nuageux" and 0.38 or (current == "Pluie" and 0.42 or 0.28)
        print("CITY LIFE RP - météo : " .. current)
        index = index % #weather + 1
        task.wait(180)
    end
end)

print("CITY LIFE RP - ambiance, feux, météo et trafic décoratif chargés")
