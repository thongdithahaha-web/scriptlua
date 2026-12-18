-- =====================================================================
-- LKIMLAMDEV SUPER VIP V6 (Anti-Cheat Bypass + Full ESP + TP + Saved Pos)
-- Tương thích: Delta / Xeno / Fluxus / Mobile & PC
-- =====================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local LP = Players.LocalPlayer
local Cam = WS.CurrentCamera

-- ================= DỌN DẸP LẦN CHẠY TRƯỚC =================
if getgenv().LK_V6_CONNS then
    for _, c in ipairs(getgenv().LK_V6_CONNS) do
        pcall(function() c:Disconnect() end)
    end
end
getgenv().LK_V6_CONNS = {}

for _, container in ipairs({CoreGui, LP:FindFirstChild("PlayerGui")}) do
    if container then
        local old = container:FindFirstChild("LK_V6_GUI")
        if old then old:Destroy() end
    end
end
-- Xóa ESP cũ còn sót
if getgenv().LK_V6_ESP then
    for _, gui in pairs(getgenv().LK_V6_ESP) do
        pcall(function() gui:Destroy() end)
    end
end
getgenv().LK_V6_ESP = {}

-- ================= CẤU HÌNH =================
getgenv().LK_V6_CFG = getgenv().LK_V6_CFG or {
    -- Movement
    SpeedEnabled = false, SpeedVal = 100, FakeSpeed = 16,
    InfJump = false,
    Noclip = false,
    Fly = false, FlySpeed = 65,
    -- ESP
    ESP_Enabled = false,
    ESP_Name = true, ESP_Distance = true, ESP_Health = true,
    ESP_BoxLine = true, ESP_Highlight = true, ESP_Teammate = false,
    -- Teleport / Coords
    SavedCoords = { [1] = nil, [2] = nil, [3] = nil },
    -- Anti-Cheat / Protection
    AntiKick = true,
    AntiBreak = true,
    AntiRubber = true,
    AntiVoid = true,
    GodMode = false,
    Debug = false,
}
local C = getgenv().LK_V6_CFG

-- ================= HÀM TIỆN ÍCH =================
local function notify(title, text, dur)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = dur or 3})
    end)
end

local function getChar()
    local char = LP.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local function isCaller()
    return (checkcaller and checkcaller()) or false
end

local function isLocalChar(inst)
    local char = LP.Character
    if not char or typeof(inst) ~= "Instance" then return false end
    if inst == char then return true end
    local ok, r = pcall(function() return inst:IsDescendantOf(char) end)
    return ok and r
end

-- ================= HOOK METATABLE (ANTI-CHEAT BYPASS) =================
if not getgenv().LK_V6_HOOKED then
    getgenv().LK_V6_HOOKED = true
    local mt = getrawmetatable(game)
    local oldIndex, oldNewIndex, oldNamecall = mt.__index, mt.__newindex, mt.__namecall
    setreadonly(mt, false)

    mt.__index = newcclosure(function(self, key)
        if isCaller() then return oldIndex(self, key) end
        local cfg = getgenv().LK_V6_CFG
        if cfg and typeof(self) == "Instance" and oldIndex(self, "ClassName") == "Humanoid" and isLocalChar(self) then
            if cfg.SpeedEnabled and key == "WalkSpeed" then
                return cfg.FakeSpeed
            end
            if cfg.GodMode and key == "Health" then
                return oldIndex(self, "MaxHealth")
            end
        end
        return oldIndex(self, key)
    end)

    mt.__newindex = newcclosure(function(self, key, val)
        if isCaller() then return oldNewIndex(self, key, val) end
        local cfg = getgenv().LK_V6_CFG
        if cfg and typeof(self) == "Instance" and oldIndex(self, "ClassName") == "Humanoid" and isLocalChar(self) then
            if cfg.SpeedEnabled and key == "WalkSpeed" then
                return oldNewIndex(self, key, cfg.SpeedVal)
            end
            if cfg.GodMode and key == "Health" then
                return oldNewIndex(self, key, oldIndex(self, "MaxHealth"))
            end
        end
        return oldNewIndex(self, key, val)
    end)

    mt.__namecall = newcclosure(function(self, ...)
        if isCaller() then return oldNamecall(self, ...) end
        local method = getnamecallmethod()
        local cfg = getgenv().LK_V6_CFG
        if cfg then
            if cfg.AntiBreak and method == "BreakJoints" and isLocalChar(self) then
                return nil
            end
            if cfg.AntiKick and method == "Kick" and self == LP then
                return nil
            end
            if method == "Destroy" and isLocalChar(self) then
                if cfg.Debug then warn("[LK_V6] Blocked Destroy on char") end
                return nil
            end
        end
        return oldNamecall(self, ...)
    end)

    setreadonly(mt, true)
