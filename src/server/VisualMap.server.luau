--!nonstrict

local Workspace = game:GetService("Workspace")

local oldMap = Workspace:FindFirstChild("SNMap")
if oldMap then
	oldMap:Destroy()
end
local map = Instance.new("Folder")
map.Name = "SNMap"
map.Parent = Workspace

local function part(
	name: string,
	size: Vector3,
	pos: Vector3,
	color: Color3,
	material: Enum.Material?,
	collide: boolean?,
	castShadow: boolean?
)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = collide ~= false
	p.CastShadow = castShadow == true
	p.Size = size
	p.Position = pos
	p.Color = color
	if material then
		p.Material = material
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = map
	return p
end

local function wedge(name: string, size: Vector3, pos: Vector3, rotY: number, color: Color3, material: Enum.Material?)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Anchored = true
	w.CanCollide = true
	w.CastShadow = true
	w.Size = size
	w.Position = pos
	w.Rotation = Vector3.new(0, rotY, 0)
	w.Color = color
	if material then
		w.Material = material
	end
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = map
	return w
end

local function cylinder(name: string, size: Vector3, pos: Vector3, rot: Vector3, color: Color3, material: Enum.Material?)
	local c = Instance.new("Part")
	c.Name = name
	c.Shape = Enum.PartType.Cylinder
	c.Anchored = true
	c.CanCollide = false
	c.CastShadow = false
	c.Size = size
	c.Position = pos
	c.Rotation = rot
	c.Color = color
	if material then
		c.Material = material
	end
	c.TopSurface = Enum.SurfaceType.Smooth
	c.BottomSurface = Enum.SurfaceType.Smooth
	c.Parent = map
	return c
end

local function light(parent: Instance, color: Color3, brightness: number, range: number)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Brightness = brightness
	l.Range = range
	l.Parent = parent
	return l
end

local function bulb(
	name: string,
	pos: Vector3,
	color: Color3,
	brightness: number,
	range: number,
	size: Vector3?
)
	local b = part(name, size or Vector3.new(0.6, 0.6, 0.6), pos, color, Enum.Material.Neon, false)
	light(b, color, brightness, range)
	return b
end

-- Palet
local C = {
	indigo = Color3.fromRGB(18, 22, 42),
	eave = Color3.fromRGB(33, 36, 46),
	shingle = Color3.fromRGB(48, 44, 52),
	brickBaru = Color3.fromRGB(116, 78, 61),
	brickOld = Color3.fromRGB(94, 63, 52),
	wallsiding = Color3.fromRGB(126, 112, 92),
	trimCream = Color3.fromRGB(214, 196, 162),
	trimDark = Color3.fromRGB(62, 48, 38),
	woodFloor = Color3.fromRGB(112, 82, 54),
	woodDark = Color3.fromRGB(78, 56, 38),
	woodWet = Color3.fromRGB(66, 52, 42),
	plaster = Color3.fromRGB(178, 168, 146),
	plasterDamp = Color3.fromRGB(138, 140, 120),
	metal = Color3.fromRGB(96, 104, 108),
	metalRust = Color3.fromRGB(110, 76, 58),
	glass = Color3.fromRGB(140, 180, 200),
	amber = Color3.fromRGB(255, 205, 112),
	teal = Color3.fromRGB(112, 225, 205),
	greenBasement = Color3.fromRGB(115, 242, 204),
	lampWarm = Color3.fromRGB(255, 214, 150),
	lampKitchen = Color3.fromRGB(190, 230, 210),
	moon = Color3.fromRGB(170, 190, 230),
	grassWet = Color3.fromRGB(34, 52, 34),
	hedge = Color3.fromRGB(30, 58, 34),
	fabricRed = Color3.fromRGB(96, 44, 44),
	fabricBlue = Color3.fromRGB(54, 74, 110),
	paper = Color3.fromRGB(230, 220, 196),
}

local M = Enum.Material

-- ===== Lantai dasar dan halaman =====
part("Baseplate", Vector3.new(160, 1, 160), Vector3.new(0, -0.5, 0), C.grassWet, M.Grass)
part("PathStone", Vector3.new(8, 0.35, 34), Vector3.new(0, 0.17, 38), Color3.fromRGB(120, 118, 110), M.Concrete)
part("Puddle1", Vector3.new(7, 0.06, 4), Vector3.new(-8, 0.03, 46), Color3.fromRGB(70, 95, 120), M.Glass, false)
part("Puddle2", Vector3.new(5, 0.06, 3), Vector3.new(9, 0.03, 35), Color3.fromRGB(70, 95, 120), M.Glass, false)
part("PuddlePorch", Vector3.new(6, 0.06, 3), Vector3.new(-4, 1.08, 26), Color3.fromRGB(80, 105, 125), M.Glass, false)

