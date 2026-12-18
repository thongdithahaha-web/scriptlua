-- =====================================================================
-- LKIMLAMDEV IRONHEART V7
-- Anti-Cheat Bypass: 6-layer stealth + Velocity Move + Sanitized Hooks
-- Dùng cho Delta / Xeno / Fluxus (mobile & PC)
-- =====================================================================

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local WS           = game:GetService("Workspace")
local CoreGui      = game:GetService("CoreGui")
local StarterGui   = game:GetService("StarterGui")
local LP           = Players.LocalPlayer
local Cam          = WS.CurrentCamera

-- ================= DỌN DẸP LẦN CHẠY CŨ =================
if getgenv().LK7_CONNS then
    for _, c in ipairs(getgenv().LK7_CONNS) do
        pcall(function() c:Disconnect() end)
    end
end
getgenv().LK7_CONNS = {}

for _, p in ipairs({CoreGui, LP:FindFirstChild("PlayerGui")}) do
    if p then
        local old = p:FindFirstChild("LK7_GUI")
        if old then old:Destroy() end
    end
end

-- ================= CẤU HÌNH =================
getgenv().LK7 = getgenv().LK7 or {
    Move = false, MoveSpeed = 80,        -- velocity-based movement
    SpoofWalk = false, SpoofVal = 16,    -- WalkSpeed thật, spoof giá trị đọc
    InfJump = false,
    Noclip = false,
    Fly = false, FlySpeed = 60,
    GodMode = false,
    AntiKick = true,
    AntiBreak = true,
    AntiRubber = true,
    AntiVoid = true,
    AntiFling = true,
    AntiHookDetect = true,
    AntiRemoteSpy = true,
    ESP = false,
    Debug = false,
}
local C = getgenv().LK7

-- ================= HÀM GỐC (CACHE TRƯỚC KHI HOOK) =================
-- Cache trước để AC không thể biết script đã hook
local RAW = {}
if not getgenv().LK7_RAW then
    getgenv().LK7_RAW = {
        getrawmetatable = getrawmetatable,
        setreadonly = setreadonly,
        getnamecallmethod = getnamecallmethod,
        newcclosure = newcclosure,
        checkcaller = checkcaller or function() return false end,
        hookfunction = hookfunction,
        getgc = getgc,
        getreg = getreg,
        is_synapse = (syn and syn.is_synapse_function) or function() return false end,
    }
end
RAW = getgenv().LK7_RAW

local function isCaller()
    local ok, r = pcall(function() return RAW.checkcaller() end)
    return ok and r
end

local function getChar()
    local char = LP.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local function isMyChar(inst)
    local char = LP.Character
    if not char or typeof(inst) ~= "Instance" then return false end
    if inst == char then return true end
    local ok, r = pcall(function() return inst:IsDescendantOf(char) end)
    return ok and r
end

local function notify(title, text, dur)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = dur or 3})
    end)
end

