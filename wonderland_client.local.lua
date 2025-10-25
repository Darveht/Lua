
-- WonderlandClient.local.lua
-- Colocar como LocalScript en StarterPlayerScripts o StarterGui

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("AliceRemotes")
local startGameEvent = remotes:WaitForChild("StartGame")
local portalEvent = remotes:WaitForChild("PortalUsed")
local introCardEvent = remotes:WaitForChild("IntroCard")

local storyFinished = false
local canPlay = false

-- Crear Intro Screen (pantalla full)
local function createIntroScreen()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "IntroScreen"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = playerGui

    local background = Instance.new("Frame")
    background.Name = "Background"
    background.Size = UDim2.new(1, 0, 1, 0)
    background.Position = UDim2.new(0, 0, 0, 0)
    background.BackgroundColor3 = Color3.fromRGB(6, 0, 20)
    background.BorderSizePixel = 0
    background.Parent = screenGui

    -- Partículas (corazones)
    for i = 1, 20 do
        local heart = Instance.new("ImageLabel")
        heart.Name = "Heart" .. i
        heart.Size = UDim2.new(0, math.random(24, 48), 0, math.random(24, 48))
        heart.Position = UDim2.new(math.random(), 0, -0.2 - math.random() * 0.5, 0)
        heart.BackgroundTransparency = 1
        heart.Image = "rbxassetid://6031075939" -- placeholder heart sprite (you can replace)
        heart.ImageColor3 = Color3.fromRGB(255, math.random(100,200), math.random(150,255))
        heart.Parent = background
        -- Tween floating down
        local targetY = 1.2 + math.random() * 0.5
        TweenService:Create(heart, TweenInfo.new(6 + math.random()*4, Enum.EasingStyle.Linear), {Position = UDim2.new(heart.Position.X.Scale, 0, targetY, 0)}):Play()
    end

    local storyFrame = Instance.new("Frame")
    storyFrame.Name = "StoryFrame"
    storyFrame.Size = UDim2.new(0.8, 0, 0.6, 0)
    storyFrame.Position = UDim2.new(0.1, 0, 0.18, 0)
    storyFrame.BackgroundColor3 = Color3.fromRGB(20, 10, 30)
    storyFrame.BackgroundTransparency = 0.25
    storyFrame.BorderSizePixel = 0
    storyFrame.Parent = background

    local border = Instance.new("UIStroke")
    border.Color = Color3.fromRGB(138, 43, 226)
    border.Thickness = 4
    border.Parent = storyFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 20)
    corner.Parent = storyFrame

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -40, 0, 80)
    title.Position = UDim2.new(0, 20, 0, 20)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "ALICE IN WONDERLAND"
    title.TextColor3 = Color3.fromRGB(255, 120, 255)
    title.TextSize = 48
    title.TextStrokeTransparency = 0.5
    title.TextScaled = true
    title.Parent = storyFrame

    local storyText = Instance.new("TextLabel")
    storyText.Name = "StoryText"
    storyText.Size = UDim2.new(1, -60, 1, -140)
    storyText.Position = UDim2.new(0, 30, 0, 110)
    storyText.BackgroundTransparency = 1
    storyText.Font = Enum.Font.Gotham
    storyText.Text = ""
    storyText.TextColor3 = Color3.fromRGB(255, 255, 255)
    storyText.TextSize = 24
    storyText.TextWrapped = true
    storyText.TextXAlignment = Enum.TextXAlignment.Left
    storyText.TextYAlignment = Enum.TextYAlignment.Top
    storyText.Parent = storyFrame

    return screenGui, storyText, background
end

local function typeWriter(textLabel, fullText, speed)
    speed = speed or 0.02
    for i = 1, #fullText do
        textLabel.Text = string.sub(fullText, 1, i)
        wait(speed)
    end
end

local function showStory(storyText)
    local stories = {
        [[Una niña llamada Alice cayó por un agujero…

Siguiendo a un conejo blanco con reloj, descubrió un mundo imposible.

¡Bienvenida a WONDERLAND! 🎩]],
        [[Aquí encontrarás:
🐰 El Conejo Blanco
🎩 El Sombrerero Loco  
👑 La Reina de Corazones
😺 El Gato de Cheshire

¡Tu aventura comienza ahora!]]
    }

    for i, story in ipairs(stories) do
        storyText.Text = ""
        typeWriter(storyText, story, 0.02)
        wait(2)
        -- fade
        local tween = TweenService:Create(storyText, TweenInfo.new(0.35), {TextTransparency = 1})
        tween:Play()
        tween.Completed:Wait()
        storyText.TextTransparency = 0
        wait(0.2)
    end
    storyFinished = true
end

