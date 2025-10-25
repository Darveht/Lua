
-- WonderlandServer.lua
-- Colocar en ServerScriptService (Script)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
math.randomseed(tick())

-- RemoteFolder / RemoteEvents (crea si no existen)
local remoteFolder = ReplicatedStorage:FindFirstChild("AliceRemotes")
if not remoteFolder then
    remoteFolder = Instance.new("Folder")
    remoteFolder.Name = "AliceRemotes"
    remoteFolder.Parent = ReplicatedStorage
end

local startGameEvent = remoteFolder:FindFirstChild("StartGame")
if not startGameEvent then
    startGameEvent = Instance.new("RemoteEvent")
    startGameEvent.Name = "StartGame"
    startGameEvent.Parent = remoteFolder
end

local portalEvent = remoteFolder:FindFirstChild("PortalUsed")
if not portalEvent then
    portalEvent = Instance.new("RemoteEvent")
    portalEvent.Name = "PortalUsed"
    portalEvent.Parent = remoteFolder
end

local introCardEvent = remoteFolder:FindFirstChild("IntroCard")
if not introCardEvent then
    introCardEvent = Instance.new("RemoteEvent")
    introCardEvent.Name = "IntroCard"
    introCardEvent.Parent = remoteFolder
end

-- Helper: aplicar "studs" decorativos (pequeños cubos) para look cuadriculado
local function makeStuds(part, studSize, spacing, limit)
    studSize = studSize or 0.8
    spacing = spacing or studSize * 1.2
    limit = limit or 256
    if not part or not part:IsA("BasePart") then return end
    local sx, sy, sz = part.Size.X, part.Size.Y, part.Size.Z
    local cols = math.max(1, math.floor(sx / spacing))
    local rows = math.max(1, math.floor(sz / spacing))
    local total = cols * rows
    if total > limit then
        local ratio = math.sqrt(limit / total)
        cols = math.max(1, math.floor(cols * ratio))
        rows = math.max(1, math.floor(rows * ratio))
    end
    local startX = part.Position.X - (cols-1)/2 * spacing
    local startZ = part.Position.Z - (rows-1)/2 * spacing
    local studsFolder = Instance.new("Folder")
    studsFolder.Name = "Studs"
    studsFolder.Parent = part
    for i = 0, cols-1 do
        for j = 0, rows-1 do
            local stud = Instance.new("Part")
            stud.Size = Vector3.new(studSize, studSize, studSize)
            stud.Anchored = true
            stud.CanCollide = false
            stud.Material = Enum.Material.SmoothPlastic
            stud.BrickColor = part.BrickColor
            stud.CFrame = CFrame.new(startX + i*spacing, part.Position.Y + part.Size.Y/2 + studSize/2, startZ + j*spacing)
            stud.Name = "Stud"
            stud.Parent = studsFolder
        end
    end
end

-- ---------------------------------------------------
-- Construcción del mundo (server-side)
-- ---------------------------------------------------
local function createWonderland()
    local existing = workspace:FindFirstChild("Wonderland")
    if existing then
        existing:Destroy()
        wait()
    end

    local wonderland = Instance.new("Model")
    wonderland.Name = "Wonderland"
    wonderland.Parent = workspace

    -- SUELO PRINCIPAL (blocky)
    local ground = Instance.new("Part")
    ground.Name = "Ground"
    ground.Size = Vector3.new(800, 2, 800)
    ground.Position = Vector3.new(0, -1, 0)
    ground.Anchored = true
    ground.BrickColor = BrickColor.new("Bright green")
    ground.Material = Enum.Material.SmoothPlastic
    ground.TopSurface = Enum.SurfaceType.Smooth
    ground.Parent = wonderland
    makeStuds(ground, 1, 2, 400)

    -- SPAWN
    local spawnLocation = Instance.new("SpawnLocation")
    spawnLocation.Name = "AliceSpawn"
    spawnLocation.Size = Vector3.new(8, 1, 8)
    spawnLocation.Position = Vector3.new(0, 1, 0)
    spawnLocation.Anchored = true
    spawnLocation.Transparency = 1
    spawnLocation.CanCollide = false
    spawnLocation.Parent = wonderland

    return wonderland
end

-- Árboles estilo studs (bloques)
local function createMagicalTree(wonderland, position, color1, color2)
    local tree = Instance.new("Model")
    tree.Name = "MagicalTree"

    -- tronco: bloques apilados
    local trunkHeight = 6
    for i = 0, trunkHeight-1 do
        local trunk = Instance.new("Part")
        trunk.Name = "TrunkBlock"
        trunk.Size = Vector3.new(4, 2, 4)
        trunk.Position = position + Vector3.new(0, i*2 + 1, 0)
        trunk.Anchored = true
        trunk.BrickColor = BrickColor.new("Reddish brown")
        trunk.Material = Enum.Material.SmoothPlastic
        trunk.Parent = tree
    end

    -- copa: varios cubos coloridos (estética studs)
    for x = -2, 2 do
        for y = 0, 2 do
            for z = -2, 2 do
                if math.abs(x) + math.abs(y) + math.abs(z) <= 4 then
                    local leaf = Instance.new("Part")
                    leaf.Name = "LeafBlock"
                    leaf.Size = Vector3.new(3, 3, 3)
                    leaf.Position = position + Vector3.new(x*3, trunkHeight*2 + y*3, z*3)
                    leaf.Anchored = true
                    leaf.BrickColor = (math.random() > 0.5) and BrickColor.new(color1) or BrickColor.new(color2)
                    leaf.Material = Enum.Material.Neon
                    leaf.Parent = tree
                end
            end
        end
    end

    tree.Parent = wonderland
    return tree
