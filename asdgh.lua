--[[
    TSB 強化對策版（研究用）
    設計目標：壓制使用基礎無敵 + 自動追蹤 + 秒殺 的腳本
    移動端 GUI
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Settings = {
    AntiGod = false,          -- 針對無敵玩家持續施壓
    AggressiveTrack = false,  -- 更激進的追蹤
    CombatAssist = false,     -- 自動戰鬥輔助
    DesyncMove = false,       -- 晃動 / 反鎖定移動
    Speed = false,
    ESP = false,
    Noclip = false,
    
    WalkSpeed = 42,
    TrackRange = 180,
    CombatRange = 22,
}

local connections = {}
local espObjects = {}
local CurrentTarget = nil

-- ====================== 工具 ======================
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

-- 優先選擇「可能在用無敵」的目標（血量長時間滿的）
local function getPriorityTarget()
    if CurrentTarget and CurrentTarget.Character then
        local eRoot = CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
        local eHum = CurrentTarget.Character:FindFirstChildOfClass("Humanoid")
        if eRoot and eHum and eHum.Health > 0 then
            return eRoot, CurrentTarget
        end
    end

    local _, _, root = getCharacter()
    if not root then return nil end

    local bestRoot, bestPlayer, bestScore = nil, nil, math.huge

    for _, player in pairs(Players:GetPlayers()) do
        if player \~= LocalPlayer and player.Character then
            local eRoot = player.Character:FindFirstChild("HumanoidRootPart")
            local eHum = player.Character:FindFirstChildOfClass("Humanoid")
            if eRoot and eHum and eHum.Health > 0 then
                local dist = (root.Position - eRoot.Position).Magnitude
                if dist <= Settings.TrackRange then
                    -- 血量越高 + 距離越近 → 分數越低（越優先）
                    local score = dist + (eHum.Health * 0.15)
                    if score < bestScore then
                        bestScore = score
                        bestRoot = eRoot
                        bestPlayer = player
                    end
                end
            end
        end
    end
    return bestRoot, bestPlayer
end

-- ====================== 功能 ======================

-- 1. 反無敵施壓（持續對目標輸出概念）
local function toggleAntiGod(state)
    Settings.AntiGod = state
    clearConnection("AntiGod")
    if state then
        connections.AntiGod = RunService.Heartbeat:Connect(function()
            local targetRoot, targetPlayer = getPriorityTarget()
            if not targetRoot or not targetPlayer then return end

            local eChar = targetPlayer.Character
            local eHum = eChar and eChar:FindFirstChildOfClass("Humanoid")
            if not eHum or eHum.Health <= 0 then return end

            -- 這裡放實際的攻擊 / 技能 Remote
            -- 概念：高頻率嘗試對目標造成傷害，逼出無敵破綻
            -- 範例（需替換成真實 Remote）：
            -- AttackRemote:FireServer(eChar)
        end)
    end
    updateButtonStates()
end

-- 2. 激進追蹤（更快、更貼）
local function toggleAggressiveTrack(state)
    Settings.AggressiveTrack = state
    clearConnection("AggressiveTrack")
    if state then
        connections.AggressiveTrack = RunService.RenderStepped:Connect(function()
            local targetRoot = getPriorityTarget()
            if not targetRoot then return end

            local cam = workspace.CurrentCamera
            local lookPos = targetRoot.Position + Vector3.new(0, 1.5, 0)
            -- 幾乎無平滑，直接鎖死
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, lookPos)
        end)
    end
    updateButtonStates()
end

-- 3. 戰鬥輔助（接近就持續嘗試攻擊）
local function toggleCombatAssist(state)
    Settings.CombatAssist = state
    clearConnection("CombatAssist")
    if state then
        connections.CombatAssist = RunService.Heartbeat:Connect(function()
            local char, _, root = getCharacter()
            if not char then return end

            local targetRoot, targetPlayer = getPriorityTarget()
            if not targetRoot then return end

            local dist = (root.Position - targetRoot.Position).Magnitude
            if dist <= Settings.CombatRange then
                -- 這裡放 M1 / 技能 Remote
                -- 概念：距離內就高頻率嘗試攻擊
            end
        end)
    end
    updateButtonStates()
end

-- 4. 反鎖定晃動（讓對方 Aim 不穩）
local function toggleDesyncMove(state)
    Settings.DesyncMove = state
    clearConnection("DesyncMove")
    if state then
        local direction = 1
        connections.DesyncMove = RunService.Heartbeat:Connect(function()
            local char, humanoid, root = getCharacter()
            if not char then return end

            -- 小幅度左右快速移動，干擾對方鎖定
            direction = direction * -1
            root.CFrame = root.CFrame * CFrame.new(direction * 1.8, 0, 0)
        end)
    end
    updateButtonStates()
end

-- 5. Speed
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

-- 6. ESP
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
                    hl.FillColor = Color3.fromRGB(0, 200, 255)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.45
                    hl.Parent = player.Character
                    espObjects[player] = hl
                end
            end
        end)
    end
    updateButtonStates()