-- ===== Teras lobby =====
part("LobbyPorch", Vector3.new(40, 1, 10), Vector3.new(0, 0.55, 24), C.woodWet, M.WoodPlanks)
part("PorchStep1", Vector3.new(16, 0.5, 2), Vector3.new(0, 0.25, 30), C.woodWet, M.WoodPlanks)
part("PorchStep2", Vector3.new(16, 0.5, 2), Vector3.new(0, 0.75, 28.5), C.woodDark, M.WoodPlanks)
part("PorchRoof", Vector3.new(42, 0.7, 12), Vector3.new(0, 9.2, 24), C.shingle, M.Slate, true, true)
part("PorchBeamL", Vector3.new(0.9, 8, 0.9), Vector3.new(-19, 5, 28.5), C.trimDark, M.Wood)
part("PorchBeamR", Vector3.new(0.9, 8, 0.9), Vector3.new(19, 5, 28.5), C.trimDark, M.Wood)
part("PorchBeamM1", Vector3.new(0.9, 8, 0.9), Vector3.new(-6.5, 5, 28.5), C.trimDark, M.Wood)
part("PorchBeamM2", Vector3.new(0.9, 8, 0.9), Vector3.new(6.5, 5, 28.5), C.trimDark, M.Wood)
part("PorchCeiling", Vector3.new(40, 0.4, 10), Vector3.new(0, 8.7, 24), Color3.fromRGB(90, 72, 56), M.WoodPlanks)
bulb("PorchBulb1", Vector3.new(-12, 7.6, 26), C.amber, 2.2, 30)
bulb("PorchBulb2", Vector3.new(12, 7.6, 26), C.amber, 2.2, 30)
bulb("PorchBulbC", Vector3.new(0, 7.6, 26), C.amber, 2.6, 34)

-- Papan judul kayu di teras
part("LobbySignBoard", Vector3.new(14, 2.2, 0.4), Vector3.new(0, 7.4, 19.4), C.woodDark, M.Wood)
part("LobbySignTrimT", Vector3.new(14.6, 0.35, 0.5), Vector3.new(0, 8.6, 19.4), C.trimCream, M.Wood)
part("LobbySignTrimB", Vector3.new(14.6, 0.35, 0.5), Vector3.new(0, 6.2, 19.4), C.trimCream, M.Wood)

-- Enam podium lobby mengelilingi titik cahaya
for i = 1, 6 do
	local angle = math.rad((i - 1) * 60)
	local x = math.cos(angle) * 10
	local z = 42 + math.sin(angle) * 6
	part("Podium" .. i, Vector3.new(3, 0.7, 3), Vector3.new(x, 0.35, z), C.woodDark, M.Wood)
	part("PodiumTop" .. i, Vector3.new(3.4, 0.25, 3.4), Vector3.new(x, 0.82, z), C.trimDark, M.Wood)
	part("PodiumGhost" .. i, Vector3.new(1.4, 2.6, 0.6), Vector3.new(x, 2.2, z), Color3.fromRGB(180, 200, 220), M.SmoothPlastic, false)
end
bulb("LobbyLantern", Vector3.new(0, 3.4, 42), C.amber, 2.4, 36, Vector3.new(1.2, 1.2, 1.2))
cylinder("LanternPost", Vector3.new(3, 0.35, 0.35), Vector3.new(0, 1.7, 42), Vector3.new(0, 0, 0), C.trimDark, M.Metal)

-- Spawn lobby
local spawn = Instance.new("SpawnLocation")
spawn.Name = "LobbySpawn"
spawn.Anchored = true
spawn.Size = Vector3.new(24, 1, 24)
spawn.Position = Vector3.new(0, 0.6, 42)
spawn.Color = C.woodWet
spawn.Material = M.WoodPlanks
spawn.AllowTeamChangeOnTouch = false
spawn.Enabled = true
spawn.Duration = 0
spawn.Neutral = true
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.BottomSurface = Enum.SurfaceType.Smooth
spawn.Parent = map

-- ===== Fondasi dan dinding eksterior rumah =====
part("HouseFoundation", Vector3.new(57, 1, 45), Vector3.new(0, 0.55, -4), Color3.fromRGB(84, 82, 76), M.Concrete)

-- Dinding depan dengan bukaan pintu 9x7 di tengah
part("FrontWallLeft", Vector3.new(24, 10, 1), Vector3.new(-16.5, 6, 18.5), C.brickBaru, M.Brick, true, true)
part("FrontWallRight", Vector3.new(24, 10, 1), Vector3.new(16.5, 6, 18.5), C.brickBaru, M.Brick, true, true)
part("FrontWallTop", Vector3.new(9, 3, 1), Vector3.new(0, 9.5, 18.5), C.brickBaru, M.Brick, true, true)
part("BackWall", Vector3.new(57, 10, 1), Vector3.new(0, 6, -26.5), C.brickOld, M.Brick, true, true)
part("LeftWall", Vector3.new(1, 10, 45), Vector3.new(-28.5, 6, -4), C.brickOld, M.Brick, true, true)
part("RightWall", Vector3.new(1, 10, 45), Vector3.new(28.5, 6, -4), C.brickOld, M.Brick, true, true)