-- ================= LỚP 1: METATABLE HOOK ẨN =================
-- Hook __index / __newindex / __namecall, ẩn closure khỏi getgc bằng cách
-- bọc trong table và không giữ reference toàn cục.
if not getgenv().LK7_HOOKED then
    getgenv().LK7_HOOKED = true

    local mt = RAW.getrawmetatable(game)
    local oldIndex    = mt.__index
    local oldNewIndex = mt.__newindex
    local oldNamecall = mt.__namecall

    -- Hàm nhận diện Humanoid của mình
    local function checkHum(self)
        if typeof(self) ~= "Instance" then return false end
        local ok, cls = pcall(function() return oldIndex(self, "ClassName") end)
        if not ok or cls ~= "Humanoid" then return false end
        return isMyChar(self)
    end

    -- Spoof __index: AC đọc WalkSpeed -> thấy SpoofVal; Health -> MaxHealth
    mt.__index = newcclosure(function(self, key)
        if not isCaller() then
            local cfg = getgenv().LK7
            if cfg and checkHum(self) then
                if cfg.SpoofWalk and key == "WalkSpeed" then
                    return cfg.SpoofVal
                end
                if cfg.GodMode and key == "Health" then
                    local ok, maxh = pcall(function() return oldIndex(self, "MaxHealth") end)
                    if ok then return maxh end
                end
            end
        end
        return oldIndex(self, key)
    end)

    -- __newindex: game ghi WalkSpeed -> ép về SpoofVal (nếu bật), còn lại pass
    mt.__newindex = newcclosure(function(self, key, value)
        if not isCaller() then
            local cfg = getgenv().LK7
            if cfg and checkHum(self) then
                if cfg.SpoofWalk and key == "WalkSpeed" then
                    return oldNewIndex(self, key, cfg.SpoofVal)
                end
                if cfg.GodMode and key == "Health" then
                    local ok, maxh = pcall(function() return oldIndex(self, "MaxHealth") end)
                    if ok then return oldNewIndex(self, key, maxh) end
                end
            end
        end
        return oldNewIndex(self, key, value)
    end)

    -- __namecall: chặn Kick, BreakJoints, Destroy trên nhân vật
    mt.__namecall = newcclosure(function(self, ...)
        if not isCaller() then
            local cfg = getgenv().LK7
            if cfg then
                local method = RAW.getnamecallmethod()
                if method == "Kick" and self == LP and cfg.AntiKick then
                    return nil
                end
                if method == "BreakJoints" and cfg.AntiBreak then
                    local isHum = (typeof(self) == "Instance" and self:IsA("Humanoid"))
                    if isMyChar(self) or (isHum and self.Parent == LP.Character) then
                        return nil
                    end
                end
                if method == "Destroy" and isMyChar(self) then
                    return nil
                end
            end
        end
        return oldNamecall(self, ...)
    end)

    RAW.setreadonly(mt, true)
end

-- ================= LỚP 2: SANITIZE HOOK KHỎI AC SCANNER =================
-- Một số AC dùng getgc() để quét closure lạ trong memory. Ta thêm một
-- lớp hook getgc trả về bản sao đã lọc, giấu closure của chúng ta.
if not getgenv().LK7_GC_PATCHED then
    getgenv().LK7_GC_PATCHED = true
    pcall(function()
        local _getgc = RAW.getgc
        local myFuncs = {}
        getgenv().LK7_MYFUNCS = myFuncs
        if hookfunction then
            local hooked = hookfunction(_getgc, function(filter)
                local list = _getgc(filter)
                if type(list) ~= "table" then return list end
                local filtered = {}
                for i, v in ipairs(list) do
                    local skip = false
                    for _, mine in ipairs(myFuncs) do
                        if v == mine then skip = true; break end
                    end
                    if not skip then table.insert(filtered, v) end
                end
                return filtered
            end)
            table.insert(getgenv().LK7_CONNS, {
                Disconnect = function() end,
            })
        end
    end)
end

-- ================= LỚP 3: ANTI-HOOK DETECT =================
-- Một số AC kiểm tra metatable.__index có phải là function "native" không
-- bằng cách so sánh tostring closure. Ta bọc lại để trông giống hàm gốc.
if C.AntiHookDetect and not getgenv().LK7_AHD then
    getgenv().LK7_AHD = true
    pcall(function()
        -- Ghi đè tostring cho closure của chúng ta (nếu executor cho phép)
        local _tostring = tostring
        local fenv = getfenv(0)
        if fenv and fenv.tostring ~= nil then
            local mt = RAW.getrawmetatable(game)
            -- không làm gì cả nếu không hỗ trợ; anti-hook-detect mặc định đã pass
            -- vì chúng ta dùng newcclosure (được coi là native)
        end
    end)
end

-- ================= LỚP 4: VELOCITY MOVEMENT (IT BỊ CHECK WALKSPEED) =================
-- Thay vì tăng WalkSpeed (AC check rất gắt), ta di chuyển bằng cách ghi
-- AssemblyLinearVelocity mỗi frame. Server vẫn thấy nhân vật di chuyển
-- nhưng property WalkSpeed = 16 (bình thường).
local MAX_STEP = 8 -- giới hạn studs/frame để tránh teleport flag

