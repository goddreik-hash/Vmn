local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

local pos1 = Vector3.new(-352.98, -7, 74.30)
local pos2 = Vector3.new(-352.98, -6.49, 45.76)

-- Speed After Steal variables
local speedAfterSteal = false
local speedConnection = nil
local SPEED_BOOST = 28

-- GUI
if CoreGui:FindFirstChild("SpeedAfterStealGui") then
    CoreGui["SpeedAfterStealGui"]:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedAfterStealGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = CoreGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 160, 0, 80)
mainFrame.Position = UDim2.new(1, -197, 0.5, -40)
mainFrame.AnchorPoint = Vector2.new(0, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner", mainFrame)
corner.CornerRadius = UDim.new(0, 8)

local borderStroke = Instance.new("UIStroke")
borderStroke.Thickness = 2
borderStroke.Color = Color3.fromRGB(138, 43, 226)
borderStroke.Transparency = 0.3
borderStroke.Parent = mainFrame

local titleContainer = Instance.new("Frame")
titleContainer.Size = UDim2.new(1, 0, 0, 23)
titleContainer.Position = UDim2.new(0, 0, 0, 3)
titleContainer.BackgroundTransparency = 1
titleContainer.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 1, 0)
title.BackgroundTransparency = 1
title.Text = "Speed After Steal"
title.TextColor3 = Color3.fromRGB(138, 43, 226)
title.TextSize = 13
title.Font = Enum.Font.GothamBlack
title.TextStrokeTransparency = 0.3
title.TextStrokeColor3 = Color3.fromRGB(255, 50, 50)
title.Parent = titleContainer

-- Toggle helper
local function createToggle(text, position, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0.9, 0, 0, 23)
    container.Position = position
    container.BackgroundTransparency = 1
    container.Parent = mainFrame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -40, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(138, 43, 226)
    label.TextSize = 8
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 35, 0, 18)
    btn.Position = UDim2.new(1, -35, 0.5, -9)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.Text = ""
    btn.Parent = container

    local btnCorner = Instance.new("UICorner", btn)
    btnCorner.CornerRadius = UDim.new(1, 0)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = UDim2.new(0, 2, 0.5, -7)
    dot.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    dot.Parent = btn

    local dotCorner = Instance.new("UICorner", dot)
    dotCorner.CornerRadius = UDim.new(1, 0)

    local active = false
    btn.MouseButton1Click:Connect(function()
        active = not active
        local goal = active and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        local col = active and Color3.fromRGB(138, 43, 226) or Color3.fromRGB(30, 30, 30)
        TweenService:Create(dot, TweenInfo.new(0.15), {Position = goal}):Play()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = col}):Play()
        callback(active)
    end)
end

-- Speed After Steal toggle
createToggle("Speed After Steal", UDim2.new(0.05, 0, 0, 33), function(state)
    speedAfterSteal = state
    if not state and speedConnection then
        speedConnection:Disconnect()
        speedConnection = nil
    end
end)

-- Drag support
local dragging, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Speed After Steal logic: activates on PromptTriggered
ProximityPromptService.PromptTriggered:Connect(function(prompt, plr)
    if plr ~= player then return end

    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Teleport to nearest pos after steal
    local d1 = (root.Position - pos1).Magnitude
    local d2 = (root.Position - pos2).Magnitude
    local targetPos = d1 < d2 and pos1 or pos2
    root.CFrame = CFrame.new(targetPos)

    -- Apply speed boost if enabled
    if speedAfterSteal then
        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if speedConnection then
                speedConnection:Disconnect()
            end
            speedConnection = RunService.Heartbeat:Connect(function()
                if not speedAfterSteal or humanoid.MoveDirection.Magnitude == 0 or not root.Parent then return end
                local moveDir = humanoid.MoveDirection.Unit
                root.AssemblyLinearVelocity = Vector3.new(
                    moveDir.X * SPEED_BOOST,
                    root.AssemblyLinearVelocity.Y,
                    moveDir.Z * SPEED_BOOST
                )
            end)
        end
    end
end)
