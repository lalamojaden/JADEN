-- JADENHUB
-- Created by JADEN

local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local uis = game:GetService("UserInputService")
local runService = game:GetService("RunService")

local gui = Instance.new("ScreenGui")
gui.Name = "JADENHUB"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 320, 0, 420)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = gui

-- Corner
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = mainFrame

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 45)
titleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -100, 1, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "JADENHUB"
titleText.TextColor3 = Color3.fromRGB(255, 85, 85)
titleText.TextScaled = true
titleText.Font = Enum.Font.GothamBlack
titleText.Parent = titleBar

local creatorText = Instance.new("TextLabel")
creatorText.Size = UDim2.new(0, 90, 1, 0)
creatorText.Position = UDim2.new(1, -95, 0, 0)
creatorText.BackgroundTransparency = 1
creatorText.Text = "by JADEN"
creatorText.TextColor3 = Color3.fromRGB(140, 140, 140)
creatorText.TextScaled = true
creatorText.Font = Enum.Font.Gotham
creatorText.Parent = titleBar

-- Close Button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 0, 35)
closeBtn.Position = UDim2.new(1, -40, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar
local closeCorner = Instance.new("UICorner", closeBtn)

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Draggable
local dragging = false
local dragInput
local dragStart
local startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

uis.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Resizable
local resizeHandle = Instance.new("TextButton")
resizeHandle.Size = UDim2.new(0, 25, 0, 25)
resizeHandle.Position = UDim2.new(1, -25, 1, -25)
resizeHandle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
resizeHandle.Text = "↘"
resizeHandle.TextColor3 = Color3.fromRGB(180, 180, 180)
resizeHandle.TextScaled = true
resizeHandle.Parent = mainFrame
local resizeCorner = Instance.new("UICorner", resizeHandle)

local resizing = false
resizeHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        resizing = true
    end
end)

resizeHandle.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        resizing = false
    end
end)

uis.InputChanged:Connect(function(input)
    if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
        local mousePos = Vector2.new(mouse.X, mouse.Y)
        local framePos = mainFrame.AbsolutePosition
        local newW = math.clamp(mousePos.X - framePos.X, 280, 650)
        local newH = math.clamp(mousePos.Y - framePos.Y, 380, 720)
        mainFrame.Size = UDim2.new(0, newW, 0, newH)
    end
end)

-- Scrolling Frame
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 1, -65)
scrollFrame.Position = UDim2.new(0, 10, 0, 55)
scrollFrame.BackgroundTransparency = 1
scrollFrame.ScrollBarThickness = 5
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 85, 85)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 500)
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 10)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

-- Variables
local flyEnabled = false
local flySpeed = 50
local infiniteJumpEnabled = false
local noclipEnabled = false
local speedEnabled = false
local walkSpeed = 50

local bodyVelocity
local flyConnection

-- Fly Function
local function toggleFly(state)
    flyEnabled = state
    if flyEnabled then
        local char = player.Character or player.CharacterAdded:Wait()
        local root = char:WaitForChild("HumanoidRootPart")
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVelocity.Velocity = Vector3.new(0,0,0)
        bodyVelocity.Parent = root

        flyConnection = runService.RenderStepped:Connect(function()
            if not flyEnabled then return end
            local cam = workspace.CurrentCamera
            local moveDir = Vector3.new(0,0,0)
            
            if uis:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
            if uis:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
            if uis:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
            if uis:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
            if uis:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0,1,0) end
            if uis:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0,1,0) end
            
            bodyVelocity.Velocity = moveDir.Unit * flySpeed
        end)
    else
        if bodyVelocity then bodyVelocity:Destroy() end
        if flyConnection then flyConnection:Disconnect() end
    end
end

-- Speed
local function toggleSpeed(state)
    speedEnabled = state
    local char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        if speedEnabled then
            char.Humanoid.WalkSpeed = walkSpeed
        else
            char.Humanoid.WalkSpeed = 16
        end
    end
end

