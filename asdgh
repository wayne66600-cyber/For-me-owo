--[[
    TSB 移動端研究範例
    功能：選人、無敵、自動追蹤、秒殺
    專為手機 / 平板操作設計
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ====================== 設定 ======================
local Settings = {
    GodMode = false,
    AutoTrack = false,
    InstantKill = false,
    Speed = false,
    ESP = false,
    Noclip = false,
    Fly = false,
    ZeroDelay = true,
    
    WalkSpeed = 38,
    FlySpeed = 55,
    TrackRange = 150,
    TrackSmooth = 0.2,
}

local connections = {}
local espObjects = {}
local CurrentTarget = nil

-- ====================== 工具函式 ======================
local function getCharacter()
    local char = LocalPlayer.Character
    if not char then return nil end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if humanoid and root then
        return char, humanoid, root
    end
    return nil
end

local function clearConnection(name)
    if connections[name] then
        connections[name]:Disconnect()
        connections[name] = nil
    end
end

local function getPlayerList()
    local list = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player \~= LocalPlayer then
            table.insert(list, player)
        end
    end
    return list
end

local function selectNextTarget()
    local list = getPlayerList()
    if #list == 0 then
        CurrentTarget = nil
        updateTargetLabel()
        return
    end
    if not CurrentTarget then
        CurrentTarget = list[1]
    else
        local idx = table.find(list, CurrentTarget) or 0
        CurrentTarget = list[(idx % #list) + 1]
    end
    updateTargetLabel()
end

local function selectPrevTarget()
    local list = getPlayerList()
    if #list == 0 then
        CurrentTarget = nil
        updateTargetLabel()
        return
    end
    if not CurrentTarget then
        CurrentTarget = list[#list]
    else
        local idx = table.find(list, CurrentTarget) or 1
        CurrentTarget = list[((idx - 2) % #list) + 1]
    end
    updateTargetLabel()
end

local function clearTarget()
    CurrentTarget = nil
    updateTargetLabel()
end

local function getTrackRoot()
    if CurrentTarget and CurrentTarget.Character then
        local eRoot = CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
        local eHum = CurrentTarget.Character:FindFirstChildOfClass("Humanoid")
        if eRoot and eHum and eHum.Health > 0 then
            return eRoot, CurrentTarget
        end
    end
    
    local _, _, root = getCharacter()
    if not root then return nil end
    
    local bestRoot, bestPlayer, bestDist = nil, nil, Settings.TrackRange
    for _, player in pairs(Players:GetPlayers()) do
        if player \~= LocalPlayer and player.Character then
            local eRoot = player.Character:FindFirstChild("HumanoidRootPart")
            local eHum = player.Character:FindFirstChildOfClass("Humanoid")
            if eRoot and eHum and eHum.Health > 0 then
                local dist = (root.Position - eRoot.Position).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    bestRoot = eRoot
                    bestPlayer = player
                end
            end
        end
    end
    return bestRoot, bestPlayer
end

-- ====================== 功能 ======================
local function toggleGodMode(state)
    Settings.GodMode = state
    clearConnection("GodMode")
    if state then
        connections.GodMode = RunService.Heartbeat:Connect(function()
            local char, humanoid, root = getCharacter()
            if not char then return end
            if humanoid.Health < humanoid.MaxHealth then
                humanoid.Health = humanoid.MaxHealth
            end
            local st = humanoid:GetState()
            if st == Enum.HumanoidStateType.Physics
                or st == Enum.HumanoidStateType.Ragdoll
                or st == Enum.HumanoidStateType.FallingDown then
                humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
            local vel = root.AssemblyLinearVelocity
            if vel.Magnitude > 25 then
                root.AssemblyLinearVelocity = vel.Unit * 25
            end
        end)
    end
    updateButtonStates()
end

local function toggleAutoTrack(state)
    Settings.AutoTrack = state
    clearConnection("AutoTrack")
    if state then
        connections.AutoTrack = RunService.RenderStepped:Connect(function()
            local targetRoot = getTrackRoot()
            if not targetRoot then return end
            local cam = workspace.CurrentCamera
            local currentCF = cam.CFrame
            local lookPos = targetRoot.Position + Vector3.new(0, 1.4, 0)
            if Settings.ZeroDelay then
                cam.CFrame = CFrame.lookAt(currentCF.Position, lookPos)
            else
                cam.CFrame = currentCF:Lerp(CFrame.lookAt(currentCF.Position, lookPos), Settings.TrackSmooth)
            end
        end)
    end
    updateButtonStates()
end

local function toggleInstantKill(state)
    Settings.InstantKill = state
    clearConnection("InstantKill")
    if state then
        connections.InstantKill = RunService.Heartbeat:Connect(function()
            local targetRoot, targetPlayer = getTrackRoot()
            if not targetRoot or not targetPlayer then return end
            local eChar = targetPlayer.Character
            local eHum = eChar and eChar:FindFirstChildOfClass("Humanoid")
            if eHum and eHum.Health > 0 then
                -- 實際秒殺請換成正確的 Remote
                eHum.Health = 0
            end
        end)
    end
    updateButtonStates()
end

local function toggleSpeed(state)
    Settings.Speed = state
    clearConnection("Speed")
    if state then
        connections.Speed = RunService.Heartbeat:Connect(function()
            local _, hum = getCharacter()
            if hum then hum.WalkSpeed = Settings.WalkSpeed end
        end)
    else
        local _, hum = getCharacter()
        if hum then hum.WalkSpeed = 16 end
    end
    updateButtonStates()
end

local function toggleESP(state)
    Settings.ESP = state
    clearConnection("ESP")
    for _, obj in pairs(espObjects) do
        if obj and obj.Parent then obj:Destroy() end
    end
    table.clear(espObjects)
    if state then
        connections.ESP = RunService.Heartbeat:Connect(function()
            for _, player in pairs(Players:GetPlayers()) do
                if player \~= LocalPlayer and player.Character and not espObjects[player] then
                    local hl = Instance.new("Highlight")
                    hl.FillColor = Color3.fromRGB(255, 40, 40)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.5
                    hl.Parent = player.Character
                    espObjects[player] = hl
                end
            end
        end)
    end
    updateButtonStates()
end

local function toggleNoclip(state)
    Settings.Noclip = state
    clearConnection("Noclip")
    if state then
        connections.Noclip = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if not char then return end
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)
    end
    updateButtonStates()
end

local function toggleFly(state)
    Settings.Fly = state
    clearConnection("Fly")
    if state then
        local bg = Instance.new("BodyGyro")
        local bv = Instance.new("BodyVelocity")
        connections.Fly = RunService.RenderStepped:Connect(function()
            local char, hum, root = getCharacter()
            if not char then return end
            if not bg.Parent then
                bg.P = 9e4
                bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                bg.Parent = root
            end
            if not bv.Parent then
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Parent = root
            end
            bg.CFrame = Camera.CFrame
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                bv.Velocity = (Camera.CFrame.LookVector * moveDir.Magnitude + Vector3.new(0, moveDir.Y, 0)) * Settings.FlySpeed
            else
                bv.Velocity = Vector3.zero
            end
            hum.PlatformStand = true
        end)
    else
        local _, hum, root = getCharacter()
        if root then
            for _, v in pairs(root:GetChildren()) do
                if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then v:Destroy() end
            end
        end
        if hum then hum.PlatformStand = false end
    end
    updateButtonStates()
end

local function disableAll()
    toggleGodMode(false)
    toggleAutoTrack(false)
    toggleInstantKill(false)
    toggleSpeed(false)
    toggleESP(false)
    toggleNoclip(false)
    toggleFly(false)
    clearTarget()
    for _, conn in pairs(connections) do
        if conn then conn:Disconnect() end
    end
    table.clear(connections)
end

-- ====================== 移動端 GUI ======================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TSB_MobileHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 280, 0, 460)
MainFrame.Position = UDim2.new(0, 20, 0.5, -230)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
Title.Text = "TSB Mobile"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = Title

local TargetLabel = Instance.new("TextLabel")
TargetLabel.Name = "TargetLabel"
TargetLabel.Size = UDim2.new(1, -20, 0, 28)
TargetLabel.Position = UDim2.new(0, 10, 0, 48)
TargetLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
TargetLabel.Text = "目標：無"
TargetLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
TargetLabel.TextSize = 14
TargetLabel.Font = Enum.Font.Gotham
TargetLabel.Parent = MainFrame

function updateTargetLabel()
    if TargetLabel then
        TargetLabel.Text = "目標：" .. (CurrentTarget and CurrentTarget.Name or "無（自動）")
    end
end

local function createButton(text, posY, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 36)
    btn.Position = UDim2.new(0, 10, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 15
    btn.Font = Enum.Font.Gotham
    btn.Parent = MainFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local buttons = {}

function updateButtonStates()
    local function setColor(btn, isOn)
        if btn then
            btn.BackgroundColor3 = isOn and Color3.fromRGB(0, 170, 80) or Color3.fromRGB(50, 50, 65)
        end
    end
    setColor(buttons.GodMode, Settings.GodMode)
    setColor(buttons.AutoTrack, Settings.AutoTrack)
    setColor(buttons.InstantKill, Settings.InstantKill)
    setColor(buttons.Speed, Settings.Speed)
    setColor(buttons.ESP, Settings.ESP)
    setColor(buttons.Noclip, Settings.Noclip)
    setColor(buttons.Fly, Settings.Fly)
end

buttons.GodMode = createButton("無敵 (不掉血+抗Stun)", 85, function()
    toggleGodMode(not Settings.GodMode)
end)

buttons.AutoTrack = createButton("自動追蹤", 125, function()
    toggleAutoTrack(not Settings.AutoTrack)
end)

buttons.InstantKill = createButton("秒殺 (Instant Kill)", 165, function()
    toggleInstantKill(not Settings.InstantKill)
end)

createButton("← 上一個目標", 205, function()
    selectPrevTarget()
end)

createButton("下一個目標 →", 245, function()
    selectNextTarget()
end)

createButton("取消選定目標", 285, function()
    clearTarget()
end)

buttons.Speed = createButton("加速", 325, function()
    toggleSpeed(not Settings.Speed)
end)

buttons.ESP = createButton("ESP 透視", 365, function()
    toggleESP(not Settings.ESP)
end)

local CloseBtn = createButton("關閉全部功能", 405, function()
    disableAll()
    updateButtonStates()
end)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)

-- ====================== 角色重生處理 ======================
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.5)
    if Settings.GodMode then toggleGodMode(true) end
    if Settings.AutoTrack then toggleAutoTrack(true) end
    if Settings.InstantKill then toggleInstantKill(true) end
    if Settings.Speed then toggleSpeed(true) end
    if Settings.ESP then toggleESP(true) end
    if Settings.Noclip then toggleNoclip(true) end
    if Settings.Fly then toggleFly(true) end
end)

print("TSB 移動端研究腳本已載入")
print("使用螢幕上的按鈕操作")
