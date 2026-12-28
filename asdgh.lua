--[[
    TSB Counter 修正版
    移動端
]]

local success, err = pcall(function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer
    local Camera = workspace.CurrentCamera

    -- 等 PlayerGui 準備好
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)
    if not PlayerGui then
        warn("找不到 PlayerGui")
        return
    end

    -- 如果已經有舊的就先清掉
    if PlayerGui:FindFirstChild("TSB_CounterHub") then
        PlayerGui.TSB_CounterHub:Destroy()
    end

    local Settings = {
        AntiGod = false,
        AggressiveTrack = false,
        CombatAssist = false,
        DesyncMove = false,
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
    local buttons = {}
    local TargetLabel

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

    local function updateTargetLabel()
        if TargetLabel then
            TargetLabel.Text = "目標：" .. (CurrentTarget and CurrentTarget.Name or "自動優先")
        end
    end

    local function selectNextTarget()
        local list = getPlayerList()
        if #list == 0 then
            CurrentTarget = nil
        else
            if not CurrentTarget then
                CurrentTarget = list[1]
            else
                local idx = table.find(list, CurrentTarget) or 0
                CurrentTarget = list[(idx % #list) + 1]
            end
        end
        updateTargetLabel()
    end

    local function selectPrevTarget()
        local list = getPlayerList()
        if #list == 0 then
            CurrentTarget = nil
        else
            if not CurrentTarget then
                CurrentTarget = list[#list]
            else
                local idx = table.find(list, CurrentTarget) or 1
                CurrentTarget = list[((idx - 2) % #list) + 1]
            end
        end
        updateTargetLabel()
    end

    local function clearTarget()
        CurrentTarget = nil
        updateTargetLabel()
    end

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

    local function updateButtonStates()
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

    -- 功能
    local function toggleAntiGod(state)
        Settings.AntiGod = state
        clearConnection("AntiGod")
        if state then
            connections.AntiGod = RunService.Heartbeat:Connect(function()
                local targetRoot, targetPlayer = getPriorityTarget()
                if not targetRoot or not targetPlayer then return end
                -- 這裡之後可放攻擊 Remote
            end)
        end
        updateButtonStates()
    end

    local function toggleAggressiveTrack(state)
        Settings.AggressiveTrack = state
        clearConnection("AggressiveTrack")
        if state then
            connections.AggressiveTrack = RunService.RenderStepped:Connect(function()
                local targetRoot = getPriorityTarget()
                if not targetRoot then return end
                local cam = workspace.CurrentCamera
                local lookPos = targetRoot.Position + Vector3.new(0, 1.5, 0)
                cam.CFrame = CFrame.lookAt(cam.CFrame.Position, lookPos)
            end)
        end
        updateButtonStates()
    end

    local function toggleCombatAssist(state)
        Settings.CombatAssist = state
        clearConnection("CombatAssist")
        if state then
            connections.CombatAssist = RunService.Heartbeat:Connect(function()
                local char, _, root = getCharacter()
                if not char then return end
                local targetRoot = getPriorityTarget()
                if not targetRoot then return end
                local dist = (root.Position - targetRoot.Position).Magnitude
                if dist <= Settings.CombatRange then
                    -- 這裡之後可放攻擊 Remote
                end
            end)
        end
        updateButtonStates()
    end

    local function toggleDesyncMove(state)
        Settings.DesyncMove = state
        clearConnection("DesyncMove")
        if state then
            local direction = 1
            connections.DesyncMove = RunService.Heartbeat:Connect(function()
                local char, _, root = getCharacter()
                if not char then return end
                direction = direction * -1
                root.CFrame = root.CFrame * CFrame.new(direction * 1.5, 0, 0)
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

    -- ====================== 建立 GUI ======================
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "TSB_CounterHub"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = PlayerGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 260, 0, 480)
    MainFrame.Position = UDim2.new(0, 15, 0.5, -240)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = MainFrame

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 38)
    Title.BackgroundColor3 = Color3.fromRGB(30, 90, 140)
    Title.Text = "TSB Counter"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 17
    Title.Font = Enum.Font.GothamBold
    Title.Parent = MainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = Title

    TargetLabel = Instance.new("TextLabel")
    TargetLabel.Size = UDim2.new(1, -16, 0, 26)
    TargetLabel.Position = UDim2.new(0, 8, 0, 44)
    TargetLabel.BackgroundColor3 = Color3.fromRGB(35, 40, 50)
    TargetLabel.Text = "目標：自動優先"
    TargetLabel.TextColor3 = Color3.fromRGB(100, 220, 255)
    TargetLabel.TextSize = 13
    TargetLabel.Font = Enum.Font.Gotham
    TargetLabel.Parent = MainFrame

    local function createButton(text, y, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -16, 0, 32)
        btn.Position = UDim2.new(0, 8, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 14
        btn.Font = Enum.Font.Gotham
        btn.Parent = MainFrame

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 7)
        c.Parent = btn

        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    buttons.AntiGod = createButton("反無敵施壓", 78, function()
        toggleAntiGod(not Settings.AntiGod)
    end)
    buttons.AggressiveTrack = createButton("激進追蹤", 114, function()
        toggleAggressiveTrack(not Settings.AggressiveTrack)
    end)
    buttons.CombatAssist = createButton("戰鬥輔助", 150, function()
        toggleCombatAssist(not Settings.CombatAssist)
    end)
    buttons.DesyncMove = createButton("反鎖定晃動", 186, function()
        toggleDesyncMove(not Settings.DesyncMove)
    end)

    createButton("← 上一個目標", 222, selectPrevTarget)
    createButton("下一個目標 →", 258, selectNextTarget)
    createButton("取消選定", 294, clearTarget)

    buttons.Speed = createButton("加速", 330, function()
        toggleSpeed(not Settings.Speed)
    end)
    buttons.ESP = createButton("ESP", 366, function()
        toggleESP(not Settings.ESP)
    end)
    buttons.Noclip = createButton("Noclip", 402, function()
        toggleNoclip(not Settings.Noclip)
    end)

    local closeBtn = createButton("關閉全部", 438, function()
        disableAll()
        updateButtonStates()
    end)
    closeBtn.BackgroundColor3 = Color3.fromRGB(160, 40, 40)

    -- 重生時重新套用
    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(1.2)
        if Settings.AntiGod then toggleAntiGod(true) end
        if Settings.AggressiveTrack then toggleAggressiveTrack(true) end
        if Settings.CombatAssist then toggleCombatAssist(true) end
        if Settings.DesyncMove then toggleDesyncMove(true) end
        if Settings.Speed then toggleSpeed(true) end
        if Settings.ESP then toggleESP(true) end
        if Settings.Noclip then toggleNoclip(true) end
    end)

    print("✅ TSB Counter 已成功載入")
end)

if not success then
    warn("❌ 腳本發生錯誤：", err)
end