end

-- ================= TELEPORT HELPERS =================
local function teleportToPos(pos)
    local char, hum, root = getChar()
    if not root then return false end
    pcall(function() root:SetNetworkOwner(LP) end)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    root.CFrame = CFrame.new(pos)
    return true
end

local function teleportToPlayer(target)
    if not target or target == LP then return false end
    local tchar = target.Character
    local troot = tchar and tchar:FindFirstChild("HumanoidRootPart")
    local _, _, root = getChar()
    if not troot or not root then return false end
    -- Dịch nhẹ ra sau/trên để tránh kẹt collision
    local back = troot.CFrame * CFrame.new(0, 3, -3)
    return teleportToPos(back.Position)
end

-- ================= ESP SYSTEM =================
local ESP_Store = getgenv().LK_V6_ESP

local function removeESP(plr)
    local data = ESP_Store[plr]
    if data then
        if data.Billboard then pcall(function() data.Billboard:Destroy() end) end
        if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
        if data.Box then pcall(function() data.Box:Remove() end) end
        if data.Line then pcall(function() data.Line:Remove() end) end
        ESP_Store[plr] = nil
    end
end

local function createESP(plr)
    removeESP(plr)
    if plr == LP and not C.ESP_Teammate then return end

    local data = {}

    -- Billboard (tên + khoảng cách + máu), luôn xuyên tường
    local bb = Instance.new("BillboardGui")
    bb.Name = "LK_ESP_" .. plr.Name
    bb.Size = UDim2.new(0, 140, 0, 48)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    bb.Parent = (pcall(function() return CoreGui end) and CoreGui) or LP:WaitForChild("PlayerGui")

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "NameLabel"
    nameLabel.Size = UDim2.new(1, 0, 0, 18)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = plr.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
    nameLabel.TextStrokeTransparency = 0
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.TextSize = 15
    nameLabel.Parent = bb

    local distLabel = Instance.new("TextLabel")
    distLabel.Name = "DistLabel"
    distLabel.Size = UDim2.new(1, 0, 0, 14)
    distLabel.Position = UDim2.new(0, 0, 0, 16)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = "0m"
    distLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
    distLabel.TextStrokeTransparency = 0
    distLabel.Font = Enum.Font.SourceSans
    distLabel.TextSize = 12
    distLabel.Parent = bb

    local hpBarBg = Instance.new("Frame")
    hpBarBg.Name = "HpBg"
    hpBarBg.Size = UDim2.new(1, -20, 0, 5)
    hpBarBg.Position = UDim2.new(0, 10, 1, -6)
    hpBarBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    hpBarBg.BorderSizePixel = 1
    hpBarBg.Parent = bb

    local hpBar = Instance.new("Frame")
    hpBar.Name = "HpBar"
    hpBar.Size = UDim2.new(1, 0, 1, 0)
    hpBar.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    hpBar.BorderSizePixel = 0
    hpBar.Parent = hpBarBg

    data.Billboard = bb
    data.NameLabel = nameLabel
    data.DistLabel = distLabel
    data.HpBar = hpBar

    -- Highlight (chams xuyên tường)
    local hl = Instance.new("Highlight")
    hl.Name = "LK_HL_" .. plr.Name
    hl.FillColor = Color3.fromRGB(255, 0, 0)
    hl.FillTransparency = 0.65
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = false
    hl.Parent = bb -- parent vào CoreGui để tránh bị xóa khi char respawn; Adornee set sau
    data.Highlight = hl

    -- Drawing Box/Line nếu executor hỗ trợ Drawing
    local hasDrawing = pcall(function() return Drawing ~= nil end)
    if hasDrawing then
        pcall(function()
            data.Box = Drawing.new("Square")
            data.Box.Thickness = 1
            data.Box.Filled = false
            data.Box.Color = Color3.fromRGB(0, 255, 255)
            data.Box.Visible = false

            data.Line = Drawing.new("Line")
            data.Line.Thickness = 1
            data.Line.Color = Color3.fromRGB(255, 0, 0)
            data.Line.Visible = false
        end)
    end

    ESP_Store[plr] = data