end

-- Crear portal blocky y seguro
local function createPortal(wonderland, position, destination, portalName)
    local portal = Instance.new("Model")
    portal.Name = portalName or "Portal"

    -- frame (dos columnas y travesaño)
    local left = Instance.new("Part")
    left.Size = Vector3.new(2, 14, 2)
    left.Position = position + Vector3.new(-5, 7, 0)
    left.Anchored = true
    left.BrickColor = BrickColor.new("Royal purple")
    left.Material = Enum.Material.SmoothPlastic
    left.Parent = portal

    local right = left:Clone()
    right.Position = position + Vector3.new(5, 7, 0)
    right.Parent = portal

    local top = Instance.new("Part")
    top.Size = Vector3.new(12, 2, 2)
    top.Position = position + Vector3.new(0, 14, 0)
    top.Anchored = true
    top.BrickColor = BrickColor.new("Royal purple")
    top.Material = Enum.Material.SmoothPlastic
    top.Parent = portal

    -- puerta (zona de detección)
    local door = Instance.new("Part")
    door.Name = "PortalDoor"
    door.Size = Vector3.new(8, 12, 2)
    door.Position = position + Vector3.new(0, 7, 0)
    door.Anchored = true
    door.Transparency = 0.6
    door.BrickColor = BrickColor.new("Bright violet")
    door.Material = Enum.Material.Neon
    door.CanCollide = false
    door.Parent = portal

    -- partículas
    local particles = Instance.new("ParticleEmitter")
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Rate = 40
    particles.Lifetime = NumberRange.new(1, 2)
    particles.Speed = NumberRange.new(1, 3)
    particles.Parent = door

    -- detección segura (teleport con debounce)
    local debounce = {}
    door.Touched:Connect(function(hit)
        local player = Players:GetPlayerFromCharacter(hit.Parent)
        if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if debounce[player] then return end
            debounce[player] = true
            -- teleport seguro
            local hrp = player.Character.HumanoidRootPart
            hrp.CFrame = CFrame.new(destination) + Vector3.new(0, 3, 0)
            portalEvent:FireClient(player, portal.Name)
            wait(1)
            debounce[player] = nil
        end
    end)

    portal.Parent = wonderland
    return portal
end

-- Camino de ladrillos amarillo (estético studs)
local function createYellowBrickRoad(wonderland)
    local paths = {
        {Vector3.new(0, 0, 0), Vector3.new(-150, 0, -150)}, -- A casa del conejo
        {Vector3.new(0, 0, 0), Vector3.new(100, 0, -100)}, -- A la mesa de té
        {Vector3.new(0, 0, 0), Vector3.new(150, 0, 150)}, -- Al jardín
    }

    for _, path in ipairs(paths) do
        local startPos = path[1]
        local endPos = path[2]
        local distance = (endPos - startPos).Magnitude
        local steps = math.max(1, math.floor(distance / 6))
        for i = 0, steps do
            local t = i / steps
            local pos = startPos:Lerp(endPos, t)
            local brick = Instance.new("Part")
            brick.Size = Vector3.new(6, 1, 6)
            brick.Position = Vector3.new(pos.X, 0.5, pos.Z)
            brick.Anchored = true
            brick.BrickColor = BrickColor.new("Bright yellow")
            brick.Material = Enum.Material.SmoothPlastic
            brick.Parent = wonderland
            makeStuds(brick, 0.8, 1.6, 64)
        end
    end
end

-- Otros elementos: setas gigantes, jardín, casa, mesa té (simplificados)
local function createGiantMushroom(wonderland, position, capColor)
    local mush = Instance.new("Model")
    mush.Name = "GiantMushroom"
    local stem = Instance.new("Part")
    stem.Name = "Stem"
    stem.Size = Vector3.new(6, 15, 6)
    stem.Position = position
    stem.Anchored = true
    stem.BrickColor = BrickColor.new("Institutional white")
    stem.Material = Enum.Material.SmoothPlastic
    stem.Parent = mush

    local cap = Instance.new("Part")
    cap.Name = "Cap"
    cap.Size = Vector3.new(18, 6, 18)
    cap.Position = position + Vector3.new(0, 12, 0)
    cap.Anchored = true
    cap.BrickColor = BrickColor.new(capColor)
    cap.Material = Enum.Material.Neon
    cap.Parent = mush

    mush.Parent = wonderland
    return mush
