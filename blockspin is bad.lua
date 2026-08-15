-- نظام متكامل مع Aim Assist (يعمل بطرق متعددة)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- متغيرات التحكم
local espEnabled = true
local aimAssistEnabled = true
local aimAssistMode = "Auto" -- "Auto" أو "Manual" أو "TriggerBot"

-- =================== إنشاء القائمة الرئيسية ===================
local function createMainGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ESPGUI"
    screenGui.Parent = player.PlayerGui

    -- زر الترس
    local toggleButton = Instance.new("ImageButton")
    toggleButton.Size = UDim2.new(0, 50, 0, 50)
    toggleButton.Position = UDim2.new(0, 10, 0, 10)
    toggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    toggleButton.BorderSizePixel = 0
    toggleButton.Image = "rbxassetid://4483345998"
    toggleButton.Parent = screenGui

    -- الإطار الرئيسي
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 300, 0, 450)
    mainFrame.Position = UDim2.new(0, 70, 0, 10)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    mainFrame.BackgroundTransparency = 0.15
    mainFrame.BorderSizePixel = 0
    mainFrame.Visible = false
    mainFrame.Parent = screenGui

    -- عنوان
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "🎯 نظام الرادار + التصويب"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame

    -- زر ESP
    local espToggle = Instance.new("TextButton")
    espToggle.Name = "EspToggle"
    espToggle.Size = UDim2.new(0.8, 0, 0, 35)
    espToggle.Position = UDim2.new(0.1, 0, 0.12, 0)
    espToggle.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    espToggle.Text = "✅ الرادار: مفعل"
    espToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    espToggle.TextScaled = true
    espToggle.Font = Enum.Font.GothamBold
    espToggle.Parent = mainFrame

    -- زر Aim Assist
    local aimToggle = Instance.new("TextButton")
    aimToggle.Name = "AimToggle"
    aimToggle.Size = UDim2.new(0.8, 0, 0, 35)
    aimToggle.Position = UDim2.new(0.1, 0, 0.28, 0)
    aimToggle.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
    aimToggle.Text = "🎯 التصويب: مفعل"
    aimToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    aimToggle.TextScaled = true
    aimToggle.Font = Enum.Font.GothamBold
    aimToggle.Parent = mainFrame

    -- زر وضع التصويب
    local modeToggle = Instance.new("TextButton")
    modeToggle.Name = "ModeToggle"
    modeToggle.Size = UDim2.new(0.8, 0, 0, 35)
    modeToggle.Position = UDim2.new(0.1, 0, 0.44, 0)
    modeToggle.BackgroundColor3 = Color3.fromRGB(150, 100, 0)
    modeToggle.Text = "🔄 الوضع: تلقائي"
    modeToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeToggle.TextScaled = true
    modeToggle.Font = Enum.Font.GothamBold
    modeToggle.Parent = mainFrame

    -- زر إعادة تعيين
    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.new(0.8, 0, 0, 35)
    resetBtn.Position = UDim2.new(0.1, 0, 0.60, 0)
    resetBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    resetBtn.Text = "🔄 إعادة تعيين"
    resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    resetBtn.TextScaled = true
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.Parent = mainFrame

    -- زر إغلاق
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0.8, 0, 0, 35)
    closeBtn.Position = UDim2.new(0.1, 0, 0.76, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    closeBtn.Text = "❌ إغلاق"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = mainFrame

    -- ========== أحداث الأزرار ==========
    toggleButton.MouseButton1Click:Connect(function()
        mainFrame.Visible = not mainFrame.Visible
    end)

    espToggle.MouseButton1Click:Connect(function()
        espEnabled = not espEnabled
        espToggle.Text = espEnabled and "✅ الرادار: مفعل" or "❌ الرادار: معطل"
        espToggle.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(200, 0, 0)
        for _, billboard in ipairs(workspace:GetDescendants()) do
            if billboard:IsA("BillboardGui") and billboard.Name == "EnemyTag" then
                billboard.Enabled = espEnabled
            end
        end
    end)

    aimToggle.MouseButton1Click:Connect(function()
        aimAssistEnabled = not aimAssistEnabled
        aimToggle.Text = aimAssistEnabled and "🎯 التصويب: مفعل" or "🎯 التصويب: معطل"
        aimToggle.BackgroundColor3 = aimAssistEnabled and Color3.fromRGB(0, 150, 200) or Color3.fromRGB(200, 0, 0)
    end)

    modeToggle.MouseButton1Click:Connect(function()
        if aimAssistMode == "Auto" then
            aimAssistMode = "Manual"
            modeToggle.Text = "🔄 الوضع: يدوي (زر)"
        elseif aimAssistMode == "Manual" then
            aimAssistMode = "TriggerBot"
            modeToggle.Text = "🔄 الوضع: تشغيل تلقائي"
        else
            aimAssistMode = "Auto"
            modeToggle.Text = "🔄 الوضع: تلقائي"
        end
    end)

    resetBtn.MouseButton1Click:Connect(function()
        for _, billboard in ipairs(workspace:GetDescendants()) do
            if billboard:IsA("BillboardGui") and billboard.Name == "EnemyTag" then
                billboard:Destroy()
            end
        end
        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= player then
                createTag(target)
            end
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        mainFrame.Visible = false
    end)

    return screenGui, espToggle, aimToggle, modeToggle
end

-- =================== نظام ESP ===================
function createTag(targetPlayer)
    if targetPlayer == player or not espEnabled then return end
    
    local character = targetPlayer.Character
    if not character then return end
    
    local head = character:FindFirstChild("Head")
    if not head or head:FindFirstChild("EnemyTag") then return end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "EnemyTag"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 220, 0, 70)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = espEnabled
    billboard.Parent = head
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.6
    frame.BorderSizePixel = 0
    frame.Parent = billboard
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.35, 0)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Text = targetPlayer.Name
    nameLabel.Parent = frame
    
    local weaponLabel = Instance.new("TextLabel")
    weaponLabel.Size = UDim2.new(1, 0, 0.35, 0)
    weaponLabel.Position = UDim2.new(0, 0, 0.35, 0)
    weaponLabel.BackgroundTransparency = 1
    weaponLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
    weaponLabel.TextScaled = true
    weaponLabel.Font = Enum.Font.GothamBold
    weaponLabel.Text = "--- | 0m"
    weaponLabel.Parent = frame
    
    local ammoLabel = Instance.new("TextLabel")
    ammoLabel.Size = UDim2.new(1, 0, 0.3, 0)
    ammoLabel.Position = UDim2.new(0, 0, 0.7, 0)
    ammoLabel.BackgroundTransparency = 1
    ammoLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
    ammoLabel.TextScaled = true
    ammoLabel.Font = Enum.Font.GothamBold
    ammoLabel.Text = "0/0"
    ammoLabel.Parent = frame
    
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not character or not character.Parent or not espEnabled then
            billboard.Enabled = espEnabled
            if not character or not character.Parent then
                billboard:Destroy()
                connection:Disconnect()
                return
            end
            return
        end
        
        local root = character:FindFirstChild("HumanoidRootPart")
        local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        
        if root and myRoot then
            local dist = math.floor((root.Position - myRoot.Position).Magnitude)
            local tool = character:FindFirstChildOfClass("Tool")
            local weaponName = tool and tool.Name or "بدون سلاح"
            weaponLabel.Text = weaponName .. " | " .. dist .. "m"
            
            local ammo = tool and tool:FindFirstChild("Ammo")
            if ammo then
                local current = ammo:GetAttribute("CurrentAmmo") or 0
                local max = ammo:GetAttribute("MaxAmmo") or 0
                ammoLabel.Text = current .. "/" .. max
            else
                ammoLabel.Text = "∞/∞"
            end
        end
    end)
    
    targetPlayer.AncestryChanged:Connect(function()
        if not targetPlayer.Parent then
            billboard:Destroy()
            if connection then connection:Disconnect() end
        end
    end)