-- Noclip
local noclipLoop
local function toggleNoclip(state)
    noclipEnabled = state
    if noclipEnabled then
        noclipLoop = runService.Stepped:Connect(function()
            pcall(function()
                for _, part in pairs(player.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end)
        end)
    else
        if noclipLoop then noclipLoop:Disconnect() end
    end
end

-- Infinite Jump
local function setupInfiniteJump()
    uis.JumpRequest:Connect(function()
        if infiniteJumpEnabled and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end

-- Korblox
local function applyKorblox()
    local char = player.Character
    if not char then return end
    for _, limb in pairs({"LeftLowerLeg", "RightLowerLeg"}) do
        local part = char:FindFirstChild(limb)
        if part then
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshId = "rbxassetid://902942093"
            mesh.TextureId = "rbxassetid://902942096"
            mesh.Parent = part
        end
    end
    print("Korblox Applied!")
end

-- Headless
local function applyHeadless()
    local char = player.Character
    if char and char:FindFirstChild("Head") then
        char.Head.Transparency = 1
        for _, v in pairs(char.Head:GetChildren()) do
            if v:IsA("Decal") or v:IsA("MeshPart") then v.Transparency = 1 end
        end
    end
end

-- Create Toggle
local function createToggle(name, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 55)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    frame.Parent = scrollFrame
    local fc = Instance.new("UICorner", frame)
    fc.CornerRadius = UDim.new(0, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.65, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.new(1,1,1)
    label.TextScaled = true
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.3, 0, 0.7, 0)
    btn.Position = UDim2.new(0.67, 0, 0.15, 0)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    btn.Text = default and "ON" or "OFF"
    btn.TextColor3 = default and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 60, 60)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = frame
    local bc = Instance.new("UICorner", btn)

    local enabled = default
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        if enabled then
            btn.Text = "ON"
            btn.TextColor3 = Color3.fromRGB(0, 255, 100)
            btn.BackgroundColor3 = Color3.fromRGB(40, 80, 40)
        else
            btn.Text = "OFF"
            btn.TextColor3 = Color3.fromRGB(255, 60, 60)
            btn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        end
        callback(enabled)
    end)
end

-- Create Button
local function createButton(name, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 55)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.Text = name
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamSemibold
    btn.Parent = scrollFrame
    local c = Instance.new("UICorner", btn)
    btn.MouseButton1Click:Connect(callback)
end

-- Toggles & Buttons
createToggle("Fly", false, toggleFly)
createToggle("Infinite Jump", false, function(s) infiniteJumpEnabled = s end)
createToggle("Noclip", false, toggleNoclip)
createToggle("Speed", false, toggleSpeed)

createButton("Apply Korblox", applyKorblox)
createButton("Apply Headless", applyHeadless)

-- Speed Slider (Simple)
local speedFrame = Instance.new("Frame")
speedFrame.Size = UDim2.new(1, 0, 0, 70)
speedFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
speedFrame.Parent = scrollFrame
local sc = Instance.new("UICorner", speedFrame)

local speedLabel = Instance.new("TextLabel")
speedLabel.Text = "Speed: 50"
speedLabel.Size = UDim2.new(1, 0, 0.5, 0)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.TextScaled = true
speedLabel.Parent = speedFrame

local speedSlider = Instance.new("TextBox")
speedSlider.Size = UDim2.new(0.9, 0, 0.4, 0)
speedSlider.Position = UDim2.new(0.05, 0, 0.55, 0)
speedSlider.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
speedSlider.Text = "50"
speedSlider.TextColor3 = Color3.new(1,1,1)
speedSlider.TextScaled = true
speedSlider.Parent = speedFrame
local slc = Instance.new("UICorner", speedSlider)

speedSlider.FocusLost:Connect(function()
    local val = tonumber(speedSlider.Text)
    if val then
        walkSpeed = math.clamp(val, 16, 500)
        flySpeed = math.clamp(val, 16, 500)
        speedLabel.Text = "Speed: " .. walkSpeed
        if speedEnabled and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = walkSpeed
        end
    end
end)

setupInfiniteJump()

print("JADENHUB loaded successfully!")