end

-- 7. Noclip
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

local function disableAll()
    toggleAntiGod(false)
    toggleAggressiveTrack(false)
    toggleCombatAssist(false)
    toggleDesyncMove(false)
    toggleSpeed(false)
    toggleESP(false)
    toggleNoclip(false)
    clearTarget()
    for _, conn in pairs(connections) do
        if conn then conn:Disconnect() end
    end
    table.clear(connections)
end

-- ====================== GUI ======================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TSB_CounterHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 280, 0, 480)
MainFrame.Position = UDim2.new(0, 20, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(30, 80, 120)
Title.Text = "TSB Counter"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = Title

local TargetLabel = Instance.new("TextLabel")
TargetLabel.Size = UDim2.new(1, -20, 0, 28)
TargetLabel.Position = UDim2.new(0, 10, 0, 48)
TargetLabel.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
TargetLabel.Text = "目標：無"
TargetLabel.TextColor3 = Color3.fromRGB(100, 220, 255)
TargetLabel.TextSize = 14
TargetLabel.Font = Enum.Font.Gotham
TargetLabel.Parent = MainFrame

function updateTargetLabel()
    if TargetLabel then
        TargetLabel.Text = "目標：" .. (CurrentTarget and CurrentTarget.Name or "自動優先")
    end
end

local function createButton(text, posY, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 34)
    btn.Position = UDim2.new(0, 10, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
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
            btn.BackgroundColor3 = isOn and Color3.fromRGB(0, 140, 200) or Color3.fromRGB(45, 50, 65)
        end
    end
    setColor(buttons.AntiGod, Settings.AntiGod)
    setColor(buttons.AggressiveTrack, Settings.AggressiveTrack)
    setColor(buttons.CombatAssist, Settings.CombatAssist)
    setColor(buttons.DesyncMove, Settings.DesyncMove)
    setColor(buttons.Speed, Settings.Speed)
    setColor(buttons.ESP, Settings.ESP)
    setColor(buttons.Noclip, Settings.Noclip)
end

buttons.AntiGod = createButton("反無敵施壓", 85, function()
    toggleAntiGod(not Settings.AntiGod)
end)

buttons.AggressiveTrack = createButton("激進追蹤", 123, function()
    toggleAggressiveTrack(not Settings.AggressiveTrack)
end)

buttons.CombatAssist = createButton("戰鬥輔助", 161, function()
    toggleCombatAssist(not Settings.CombatAssist)
end)

buttons.DesyncMove = createButton("反鎖定晃動", 199, function()
    toggleDesyncMove(not Settings.DesyncMove)
end)

createButton("← 上一個目標", 237, selectPrevTarget)
createButton("下一個目標 →", 275, selectNextTarget)
createButton("取消選定", 313, clearTarget)

buttons.Speed = createButton("加速", 351, function()
    toggleSpeed(not Settings.Speed)
end)

buttons.ESP = createButton("ESP", 389, function()
    toggleESP(not Settings.ESP)
end)

buttons.Noclip = createButton("Noclip", 427, function()
    toggleNoclip(not Settings.Noclip)
end)

local CloseBtn = createButton("關閉全部", 465, function()
    disableAll()
    updateButtonStates()
end)
CloseBtn.BackgroundColor3 = Color3.fromRGB(160, 40, 40)

MainFrame.Size = UDim2.new(0, 280, 0, 510)

-- 重生處理
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.5)
    if Settings.AntiGod then toggleAntiGod(true) end
    if Settings.AggressiveTrack then toggleAggressiveTrack(true) end
    if Settings.CombatAssist then toggleCombatAssist(true) end
    if Settings.DesyncMove then toggleDesyncMove(true) end
    if Settings.Speed then toggleSpeed(true) end
    if Settings.ESP then toggleESP(true) end
    if Settings.Noclip then toggleNoclip(true) end
end)

print("TSB Counter 已載入")