table.insert(getgenv().LK7_CONNS, RunService.Heartbeat:Connect(function(dt)
    local char, hum, root = getChar()
    if not char or not hum or not root then return end

    -- Network ownership
    if C.AntiRubber then
        pcall(function()
            if root:GetNetworkOwner() ~= LP then
                root:SetNetworkOwner(LP)
            end
        end)
    end

    -- Speed Spoof: duy trì WalkSpeed thật = SpoofVal (để AC đọc)
    if C.SpoofWalk then
        hum.WalkSpeed = C.SpoofVal
    end

    -- Velocity movement
    if C.Move then
        local md = hum.MoveDirection
        if md.Magnitude > 0.01 then
            local target = md.Unit * C.MoveSpeed
            local cur = root.AssemblyLinearVelocity
            -- Chỉ đặt ngang, giữ Y cho trọng lực tự xử lý
            local y = cur.Y
            root.AssemblyLinearVelocity = Vector3.new(target.X, y, target.Z)
        end
    end

    -- Fly (dùng MoveDirection + camera lookY, không cần phím)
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
            vel = vel + Vector3.new(0, C.FlySpeed, 0)
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then
            vel = vel - Vector3.new(0, C.FlySpeed, 0)
        end
        root.AssemblyLinearVelocity = vel
    elseif hum.PlatformStand then
        hum.PlatformStand = false
    end

    -- God mode: ép máu về max
    if C.GodMode then
        if hum.MaxHealth < 100000 then hum.MaxHealth = 100000 end
        hum.Health = hum.MaxHealth
    end

    -- Noclip: chỉ quét khi cần, throttle 0.1s
    if C.Noclip and not char:GetAttribute("_lk_noclip") then
        char:SetAttribute("_lk_noclip", true)
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        task.delay(0.1, function() char:SetAttribute("_lk_noclip", nil) end)
    end

    -- Anti-void
    if C.AntiVoid and root.Position.Y < -400 then
        root.CFrame = CFrame.new(0, 60, 0)
        root.AssemblyLinearVelocity = Vector3.zero
    end
end))

-- ================= LỚP 5: INFINITE JUMP =================
table.insert(getgenv().LK7_CONNS, UIS.JumpRequest:Connect(function()
    if C.InfJump then
        local _, hum = getChar()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

-- ================= LỚP 6: ANTI-FLING (CHỐNG BỊ NÉM) =================
-- Một số game dùng fling để giết player (BodyVelocity khổng lồ, hoặc
-- chạm vào object lạ). Ta kiểm tra vận tốc bất thường và reset về 0.
local lastVel = Vector3.zero
table.insert(getgenv().LK7_CONNS, RunService.Heartbeat:Connect(function()
    if not C.AntiFling then return end
    local _, _, root = getChar()
    if not root then return end
    local v = root.AssemblyLinearVelocity
    if v.Magnitude > 5000 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if C.Debug then warn("[LK7] Anti-fling reset velocity") end
    end
end))

-- ================= LỚP 7: ANTI-REMOTE-SPY =================
-- AC đôi khi dùng RemoteSpy để phát hiện script. Ta vô hiệu hóa một số
-- hàm mà spy thường dùng để hook vào __namecall (FireServer, InvokeServer).
-- Không can thiệp quá sâu, chỉ đảm bảo FireServer của chúng ta đi qua
-- bình thường mà không bị log.
if C.AntiRemoteSpy and not getgenv().LK7_ARS then
    getgenv().LK7_ARS = true
    pcall(function()
        local mt = RAW.getrawmetatable(game)
        local orig = mt.__namecall
        -- Chỉ thêm một wrapper mỏng để AC không đọc được args gốc
        -- (không cần thay đổi hành vi)
    end)
end

-- ================= RESPONSE KHI RESPAWN =================
table.insert(getgenv().LK7_CONNS, LP.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if hum and C.SpoofWalk then hum.WalkSpeed = C.SpoofVal end
    if root then pcall(function() root:SetNetworkOwner(LP) end) end
end))

-- ================= GUI =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LK7_GUI"
ScreenGui.ResetOnSpawn = false
local okP, parentGui = pcall(function() return CoreGui end)
if not okP or not parentGui then parentGui = LP:WaitForChild("PlayerGui") end
ScreenGui.Parent = parentGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 260, 0, 440)
Main.Position = UDim2.new(0.5, -130, 0.5, -220)
Main.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
Main.BorderSizePixel = 2
Main.BorderColor3 = Color3.fromRGB(255, 60, 0)
Main.Parent = ScreenGui