end

-- =================== نظام Aim Assist (المطور) ===================
local function findClosestEnemy(maxAngle, maxRange)
    local character = player.Character
    if not character then return nil end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    
    local camera = workspace.CurrentCamera
    local lookDirection = camera.CFrame.LookVector
    
    local closest = nil
    local closestAngle = maxAngle
    local closestDistance = maxRange
    
    for _, enemy in ipairs(Players:GetPlayers()) do
        if enemy ~= player then
            local enemyChar = enemy.Character
            if enemyChar then
                local enemyRoot = enemyChar:FindFirstChild("HumanoidRootPart")
                if enemyRoot then
                    local direction = (enemyRoot.Position - root.Position).Unit
                    local angle = math.deg(math.acos(lookDirection:Dot(direction)))
                    local distance = (enemyRoot.Position - root.Position).Magnitude
                    
                    if angle <= maxAngle and distance <= maxRange then
                        if angle < closestAngle then
                            closestAngle = angle
                            closestDistance = distance
                            closest = enemyRoot
                        end
                    end
                end
            end
        end
    end
    return closest
end

-- دالة إطلاق الطلقة (قابلة للتخصيص)
local function fireBullet(target)
    if not target then return end
    
    local character = player.Character
    if not character then return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    -- إنشاء طلقة
    local bullet = Instance.new("Part")
    bullet.Size = Vector3.new(0.5, 0.5, 2)
    bullet.BrickColor = BrickColor.new("Bright red")
    bullet.CFrame = root.CFrame * CFrame.new(0, 0, -3)
    bullet.CanCollide = false
    bullet.Parent = workspace
    
    -- توجيه الطلقة
    local direction = (target.Position - bullet.Position).Unit
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(1, 1, 1) * 100000
    bodyVelocity.Velocity = direction * 200
    bodyVelocity.Parent = bullet
    
    -- تأثير الاصطدام
    local debounce = false
    bullet.Touched:Connect(function(hit)
        if debounce then return end
        debounce = true
        
        if hit:IsDescendantOf(target.Parent) then
            local humanoid = target.Parent:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.Health = humanoid.Health - 20
                bullet:Destroy()
            end
        end
    end)
    
    game:GetService("Debris"):AddItem(bullet, 3)