end

local function refreshAllESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP or C.ESP_Teammate then
            createESP(plr)
        else
            removeESP(plr)
        end
    end
end

table.insert(getgenv().LK_V6_CONNS, Players.PlayerAdded:Connect(function(p)
    task.wait(0.5)
    createESP(p)
end))
table.insert(getgenv().LK_V6_CONNS, Players.PlayerRemoving:Connect(function(p)
    removeESP(p)
end))

refreshAllESP()

-- Cập nhật ESP mỗi frame
table.insert(getgenv().LK_V6_CONNS, RunService.RenderStepped:Connect(function()
    local camPos = Cam.CFrame.Position
    local vpSize = Cam.ViewportSize

    for plr, data in pairs(ESP_Store) do
        if plr ~= LP and plr.Parent then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local head = char and char:FindFirstChild("Head")
            local root = char and char:FindFirstChild("HumanoidRootPart")

            local alive = hum and hum.Health > 0
            local show = C.ESP_Enabled and alive and head and root

            -- Billboard
            if data.Billboard then
                data.Billboard.Enabled = show and (C.ESP_Name or C.ESP_Distance or C.ESP_Health)
                if show then
                    data.Billboard.Adornee = head
                    if data.NameLabel then
                        data.NameLabel.Visible = C.ESP_Name
                        data.NameLabel.Text = plr.Name
                    end
                    if data.DistLabel then
                        data.DistLabel.Visible = C.ESP_Distance
                        local d = (camPos - head.Position).Magnitude
                        data.DistLabel.Text = string.format("%dm", math.floor(d))
                    end
                    if data.HpBar then
                        data.HpBar.Visible = C.ESP_Health
                        data.HpBar.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0)
                        local pct = hum.Health / hum.MaxHealth
                        data.HpBar.BackgroundColor3 = Color3.fromRGB(
                            math.floor(255 * (1 - pct)),
                            math.floor(255 * pct), 60)
                    end
                end
            end

            -- Highlight
            if data.Highlight then
                data.Highlight.Enabled = show and C.ESP_Highlight
                if show then
                    data.Highlight.Adornee = char
                end
            end

            -- Box/Line (Drawing)
            if data.Box and data.Line then
                if show and C.ESP_BoxLine then
                    local headV, onScreen = Cam:WorldToViewportPoint(head.Position)
                    local rootV = Cam:WorldToViewportPoint(root.Position)
                    if onScreen then
                        local h = math.abs(headV.Y - rootV.Y) * 2.2
                        local w = h * 0.6
                        data.Box.Size = Vector2.new(w, h)
                        data.Box.Position = Vector2.new(headV.X - w / 2, headV.Y - h / 4)
                        data.Box.Visible = true

                        data.Line.From = Vector2.new(vpSize.X / 2, vpSize.Y)
                        data.Line.To = Vector2.new(headV.X, headV.Y)
                        data.Line.Visible = true
                    else
                        data.Box.Visible = false
                        data.Line.Visible = false
                    end
                else
                    data.Box.Visible = false
                    data.Line.Visible = false
                end
            end
        else
            if data.Billboard then data.Billboard.Enabled = false end
            if data.Highlight then data.Highlight.Enabled = false end
            if data.Box then data.Box.Visible = false end
            if data.Line then data.Line.Visible = false end
        end
    end
end))