-- Skirting dan crown molding eksterior (berhenti di bukaan, tidak melintasi pintu)
part("SkirtLeft", Vector3.new(24, 0.8, 0.3), Vector3.new(-16.5, 1.4, 19.1), C.trimCream, M.Wood)
part("SkirtRight", Vector3.new(24, 0.8, 0.3), Vector3.new(16.5, 1.4, 19.1), C.trimCream, M.Wood)
part("CrownLeft", Vector3.new(24, 0.7, 0.3), Vector3.new(-16.5, 10.6, 19.1), C.trimCream, M.Wood)
part("CrownRight", Vector3.new(24, 0.7, 0.3), Vector3.new(16.5, 10.6, 19.1), C.trimCream, M.Wood)
part("CrownMid", Vector3.new(9, 0.7, 0.3), Vector3.new(0, 10.6, 19.1), C.trimCream, M.Wood)

-- Kusen pintu depan berlapis
part("DoorFrameL", Vector3.new(0.8, 7.4, 1.4), Vector3.new(-4.9, 4.7, 18.5), C.trimDark, M.Wood)
part("DoorFrameR", Vector3.new(0.8, 7.4, 1.4), Vector3.new(4.9, 4.7, 18.5), C.trimDark, M.Wood)
part("DoorFrameT", Vector3.new(10.6, 0.8, 1.4), Vector3.new(0, 8.4, 18.5), C.trimDark, M.Wood)
part("DoorSill", Vector3.new(10, 0.5, 1.8), Vector3.new(0, 1.15, 18.5), C.trimDark, M.Wood)
-- Daun pintu terbuka miring
local door = part("FrontDoor", Vector3.new(4, 6.8, 0.35), Vector3.new(-3.4, 4.4, 17.2), C.woodDark, M.WoodPlanks)
door.Rotation = Vector3.new(0, 38, 0)
part("DoorPanelInset", Vector3.new(2.6, 2.2, 0.15), Vector3.new(-3.4, 5.4, 17.35), C.woodWet, M.Wood, false).Rotation = Vector3.new(0, 38, 0)
part("DoorHandle", Vector3.new(0.5, 0.5, 0.5), Vector3.new(-1.9, 4.2, 16.7), C.metal, M.Metal, false)

-- Jendela depan dengan kusen, muntin, kaca, ambang
local function windowFront(name: string, x: number, y: number, lit: boolean)
	local g = Instance.new("Folder")
	g.Name = name
	g.Parent = map
	local glow = part(name .. "Glass", Vector3.new(3.6, 3.2, 0.18), Vector3.new(x, y, 19.05), lit and C.lampWarm or C.glass, lit and M.Neon or M.Glass, false)
	glow.Parent = g
	part(name .. "FrameT", Vector3.new(4.2, 0.5, 0.4), Vector3.new(x, y + 1.85, 19.1), C.trimCream, M.Wood)
		.Parent = g
	part(name .. "FrameB", Vector3.new(4.2, 0.5, 0.4), Vector3.new(x, y - 1.85, 19.1), C.trimCream, M.Wood)
		.Parent = g
	part(name .. "FrameL", Vector3.new(0.5, 4.2, 0.4), Vector3.new(x - 1.85, y, 19.1), C.trimCream, M.Wood)
		.Parent = g
	part(name .. "FrameR", Vector3.new(0.5, 4.2, 0.4), Vector3.new(x + 1.85, y, 19.1), C.trimCream, M.Wood)
		.Parent = g
	part(name .. "MuntinV", Vector3.new(0.25, 3.2, 0.25), Vector3.new(x, y, 19.15), C.trimCream, M.Wood, false)
		.Parent = g
	part(name .. "MuntinH", Vector3.new(3.6, 0.25, 0.25), Vector3.new(x, y, 19.15), C.trimCream, M.Wood, false)
		.Parent = g
	part(name .. "Sill", Vector3.new(4.6, 0.4, 0.8), Vector3.new(x, y - 2.25, 19.2), C.trimCream, M.Wood)
		.Parent = g
	if lit then
		light(glow, C.lampWarm, 1.4, 20)
	end
end

windowFront("WinFL", -16, 6, true)
windowFront("WinFR", 16, 6, true)
windowFront("WinFL2", -16, 3.4, false)
windowFront("WinFR2", 16, 3.4, false)

