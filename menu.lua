-- =====================================================================
-- LKIMLAMDEV AIM HUB v4 (Rayfield Multi-CDN + Auto Fallback GUI)
-- Aimbot + Aim Aura + Silent Aim + ESP + Speed + Infinite Jump
-- =====================================================================

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local WS         = game:GetService("Workspace")
local CoreGui    = game:GetService("CoreGui")
local LP         = Players.LocalPlayer

-- Fallback an toàn cho executor yếu
local newcclosure = newcclosure or function(f) return f end
local checkcaller = checkcaller or function() return false end
local function notify(title, text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = tostring(title), Text = tostring(text), Duration = 5
        })
    end)
end

-- ================= DỌN DẸP LẦN CHẠY TRƯỚC =================
if getgenv().LK4_CONNS then
    for _, c in ipairs(getgenv().LK4_CONNS) do
        pcall(function() c:Disconnect() end)
    end
end
getgenv().LK4_CONNS = {}

if getgenv().LK4_ESP then
    for _, d in pairs(getgenv().LK4_ESP) do
        pcall(function() if d.Billboard then d.Billboard:Destroy() end end)
        pcall(function() if d.Line then d.Line:Remove() end end)
        pcall(function() if d.Box then d.Box:Remove() end end)
    end
end
getgenv().LK4_ESP = {}

-- Xóa GUI cũ
for _, parent in ipairs({CoreGui, LP:FindFirstChild("PlayerGui")}) do
    if parent then
        for _, obj in ipairs(parent:GetChildren()) do
            if obj.Name == "LK4_FALLBACK_GUI" or obj.Name == "Rayfield" or obj.Name:find("LKIMLAMDEV") then
                pcall(function() obj:Destroy() end)
            end
        end
    end
end

-- ================= CẤU HÌNH =================
getgenv().LK4_CFG = getgenv().LK4_CFG or {
    AimEnabled = false, AimSmooth = 0.25, AimFOV = 200,
    AimHoldKey = false, AimPrediction = 0.12,
    AimTeamCheck = true, AimWallCheck = false,
    SilentAim = false, AuraEnabled = false,
    ESPEnabled = false, ESPLines = true, ESPBox = true,
    ESPName = true, ESPDistance = true, ESPHealth = true,
    ESPTeammate = false,
    SpeedEnabled = false, SpeedValue = 100, FakeSpeed = 16,
    InfJump = false,
}
local C = getgenv().LK4_CFG

-- ================= HÀM HỖ TRỢ =================
local function getChar()
    local char = LP.Character
    return char, char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
end

local function isMyChar(inst)
    local char = LP.Character
    if not char or typeof(inst) ~= "Instance" then return false end
    if inst == char then return true end
    local ok, r = pcall(function() return inst:IsDescendantOf(char) end)
    return ok and r
end

local function isTeammate(plr)
    if not LP.Team or not plr.Team then return false end
    return plr.Team == LP.Team
end

-- ================= TÌM ĐỊCH =================
local function getClosestPlayer()
    local cam = WS.CurrentCamera
    if not cam then return nil end
    local closest, shortest = nil, C.AimFOV
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local myChar = LP.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return nil end

    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= LP and v.Character then
            local hum = v.Character:FindFirstChildOfClass("Humanoid")
            local head = v.Character:FindFirstChild("Head")
            if hum and hum.Health > 0 and head then
                if not (C.AimTeamCheck and isTeammate(v)) then
                    local sp, onScreen = cam:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if dist < shortest then
                            local pass = true
                            if C.AimWallCheck then
                                local dir = (head.Position - cam.CFrame.Position)
                                local okR, hit = pcall(function()
                                    local rp = RaycastParams.new()
                                    rp.FilterDescendantsInstances = {myChar}
                                    rp.FilterType = Enum.RaycastFilterType.Exclude
                                    return WS:Raycast(cam.CFrame.Position, dir, rp)
                                end)
                                if okR and hit and not hit.Instance:IsDescendantOf(v.Character) then
                                    pass = false
                                end
                            end
                            if pass then
                                shortest = dist
                                closest = v
                            end
                        end
                    end
                end
            end
        end
    end
    return closest
