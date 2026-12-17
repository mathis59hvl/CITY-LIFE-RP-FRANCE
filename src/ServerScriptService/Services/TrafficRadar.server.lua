-- TrafficRadar.server.lua
-- Radar RP : mesure la vitesse réelle du véhicule lorsqu'un siège conducteur franchit le capteur.
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("CityLifeRemotes")
local notify = remotes:WaitForChild("Notify")
local LIMIT_KMH = 50
local FINE_EUROS = 90
local lastFine = {}

local folder = Workspace:FindFirstChild("TrafficRadars") or Instance.new("Folder")
folder.Name = "TrafficRadars"
folder.Parent = Workspace
folder:ClearAllChildren()

local function createRadar(name, position, size)
    local sensor = Instance.new("Part")
    sensor.Name = name
    sensor.Size = size
    sensor.Position = position
    sensor.Anchored = true
    sensor.Transparency = 1
    sensor.CanCollide = false
    sensor.CanTouch = true
    sensor.Parent = folder

    local post = Instance.new("Part")
    post.Name = "BorneRadar"
    post.Size = Vector3.new(1, 5, 1)
    post.Position = position + Vector3.new(5, 2.5, 0)
    post.Anchored = true
    post.Color = Color3.fromRGB(45, 55, 65)
    post.Material = Enum.Material.Metal
    post.Parent = folder

    local face = Instance.new("Part")
    face.Name = "Panneau50"
    face.Size = Vector3.new(3, 3, 0.25)
    face.Position = post.Position + Vector3.new(0, 2.8, -0.65)
    face.Anchored = true
    face.Color = Color3.fromRGB(245, 245, 245)
    face.Parent = folder

    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.Parent = face
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "50"
    label.TextColor3 = Color3.fromRGB(210, 25, 25)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBlack
    label.Parent = gui

    sensor.Touched:Connect(function(hit)
        local model = hit:FindFirstAncestorOfClass("Model")
        if not model then return end
        local seat = model:FindFirstChildWhichIsA("VehicleSeat", true)
        if not seat or not seat.Occupant then return end
        local driver = Players:GetPlayerFromCharacter(seat.Occupant.Parent)
        if not driver then return end
        local now = os.clock()
        if lastFine[driver] and now - lastFine[driver] < 20 then return end

        local speed = seat.AssemblyLinearVelocity.Magnitude * 3.6
        if speed > LIMIT_KMH then
            lastFine[driver] = now
            local stats = driver:FindFirstChild("leaderstats")
            local money = stats and stats:FindFirstChild("Argent")
            if money then money.Value = math.max(0, money.Value - FINE_EUROS) end
            notify:FireClient(driver, string.format("Radar : %.0f km/h au lieu de %d. Amende : %d €.", speed, LIMIT_KMH, FINE_EUROS))
        end
    end)
end

-- Capteurs de démonstration sur les deux axes de la ville générée.
createRadar("RadarAvenue", Vector3.new(95, 3, 0), Vector3.new(5, 8, 42))
createRadar("RadarRoute", Vector3.new(0, 3, 95), Vector3.new(42, 8, 5))

Players.PlayerRemoving:Connect(function(player) lastFine[player] = nil end)
print("CITY LIFE RP FRANCE - radars de vitesse chargés")