-- ===== Atap gable dua lereng =====
wedge("RoofLeft", Vector3.new(30, 7, 48), Vector3.new(-14.5, 14.25, -4), 0, C.shingle, M.Slate)
wedge("RoofRight", Vector3.new(30, 7, 48), Vector3.new(14.5, 14.25, -4), 180, C.shingle, M.Slate)
part("RidgeBeam", Vector3.new(1.2, 1, 48), Vector3.new(0, 17.9, -4), C.trimDark, M.Wood)
part("FasciaFront", Vector3.new(60, 0.9, 0.8), Vector3.new(0, 11.2, 20.2), C.trimCream, M.Wood)
part("FasciaBack", Vector3.new(60, 0.9, 0.8), Vector3.new(0, 11.2, -28.2), C.trimCream, M.Wood)
part("GutterFront", Vector3.new(60, 0.5, 0.5), Vector3.new(0, 10.7, 20.4), C.metal, M.Metal)
cylinder("DownspoutL", Vector3.new(10, 0.35, 0.35), Vector3.new(-29.5, 6, 20.4), Vector3.new(0, 0, 0), C.metal, M.Metal)
cylinder("DownspoutR", Vector3.new(10, 0.35, 0.35), Vector3.new(29.5, 6, 20.4), Vector3.new(0, 0, 0), C.metal, M.Metal)
part("Chimney", Vector3.new(3, 5, 3), Vector3.new(-16, 15.5, -18), C.brickOld, M.Brick, true, true)
part("ChimneyCap", Vector3.new(3.8, 0.6, 3.8), Vector3.new(-16, 18.2, -18), C.trimDark, M.Concrete)
part("Dormer", Vector3.new(7, 4, 5), Vector3.new(12, 13.5, 8), C.wallsiding, M.WoodPlanks, true, true)
wedge("DormerRoof", Vector3.new(8, 2.5, 6), Vector3.new(12, 16.2, 8), 0, C.shingle, M.Slate)
part("DormerGlass", Vector3.new(3.5, 2, 0.2), Vector3.new(12, 13.5, 10.6), C.lampWarm, M.Neon, false)

-- ===== Hedge dan pagar =====
part("HedgeFront", Vector3.new(56, 5.2, 2), Vector3.new(0, 3.1, 54), C.hedge, M.Grass)
part("HedgeLeft", Vector3.new(2, 5.2, 60), Vector3.new(-38, 3.1, 10), C.hedge, M.Grass)
part("HedgeRight", Vector3.new(2, 5.2, 60), Vector3.new(38, 3.1, 10), C.hedge, M.Grass)
for i = -3, 3 do
	part("FencePost" .. (i + 4), Vector3.new(0.6, 3.4, 0.6), Vector3.new(i * 9, 2.2, 58), C.trimDark, M.Wood)
end

-- ===== Lantai dan dinding interior =====
part("FoyerFloor", Vector3.new(18, 1, 22), Vector3.new(-13, 1.05, 6), C.woodFloor, M.WoodPlanks)
part("LivingFloor", Vector3.new(20, 1, 22), Vector3.new(14, 1.05, 6), Color3.fromRGB(104, 74, 50), M.WoodPlanks)
part("KitchenFloor", Vector3.new(16, 1, 15), Vector3.new(16, 1.05, -19), Color3.fromRGB(150, 150, 140), M.Marble)
part("BedroomFloor", Vector3.new(18, 1, 15), Vector3.new(-13, 1.05, -19), Color3.fromRGB(70, 86, 116), M.WoodPlanks)

-- Partisi interior (celah 5 stud untuk chase)
part("WallFoyerLiving", Vector3.new(1, 10, 17), Vector3.new(-3.5, 6, 0), C.plaster, M.Plaster)
part("WallLivingKitchen", Vector3.new(20, 10, 1), Vector3.new(14, 6, -11), C.plaster, M.Plaster)
part("WallFoyerBed", Vector3.new(18, 10, 1), Vector3.new(-13, 6, -11), C.plaster, M.Plaster)

-- Skirting interior
part("SkirtFoyer", Vector3.new(17, 1, 0.35), Vector3.new(-13, 1.9, 16.8), C.trimDark, M.Wood)
part("SkirtLiving", Vector3.new(19, 1, 0.35), Vector3.new(14, 1.9, 16.8), C.trimDark, M.Wood)

-- ===== Foyer: tangga, railing, jam, cermin, kap lampu =====
for i = 1, 10 do
	local y = 1.55 + i * 1.0
	local z = -2 - i * 1.9
	part("StairStep" .. i, Vector3.new(7, 0.5, 2), Vector3.new(-18, y, z), C.woodDark, M.WoodPlanks)
end
wedge("StairStringer", Vector3.new(0.6, 10.5, 21), Vector3.new(-21.8, 6, -11), 90, C.woodDark, M.Wood)
cylinder("StairRail", Vector3.new(20, 0.4, 0.4), Vector3.new(-14.4, 8.4, -11), Vector3.new(0, 0, 26), C.trimDark, M.Wood)
for i = 1, 5 do
	part("Baluster" .. i, Vector3.new(0.35, 3, 0.35), Vector3.new(-14.4, 6.5, -4 - i * 4), C.trimCream, M.Wood, false)
