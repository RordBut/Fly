-- RORD | Stealth Fly (телефонная версия)
local player = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- НАСТРОЙКИ
local FLY_SPEED = 50
local MAX_SPEED = 200
local MIN_SPEED = 10

-- Состояние
local flying = false
local speed = FLY_SPEED
local bodyVelocity = nil
local bodyGyro = nil
local flyPart = nil
local noclipEnabled = true

-- Виртуальные оси для телефона
local moveX = 0
local moveY = 0
local moveZ = 0

-- Функция создания невидимой части
local function createFlyPart()
    if flyPart then flyPart:Destroy() end
    
    flyPart = Instance.new("Part")
    flyPart.Name = "RORD_FlyPart"
    flyPart.Size = Vector3.new(1, 1, 1)
    flyPart.Transparency = 1
    flyPart.Anchored = false
    flyPart.CanCollide = false
    flyPart.Parent = workspace
    
    local char = player.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            flyPart.CFrame = hrp.CFrame
        end
    end
    
    return flyPart
end

-- Включение полёта
local function startFly()
    if flying then return end
    
    local char = player.Character
    if not char then return end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    flyPart = createFlyPart()
    
    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = flyPart
    
    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bodyGyro.P = 10000
    bodyGyro.CFrame = hrp.CFrame
    bodyGyro.Parent = flyPart
    
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = true
    end
    
    if noclipEnabled then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
    
    flying = true
    print("✈️ Флай ВКЛЮЧЁН (скорость: " .. speed .. ")")
end

-- Выключение полёта
local function stopFly()
    if not flying then return end
    
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.PlatformStand = false
        end
        
        if noclipEnabled then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
    
    if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
    if flyPart then flyPart:Destroy(); flyPart = nil end
    
    flying = false
    print("✈️ Флай ВЫКЛЮЧЁН")
end

-- Обновление полёта
local function updateFly()
    if not flying or not flyPart then return end
    
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    flyPart.CFrame = hrp.CFrame
    
    local moveVector = Vector3.zero
    local camera = workspace.CurrentCamera
    if not camera then return end
    
    local forward = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector
    local up = camera.CFrame.UpVector
    
    moveVector = (right * moveX + up * moveY + forward * -moveZ).Unit * speed
    
    if moveVector.Magnitude > 0 then
        bodyVelocity.Velocity = moveVector
    else
        bodyVelocity.Velocity = Vector3.zero
    end
end

RunService.RenderStepped:Connect(function()
    if flying then
        updateFly()
    end
end)

-- UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RORD_Fly"
screenGui.Parent = player.PlayerGui

-- Главная панель
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 150, 0, 180)
frame.Position = UDim2.new(0.85, -75, 0.05, 0)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.2
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(255, 107, 0)
frame.Parent = screenGui

-- Перетаскивание
local dragging = false
local dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)
frame.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
frame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Кнопка включения
local btnToggle = Instance.new("TextButton")
btnToggle.Size = UDim2.new(0, 80, 0, 35)
btnToggle.Position = UDim2.new(0.5, -40, 0, 5)
btnToggle.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
btnToggle.Text = "✈️ Вкл"
btnToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
btnToggle.TextScaled = true
btnToggle.Font = Enum.Font.GothamBold
btnToggle.Parent = frame
btnToggle.MouseButton1Click:Connect(function()
    if flying then
        stopFly()
        btnToggle.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        btnToggle.Text = "✈️ Вкл"
    else
        startFly()
        btnToggle.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        btnToggle.Text = "✈️ Летим"
    end
end)

-- Скорость
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, 0, 0, 25)
speedLabel.Position = UDim2.new(0, 0, 0, 45)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Скорость: " .. speed
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.Gotham
speedLabel.Parent = frame

-- Кнопка "+"
local btnPlus = Instance.new("TextButton")
btnPlus.Size = UDim2.new(0, 35, 0, 30)
btnPlus.Position = UDim2.new(0.5, 5, 0, 75)
btnPlus.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
btnPlus.Text = "+"
btnPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
btnPlus.TextScaled = true
btnPlus.Font = Enum.Font.GothamBold
btnPlus.Parent = frame
btnPlus.MouseButton1Click:Connect(function()
    speed = math.min(speed + 5, MAX_SPEED)
    speedLabel.Text = "Скорость: " .. speed
end)

-- Кнопка "-"
local btnMinus = Instance.new("TextButton")
btnMinus.Size = UDim2.new(0, 35, 0, 30)
btnMinus.Position = UDim2.new(0.5, -40, 0, 75)
btnMinus.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
btnMinus.Text = "−"
btnMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
btnMinus.TextScaled = true
btnMinus.Font = Enum.Font.GothamBold
btnMinus.Parent = frame
btnMinus.MouseButton1Click:Connect(function()
    speed = math.max(speed - 5, MIN_SPEED)
    speedLabel.Text = "Скорость: " .. speed
end)

-- Джойстик (крестовина)
local function createJoystickButton(text, x, y, xDir, yDir, zDir)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 45, 0, 45)
    btn.Position = UDim2.new(x, y, 0, 115)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = frame
    
    btn.MouseButton1Down:Connect(function()
        moveX = moveX + xDir
        moveY = moveY + yDir
        moveZ = moveZ + zDir
    end)
    
    btn.MouseButton1Up:Connect(function()
        moveX = moveX - xDir
        moveY = moveY - yDir
        moveZ = moveZ - zDir
    end)
    
    -- Для телефона
    btn.TouchBegan:Connect(function()
        moveX = moveX + xDir
        moveY = moveY + yDir
        moveZ = moveZ + zDir
    end)
    
    btn.TouchEnded:Connect(function()
        moveX = moveX - xDir
        moveY = moveY - yDir
        moveZ = moveZ - zDir
    end)
end

-- Крестовина
createJoystickButton("⬆", 0.5, -25, 0, 0, -1)   -- Вперёд (W)
createJoystickButton("⬇", 0.5, 25, 0, 0, 1)     -- Назад (S)
createJoystickButton("⬅", 0.5, -75, -1, 0, 0)   -- Влево (A)
createJoystickButton("➡", 0.5, 25, 1, 0, 0)     -- Вправо (D)
createJoystickButton("⬆", 0.85, -40, 0, 1, 0)   -- Вверх (Space)
createJoystickButton("⬇", 0.15, -40, 0, -1, 0)  -- Вниз (Shift)

-- Подсказка
local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, 0, 0, 20)
hint.Position = UDim2.new(0, 0, 0, 165)
hint.BackgroundTransparency = 1
hint.Text = "Нажми и держи"
hint.TextColor3 = Color3.fromRGB(150, 150, 150)
hint.TextScaled = true
hint.Font = Enum.Font.Gotham
hint.Parent = frame

print("✈️ Stealth Fly (телефон) загружен!")
print("🔄 Нажми 'Вкл' чтобы лететь")
print("➕ − скорость")
print("🖱️ Крестовина — движение")