end

-- ================= METATABLE HOOK (SPEED + SILENT AIM) =================
local holdingRMB = false
local inHook = false

if not getgenv().LK4_HOOKED then
    getgenv().LK4_HOOKED = true
    pcall(function()
        local mt = getrawmetatable(game)
        local oldIndex = mt.__index
        local oldNewIndex = mt.__newindex
        local oldNamecall = mt.__namecall
        setreadonly(mt, false)

        -- Spoof WalkSpeed khi AC đọc
        mt.__index = newcclosure(function(self, key)
            if not inHook and not checkcaller() and typeof(self) == "Instance"
               and self:IsA("Humanoid") and isMyChar(self) then
                if C.SpeedEnabled and key == "WalkSpeed" then
                    return C.FakeSpeed
                end
            end
            return oldIndex(self, key)
        end)

        -- Chặn AC ghi đè WalkSpeed
        mt.__newindex = newcclosure(function(self, key, val)
            if not inHook and not checkcaller() and typeof(self) == "Instance"
               and self:IsA("Humanoid") and isMyChar(self) then
                if C.SpeedEnabled and key == "WalkSpeed" then
                    return oldNewIndex(self, key, C.SpeedValue)
                end
            end
            return oldNewIndex(self, key, val)
        end)

        -- Hook Raycast qua __namecall cho Silent Aim
        mt.__namecall = newcclosure(function(self, ...)
            if not inHook and not checkcaller() then
                local method = getnamecallmethod()
                if method == "Raycast" and C.SilentAim then
                    local args = {...}
                    local origin, direction = args[1], args[2]
                    if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                        local target = getClosestPlayer()
                        if target and target.Character then
                            local head = target.Character:FindFirstChild("Head")
                            if head then
                                inHook = true
                                local newDir = (head.Position - origin).Unit * direction.Magnitude
                                local res = oldNamecall(self, origin, newDir, args[3])
                                inHook = false
                                return res
                            end
                        end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)

        setreadonly(mt, true)
    end)
end

-- ================= AIMBOT / AURA / ESP / INFJUMP =================
table.insert(getgenv().LK4_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if not gp and input.UserInputType == Enum.UserInputType.MouseButton2 then holdingRMB = true end
end))
table.insert(getgenv().LK4_CONNS, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then holdingRMB = false end
end))

table.insert(getgenv().LK4_CONNS, RunService.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local shouldAim = C.AuraEnabled or (C.AimEnabled and (not C.AimHoldKey or holdingRMB))
    if not shouldAim then return end
    local target = getClosestPlayer()
    if target and target.Character then
        local head = target.Character:FindFirstChild("Head")
        local root = target.Character:FindFirstChild("HumanoidRootPart")
        if head and root then
            local aimPos = head.Position + root.AssemblyLinearVelocity * C.AimPrediction
            cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, aimPos), C.AimSmooth)
        end
    end
end))

