
-- WonderlandNPCs.lua
-- Colocar en ServerScriptService (Script) o como módulo que se requiera

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
math.randomseed(tick())

local function createWhiteRabbit(wonderland, position)
    local rabbit = Instance.new("Model")
    rabbit.Name = "WhiteRabbit"

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = Vector3.new(3, 4, 2)
    body.Position = position
    body.BrickColor = BrickColor.new("White")
    body.Material = Enum.Material.SmoothPlastic
    body.Anchored = true
    body.Parent = rabbit

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(2.5, 2.5, 2.5)
    head.Position = position + Vector3.new(0, 3.5, 0)
    head.BrickColor = BrickColor.new("White")
    head.Material = Enum.Material.SmoothPlastic
    head.Anchored = true
    head.Parent = rabbit

    -- orejas
    for i = -1, 1, 2 do
        local ear = Instance.new("Part")
        ear.Name = "Ear"
        ear.Size = Vector3.new(0.8, 4, 0.8)
        ear.Position = head.Position + Vector3.new(i * 1, 3, 0)
        ear.BrickColor = BrickColor.new("White")
        ear.Material = Enum.Material.SmoothPlastic
        ear.Anchored = true
        ear.Parent = rabbit
    end

    -- reloj (decorativo)
    local watch = Instance.new("Part")
    watch.Name = "Watch"
    watch.Size = Vector3.new(0.6, 0.6, 0.2)
    watch.Position = body.Position + Vector3.new(0.9, -0.5, 1)
    watch.BrickColor = BrickColor.new("Gold")
    watch.Material = Enum.Material.Metal
    watch.Anchored = true
    watch.Parent = rabbit

    -- billboard dialog
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "DialogGui"
    billboardGui.Size = UDim2.new(0, 200, 0, 50)
    billboardGui.StudsOffset = Vector3.new(0, 4, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = head

    local dialogFrame = Instance.new("Frame")
    dialogFrame.Size = UDim2.new(1, 0, 1, 0)
    dialogFrame.BackgroundColor3 = Color3.fromRGB(255,255,255)
    dialogFrame.BackgroundTransparency = 0.1
    dialogFrame.BorderSizePixel = 0
    dialogFrame.Parent = billboardGui

    local dialogText = Instance.new("TextLabel")
    dialogText.Size = UDim2.new(1, -12, 1, -12)
    dialogText.Position = UDim2.new(0, 6, 0, 6)
    dialogText.BackgroundTransparency = 1
    dialogText.Font = Enum.Font.GothamBold
    dialogText.Text = "¡Llegaré tarde!"
    dialogText.TextColor3 = Color3.fromRGB(0,0,0)
    dialogText.TextSize = 16
    dialogText.TextWrapped = true
    dialogText.Parent = dialogFrame

    rabbit.Parent = wonderland

    -- diálogos aleatorios
    task.spawn(function()
        local dialogs = {
            "¡Oh no! ¡Llegaré tarde!",
            "¡La Reina me cortará la cabeza!",
            "¡Tengo prisa!",
            "¿Qué hora es?"
        }
        while rabbit.Parent do
            dialogText.Text = dialogs[math.random(1,#dialogs)]
            wait(math.random(3,6))
        end
    end)

    return rabbit
end

local function createCheshireCat(wonderland, position)
    local cat = Instance.new("Model")
    cat.Name = "CheshireCat"

    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = Vector3.new(4,3,2)
    body.Position = position
    body.BrickColor = BrickColor.new("Bright violet")
    body.Material = Enum.Material.Neon
    body.Transparency = 0.25
    body.Anchored = true
    body.Parent = cat

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(3,3,3)
    head.Position = position + Vector3.new(0,2.5,0)
    head.BrickColor = BrickColor.new("Bright violet")
    head.Material = Enum.Material.Neon
    head.Transparency = 0.25
    head.Anchored = true
    head.Parent = cat

    local smile = Instance.new("Part")
    smile.Name = "Smile"
    smile.Size = Vector3.new(2.5, 0.3, 0.3)
    smile.Position = head.Position + Vector3.new(0, -0.5, 1.4)
    smile.BrickColor = BrickColor.new("White")
    smile.Material = Enum.Material.Neon
    smile.Anchored = true
    smile.Parent = cat

    -- eyes
    for i = -1,1,2 do
        local eye = Instance.new("Part")
        eye.Name = "Eye"
        eye.Size = Vector3.new(0.8,0.8,0.2)
        eye.Position = head.Position + Vector3.new(i*0.8,0.3,1.3)
        eye.BrickColor = BrickColor.new("Lime green")
        eye.Material = Enum.Material.Neon
        eye.Anchored = true
        eye.Parent = cat
    end

    -- dialog
    local billboardGui = Instance.new("BillboardGui")
    billboardGui.Name = "DialogGui"
    billboardGui.Size = UDim2.new(0, 220, 0, 50)
    billboardGui.StudsOffset = Vector3.new(0, 4, 0)
    billboardGui.AlwaysOnTop = true
    billboardGui.Parent = head

    local dialogFrame = Instance.new("Frame")
    dialogFrame.Size = UDim2.new(1,0,1,0)
    dialogFrame.BackgroundColor3 = Color3.fromRGB(138,43,226)
    dialogFrame.BackgroundTransparency = 0.25
    dialogFrame.BorderSizePixel = 0
    dialogFrame.Parent = billboardGui

    local dialogText = Instance.new("TextLabel")
    dialogText.Size = UDim2.new(1, -8, 1, -8)
    dialogText.Position = UDim2.new(0,4,0,4)
    dialogText.BackgroundTransparency = 1
    dialogText.Font = Enum.Font.GothamBold
    dialogText.Text = "😸 Todos estamos locos aquí..."
    dialogText.TextColor3 = Color3.fromRGB(255,255,255)
    dialogText.TextScaled = true
    dialogText.Parent = dialogFrame

    cat.Parent = wonderland

    -- apariciones/desapariciones
    task.spawn(function()
        local lines = {
            "😸 ¿A dónde vas?",
            "😺 Todos estamos locos aquí",
            "😸 Cualquier camino te llevará allí",
            "😺 ¿Qué ves al cerrar los ojos?"
        }
        while cat.Parent do
            dialogText.Text = lines[math.random(1,#lines)]
            -- desaparecer parcialmente
            for _, part in pairs(cat:GetChildren()) do
                if part:IsA("BasePart") and part.Name ~= "Smile" then
                    TweenService:Create(part, TweenInfo.new(1), {Transparency = 1}):Play()
                end
            end
            dialogFrame.BackgroundTransparency = 1
            dialogText.TextTransparency = 1
            wait(2)
            -- reaparecer
            for _, part in pairs(cat:GetChildren()) do
                if part:IsA("BasePart") then
                    local target = (part.Name == "Smile") and 0 or 0.25
                    TweenService:Create(part, TweenInfo.new(1.2), {Transparency = target}):Play()
                end
            end
            dialogFrame.BackgroundTransparency = 0.25
            dialogText.TextTransparency = 0
            wait(4)
        end
    end)

    return cat
end

-- Inicializar NPCs en workspace.Wonderland
local function initNPCs()
    local wonderland = workspace:FindFirstChild("Wonderland")
    if not wonderland then
        warn("Wonderland no existe aún. NPCs no creados.")
        return
    end

    createWhiteRabbit(wonderland, Vector3.new(-30, 2, -30))
    createCheshireCat(wonderland, Vector3.new(50, 25, 50))

    -- soldados de cartas (simple)
    for i = 1, 8 do
        local card = Instance.new("Part")
        card.Size = Vector3.new(4,7,1)
        card.Position = Vector3.new(150 + math.cos(i) * 60, 1, 150 + math.sin(i) * 60)
        card.Anchored = true
        card.BrickColor = BrickColor.new(i % 2 == 0 and "Really red" or "Really black")
        card.Parent = wonderland
    end
end

-- Esperar que Wonderland exista (sencillo)
task.delay(1, initNPCs)

print("✅ NPCs script cargado")