end
part("ClockBody", Vector3.new(2.4, 3.2, 0.5), Vector3.new(-10, 5.4, 17.4), C.woodDark, M.Wood)
cylinder("ClockFace", Vector3.new(0.25, 2, 2), Vector3.new(-10, 5.7, 17.05), Vector3.new(0, 0, 90), C.paper, M.SmoothPlastic)
part("ClockHand", Vector3.new(0.18, 1.1, 0.12), Vector3.new(-10, 6.1, 16.95), C.trimDark, M.Metal, false)
part("MirrorCrack", Vector3.new(3, 4, 0.2), Vector3.new(-4.2, 5, 17.6), C.glass, M.Glass, false)
part("MirrorFrameT", Vector3.new(3.4, 0.4, 0.35), Vector3.new(-4.2, 7.1, 17.6), C.trimCream, M.Wood)
part("MirrorFrameB", Vector3.new(3.4, 0.4, 0.35), Vector3.new(-4.2, 2.9, 17.6), C.trimCream, M.Wood)
part("RunnerCarpet", Vector3.new(5, 0.18, 16), Vector3.new(-13, 1.68, 6), C.fabricRed, M.Fabric, false)
bulb("FoyerChandelier", Vector3.new(-13, 8.6, 6), C.lampWarm, 3.0, 40, Vector3.new(2.4, 0.8, 2.4))
cylinder("ChandelierRod", Vector3.new(3, 0.25, 0.25), Vector3.new(-13, 10, 6), Vector3.new(0, 0, 0), C.metal, M.Metal)
part("CoatStand", Vector3.new(0.5, 6, 0.5), Vector3.new(-21, 4, 15), C.woodDark, M.Wood)
part("CoatHat", Vector3.new(1.6, 0.3, 1.6), Vector3.new(-21, 6.2, 15), C.fabricBlue, M.Fabric, false)
part("UmbrellaStand", Vector3.new(1, 2, 1), Vector3.new(-20, 2.5, 13), C.metalRust, M.Metal)

-- ===== Ruang tamu: sofa, perapian, rak, karpet =====
part("SofaBase", Vector3.new(9, 2, 3.4), Vector3.new(14, 2.4, 12), C.fabricRed, M.Fabric)
part("SofaBack", Vector3.new(9, 3.4, 1), Vector3.new(14, 3.8, 13.6), C.fabricRed, M.Fabric)
part("SofaArmL", Vector3.new(1.4, 2.6, 3.4), Vector3.new(9.8, 2.9, 12), C.fabricRed, M.Fabric)
part("SofaArmR", Vector3.new(1.4, 2.6, 3.4), Vector3.new(18.2, 2.9, 12), C.fabricRed, M.Fabric)
part("SofaCushion1", Vector3.new(3.4, 0.8, 2.6), Vector3.new(12, 3.7, 11.9), Color3.fromRGB(116, 58, 58), M.Fabric, false)
part("SofaCushion2", Vector3.new(3.4, 0.8, 2.6), Vector3.new(16, 3.7, 11.9), Color3.fromRGB(116, 58, 58), M.Fabric, false)
part("CoffeeTable", Vector3.new(5, 0.4, 2.6), Vector3.new(14, 1.9, 7.5), C.woodDark, M.Wood)
part("CoffeeLeg1", Vector3.new(0.4, 1, 0.4), Vector3.new(11.8, 1.2, 6.6), C.woodDark, M.Wood)
part("CoffeeLeg2", Vector3.new(0.4, 1, 0.4), Vector3.new(16.2, 1.2, 8.4), C.woodDark, M.Wood)
part("LivingCarpet", Vector3.new(12, 0.18, 8), Vector3.new(14, 1.68, 9), Color3.fromRGB(80, 42, 46), M.Fabric, false)
part("Fireplace", Vector3.new(6, 5, 1.6), Vector3.new(14, 3.5, 16.8), C.brickOld, M.Brick)
part("FireplaceOpening", Vector3.new(3.4, 2.6, 0.4), Vector3.new(14, 2.6, 16.1), Color3.fromRGB(20, 12, 10), M.SmoothPlastic, false)
part("FireplaceMantel", Vector3.new(7, 0.5, 2.2), Vector3.new(14, 6.2, 16.8), C.trimDark, M.Wood)
part("FireLog1", Vector3.new(2, 0.5, 0.6), Vector3.new(14, 1.7, 16.2), C.woodDark, M.Wood, false)
part("Bookshelf", Vector3.new(5, 7, 1.2), Vector3.new(24, 4.6, 0), C.woodDark, M.Wood)
for i = 1, 3 do
	part("ShelfBoard" .. i, Vector3.new(4.6, 0.25, 1.3), Vector3.new(24, 2.6 + i * 1.8, 0), C.woodWet, M.Wood, false)
	for j = 1, 4 do
		part(
			"ShelfBook" .. i .. "_" .. j,
			Vector3.new(0.5, 1.3, 0.9),
			Vector3.new(22.4 + j * 1.05, 3.42 + i * 1.8, 0),
			Color3.fromHSV(j * 0.13 + i * 0.07, 0.45, 0.55),
			M.SmoothPlastic,
			false
		)
	end