local function createPlayScreen(parentGui)
    local playFrame = Instance.new("Frame")
    playFrame.Name = "PlayFrame"
    playFrame.Size = UDim2.new(1, 0, 1, 0)
    playFrame.BackgroundColor3 = Color3.fromRGB(10, 0, 20)
    playFrame.BorderSizePixel = 0
    playFrame.Parent = parentGui

    local bigTitle = Instance.new("TextLabel")
    bigTitle.Size = UDim2.new(0.8, 0, 0, 120)
    bigTitle.Position = UDim2.new(0.1, 0, 0.2, 0)
    bigTitle.BackgroundTransparency = 1
    bigTitle.Font = Enum.Font.GothamBold
    bigTitle.Text = "ALICE IN WONDERLAND"
    bigTitle.TextColor3 = Color3.fromRGB(255, 150, 255)
    bigTitle.TextSize = 72
    bigTitle.TextScaled = true
    bigTitle.Parent = playFrame

    local playButton = Instance.new("TextButton")
    playButton.Name = "PlayButton"
    playButton.Size = UDim2.new(0, 300, 0, 100)
    playButton.Position = UDim2.new(0.5, -150, 0.55, 0)
    playButton.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    playButton.Font = Enum.Font.GothamBold
    playButton.Text = "▶ JUGAR"
    playButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    playButton.TextSize = 48
    playButton.Parent = playFrame

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 20)
    buttonCorner.Parent = playButton

    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Color = Color3.fromRGB(255, 255, 255)
    buttonStroke.Thickness = 3
    buttonStroke.Parent = playButton

    -- hover
    playButton.MouseEnter:Connect(function()
        TweenService:Create(playButton, TweenInfo.new(0.18), {
            BackgroundColor3 = Color3.fromRGB(180, 80, 255),
            TextSize = 52
        }):Play()
    end)
    playButton.MouseLeave:Connect(function()
        TweenService:Create(playButton, TweenInfo.new(0.18), {
            BackgroundColor3 = Color3.fromRGB(138, 43, 226),
            TextSize = 48
        }):Play()
    end)

    return playFrame, playButton
end

local function createFallingEffect()
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local particles = Instance.new("ParticleEmitter")
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Rate = 120
    particles.Lifetime = NumberRange.new(0.6, 1.4)
    particles.Speed = NumberRange.new(6, 12)
    particles.SpreadAngle = Vector2.new(180, 180)
    particles.Color = ColorSequence.new(Color3.fromRGB(255, 120, 255))
    particles.LightEmission = 1
    particles.Parent = hrp

    Debris:AddItem(particles, 2.5)
end

local function createGameHUD()
    local hudGui = Instance.new("ScreenGui")
    hudGui.Name = "GameHUD"
    hudGui.ResetOnSpawn = false
    hudGui.Parent = playerGui

    local questFrame = Instance.new("Frame")
    questFrame.Name = "QuestFrame"
    questFrame.Size = UDim2.new(0, 300, 0, 150)
    questFrame.Position = UDim2.new(0, 20, 0, 20)
    questFrame.BackgroundColor3 = Color3.fromRGB(20, 10, 30)
    questFrame.BackgroundTransparency = 0.3
    questFrame.BorderSizePixel = 0
    questFrame.Parent = hudGui

    local questCorner = Instance.new("UICorner")
    questCorner.CornerRadius = UDim.new(0, 15)
    questCorner.Parent = questFrame

    local questStroke = Instance.new("UIStroke")
    questStroke.Color = Color3.fromRGB(138, 43, 226)
    questStroke.Thickness = 2
    questStroke.Parent = questFrame

    local questTitle = Instance.new("TextLabel")
    questTitle.Size = UDim2.new(1, -20, 0, 30)
    questTitle.Position = UDim2.new(0, 10, 0, 10)
    questTitle.BackgroundTransparency = 1
    questTitle.Font = Enum.Font.GothamBold
    questTitle.Text = "🎯 MISIONES"
    questTitle.TextColor3 = Color3.fromRGB(255, 200, 255)
    questTitle.TextSize = 20
    questTitle.TextXAlignment = Enum.TextXAlignment.Left
    questTitle.Parent = questFrame

    local questList = Instance.new("TextLabel")
    questList.Name = "QuestList"
    questList.Size = UDim2.new(1, -20, 1, -50)
    questList.Position = UDim2.new(0, 10, 0, 40)
    questList.BackgroundTransparency = 1
    questList.Font = Enum.Font.Gotham
    questList.Text = "⭘ Encuentra al Conejo Blanco\n⭘ Visita la Mesa de Té\n⭘ Explora el Jardín de Rosas\n⭘ Habla con el Gato de Cheshire"
    questList.TextColor3 = Color3.fromRGB(255, 255, 255)
    questList.TextSize = 16
    questList.TextWrapped = true
    questList.Parent = questFrame

    return hudGui, questList