-- Infinite Jump
table.insert(getgenv().LK4_CONNS, UIS.JumpRequest:Connect(function()
    if C.InfJump then
        local _, hum = getChar()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

-- Speed + InfJump watchdog
table.insert(getgenv().LK4_CONNS, RunService.Heartbeat:Connect(function()
    local _, hum = getChar()
    if not hum then return end
    if C.SpeedEnabled then hum.WalkSpeed = C.SpeedValue end
    if C.InfJump and UIS:IsKeyDown(Enum.KeyCode.Space) and hum:GetState() == Enum.HumanoidStateType.Freefall then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end))

table.insert(getgenv().LK4_CONNS, LP.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and C.SpeedEnabled then hum.WalkSpeed = C.SpeedValue end
end))

-- ESP
local ESP = getgenv().LK4_ESP
local espParent = LP:WaitForChild("PlayerGui")
pcall(function() espParent = CoreGui end)

local function createESP(plr)
    if plr == LP or ESP[plr] then return end
    local d = {}
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 150, 0, 50)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    bb.Parent = espParent

    local nl = Instance.new("TextLabel")
    nl.Size = UDim2.new(1,0,0,18)
    nl.BackgroundTransparency = 1
    nl.Text = plr.Name
    nl.TextColor3 = Color3.fromRGB(255, 80, 80)
    nl.TextStrokeTransparency = 0
    nl.Font = Enum.Font.SourceSansBold
    nl.TextSize = 15
    nl.Parent = bb

    local dl = Instance.new("TextLabel")
    dl.Size = UDim2.new(1,0,0,14)
    dl.Position = UDim2.new(0,0,0,17)
    dl.BackgroundTransparency = 1
    dl.Text = "0m"
    dl.TextColor3 = Color3.fromRGB(255,255,0)
    dl.TextStrokeTransparency = 0
    dl.Font = Enum.Font.SourceSans
    dl.TextSize = 12
    dl.Parent = bb

    local hbg = Instance.new("Frame")
    hbg.Size = UDim2.new(1,-20,0,5)
    hbg.Position = UDim2.new(0,10,1,-6)
    hbg.BackgroundColor3 = Color3.fromRGB(30,30,30)
    hbg.BorderSizePixel = 1
    hbg.Parent = bb

    local hb = Instance.new("Frame")
    hb.Size = UDim2.new(1,0,1,0)
    hb.BackgroundColor3 = Color3.fromRGB(0,255,100)
    hb.BorderSizePixel = 0
    hb.Parent = hbg

    d.Billboard, d.NameLbl, d.DistLbl, d.HpBar = bb, nl, dl, hb

    pcall(function()
        d.Line = Drawing.new("Line")
        d.Line.Thickness = 1.5
        d.Line.Color = Color3.fromRGB(255,0,0)
        d.Line.Visible = false
        d.Box = Drawing.new("Square")
        d.Box.Thickness = 1.5
        d.Box.Filled = false
        d.Box.Color = Color3.fromRGB(0,255,255)
        d.Box.Visible = false
    end)
    ESP[plr] = d
end

local function removeESP(plr)
    local d = ESP[plr]
    if not d then return end
    pcall(function() d.Billboard:Destroy() end)
    pcall(function() if d.Line then d.Line:Remove() end end)
    pcall(function() if d.Box then d.Box:Remove() end end)
    ESP[plr] = nil
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
table.insert(getgenv().LK4_CONNS, Players.PlayerAdded:Connect(function(p) task.wait(0.3); createESP(p) end))
table.insert(getgenv().LK4_CONNS, Players.PlayerRemoving:Connect(removeESP))

table.insert(getgenv().LK4_CONNS, RunService.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position
    local vp = cam.ViewportSize
    for plr, d in pairs(ESP) do
        if plr.Parent then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local head = char and char:FindFirstChild("Head")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local alive = hum and hum.Health > 0
            local mate = isTeammate(plr)
            local show = C.ESPEnabled and alive and head and root and plr ~= LP
            if show and mate and not C.ESPTeammate then show = false end

            d.Billboard.Enabled = show
            if show then
                d.Billboard.Adornee = head
                d.NameLbl.Visible = C.ESPName
                d.DistLbl.Visible = C.ESPDistance
                d.DistLbl.Text = string.format("%dm", math.floor((camPos - head.Position).Magnitude))
                d.HpBar.Visible = C.ESPHealth
                d.HpBar.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0)
            end

            if d.Line and d.Box then
                if show and (C.ESPLines or C.ESPBox) then
                    local hv, onS = cam:WorldToViewportPoint(head.Position)
                    local rv = cam:WorldToViewportPoint(root.Position)
                    if onS then
                        if C.ESPLines then
                            d.Line.From = Vector2.new(vp.X/2, vp.Y)
                            d.Line.To = Vector2.new(hv.X, hv.Y)
                            d.Line.Visible = true
                        else d.Line.Visible = false end
                        if C.ESPBox then
                            local h = math.abs(hv.Y - rv.Y) * 2.4
                            local w = h * 0.65
                            d.Box.Size = Vector2.new(w, h)
                            d.Box.Position = Vector2.new(hv.X - w/2, hv.Y - h/4)
                            d.Box.Visible = true
                        else d.Box.Visible = false end
                    else
                        d.Line.Visible = false
                        d.Box.Visible = false
                    end
                else
                    d.Line.Visible = false
                    d.Box.Visible = false
                end
            end
        end
    end