end
part("FloorLampPole", Vector3.new(0.35, 5, 0.35), Vector3.new(6, 3.6, 14), C.metal, M.Metal)
bulb("FloorLampShade", Vector3.new(6, 6.2, 14), C.lampWarm, 1.8, 24, Vector3.new(1.6, 1.4, 1.6))
bulb("LivingCeiling", Vector3.new(14, 8.8, 6), C.lampWarm, 2.4, 34, Vector3.new(2.2, 0.7, 2.2))
part("PaintingFrame", Vector3.new(4, 3, 0.3), Vector3.new(14, 6.4, 17.4), C.trimCream, M.Wood, false)
part("PaintingCanvas", Vector3.new(3.4, 2.4, 0.2), Vector3.new(14, 6.4, 17.25), Color3.fromRGB(60, 80, 100), M.SmoothPlastic, false)

-- ===== Dapur: counter, kulkas, meja, lampu berkedip stabil =====
part("KitchenCounter", Vector3.new(10, 3, 3), Vector3.new(20, 3, -22), Color3.fromRGB(150, 152, 142), M.Marble)
part("KitchenCounterBack", Vector3.new(10, 5, 0.6), Vector3.new(20, 4.4, -23.8), Color3.fromRGB(120, 122, 114), M.Concrete)
part("Refrigerator", Vector3.new(3.6, 6.5, 3), Vector3.new(8.5, 4.3, -21), Color3.fromRGB(180, 185, 190), M.Metal)
part("FridgeHandle", Vector3.new(0.3, 2, 0.3), Vector3.new(10.1, 5, -19.3), C.metal, M.Metal, false)
part("DiningTable", Vector3.new(6, 0.5, 4), Vector3.new(15, 2.8, -15), C.woodDark, M.Wood)
part("DiningLeg1", Vector3.new(0.5, 1.5, 0.5), Vector3.new(12.5, 1.9, -16.5), C.woodDark, M.Wood)
part("DiningLeg2", Vector3.new(0.5, 1.5, 0.5), Vector3.new(17.5, 1.9, -13.5), C.woodDark, M.Wood)
for i = 1, 4 do
	local x = 11.5 + (i - 1) * 2.3
	part("Chair" .. i, Vector3.new(1.6, 0.3, 1.6), Vector3.new(x, 2.4, i % 2 == 0 and -12.8 or -17.2), C.woodWet, M.Wood)
	part("ChairBack" .. i, Vector3.new(1.6, 2, 0.3), Vector3.new(x, 3.6, i % 2 == 0 and -12.1 or -17.9), C.woodWet, M.Wood)
end
bulb("KitchenLight", Vector3.new(16, 8.6, -17), C.lampKitchen, 2.0, 30, Vector3.new(2, 0.6, 2))
part("Plate1", Vector3.new(1, 0.15, 1), Vector3.new(15, 3.15, -15), C.paper, M.SmoothPlastic, false)
part("Bottle1", Vector3.new(0.5, 1.2, 0.5), Vector3.new(17, 3.7, -15), Color3.fromRGB(60, 110, 90), M.Glass, false)

