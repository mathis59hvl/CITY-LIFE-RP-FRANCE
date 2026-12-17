-- Décor urbain français complémentaire : passages piétons, lampadaires, abribus et panneaux.
-- Les éléments sont ancrés et non destructibles pour limiter les coûts physiques.
local Workspace = game:GetService("Workspace")
local folder = Workspace:FindFirstChild("CityLifeFrenchDetails") or Instance.new("Folder")
folder.Name = "CityLifeFrenchDetails"
folder.Parent = Workspace
folder:ClearAllChildren()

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
    p.Parent = folder
    return p
end

-- Passages piétons autour du carrefour central.
for _, z in ipairs({-34,34}) do
    for i=1,9 do
        part("PassagePieton", Vector3.new(2,0.12,10), Vector3.new(-18+(i-1)*4,0.12,z), Color3.fromRGB(240,240,235), Enum.Material.SmoothPlastic)
    end
end
for _, x in ipairs({-34,34}) do
    for i=1,9 do
        part("PassagePieton", Vector3.new(10,0.12,2), Vector3.new(x,0.13,-18+(i-1)*4), Color3.fromRGB(240,240,235), Enum.Material.SmoothPlastic)
    end
end

local function streetLamp(position)
    part("PoteauLampadaire", Vector3.new(0.45,8,0.45), position+Vector3.new(0,4,0), Color3.fromRGB(55,58,62), Enum.Material.Metal)
    local arm = part("BrasLampadaire", Vector3.new(2.5,0.25,0.25), position+Vector3.new(1,7.8,0), Color3.fromRGB(55,58,62), Enum.Material.Metal)
    local head = part("LampeLED", Vector3.new(1.2,0.25,0.8), position+Vector3.new(2.1,7.65,0), Color3.fromRGB(255,244,205), Enum.Material.Neon)
    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255,230,180)
    light.Range = 22
    light.Brightness = 1.4
    light.Parent = head
end
for _, pos in ipairs({
    Vector3.new(-42,0,-42),Vector3.new(42,0,-42),Vector3.new(-42,0,42),Vector3.new(42,0,42),
    Vector3.new(90,0,110),Vector3.new(210,0,110),Vector3.new(90,0,210),Vector3.new(210,0,210)
}) do streetLamp(pos) end

local function sign(position, title, subtitle)
    local pole = part("PoteauPanneau", Vector3.new(0.25,3,0.25), position+Vector3.new(0,1.5,0), Color3.fromRGB(90,90,90), Enum.Material.Metal)
    local board = part("PanneauFrancais", Vector3.new(4,1.5,0.2), position+Vector3.new(0,3.3,0), Color3.fromRGB(35,95,160), Enum.Material.SmoothPlastic)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.Parent = board
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1,1)
    label.BackgroundTransparency = 1
    label.Text = title.."\n"..subtitle
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = gui
end
sign(Vector3.new(-48,0,-52),"CENTRE-VILLE","Toutes directions")
sign(Vector3.new(48,0,52),"PARC MUNICIPAL","Zone 30")

local function busStop(position)
    part("Abribus_Socle", Vector3.new(12,0.3,4), position, Color3.fromRGB(100,105,110))
    part("Abribus_Dos", Vector3.new(12,3,0.25), position+Vector3.new(0,1.6,-1.8), Color3.fromRGB(100,160,190), Enum.Material.Glass)
    part("Abribus_Toit", Vector3.new(12,0.3,4), position+Vector3.new(0,3.2,0), Color3.fromRGB(45,55,65), Enum.Material.Metal)
    local signPart = part("ArretBus", Vector3.new(0.3,3,0.3), position+Vector3.new(7,1.5,0), Color3.fromRGB(50,90,150), Enum.Material.Metal)
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(100,35)
    gui.StudsOffset = Vector3.new(0,2.2,0)
    gui.Parent = signPart
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1,1)
    label.BackgroundTransparency = 1
    label.Text = "BUS • ARRÊT"
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui
end
busStop(Vector3.new(65,0,75))
busStop(Vector3.new(-65,0,-75))
print("CITY LIFE RP - décor français, passages piétons, lampadaires et abribus chargés")
