local Workspace = game:GetService("Workspace")

local map = Workspace:FindFirstChild("GeneratedCity") or Instance.new("Folder")
map.Name = "GeneratedCity"
map.Parent = Workspace
map:ClearAllChildren()

local function part(name, size, position, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.Concrete
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = map
    return p
end

part("Sol", Vector3.new(700, 2, 700), Vector3.new(0, -1.5, 0), Color3.fromRGB(90, 135, 85), Enum.Material.Grass)


-- Point de réapparition neutre sur une zone dégagée de l'avenue.
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnVille"
spawn.Size = Vector3.new(10, 1, 10)
spawn.Position = Vector3.new(0, 0.5, -60)
spawn.Anchored = true
spawn.Neutral = true
spawn.AllowTeamChangeOnTouch = false
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Parent = map

-- Main crossroad and side streets
part("Route principale", Vector3.new(700, 1, 42), Vector3.new(0, -0.35, 0), Color3.fromRGB(45, 45, 48), Enum.Material.Asphalt)
part("Avenue", Vector3.new(42, 1, 700), Vector3.new(0, -0.34, 0), Color3.fromRGB(45, 45, 48), Enum.Material.Asphalt)
for x = -300, 300, 50 do
    part("Ligne route", Vector3.new(18, 0.08, 0.7), Vector3.new(x, 0.2, 0), Color3.fromRGB(245, 220, 100), Enum.Material.Neon)
end
for z = -300, 300, 50 do
    part("Ligne route", Vector3.new(0.7, 0.08, 18), Vector3.new(0, 0.21, z), Color3.fromRGB(245, 220, 100), Enum.Material.Neon)
end

-- City blocks with varied building heights and simple shop fronts
local colors = {
    Color3.fromRGB(205, 190, 165),
    Color3.fromRGB(180, 190, 200),
    Color3.fromRGB(210, 205, 190),
    Color3.fromRGB(165, 175, 165)
}
local index = 1
for x = -250, 250, 100 do
    for z = -250, 250, 100 do
        if math.abs(x) > 45 or math.abs(z) > 45 then
            local height = 18 + ((math.abs(x + z) % 4) * 7)
            local building = part("Immeuble français", Vector3.new(48, height, 48), Vector3.new(x, height / 2, z), colors[index])
            index = index % #colors + 1
            local sign = part("Enseigne", Vector3.new(18, 4, 0.5), Vector3.new(x, 5, z - 24.3), Color3.fromRGB(35, 80, 130), Enum.Material.SmoothPlastic)
            sign.CanCollide = false
        end
    end
end

-- Small park
part("Parc", Vector3.new(70, 0.3, 70), Vector3.new(160, 0.1, 160), Color3.fromRGB(70, 155, 80), Enum.Material.Grass)
for _, offset in ipairs({Vector3.new(140,0,140), Vector3.new(180,0,140), Vector3.new(140,0,180), Vector3.new(180,0,180)}) do
    part("Tronc", Vector3.new(2, 10, 2), offset + Vector3.new(0, 5, 0), Color3.fromRGB(100, 65, 35), Enum.Material.Wood)
    local crown = part("Feuillage", Vector3.new(12, 12, 12), offset + Vector3.new(0, 13, 0), Color3.fromRGB(45, 125, 55), Enum.Material.Grass)
    crown.Shape = Enum.PartType.Ball
end

print("CITY LIFE RP FRANCE - ville de départ générée")