end

local function showNotification(message, duration)
    duration = duration or 3
    local notifGui = Instance.new("ScreenGui")
    notifGui.Name = "Notification"
    notifGui.Parent = playerGui

    local notifFrame = Instance.new("Frame")
    notifFrame.Size = UDim2.new(0, 420, 0, 72)
    notifFrame.Position = UDim2.new(0.5, -210, 0, -100)
    notifFrame.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    notifFrame.BorderSizePixel = 0
    notifFrame.Parent = notifGui

    local notifCorner = Instance.new("UICorner")
    notifCorner.CornerRadius = UDim.new(0, 14)
    notifCorner.Parent = notifFrame

    local notifText = Instance.new("TextLabel")
    notifText.Size = UDim2.new(1, -20, 1, -20)
    notifText.Position = UDim2.new(0, 10, 0, 10)
    notifText.BackgroundTransparency = 1
    notifText.Font = Enum.Font.GothamBold
    notifText.Text = message
    notifText.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifText.TextSize = 20
    notifText.TextWrapped = true
    notifText.Parent = notifFrame

    TweenService:Create(notifFrame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -210, 0, 20)
    }):Play()

    delay(duration, function()
        TweenService:Create(notifFrame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, -210, 0, -100)
        }):Play()
        wait(0.5)
        notifGui:Destroy()
    end)
end

-- Portal feedback
portalEvent.OnClientEvent:Connect(function(portalName)
    showNotification("✨ ¡Atravesaste " .. portalName .. "! ✨", 2)
    -- flash
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local hrp = char.HumanoidRootPart
        local flash = Instance.new("Part")
        flash.Shape = Enum.PartType.Ball
        flash.Size = Vector3.new(20,20,20)
        flash.CFrame = hrp.CFrame
        flash.Anchored = true
        flash.CanCollide = false
        flash.Material = Enum.Material.Neon
        flash.BrickColor = BrickColor.new("Bright violet")
        flash.Parent = workspace
        TweenService:Create(flash, TweenInfo.new(0.45), {Size = Vector3.new(0.1,0.1,0.1), Transparency = 1}):Play()
        Debris:AddItem(flash, 0.6)
    end
end)

-- Música ambiente (usa sound Ids que tengas)
local function playAmbientMusic()
    local ambientSound = Instance.new("Sound")
    ambientSound.Name = "AmbientMusic"
    ambientSound.SoundId = "rbxasset://sounds/uuhhh.mp3"
    ambientSound.Volume = 0.35
    ambientSound.Looped = true
    ambientSound.Parent = workspace
    ambientSound:Play()
end

-- Inicialización
local function initialize()
    wait(0.5)
    local introGui, storyText, background = createIntroScreen()
    showStory(storyText)
    while not storyFinished do wait(0.05) end
    wait(0.4)
    -- transición
    TweenService:Create(background, TweenInfo.new(0.45), {BackgroundTransparency = 1}):Play()
    wait(0.45)
    background:ClearAllChildren()
    background.BackgroundTransparency = 0

    local playFrame, playButton = createPlayScreen(introGui)
    playButton.MouseButton1Click:Connect(function()
        if not canPlay then
            canPlay = true
            TweenService:Create(playButton, TweenInfo.new(0.08), {Size = UDim2.new(0, 280, 0, 90)}):Play()
            wait(0.08)
            TweenService:Create(playButton, TweenInfo.new(0.08), {Size = UDim2.new(0, 300, 0, 100)}):Play()
            playButton.Text = "✨ INICIANDO... ✨"
            wait(0.25)
            TweenService:Create(playFrame, TweenInfo.new(0.45), {BackgroundTransparency = 1}):Play()
            for _, child in pairs(playFrame:GetChildren()) do
                if child:IsA("TextLabel") or child:IsA("TextButton") then
                    TweenService:Create(child, TweenInfo.new(0.45), {TextTransparency = 1}):Play()
                end
            end
            wait(0.45)
            introGui:Destroy()
            startGameEvent:FireServer()
            createFallingEffect()
            createGameHUD()
            playAmbientMusic()
            wait(1)
            showNotification("🎩 ¡Bienvenido a Wonderland! 🎩", 2)
            wait(1.6)
            showNotification("✨ Sigue el camino amarillo ✨", 2)
        end
    end)
end

-- Ejecutar cuando el personaje exista
if player.Character then
    initialize()
else
    player.CharacterAdded:Wait()
    initialize()
end

print("🎮 Alice in Wonderland Client listo!")