-- ================= INFINITE JUMP =================
table.insert(getgenv().LK_V6_CONNS, UIS.JumpRequest:Connect(function()
    if C.InfJump then
        local _, hum = getChar()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- ================= HEARTBEAT: SPEED, NOCLIP, FLY, ANTIVOID, NETWORK OWNER =================
table.insert(getgenv().LK_V6_CONNS, RunService.Heartbeat:Connect(function(dt)
    local char, hum, root = getChar()
    if not char or not hum or not root then return end

    -- Network owner chống rubberband
    if C.AntiRubber then
        pcall(function()
            if root:GetNetworkOwner() ~= LP then
                root:SetNetworkOwner(LP)
            end
        end)
    end

    -- Speed duy trì
    if C.SpeedEnabled then
        hum.UseJumpPower = true
        hum.WalkSpeed = C.SpeedVal
    end

    -- GodMode
    if C.GodMode then
        if hum.MaxHealth < 100000 then hum.MaxHealth = 100000 end
        hum.Health = hum.MaxHealth
    end

    -- Noclip
    if C.Noclip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end

    -- Fly (dùng MoveDirection + Camera, chạy cả mobile)
    if C.Fly then
        hum.PlatformStand = true
        local md = hum.MoveDirection
        local vel = Vector3.zero
        if md.Magnitude > 0.05 then
            local flat = Vector3.new(md.X, 0, md.Z).Unit * md.Magnitude
            local lookY = Cam.CFrame.LookVector.Y
            vel = flat * C.FlySpeed + Vector3.new(0, lookY * C.FlySpeed * 1.2, 0)
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            vel += Vector3.new(0, C.FlySpeed, 0)
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then
            vel -= Vector3.new(0, C.FlySpeed, 0)
        end
        root.AssemblyLinearVelocity = vel
    else
        if hum.PlatformStand then hum.PlatformStand = false end
    end

    -- Anti-Void
    if C.AntiVoid and root.Position.Y < -400 then
        local s = C.SavedCoords[1]
        if s then
            teleportToPos(Vector3.new(s.x, s.y, s.z))
        else
            root.CFrame = CFrame.new(0, 50, 0)
        end
    end
end))

-- Phục hồi khi respawn
table.insert(getgenv().LK_V6_CONNS, LP.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if hum and C.SpeedEnabled then hum.WalkSpeed = C.SpeedVal end
    if root then pcall(function() root:SetNetworkOwner(LP) end) end
end))

-- ================= GUI =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LK_V6_GUI"
ScreenGui.ResetOnSpawn = false
local okParent, parentGui = pcall(function() return CoreGui end)
if not okParent or not parentGui then parentGui = LP:WaitForChild("PlayerGui") end
ScreenGui.Parent = parentGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 280, 0, 460)
Main.Position = UDim2.new(0.5, -140, 0.5, -230)
Main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
Main.BorderSizePixel = 2
Main.BorderColor3 = Color3.fromRGB(180, 0, 255)
Main.Active = true
Main.Parent = ScreenGui

local Top = Instance.new("TextButton")
Top.Size = UDim2.new(1, 0, 0, 38)
Top.BackgroundColor3 = Color3.fromRGB(28, 22, 38)
Top.Text = "  LKIMLAMDEV | SUPER VIP V6"
Top.TextColor3 = Color3.fromRGB(210, 140, 255)
Top.Font = Enum.Font.SourceSansBold
Top.TextSize = 14
Top.TextXAlignment = Enum.TextXAlignment.Left
Top.AutoButtonColor = false
Top.Parent = Main

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -34, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.TextSize = 18
MinBtn.AutoButtonColor = false
MinBtn.Parent = Top

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, 0, 1, -38)
Content.Position = UDim2.new(0, 0, 0, 38)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Color3.fromRGB(180, 0, 255)
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.Parent = Content

