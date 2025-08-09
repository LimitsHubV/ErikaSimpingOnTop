local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local mutations = {
    "Shiny", "Inverted", "Frozen", "Windy", "Golden", "Mega", "Tiny",
    "Tranquil", "IronSkin", "Radiant", "Rainbow", "Shocked", "Ascended"
}
local currentMutation = mutations[math.random(#mutations)]
local espVisible = true

-- GUI Setup
local gui = Instance.new("ScreenGui")
gui.Name = "PetMutationFinder"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 185)
frame.Position = UDim2.new(0.4, 0, 0.4, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
frame.BorderColor3 = Color3.fromRGB(255, 215, 0) -- gold accent
frame.BorderSizePixel = 2
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", frame).Color = Color3.fromRGB(212, 175, 55) -- luxury gold

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 28)
title.Text = "🔬 ErikaSimping On Top Script"
title.TextColor3 = Color3.fromRGB(255, 223, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 16

local function createButton(text, yPos, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 16
    btn.TextColor3 = Color3.new(0, 0, 0)
    btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Color3.fromRGB(0, 0, 0)
    stroke.Thickness = 1.2
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = color:Lerp(Color3.new(1,1,1), 0.2)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = color}):Play()
    end)
    btn.Parent = frame
    return btn
end

local reroll = createButton("🎲 Mutation Reroll", 45, Color3.fromRGB(255, 215, 0))
local toggle = createButton("👁 Toggle Mutation", 90, Color3.fromRGB(180, 255, 180))

local credit = Instance.new("TextLabel", frame)
credit.Size = UDim2.new(1, 0, 0, 20)
credit.Position = UDim2.new(0, 0, 1, -20)
credit.Text = "Made By ErikaSimping"
credit.TextColor3 = Color3.fromRGB(200, 200, 200)
credit.BackgroundTransparency = 1
credit.Font = Enum.Font.Gotham
credit.TextSize = 13

-- Manual draggable support
local dragging
local dragInput
local dragStart
local startPos

local function updateInput(input)
    local delta = input.Position - dragStart
    frame.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + delta.X,
        startPos.Y.Scale,
        startPos.Y.Offset + delta.Y
    )
end

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or 
       input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        updateInput(input)
    end
end)

-- Find Machine
local function findMachine()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:lower():find("mutation") then
            return obj
        end
    end
end
local machine = findMachine()
if not machine or not machine:FindFirstChildWhichIsA("BasePart") then
    warn("Pet Mutation Machine not found.")
    return
end
local basePart = machine:FindFirstChildWhichIsA("BasePart")

-- ESP Billboard
local espGui = Instance.new("BillboardGui", basePart)
espGui.Size = UDim2.new(0, 200, 0, 50)
espGui.AlwaysOnTop = true
espGui.StudsOffset = Vector3.new(0, 3, 0)

local espText = Instance.new("TextLabel", espGui)
espText.Size = UDim2.new(1, 0, 1, 0)
espText.BackgroundTransparency = 1
espText.TextColor3 = Color3.new(1, 1, 1)
espText.Font = Enum.Font.GothamBlack
espText.TextSize = 22
espText.TextStrokeTransparency = 0
espText.TextStrokeColor3 = Color3.new(0, 0, 0)
espText.Text = "Mutation: " .. currentMutation

-- Rainbow Gradient
local gradient = Instance.new("UIGradient", espText)
gradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255))
}

-- Animate Rainbow
task.spawn(function()
    local t = 0
    while true do
        t += RunService.Heartbeat:Wait()
        gradient.Rotation = t * 50
    end
end)

-- Jackpot Flash
local function jackpotFlash(finalMutation)
    local colors = {
        Color3.fromRGB(255, 0, 0),
        Color3.fromRGB(255, 255, 0),
        Color3.fromRGB(0, 255, 0),
        Color3.fromRGB(0, 255, 255),
        Color3.fromRGB(0, 0, 255),
        Color3.fromRGB(255, 0, 255)
    }
    local flashColor = colors[math.random(#colors)]
    espText.TextColor3 = flashColor
    espText.Text = "Mutation: " .. finalMutation

    if basePart and basePart:IsA("BasePart") then
        basePart.Material = Enum.Material.Neon
        basePart.Color = flashColor
    end

    local popTween = TweenService:Create(
        espText,
        TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {TextSize = 36}
    )
    popTween:Play()
    popTween.Completed:Wait()

    local shrinkTween = TweenService:Create(
        espText,
        TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {TextSize = 22}
    )
    shrinkTween:Play()

    task.delay(0.5, function()
        if basePart and basePart:IsA("BasePart") then
            local fadeTween = TweenService:Create(
                basePart,
                TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {Color = Color3.fromRGB(255, 255, 255)}
            )
            fadeTween:Play()
            fadeTween.Completed:Connect(function()
                basePart.Material = Enum.Material.SmoothPlastic
            end)
        end
    end)
end

-- Button Events
reroll.MouseButton1Click:Connect(function()
    local spinCount = math.random(15, 25)
    local delayTime = 0.05

    for i = 1, spinCount do
        local randomMutation = mutations[math.random(#mutations)]
        espText.Text = "Mutation: " .. randomMutation

        TweenService:Create(espText, TweenInfo.new(0.05), {Rotation = math.random(-15, 15), TextSize = 28}):Play()
        TweenService:Create(basePart, TweenInfo.new(0.05), {Orientation = basePart.Orientation + Vector3.new(0, math.random(-10, 10), 0)}):Play()

        task.wait(0.05)
        TweenService:Create(espText, TweenInfo.new(0.05), {Rotation = 0, TextSize = 22}):Play()

        delayTime = delayTime + 0.005
        task.wait(delayTime)
    end

    currentMutation = mutations[math.random(#mutations)]
    jackpotFlash(currentMutation)

    TweenService:Create(basePart, TweenInfo.new(0.3), {Orientation = Vector3.new(0, basePart.Orientation.Y, 0)}):Play()
end)

toggle.MouseButton1Click:Connect(function()
    espVisible = not espVisible
    espGui.Enabled = espVisible
end)