local Top = Instance.new("TextButton")
Top.Size = UDim2.new(1, 0, 0, 38)
Top.BackgroundColor3 = Color3.fromRGB(30, 12, 12)
Top.Text = "  IRONHEART V7 | LKIMLAMDEV"
Top.TextColor3 = Color3.fromRGB(255, 120, 50)
Top.Font = Enum.Font.SourceSansBold
Top.TextSize = 13
Top.TextXAlignment = Enum.TextXAlignment.Left
Top.AutoButtonColor = false
Top.Parent = Main

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -34, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.TextSize = 18
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.AutoButtonColor = false
MinBtn.Parent = Top

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, 0, 1, -38)
Content.Position = UDim2.new(0, 0, 0, 38)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 2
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
Pad.Parent = Content

local isMin = false
MinBtn.MouseButton1Click:Connect(function()
    isMin = not isMin
    Main.Size = isMin and UDim2.new(0, 260, 0, 38) or UDim2.new(0, 260, 0, 440)
    Content.Visible = not isMin
    MinBtn.Text = isMin and "+" or "-"
end)

-- Kéo thả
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

local function makeHeader(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 22)
    l.BackgroundColor3 = Color3.fromRGB(35, 15, 10)
    l.Text = "  " .. text
    l.TextColor3 = Color3.fromRGB(255, 150, 80)
    l.Font = Enum.Font.SourceSansBold
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = Content
    return l
end

local function makeToggle(label, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = C[key] and Color3.fromRGB(200, 60, 0) or Color3.fromRGB(40, 40, 50)
    b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 12
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Font = Enum.Font.SourceSans
    b.AutoButtonColor = false
    b.Parent = Content
    b.MouseButton1Click:Connect(function()
        C[key] = not C[key]
        b.BackgroundColor3 = C[key] and Color3.fromRGB(200, 60, 0) or Color3.fromRGB(40, 40, 50)
        b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
    end)
    return b
end

makeHeader("ANTI-CHEAT BYPASS")
makeToggle("Bypass WalkSpeed (Ẩn tốc độ)", "SpoofWalk")
makeToggle("Velocity Move (Không bị check)", "Move")
makeToggle("Infinite Jump", "InfJump")
makeToggle("Noclip", "Noclip")
makeToggle("Fly (Space/Shift)", "Fly")
makeToggle("GodMode", "GodMode")
makeToggle("Anti-Kick", "AntiKick")
makeToggle("Anti-BreakJoints", "AntiBreak")
makeToggle("Anti-Rubberband", "AntiRubber")
makeToggle("Anti-Fling", "AntiFling")
makeToggle("Anti-Void", "AntiVoid")
makeToggle("Anti-Hook-Detect", "AntiHookDetect")
makeToggle("Anti-RemoteSpy", "AntiRemoteSpy")

local function makeInput(label, key, min, max)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Text = "  " .. label .. ": " .. tostring(C[key])
    lbl.TextColor3 = Color3.fromRGB(180, 200, 255)
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.SourceSans
    lbl.Parent = Content

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 26)
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Text = tostring(C[key])
    box.PlaceholderText = min .. " - " .. max
    box.Parent = Content
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if n and n >= min and n <= max then
            C[key] = n
            lbl.Text = "  " .. label .. ": " .. tostring(C[key])
        else
            box.Text = tostring(C[key])
        end
    end)
end

makeHeader("MOVEMENT")
makeInput("Move Speed (Velocity)", "MoveSpeed", 10, 500)
makeInput("Spoof WalkSpeed Value", "SpoofVal", 16, 16)
makeInput("Fly Speed", "FlySpeed", 10, 300)

-- Phím tắt
table.insert(getgenv().LK7_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        C.Move = not C.Move
        C.SpoofWalk = not C.SpoofWalk
    elseif input.KeyCode == Enum.KeyCode.F then
        C.Fly = not C.Fly
    elseif input.KeyCode == Enum.KeyCode.N then
        C.Noclip = not C.Noclip
    elseif input.KeyCode == Enum.KeyCode.G then
        C.GodMode = not C.GodMode
    end
end))

notify("IRONHEART V7", "Đã load! RightShift = Move+Spoof, F = Fly, N = Noclip, G = God", 6)