local Pad = Instance.new("UIPadding")
Pad.PaddingTop = UDim.new(0, 8)
Pad.PaddingLeft = UDim.new(0, 8)
Pad.PaddingRight = UDim.new(0, 8)
Pad.PaddingBottom = UDim.new(0, 12)
Pad.Parent = Content

local isMin = false
MinBtn.MouseButton1Click:Connect(function()
    isMin = not isMin
    Main.Size = isMin and UDim2.new(0, 280, 0, 38) or UDim2.new(0, 280, 0, 460)
    Content.Visible = not isMin
    MinBtn.Text = isMin and "+" or "-"
end)

-- Kéo thả custom
local dragging, dragInput, dragStart, startPos
Top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
Top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Helpers UI
local function makeHeader(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 24)
    l.BackgroundColor3 = Color3.fromRGB(35, 25, 50)
    l.Text = "  " .. text
    l.TextColor3 = Color3.fromRGB(200, 150, 255)
    l.Font = Enum.Font.SourceSansBold
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = Content
    return l
end

local function makeToggle(label, key, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = C[key] and Color3.fromRGB(130, 0, 200) or Color3.fromRGB(45, 45, 55)
    b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 13
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Font = Enum.Font.SourceSans
    b.AutoButtonColor = false
    b.Parent = Content
    b.MouseButton1Click:Connect(function()
        C[key] = not C[key]
        b.BackgroundColor3 = C[key] and Color3.fromRGB(130, 0, 200) or Color3.fromRGB(45, 45, 55)
        b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
        if callback then callback(C[key]) end
    end)
    return b
end

local function makeButton(label, color, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = color or Color3.fromRGB(60, 60, 80)
    b.Text = "  " .. label
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 13
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Font = Enum.Font.SourceSans
    b.AutoButtonColor = false
    b.Parent = Content
    b.MouseButton1Click:Connect(callback)
    return b
end

-- ================= SECTION: MOVEMENT =================
makeHeader("MOVEMENT / ANTI-CHEAT")
makeToggle("Speed Hack", "SpeedEnabled")
makeToggle("Infinite Jump", "InfJump")
makeToggle("Noclip", "Noclip")
makeToggle("Fly (Space/Shift)", "Fly")
makeToggle("GodMode", "GodMode")
makeToggle("Anti-Kick", "AntiKick")
makeToggle("Anti-BreakJoints", "AntiBreak")
makeToggle("Anti-Rubberband", "AntiRubber")
makeToggle("Anti-Void", "AntiVoid")

-- Speed input + quick buttons
local speedLbl = Instance.new("TextLabel")
speedLbl.Size = UDim2.new(1, 0, 0, 18)
speedLbl.BackgroundTransparency = 1
speedLbl.Text = "  Tốc độ hiện tại: " .. tostring(C.SpeedVal)
speedLbl.TextColor3 = Color3.fromRGB(180, 220, 255)
speedLbl.TextSize = 12
speedLbl.TextXAlignment = Enum.TextXAlignment.Left
speedLbl.Font = Enum.Font.SourceSans
speedLbl.Parent = Content

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(1, 0, 0, 28)
speedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.Text = tostring(C.SpeedVal)
speedBox.PlaceholderText = "Nhập Speed (1 - 2000)"
speedBox.Parent = Content
speedBox.FocusLost:Connect(function()
    local n = tonumber(speedBox.Text)
    if n and n >= 1 and n <= 2000 then
        C.SpeedVal = n
        speedLbl.Text = "  Tốc độ hiện tại: " .. tostring(C.SpeedVal)
        local _, hum = getChar()
        if hum and C.SpeedEnabled then hum.WalkSpeed = C.SpeedVal end
    else
        speedBox.Text = tostring(C.SpeedVal)
    end
end)

local quickRow = Instance.new("Frame")
quickRow.Size = UDim2.new(1, 0, 0, 28)
quickRow.BackgroundTransparency = 1
quickRow.Parent = Content
local quickLayout = Instance.new("UIListLayout")
quickLayout.FillDirection = Enum.FillDirection.Horizontal
quickLayout.Padding = UDim.new(0, 4)
quickLayout.Parent = quickRow
for _, val in ipairs({16, 50, 100, 250, 500}) do
    local qb = Instance.new("TextButton")
    qb.Size = UDim2.new(0, 46, 1, 0)
    qb.BackgroundColor3 = Color3.fromRGB(60, 40, 90)
    qb.Text = tostring(val)
    qb.TextColor3 = Color3.fromRGB(255, 255, 255)
    qb.TextSize = 12
    qb.Font = Enum.Font.SourceSansBold
    qb.AutoButtonColor = false
    qb.Parent = quickRow
    qb.MouseButton1Click:Connect(function()
        C.SpeedVal = val
        speedBox.Text = tostring(val)
        speedLbl.Text = "  Tốc độ hiện tại: " .. tostring(val)
        local _, hum = getChar()
        if hum and C.SpeedEnabled then hum.WalkSpeed = val end
    end)
end

-- ================= SECTION: ESP =================
makeHeader("ESP TOÀN BỘ NGƯỜI CHƠI")
makeToggle("Bật ESP", "ESP_Enabled")
makeToggle("Hiện Tên", "ESP_Name")
makeToggle("Hiện Khoảng Cách", "ESP_Distance")
makeToggle("Hiện Máu", "ESP_Health")
makeToggle("Box + Line", "ESP_BoxLine")
makeToggle("Highlight (Chams)", "ESP_Highlight")
makeToggle("Hiện cả đồng đội/bản thân", "ESP_Teammate", function()
    refreshAllESP()
end)

-- ================= SECTION: TELEPORT NGƯỜI CHƠI =================
makeHeader("TELEPORT TỚI NGƯỜI CHƠI")
local playerListFrame = Instance.new("Frame")
playerListFrame.Size = UDim2.new(1, 0, 0, 0)
playerListFrame.AutomaticSize = Enum.AutomaticSize.Y
playerListFrame.BackgroundTransparency = 1
playerListFrame.Parent = Content

local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Padding = UDim.new(0, 4)
playerListLayout.Parent = playerListFrame

local function rebuildPlayerTPList()
    for _, child in ipairs(playerListFrame:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 28)
            row.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
            row.BorderSizePixel = 1
            row.BorderColor3 = Color3.fromRGB(70, 70, 90)
            row.Parent = playerListFrame

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, -70, 1, 0)
            nameLbl.Position = UDim2.new(0, 6, 0, 0)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = plr.Name .. (plr.Team and (" [" .. plr.Team.Name .. "]") or "")
            nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLbl.TextSize = 12
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.Font = Enum.Font.SourceSans
            nameLbl.Parent = row

            local tpBtn = Instance.new("TextButton")
            tpBtn.Size = UDim2.new(0, 56, 0, 22)
            tpBtn.Position = UDim2.new(1, -60, 0, 3)
            tpBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 90)
            tpBtn.Text = "TP"
            tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            tpBtn.TextSize = 12
            tpBtn.Font = Enum.Font.SourceSansBold
            tpBtn.AutoButtonColor = false
            tpBtn.Parent = row
            tpBtn.MouseButton1Click:Connect(function()
                if teleportToPlayer(plr) then
                    notify("TP", "Đã TP tới " .. plr.Name, 2)
                else
                    notify("TP", "Không thể TP tới " .. plr.Name, 2)
                end
            end)
        end
    end