end))

-- ================= LOAD RAYFIELD MULTI-CDN =================
local function tryLoadRayfield()
    local urls = {
        "https://cdn.jsdelivr.net/gh/SiriusSoftwareLtd/Rayfield@main/source.lua",
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua",
        "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/Source.lua",
        "https://sirius.menu/rayfield"
    }
    if type(loadstring) ~= "function" then return nil end
    for _, url in ipairs(urls) do
        local ok, src = pcall(function() return game:HttpGet(url, true) end)
        if ok and type(src) == "string" and #src > 1000
           and not src:lower():find("<!doctype")
           and not src:lower():find("<html") then
            local fn = loadstring(src)
            if fn then
                local ok2, res = pcall(fn)
                if ok2 and type(res) == "table" and res.CreateWindow then
                    return res
                end
            end
        end
    end
    return nil
end

local Rayfield = tryLoadRayfield()
local usingFallback = false

-- ================= DỰNG GIAO DIỆN =================
local Window, toggleUI

if Rayfield then
    local ok, err = pcall(function()
        Window = Rayfield:CreateWindow({
            Name = "LKIMLAMDEV AIM HUB",
            LoadingTitle = "LKIMLAMDEV",
            LoadingSubtitle = "by Le Kim Lam",
            Theme = "Default",
            ConfigurationSaving = { Enabled = false },
            KeySystem = false
        })
        local AimTab  = Window:CreateTab("Aimbot", 4483362458)
        local EspTab  = Window:CreateTab("ESP", 4483362458)
        local MoveTab = Window:CreateTab("Movement", 4483362458)

        AimTab:CreateSection("Aimbot")
        AimTab:CreateToggle({ Name = "Bật Aimbot", CurrentValue = C.AimEnabled, Flag = "AimEnabled", Callback = function(v) C.AimEnabled = v end })
        AimTab:CreateToggle({ Name = "Giữ chuột phải mới Aim", CurrentValue = C.AimHoldKey, Flag = "AimHoldKey", Callback = function(v) C.AimHoldKey = v end })
        AimTab:CreateSlider({ Name = "Smooth", Range = {0.05, 1}, Increment = 0.05, Suffix = "", CurrentValue = C.AimSmooth, Flag = "AimSmooth", Callback = function(v) C.AimSmooth = v end })
        AimTab:CreateSlider({ Name = "FOV", Range = {50, 600}, Increment = 10, Suffix = "px", CurrentValue = C.AimFOV, Flag = "AimFOV", Callback = function(v) C.AimFOV = v end })
        AimTab:CreateSlider({ Name = "Prediction", Range = {0, 0.5}, Increment = 0.02, Suffix = "s", CurrentValue = C.AimPrediction, Flag = "AimPrediction", Callback = function(v) C.AimPrediction = v end })
        AimTab:CreateToggle({ Name = "Bỏ qua đồng đội", CurrentValue = C.AimTeamCheck, Flag = "AimTeamCheck", Callback = function(v) C.AimTeamCheck = v end })
        AimTab:CreateToggle({ Name = "Wall Check", CurrentValue = C.AimWallCheck, Flag = "AimWallCheck", Callback = function(v) C.AimWallCheck = v end })
        AimTab:CreateSection("Aim Aura")
        AimTab:CreateToggle({ Name = "Bật Aim Aura", CurrentValue = C.AuraEnabled, Flag = "AuraEnabled", Callback = function(v) C.AuraEnabled = v end })
        AimTab:CreateSection("Silent Aim")
        AimTab:CreateToggle({ Name = "Bật Silent Aim", CurrentValue = C.SilentAim, Flag = "SilentAim", Callback = function(v) C.SilentAim = v end })

        EspTab:CreateSection("ESP")
        EspTab:CreateToggle({ Name = "Bật ESP", CurrentValue = C.ESPEnabled, Flag = "ESPEnabled", Callback = function(v) C.ESPEnabled = v end })
        EspTab:CreateToggle({ Name = "Line", CurrentValue = C.ESPLines, Flag = "ESPLines", Callback = function(v) C.ESPLines = v end })
        EspTab:CreateToggle({ Name = "Box", CurrentValue = C.ESPBox, Flag = "ESPBox", Callback = function(v) C.ESPBox = v end })
        EspTab:CreateToggle({ Name = "Tên", CurrentValue = C.ESPName, Flag = "ESPName", Callback = function(v) C.ESPName = v end })
        EspTab:CreateToggle({ Name = "Khoảng cách", CurrentValue = C.ESPDistance, Flag = "ESPDistance", Callback = function(v) C.ESPDistance = v end })
        EspTab:CreateToggle({ Name = "Thanh máu", CurrentValue = C.ESPHealth, Flag = "ESPHealth", Callback = function(v) C.ESPHealth = v end })
        EspTab:CreateToggle({ Name = "Hiện đồng đội", CurrentValue = C.ESPTeammate, Flag = "ESPTeammate", Callback = function(v) C.ESPTeammate = v end })

        MoveTab:CreateSection("Movement")
        MoveTab:CreateToggle({ Name = "Speed Hack (Bypass)", CurrentValue = C.SpeedEnabled, Flag = "SpeedEnabled", Callback = function(v) C.SpeedEnabled = v end })
        MoveTab:CreateSlider({ Name = "Speed", Range = {16, 1000}, Increment = 5, Suffix = "", CurrentValue = C.SpeedValue, Flag = "SpeedValue", Callback = function(v) C.SpeedValue = v end })
        MoveTab:CreateToggle({ Name = "Infinite Jump", CurrentValue = C.InfJump, Flag = "InfJump", Callback = function(v) C.InfJump = v end })

        toggleUI = function()
            local rfGui = CoreGui:FindFirstChild("Rayfield")
            if rfGui and rfGui:IsA("ScreenGui") then
                rfGui.Enabled = not rfGui.Enabled
            end
        end
    end)
    if not ok then
        usingFallback = true
    end