-- ===== Kamar biru: tempat tidur, lemari hide, lampu meja =====
part("BedFrame", Vector3.new(6, 1.6, 9), Vector3.new(-18, 2.2, -20), C.woodDark, M.Wood)
part("BedHeadboard", Vector3.new(6.4, 4.5, 0.5), Vector3.new(-18, 3.6, -24.2), C.woodDark, M.Wood)
part("BedBlanket", Vector3.new(5.4, 0.7, 6), Vector3.new(-18, 3.2, -18.5), C.fabricBlue, M.Fabric, false)
part("Pillow1", Vector3.new(2, 0.7, 1.4), Vector3.new(-19.2, 3.4, -22.8), C.paper, M.Fabric, false)
part("Pillow2", Vector3.new(2, 0.7, 1.4), Vector3.new(-16.8, 3.4, -22.8), C.paper, M.Fabric, false)
part("Nightstand", Vector3.new(2.4, 2.2, 2.4), Vector3.new(-12, 2.6, -23), C.woodWet, M.Wood)
bulb("NightLamp", Vector3.new(-12, 4.4, -23), C.lampWarm, 1.6, 22, Vector3.new(0.9, 1, 0.9))
-- Lemari hide dengan celah teal tipis (tier 2 affordance)
part("WardrobeBody", Vector3.new(3.4, 6.8, 4.6), Vector3.new(-24, 4.9, -15), C.woodDark, M.Wood)
part("WardrobeDoorL", Vector3.new(1.5, 6, 0.3), Vector3.new(-24.9, 4.7, -12.55), C.woodWet, M.WoodPlanks)
part("WardrobeDoorR", Vector3.new(1.5, 6, 0.3), Vector3.new(-23.1, 4.7, -12.55), C.woodWet, M.WoodPlanks)
part("WardrobeGap", Vector3.new(0.25, 5.6, 0.15), Vector3.new(-24, 4.7, -12.4), C.teal, M.Neon, false)
part("WardrobeHandleL", Vector3.new(0.35, 0.35, 0.35), Vector3.new(-24.4, 4.7, -12.3), C.metal, M.Metal, false)
part("WardrobeHandleR", Vector3.new(0.35, 0.35, 0.35), Vector3.new(-23.6, 4.7, -12.3), C.metal, M.Metal, false)
part("WardrobeTop", Vector3.new(3.8, 0.5, 5), Vector3.new(-24, 8.55, -15), C.trimDark, M.Wood)
part("Dresser", Vector3.new(5, 3, 2), Vector3.new(-8, 3, -24.5), C.woodWet, M.Wood)
part("DresserDrawer1", Vector3.new(4.4, 0.8, 0.15), Vector3.new(-8, 3.8, -23.4), C.woodDark, M.Wood, false)
part("DresserDrawer2", Vector3.new(4.4, 0.8, 0.15), Vector3.new(-8, 2.6, -23.4), C.woodDark, M.Wood, false)
bulb("BedroomCeiling", Vector3.new(-13, 8.8, -19), C.lampWarm, 1.8, 28, Vector3.new(2, 0.6, 2))
part("BedroomWindowGlass", Vector3.new(0.2, 3, 4), Vector3.new(-28.2, 6, -19), C.moon, M.Neon, false)
part("BedroomWindowFrame", Vector3.new(0.4, 3.6, 4.6), Vector3.new(-28.3, 6, -19), C.trimCream, M.Wood, false)

-- ===== Kamar mandi kecil =====
part("BathFloor", Vector3.new(9, 1, 8), Vector3.new(22, 1.05, -23), Color3.fromRGB(150, 165, 170), M.Marble)
part("Bathtub", Vector3.new(6, 2, 3), Vector3.new(22, 2.4, -24), Color3.fromRGB(190, 200, 205), M.SmoothPlastic)
part("BathWater", Vector3.new(5.4, 0.3, 2.4), Vector3.new(22, 3.3, -24), Color3.fromRGB(100, 140, 160), M.Glass, false)
part("Sink", Vector3.new(2.4, 2.4, 2), Vector3.new(25.5, 2.6, -21), Color3.fromRGB(190, 200, 205), M.SmoothPlastic)
bulb("BathLight", Vector3.new(22, 8, -23), Color3.fromRGB(200, 230, 240), 1.4, 20, Vector3.new(1.6, 0.5, 1.6))

-- ===== Loteng =====
part("AtticFloor", Vector3.new(50, 0.8, 38), Vector3.new(0, 10.9, -4), C.woodWet, M.WoodPlanks)
bulb("AtticLamp", Vector3.new(0, 13.5, -4), C.lampWarm, 1.2, 26, Vector3.new(1, 0.8, 1))
part("AtticChest1", Vector3.new(4, 2.4, 2.4), Vector3.new(-14, 12.5, -14), C.woodDark, M.Wood)
part("AtticChest2", Vector3.new(3.4, 2, 2), Vector3.new(10, 12.3, -18), C.woodWet, M.Wood)
part("AtticBeam1", Vector3.new(50, 0.8, 0.8), Vector3.new(0, 14.5, -14), C.woodDark, M.Wood)
part("AtticBeam2", Vector3.new(50, 0.8, 0.8), Vector3.new(0, 14.5, 4), C.woodDark, M.Wood)

-- ===== Basement focal: pintu 6 lock, kurungan, generator =====
part("BasementFloor", Vector3.new(20, 1, 18), Vector3.new(0, -9.5, -20), Color3.fromRGB(70, 76, 72), M.Concrete)
part("BasementWallBack", Vector3.new(20, 10, 1), Vector3.new(0, -4, -29), Color3.fromRGB(72, 80, 76), M.Concrete)
part("BasementWallLeft", Vector3.new(1, 10, 18), Vector3.new(-10, -4, -20), Color3.fromRGB(72, 80, 76), M.Concrete)
part("BasementWallRight", Vector3.new(1, 10, 18), Vector3.new(10, -4, -20), Color3.fromRGB(72, 80, 76), M.Concrete)
part("BasementDoor", Vector3.new(6, 7, 0.8), Vector3.new(0, -5.4, -12), Color3.fromRGB(52, 64, 60), M.Metal)
part("BasementFrameTop", Vector3.new(8, 1, 1.4), Vector3.new(0, -1.4, -12), C.metalRust, M.Metal)
part("BasementFrameL", Vector3.new(1, 7.5, 1.4), Vector3.new(-3.5, -5.2, -12), C.metalRust, M.Metal)
part("BasementFrameR", Vector3.new(1, 7.5, 1.4), Vector3.new(3.5, -5.2, -12), C.metalRust, M.Metal)