end

rebuildPlayerTPList()
table.insert(getgenv().LK_V6_CONNS, Players.PlayerAdded:Connect(function() task.wait(0.5); rebuildPlayerTPList() end))
table.insert(getgenv().LK_V6_CONNS, Players.PlayerRemoving:Connect(function() task.wait(0.2); rebuildPlayerTPList() end))

-- ================= SECTION: LƯU TỌA ĐỘ =================
makeHeader("LƯU & DỊCH CHUYỂN TỌA ĐỘ")

local slotRows = {}
local function refreshSlotUI()
    for i = 1, 3 do
        local row = slotRows[i]
        if row and row.label then
            local s = C.SavedCoords[i]
            if s then
                row.label.Text = string.format("Slot %d: %.0f, %.0f, %.0f", i, s.x, s.y, s.z)
            else
                row.label.Text = "Slot " .. i .. ": (trống)"
            end
        end
    end
end

for i = 1, 3 do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
    row.BorderSizePixel = 1
    row.BorderColor3 = Color3.fromRGB(70, 70, 90)
    row.Parent = Content

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -130, 1, 0)
    lbl.Position = UDim2.new(0, 6, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Slot " .. i .. ": (trống)"
    lbl.TextColor3 = Color3.fromRGB(220, 220, 255)
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.SourceSans
    lbl.Parent = row

    local saveBtn = Instance.new("TextButton")
    saveBtn.Size = UDim2.new(0, 58, 0, 22)
    saveBtn.Position = UDim2.new(1, -126, 0, 4)
    saveBtn.BackgroundColor3 = Color3.fromRGB(80, 60, 140)
    saveBtn.Text = "SAVE"
    saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    saveBtn.TextSize = 11
    saveBtn.Font = Enum.Font.SourceSansBold
    saveBtn.AutoButtonColor = false
    saveBtn.Parent = row
    saveBtn.MouseButton1Click:Connect(function()
        local _, _, root = getChar()
        if root then
            local p = root.Position
            C.SavedCoords[i] = {x = p.X, y = p.Y, z = p.Z}
            refreshSlotUI()
            notify("Coords", "Đã lưu Slot " .. i, 2)
        end
    end)

    local tpBtn = Instance.new("TextButton")
    tpBtn.Size = UDim2.new(0, 58, 0, 22)
    tpBtn.Position = UDim2.new(1, -62, 0, 4)
    tpBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 90)
    tpBtn.Text = "TP"
    tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    tpBtn.TextSize = 11
    tpBtn.Font = Enum.Font.SourceSansBold
    tpBtn.AutoButtonColor = false
    tpBtn.Parent = row
    tpBtn.MouseButton1Click:Connect(function()
        local s = C.SavedCoords[i]
        if s then
            if teleportToPos(Vector3.new(s.x, s.y, s.z)) then
                notify("Coords", "Đã TP tới Slot " .. i, 2)
            end
        else
            notify("Coords", "Slot " .. i .. " trống", 2)
        end
    end)

    slotRows[i] = {label = lbl}