else
    usingFallback = true
end

-- ================= FALLBACK GUI (Nếu Rayfield fail) =================
if usingFallback then
    local gui = Instance.new("ScreenGui")
    gui.Name = "LK4_FALLBACK_GUI"
    gui.ResetOnSpawn = false
    local okP, pg = pcall(function() return CoreGui end)
    gui.Parent = (okP and pg) or LP:WaitForChild("PlayerGui")

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 260, 0, 420)
    main.Position = UDim2.new(0.5, -130, 0.5, -210)
    main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    main.BorderSizePixel = 2
    main.BorderColor3 = Color3.fromRGB(170, 0, 255)
    main.Parent = gui

    local top = Instance.new("TextButton")
    top.Size = UDim2.new(1, 0, 0, 36)
    top.BackgroundColor3 = Color3.fromRGB(35, 25, 50)
    top.Text = "  LKIMLAMDEV AIM HUB (Fallback)"
    top.TextColor3 = Color3.fromRGB(210, 140, 255)
    top.Font = Enum.Font.SourceSansBold
    top.TextSize = 13
    top.TextXAlignment = Enum.TextXAlignment.Left
    top.AutoButtonColor = false
    top.Parent = main

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 30, 0, 30)
    minBtn.Position = UDim2.new(1, -34, 0, 3)
    minBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
    minBtn.Text = "-"
    minBtn.TextColor3 = Color3.new(1,1,1)
    minBtn.Font = Enum.Font.SourceSansBold
    minBtn.TextSize = 18
    minBtn.AutoButtonColor = false
    minBtn.Parent = top

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, -36)
    scroll.Position = UDim2.new(0, 0, 0, 36)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = main

    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 5)
    lay.Parent = scroll
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = scroll

    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        main.Size = minimized and UDim2.new(0, 260, 0, 36) or UDim2.new(0, 260, 0, 420)
        scroll.Visible = not minimized
        minBtn.Text = minimized and "+" or "-"
    end)

    -- Kéo thả
    local dragging, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    local function header(text)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1,0,0,22)
        l.BackgroundColor3 = Color3.fromRGB(35,25,50)
        l.Text = "  " .. text
        l.TextColor3 = Color3.fromRGB(200,150,255)
        l.Font = Enum.Font.SourceSansBold
        l.TextSize = 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = scroll
    end
    local function toggleBtn(label, key)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1,0,0,28)
        b.BackgroundColor3 = C[key] and Color3.fromRGB(130,0,200) or Color3.fromRGB(45,45,55)
        b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
        b.TextColor3 = Color3.new(1,1,1)
        b.TextSize = 12
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Font = Enum.Font.SourceSans
        b.AutoButtonColor = false
        b.Parent = scroll
        b.MouseButton1Click:Connect(function()
            C[key] = not C[key]
            b.BackgroundColor3 = C[key] and Color3.fromRGB(130,0,200) or Color3.fromRGB(45,45,55)
            b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
        end)
    end
    local function numberInput(label, key, min, max)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1,0,0,16)
        lbl.BackgroundTransparency = 1
        lbl.Text = "  " .. label .. ": " .. tostring(C[key])
        lbl.TextColor3 = Color3.fromRGB(180,200,255)
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Font = Enum.Font.SourceSans
        lbl.Parent = scroll
        local box = Instance.new("TextBox")
        box.Size = UDim2.new(1,0,0,26)
        box.BackgroundColor3 = Color3.fromRGB(35,35,45)
        box.TextColor3 = Color3.new(1,1,1)
        box.Text = tostring(C[key])
        box.PlaceholderText = min .. " - " .. max
        box.Parent = scroll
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

    header("AIMBOT")
    toggleBtn("Bật Aimbot", "AimEnabled")
    toggleBtn("Giữ chuột phải mới Aim", "AimHoldKey")
    numberInput("Smooth (0.05-1)", "AimSmooth", 0.05, 1)
    numberInput("FOV (50-600)", "AimFOV", 50, 600)
    numberInput("Prediction (0-0.5)", "AimPrediction", 0, 0.5)
    toggleBtn("Bỏ qua đồng đội", "AimTeamCheck")
    toggleBtn("Wall Check", "AimWallCheck")
    toggleBtn("Bật Aim Aura", "AuraEnabled")
    toggleBtn("Bật Silent Aim", "SilentAim")

    header("ESP")
    toggleBtn("Bật ESP", "ESPEnabled")
    toggleBtn("Line", "ESPLines")
    toggleBtn("Box", "ESPBox")
    toggleBtn("Tên", "ESPName")
    toggleBtn("Khoảng cách", "ESPDistance")
    toggleBtn("Thanh máu", "ESPHealth")
    toggleBtn("Hiện đồng đội", "ESPTeammate")

    header("MOVEMENT")
    toggleBtn("Speed Hack (Bypass)", "SpeedEnabled")
    numberInput("Speed (16-1000)", "SpeedValue", 16, 1000)
    toggleBtn("Infinite Jump", "InfJump")

    toggleUI = function()
        gui.Enabled = not gui.Enabled
    end
end

-- ================= PHÍM TẮT K =================
table.insert(getgenv().LK4_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.K and toggleUI then
        toggleUI()
    end
end))

notify("LKIMLAMDEV AIM HUB v4", usingFallback
    and "Không tải được Rayfield — đã dùng GUI dự phòng. Nhấn K để ẩn/hiện."
    or "Đã load Rayfield UI thành công! Nhấn K để ẩn/hiện menu.")