local lockColors = {
	Color3.fromRGB(220, 60, 60),
	Color3.fromRGB(60, 120, 220),
	Color3.fromRGB(60, 200, 110),
	Color3.fromRGB(240, 200, 60),
	Color3.fromRGB(190, 110, 220),
	Color3.fromRGB(240, 150, 60),
}
for i = 1, 6 do
	local x = -2.5 + (i - 1) * 1.0
	cylinder("LockHousing" .. i, Vector3.new(0.5, 0.85, 0.85), Vector3.new(x, -5.4, -11.45), Vector3.new(0, 0, 90), lockColors[i], M.Metal)
	part("LockSlot" .. i, Vector3.new(0.18, 0.5, 0.15), Vector3.new(x, -5.4, -11.15), C.trimDark, M.Metal, false)
end

-- Kurungan jeruji
part("CageFloor", Vector3.new(8, 0.6, 8), Vector3.new(-6, -8.7, -24), Color3.fromRGB(60, 64, 62), M.Concrete)
for i = 1, 7 do
	local x = -9.5 + i * 1.0
	part("CageBarF" .. i, Vector3.new(0.22, 6, 0.22), Vector3.new(x, -5.6, -20.2), C.metal, M.Metal, false)
	part("CageBarS" .. i, Vector3.new(0.22, 6, 0.22), Vector3.new(-9.7, -5.6, -27.5 + i * 1.0), C.metal, M.Metal, false)
end
part("CageTop", Vector3.new(8.4, 0.4, 8.4), Vector3.new(-6, -2.6, -24), C.metalRust, M.Metal)
part("CageDoor", Vector3.new(3, 5, 0.3), Vector3.new(-4, -5.8, -20.2), C.metal, M.Metal, false)
part("RescueLeverBase", Vector3.new(1.2, 1.6, 1.2), Vector3.new(1.2, -8.2, -21), C.metalRust, M.Metal)
part("RescueLeverArm", Vector3.new(0.3, 2.2, 0.3), Vector3.new(1.2, -6.6, -21), C.amber, M.Metal, false)
part("RescueLeverKnob", Vector3.new(0.7, 0.7, 0.7), Vector3.new(1.2, -5.6, -21), C.greenBasement, M.Neon, false)
part("RescueRing", Vector3.new(4, 0.2, 4), Vector3.new(1.2, -8.95, -21), Color3.fromRGB(80, 200, 140), M.Neon, false)
part("Generator", Vector3.new(4, 3, 2.5), Vector3.new(6.5, -7.6, -25), Color3.fromRGB(90, 92, 88), M.Metal)
cylinder("GeneratorPipe1", Vector3.new(5, 0.4, 0.4), Vector3.new(6.5, -5.6, -25), Vector3.new(0, 0, 90), C.metalRust, M.Metal)
cylinder("GeneratorPipe2", Vector3.new(5, 0.4, 0.4), Vector3.new(6.5, -5.6, -24), Vector3.new(0, 0, 90), C.metalRust, M.Metal)
bulb("BasementLight", Vector3.new(0, -2.5, -20), C.greenBasement, 1.8, 30, Vector3.new(1.2, 1.2, 1.2))
bulb("BasementLight2", Vector3.new(-6, -3, -24), C.greenBasement, 1.2, 22, Vector3.new(0.8, 0.8, 0.8))
part("EscapeZone", Vector3.new(10, 0.15, 5), Vector3.new(0, -8.85, -14.5), Color3.fromRGB(80, 220, 140), M.Neon, false).Transparency = 0.65

-- Pipa basement
cylinder("BasementPipeTop", Vector3.new(18, 0.5, 0.5), Vector3.new(0, -1.2, -26), Vector3.new(0, 0, 90), C.metalRust, M.Metal)
cylinder("BasementPipeSide", Vector3.new(0.5, 9, 0.5), Vector3.new(9.2, -5, -26), Vector3.new(0, 0, 0), C.metalRust, M.Metal)

-- Lampu luar keamanan
bulb("PorchSideLight", Vector3.new(29.5, 6, 10), C.amber, 1.6, 24)
part("StreetLampPost", Vector3.new(0.5, 9, 0.5), Vector3.new(-20, 4.5, 48), C.metal, M.Metal)
bulb("StreetLampGlow", Vector3.new(-20, 9.4, 48), C.moon, 1.8, 30, Vector3.new(1, 1, 1))
part("MoonDisc", Vector3.new(8, 8, 0.5), Vector3.new(-45, 38, -80), C.moon, M.Neon, false)

return true