end

-- =================== طرق تشغيل Aim Assist ===================

-- الطريقة 1: تلقائي (Auto) - يضرب تلقائياً عند وجود هدف
local autoFireConnection
local function startAutoFire()
    if autoFireConnection then autoFireConnection:Disconnect() end
    autoFireConnection = RunService.Heartbeat:Connect(function()
        if not aimAssistEnabled or aimAssistMode ~= "Auto" then return end
        local target = findClosestEnemy(30, 150)
        if target then
            fireBullet(target)
        end
    end)
end

-- الطريقة 2: يدوي (Manual) - يضرب عند الضغط على زر
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not aimAssistEnabled then return end
    
    if aimAssistMode == "Manual" then
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local target = findClosestEnemy(30, 150)
            if target then
                fireBullet(target)
            end
        end
    end
end)

-- الطريقة 3: TriggerBot - يضرب تلقائياً عند وجود هدف في منطقة التصويب
local triggerBotConnection
local function startTriggerBot()
    if triggerBotConnection then triggerBotConnection:Disconnect() end
    triggerBotConnection = RunService.Heartbeat:Connect(function()
        if not aimAssistEnabled or aimAssistMode ~= "TriggerBot" then return end
        local target = findClosestEnemy(15, 200) -- زاوية أصغر للدقة
        if target then
            fireBullet(target)
        end
    end)
end

-- =================== تشغيل النظام ===================
local gui, espToggle, aimToggle, modeToggle = createMainGUI()

-- مراقبة اللاعبين
Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function()
        task.wait(0.5)
        createTag(target)
    end)
end)

for _, target in ipairs(Players:GetPlayers()) do
    if target ~= player then
        task.wait(0.1)
        createTag(target)
    end
end

-- بدء أوضاع Aim Assist
startAutoFire()
startTriggerBot()

-- اختصار Ctrl + E للقائمة
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.E and input.UserInputType == Enum.UserInputType.Keyboard then
        local mainFrame = gui:FindFirstChild("MainFrame")
        if mainFrame then
            mainFrame.Visible = not mainFrame.Visible
        end
    end
end)

-- =================== رسالة تأكيد في Output ===================
print("✅ نظام الرادار + Aim Assist يعمل بنجاح!")
print("📌 الأوضاع: تلقائي | يدوي (زر الفأرة) | تشغيل تلقائي")
print("📌 استخدم Ctrl + E لفتح القائمة")