end

local function createRoseGarden(wonderland, centerPos)
    local garden = Instance.new("Model")
    garden.Name = "RoseGarden"
    for i = -40, 40, 8 do
        for j = -40, 40, 8 do
            if math.random() > 0.5 then
                local hedge = Instance.new("Part")
                hedge.Size = Vector3.new(6, 8, 2)
                hedge.Position = centerPos + Vector3.new(i, 4, j)
                hedge.Anchored = true
                hedge.BrickColor = BrickColor.new("Dark green")
                hedge.Material = Enum.Material.SmoothPlastic
                hedge.Parent = garden
            end
        end
    end
    garden.Parent = wonderland
    return garden
end

local function createRabbitHouse(wonderland, position)
    local house = Instance.new("Model")
    house.Name = "RabbitHouse"
    local base = Instance.new("Part")
    base.Size = Vector3.new(30, 16, 30)
    base.Position = position
    base.Anchored = true
    base.BrickColor = BrickColor.new("Bright yellow")
    base.Material = Enum.Material.SmoothPlastic
    base.Parent = house

    local roof = Instance.new("Part")
    roof.Size = Vector3.new(34, 6, 34)
    roof.Position = position + Vector3.new(0, 12, 0)
    roof.Anchored = true
    roof.BrickColor = BrickColor.new("Bright red")
    roof.Material = Enum.Material.SmoothPlastic
    roof.Parent = house

    house.Parent = wonderland
    return house
end

local function createTeaPartyTable(wonderland, position)
    local teaParty = Instance.new("Model")
    teaParty.Name = "TeaPartyTable"
    local table = Instance.new("Part")
    table.Size = Vector3.new(40, 1, 10)
    table.Position = position
    table.Anchored = true
    table.BrickColor = BrickColor.new("Medium blue")
    table.Material = Enum.Material.SmoothPlastic
    table.Parent = teaParty

    for i = -3, 3 do
        local chair = Instance.new("Part")
        chair.Size = Vector3.new(4, 8, 4)
        chair.Position = position + Vector3.new(i * 6, -4, 8)
        chair.Anchored = true
        chair.BrickColor = BrickColor.new("Bright violet")
        chair.Material = Enum.Material.SmoothPlastic
        chair.Parent = teaParty
    end

    teaParty.Parent = wonderland
    return teaParty
end

-- Crear cielo simple (no heavy assets)
local function createMagicalSky()
    local lighting = game:GetService("Lighting")
    lighting.Ambient = Color3.fromRGB(255, 200, 255)
    lighting.Brightness = 2
    lighting.OutdoorAmbient = Color3.fromRGB(150, 100, 200)
    lighting.TimeOfDay = "14:00:00"

    local sky = Instance.new("Sky")
    sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
    sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
    sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
    sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
    sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
    sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
    sky.Parent = lighting
end

-- Inicializar mundo completo
local function initializeWorld()
    print("🎨 Construyendo Wonderland…")
    local wonderland = createWonderland()
    createMagicalSky()
    createYellowBrickRoad(wonderland)

    -- Bosque mágico (menos árboles para performance)
    for i = 1, 25 do
        createMagicalTree(wonderland,
            Vector3.new(math.random(-300, 300), 0, math.random(-300, 300)),
            "Hot pink",
            "Bright violet"
        )
    end

    -- Setas gigantes
    for i = 1, 12 do
        createGiantMushroom(wonderland,
            Vector3.new(math.random(-250, 250), 0, math.random(-250, 250)),
            i % 2 == 0 and "Really red" or "Bright blue"
        )
    end

    -- Portales conectados
    createPortal(wonderland, Vector3.new(50, 0, 0), Vector3.new(-100, 10, 100), "PortalDelConejo")
    createPortal(wonderland, Vector3.new(-100, 0, 100), Vector3.new(0, 50, 0), "PortalDelGato")
    createPortal(wonderland, Vector3.new(0, 50, 0), Vector3.new(150, 10, 150), "PortalDeLaReina")

    -- Ubicaciones especiales
    createRoseGarden(wonderland, Vector3.new(150, 1, 150))
    createRabbitHouse(wonderland, Vector3.new(-150, 8, -150))
    createTeaPartyTable(wonderland, Vector3.new(100, 5, -100))

    print("✅ ¡Wonderland completado!")
end

-- Evento de inicio: teleporta jugador al spawn alto para la caída
startGameEvent.OnServerEvent:Connect(function(player)
    local character = player.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        local hrp = character.HumanoidRootPart
        hrp.CFrame = CFrame.new(0, 60, 0)
    end
end)

-- Trigger para intro card (opcional: otros servidores pueden llamarlo)
introCardEvent.OnServerEvent:Connect(function(player, fromPos, toPos)
    -- Este RemoteEvent existe para sincronizar efectos entre clients si lo necesitas
    -- Aquí no hacemos nada server-side por defecto.
end)

-- Inicializamos cuando el script corra
initializeWorld()
print("🎮 Alice in Wonderland Server listo!")