end
refreshSlotUI()

-- Nhập tay X/Y/Z
local coordInput = Instance.new("TextBox")
coordInput.Size = UDim2.new(1, 0, 0, 28)
coordInput.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
coordInput.TextColor3 = Color3.fromRGB(255, 255, 255)
coordInput.Text = ""
coordInput.PlaceholderText = "Nhập tay: X,Y,Z (vd: 10,50,100)"
coordInput.Parent = Content

makeButton("TP TỚI TỌA ĐỘ NHẬP TAY", Color3.fromRGB(0, 140, 120), function()
    local parts = string.split(coordInput.Text, ",")
    if #parts >= 3 then
        local x = tonumber(parts[1])
        local y = tonumber(parts[2])
        local z = tonumber(parts[3])
        if x and y and z then
            teleportToPos(Vector3.new(x, y, z))
            notify("Coords", "Đã TP tới tọa độ nhập tay", 2)
        else
            notify("Coords", "Tọa độ không hợp lệ", 2)
        end
    else
        notify("Coords", "Định dạng phải là X,Y,Z", 2)
    end
end)

-- ================= KEYBINDS =================
table.insert(getgenv().LK_V6_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        C.SpeedEnabled = not C.SpeedEnabled
        C.InfJump = not C.InfJump
    elseif input.KeyCode == Enum.KeyCode.F then
        C.Fly = not C.Fly
    elseif input.KeyCode == Enum.KeyCode.N then
        C.Noclip = not C.Noclip
    elseif input.KeyCode == Enum.KeyCode.G then
        C.GodMode = not C.GodMode
    end
end))

task.spawn(function()
    notify("LKIMLAMDEV V6", "Đã load! RightShift=Speed+InfJump, F=Fly, N=Noclip, G=God", 5)
end)
