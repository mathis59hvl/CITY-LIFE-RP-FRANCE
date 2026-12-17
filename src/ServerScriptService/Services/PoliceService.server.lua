-- PoliceService: contrôles, amendes et interpellations RP.
-- Toutes les actions sont vérifiées côté serveur.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local FINE_AMOUNT = 135
local JAIL_SECONDS = 60
local MAX_DISTANCE = 12
local cooldowns = {}
local jailedPlayers = {}

local jail = Workspace:FindFirstChild("PoliceJail") or Instance.new("Folder")
jail.Name = "PoliceJail"
jail.Parent = Workspace

local cell = jail:FindFirstChild("CellSpawn")
if not cell then
    cell = Instance.new("Part")
    cell.Name = "CellSpawn"
    cell.Size = Vector3.new(12, 1, 12)
    cell.Position = Vector3.new(315, 0, 315)
    cell.Anchored = true
    cell.Transparency = 0.35
    cell.Color = Color3.fromRGB(90, 100, 110)
    cell.Parent = jail

    local sign = Instance.new("Part")
    sign.Name = "PanneauCellule"
    sign.Size = Vector3.new(12, 5, 1)
    sign.Position = cell.Position + Vector3.new(0, 3, -6)
    sign.Anchored = true
    sign.Color = Color3.fromRGB(35, 45, 60)
    sign.Parent = jail

    local label = Instance.new("SurfaceGui")
    label.Face = Enum.NormalId.Front
    label.Parent = sign
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = "COMMISSARIAT - CELLULE"
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextScaled = true
    text.Font = Enum.Font.GothamBold
    text.Parent = label
end

local function isPolice(player)
    local stats = player:FindFirstChild("leaderstats")
    local job = stats and stats:FindFirstChild("Metier")
    return job and job.Value == "Policier"
end

local function notify(player, message)
    local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("CityLifeRemotes")
    local event = remotes and remotes:FindFirstChild("Notify")
    if event then event:FireClient(player, message) end
end

local function canAct(officer, target, prompt)
    if not officer or not target or officer == target then return false end
    if not isPolice(officer) then
        notify(officer, "Réservé au métier Policier.")
        return false
    end
    local a = officer.Character and officer.Character:FindFirstChild("HumanoidRootPart")
    local b = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if not a or not b or (a.Position - b.Position).Magnitude > MAX_DISTANCE + 2 then return false end
    local key = tostring(officer.UserId) .. ":" .. tostring(target.UserId) .. ":" .. prompt
    local now = os.clock()
    if cooldowns[key] and now - cooldowns[key] < 3 then return false end
    cooldowns[key] = now
    return true
end

local function attachPrompts(player, character)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    if not root then return end

    local finePrompt = Instance.new("ProximityPrompt")
    finePrompt.Name = "PoliceFinePrompt"
    finePrompt.ActionText = "Donner une amende (" .. FINE_AMOUNT .. " €)"
    finePrompt.ObjectText = player.DisplayName
    finePrompt.KeyboardKeyCode = Enum.KeyCode.E
    finePrompt.HoldDuration = 1
    finePrompt.MaxActivationDistance = MAX_DISTANCE
    finePrompt.RequiresLineOfSight = false
    finePrompt.Parent = root

    finePrompt.Triggered:Connect(function(officer)
        if not canAct(officer, player, "fine") then return end
        local stats = player:FindFirstChild("leaderstats")
        local money = stats and stats:FindFirstChild("Argent")
        if not money then return end
        money.Value = math.max(0, money.Value - FINE_AMOUNT)
        notify(player, "Amende reçue : -" .. FINE_AMOUNT .. " €")
        notify(officer, "Amende appliquée à " .. player.DisplayName .. ".")
    end)

    local arrestPrompt = Instance.new("ProximityPrompt")
    arrestPrompt.Name = "PoliceArrestPrompt"
    arrestPrompt.ActionText = "Interpeller"
    arrestPrompt.ObjectText = player.DisplayName
    arrestPrompt.KeyboardKeyCode = Enum.KeyCode.F
    arrestPrompt.HoldDuration = 2
    arrestPrompt.MaxActivationDistance = MAX_DISTANCE
    arrestPrompt.RequiresLineOfSight = false
    arrestPrompt.Parent = root

    arrestPrompt.Triggered:Connect(function(officer)
        if jailedPlayers[player.UserId] then
            notify(officer, "Cette personne est déjà en garde à vue.")
            return
        end
        if not canAct(officer, player, "arrest") then return end
        local targetCharacter = player.Character
        local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
        local humanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
        if not targetRoot or not humanoid then return end

        jailedPlayers[player.UserId] = true
        local originalWalkSpeed = humanoid.WalkSpeed
        local originalJumpPower = humanoid.JumpPower
        targetRoot.CFrame = cell.CFrame + Vector3.new(0, 4, 0)
        humanoid.WalkSpeed = 0
        humanoid.JumpPower = 0
        notify(player, "Vous êtes en garde à vue pendant 60 secondes.")
        notify(officer, player.DisplayName .. " a été placé en cellule.")

        task.delay(JAIL_SECONDS, function()
            if player.Parent and player.Character then
                local newRoot = player.Character:FindFirstChild("HumanoidRootPart")
                local newHumanoid = player.Character:FindFirstChildOfClass("Humanoid")
                if newRoot and newHumanoid then
                    newRoot.CFrame = CFrame.new(0, 5, 25)
                    newHumanoid.WalkSpeed = originalWalkSpeed
                    newHumanoid.JumpPower = originalJumpPower
                    notify(player, "Fin de garde à vue.")
                else
                    notify(player, "Fin de garde à vue.")
                end
            end
            jailedPlayers[player.UserId] = nil
        end)
    end)
end

local function onPlayer(player)
    player.CharacterAdded:Connect(function(character)
        attachPrompts(player, character)
    end)
    if player.Character then task.spawn(attachPrompts, player, player.Character) end
end

Players.PlayerAdded:Connect(onPlayer)
Players.PlayerRemoving:Connect(function(player)
    jailedPlayers[player.UserId] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do onPlayer(player) end

print("CITY LIFE RP FRANCE - système police chargé")
