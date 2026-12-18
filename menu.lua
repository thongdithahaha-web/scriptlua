-- =====================================================================
-- LKIMLAMDEV AIM HUB v3 (Fixed Loading / Không treo menu)
-- =====================================================================

-- 1. Load Rayfield qua CDN chính thức (nhanh, không bị chặn như raw GitHub)
local okRF, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield", true))()
end)
if not okRF or not Rayfield then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "LỖI TẢI UI",
        Text = "Không tải được Rayfield. Kiểm tra mạng hoặc dùng VPN!",
        Duration = 5
    })
    return
end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local WS         = game:GetService("Workspace")
local LP         = Players.LocalPlayer

-- Fallback an toàn cho Executor yếu
local newcclosure = newcclosure or function(f) return f end
local checkcaller = checkcaller or function() return false end

-- 2. Dọn dẹp lần chạy cũ
if getgenv().LK_AIM_CONNS then
    for _, c in ipairs(getgenv().LK_AIM_CONNS) do
        pcall(function() c:Disconnect() end)
    end
end
getgenv().LK_AIM_CONNS = {}

if getgenv().LK_AIM_ESP then
    for _, d in pairs(getgenv().LK_AIM_ESP) do
        pcall(function() if d.Billboard then d.Billboard:Destroy() end end)
        pcall(function() if d.Line then d.Line:Remove() end end)
        pcall(function() if d.Box then d.Box:Remove() end end)
    end
end
getgenv().LK_AIM_ESP = {}

-- 3. Cấu hình toàn cục
getgenv().LK_AIM_CFG = getgenv().LK_AIM_CFG or {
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
local C = getgenv().LK_AIM_CFG

-- 4. TẠO RAYFIELD UI TRƯỚC (đảm bảo menu luôn hiện, không bị treo do hook lỗi)
local Window = Rayfield:CreateWindow({
    Name = "LKIMLAMDEV AIM HUB",
    LoadingTitle = "Đang tải...",
    LoadingSubtitle = "by Lê Kim Lâm",
    Theme = "Default",
    ToggleUIKeybind = "K",
    ConfigurationSaving = { Enabled = false }, -- Tắt lưu config để tránh treo trên mobile
    KeySystem = false
})

local AimTab  = Window:CreateTab("Aimbot", 4483362458)
local EspTab  = Window:CreateTab("ESP", 4483362458)
local MoveTab = Window:CreateTab("Movement", 4483362458)

-- ===== GIAO DIỆN TAB AIMBOT =====
AimTab:CreateSection("Aimbot (Ghim Camera vào đầu)")
AimTab:CreateToggle({ Name = "Bật Aimbot", CurrentValue = false, Flag = "AimEnabled", Callback = function(v) C.AimEnabled = v end })
AimTab:CreateToggle({ Name = "Chỉ Aim khi giữ chuột phải", CurrentValue = false, Flag = "AimHoldKey", Callback = function(v) C.AimHoldKey = v end })
AimTab:CreateSlider({ Name = "Độ mượt (Smooth)", Range = {0.05, 1}, Increment = 0.05, Suffix = "", CurrentValue = 0.25, Flag = "AimSmooth", Callback = function(v) C.AimSmooth = v end })
AimTab:CreateSlider({ Name = "FOV (Bán kính ngắm)", Range = {50, 600}, Increment = 10, Suffix = "px", CurrentValue = 200, Flag = "AimFOV", Callback = function(v) C.AimFOV = v end })
AimTab:CreateSlider({ Name = "Prediction (Bắn đón đầu)", Range = {0, 0.5}, Increment = 0.02, Suffix = "s", CurrentValue = 0.12, Flag = "AimPrediction", Callback = function(v) C.AimPrediction = v end })
AimTab:CreateToggle({ Name = "Bỏ qua đồng đội", CurrentValue = true, Flag = "AimTeamCheck", Callback = function(v) C.AimTeamCheck = v end })

AimTab:CreateSection("Aim Aura (Tự khóa liên tục)")
AimTab:CreateToggle({ Name = "Bật Aim Aura", CurrentValue = false, Flag = "AuraEnabled", Callback = function(v) C.AuraEnabled = v end })

AimTab:CreateSection("Silent Aim (Đạn bay vòng vào đầu)")
AimTab:CreateToggle({ Name = "Bật Silent Aim", CurrentValue = false, Flag = "SilentAim", Callback = function(v) C.SilentAim = v end })

-- ===== GIAO DIỆN TAB ESP =====
EspTab:CreateSection("ESP Tổng")
EspTab:CreateToggle({ Name = "Bật ESP", CurrentValue = false, Flag = "ESPEnabled", Callback = function(v) C.ESPEnabled = v end })

EspTab:CreateSection("Thành phần hiển thị")
EspTab:CreateToggle({ Name = "Line (Đường kẻ chỉ địch)", CurrentValue = true, Flag = "ESPLines", Callback = function(v) C.ESPLines = v end })
EspTab:CreateToggle({ Name = "Box (Khung bao)", CurrentValue = true, Flag = "ESPBox", Callback = function(v) C.ESPBox = v end })
EspTab:CreateToggle({ Name = "Tên người chơi", CurrentValue = true, Flag = "ESPName", Callback = function(v) C.ESPName = v end })
EspTab:CreateToggle({ Name = "Khoảng cách", CurrentValue = true, Flag = "ESPDistance", Callback = function(v) C.ESPDistance = v end })
EspTab:CreateToggle({ Name = "Thanh máu", CurrentValue = true, Flag = "ESPHealth", Callback = function(v) C.ESPHealth = v end })
EspTab:CreateToggle({ Name = "Hiện cả đồng đội", CurrentValue = false, Flag = "ESPTeammate", Callback = function(v) C.ESPTeammate = v end })

-- ===== GIAO DIỆN TAB MOVEMENT =====
MoveTab:CreateSection("Speed Hack (Bypass WalkSpeed)")
MoveTab:CreateToggle({ Name = "Bật Speed Hack", CurrentValue = false, Flag = "SpeedEnabled", Callback = function(v) C.SpeedEnabled = v end })
MoveTab:CreateSlider({ Name = "Tốc độ (WalkSpeed thật)", Range = {16, 1000}, Increment = 5, Suffix = "studs/s", CurrentValue = 100, Flag = "SpeedValue", Callback = function(v) C.SpeedValue = v end })

MoveTab:CreateSection("Infinite Jump")
MoveTab:CreateToggle({ Name = "Bật Infinite Jump", CurrentValue = false, Flag = "InfJump", Callback = function(v) C.InfJump = v end })

-- 5. SAU KHI UI ĐÃ HIỆN -> MỚI CHẠY HOOK & LOGIC (Bọc pcall để không làm sập script)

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

-- Hook Speed an toàn
pcall(function()
    if not getgenv().LK_AIM_HOOKED then
        getgenv().LK_AIM_HOOKED = true
        local mt = getrawmetatable(game)
        local oldIndex = mt.__index
        local oldNewIndex = mt.__newindex
        setreadonly(mt, false)
        mt.__index = newcclosure(function(self, key)
            if not checkcaller() and typeof(self) == "Instance" and self:IsA("Humanoid") and isMyChar(self) then
                local cfg = getgenv().LK_AIM_CFG
                if cfg and cfg.SpeedEnabled and key == "WalkSpeed" then return cfg.FakeSpeed end
            end
            return oldIndex(self, key)
        end)
        mt.__newindex = newcclosure(function(self, key, val)
            if not checkcaller() and typeof(self) == "Instance" and self:IsA("Humanoid") and isMyChar(self) then
                local cfg = getgenv().LK_AIM_CFG
                if cfg and cfg.SpeedEnabled and key == "WalkSpeed" then return oldNewIndex(self, key, cfg.SpeedValue) end
            end
            return oldNewIndex(self, key, val)
        end)
        setreadonly(mt, true)
    end
end)

local function getClosestPlayer()
    local cam = WS.CurrentCamera
    if not cam then return nil end
    local closest, shortest = nil, C.AimFOV
    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end

    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= LP and v.Character then
            local hum = v.Character:FindFirstChildOfClass("Humanoid")
            local head = v.Character:FindFirstChild("Head")
            if hum and hum.Health > 0 and head then
                if not (C.AimTeamCheck and isTeammate(v)) then
                    local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < shortest then
                            shortest = dist
                            closest = v
                        end
                    end
                end
            end
        end
    end
    return closest
end

local holdingRightClick = false
table.insert(getgenv().LK_AIM_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if not gp and input.UserInputType == Enum.UserInputType.MouseButton2 then holdingRightClick = true end
end))
table.insert(getgenv().LK_AIM_CONNS, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then holdingRightClick = false end
end))

-- Aimbot / Aura loop
table.insert(getgenv().LK_AIM_CONNS, RunService.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local shouldAim = C.AuraEnabled or (C.AimEnabled and (not C.AimHoldKey or holdingRightClick))
    if not shouldAim then return end
    local target = getClosestPlayer()
    if target and target.Character then
        local head = target.Character:FindFirstChild("Head")
        local root = target.Character:FindFirstChild("HumanoidRootPart")
        if head and root then
            local aimPos = head.Position + (root.AssemblyLinearVelocity * C.AimPrediction)
            local targetCFrame = CFrame.new(cam.CFrame.Position, aimPos)
            cam.CFrame = cam.CFrame:Lerp(targetCFrame, C.AimSmooth)
        end
    end
end))

-- Silent Aim (bọc pcall)
pcall(function()
    local origRay = WS.Raycast
    if hookfunction then
        hookfunction(origRay, function(self, origin, direction, params)
            if C.SilentAim and not checkcaller() then
                local target = getClosestPlayer()
                if target and target.Character and target.Character:FindFirstChild("Head") then
                    direction = (target.Character.Head.Position - origin).Unit * direction.Magnitude
                end
            end
            return origRay(self, origin, direction, params)
        end)
    else
        WS.Raycast = newcclosure(function(self, origin, direction, params)
            if C.SilentAim and not checkcaller() then
                local target = getClosestPlayer()
                if target and target.Character and target.Character:FindFirstChild("Head") then
                    direction = (target.Character.Head.Position - origin).Unit * direction.Magnitude
                end
            end
            return origRay(self, origin, direction, params)
        end)
    end
end)

-- ESP
local ESP_Drawings = getgenv().LK_AIM_ESP
local espParent = LP:WaitForChild("PlayerGui")
pcall(function() espParent = game:GetService("CoreGui") end)

local function createESP(plr)
    if plr == LP or ESP_Drawings[plr] then return end
    local data = {}
    local bb = Instance.new("BillboardGui")
    bb.Name = "LK_ESP_" .. plr.Name
    bb.Size = UDim2.new(0, 140, 0, 50)
    bb.StudsOffset = Vector3.new(0, 3.2, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    bb.Parent = espParent

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, 0, 0, 18)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = plr.Name
    nameLbl.TextColor3 = Color3.fromRGB(255, 80, 80)
    nameLbl.TextStrokeTransparency = 0
    nameLbl.Font = Enum.Font.SourceSansBold
    nameLbl.TextSize = 15
    nameLbl.Parent = bb

    local distLbl = Instance.new("TextLabel")
    distLbl.Size = UDim2.new(1, 0, 0, 14)
    distLbl.Position = UDim2.new(0, 0, 0, 17)
    distLbl.BackgroundTransparency = 1
    distLbl.Text = "0m"
    distLbl.TextColor3 = Color3.fromRGB(255, 255, 0)
    distLbl.TextStrokeTransparency = 0
    distLbl.Font = Enum.Font.SourceSans
    distLbl.TextSize = 12
    distLbl.Parent = bb

    local hpBg = Instance.new("Frame")
    hpBg.Size = UDim2.new(1, -20, 0, 5)
    hpBg.Position = UDim2.new(0, 10, 1, -6)
    hpBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    hpBg.BorderSizePixel = 1
    hpBg.Parent = bb

    local hpBar = Instance.new("Frame")
    hpBar.Size = UDim2.new(1, 0, 1, 0)
    hpBar.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    hpBar.BorderSizePixel = 0
    hpBar.Parent = hpBg

    data.Billboard = bb
    data.NameLbl = nameLbl
    data.DistLbl = distLbl
    data.HpBar = hpBar

    pcall(function()
        data.Line = Drawing.new("Line")
        data.Line.Thickness = 1.5
        data.Line.Color = Color3.fromRGB(255, 0, 0)
        data.Line.Visible = false
        data.Box = Drawing.new("Square")
        data.Box.Thickness = 1.5
        data.Box.Filled = false
        data.Box.Color = Color3.fromRGB(0, 255, 255)
        data.Box.Visible = false
    end)

    ESP_Drawings[plr] = data
end

local function removeESP(plr)
    local d = ESP_Drawings[plr]
    if not d then return end
    pcall(function() if d.Billboard then d.Billboard:Destroy() end end)
    pcall(function() if d.Line then d.Line:Remove() end end)
    pcall(function() if d.Box then d.Box:Remove() end end)
    ESP_Drawings[plr] = nil
end

for _, plr in ipairs(Players:GetPlayers()) do createESP(plr) end
table.insert(getgenv().LK_AIM_CONNS, Players.PlayerAdded:Connect(function(p) task.wait(0.3); createESP(p) end))
table.insert(getgenv().LK_AIM_CONNS, Players.PlayerRemoving:Connect(removeESP))

table.insert(getgenv().LK_AIM_CONNS, RunService.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position
    local vp = cam.ViewportSize

    for plr, data in pairs(ESP_Drawings) do
        if plr.Parent then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local head = char and char:FindFirstChild("Head")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local alive = hum and hum.Health > 0
            local mate = isTeammate(plr)
            local show = C.ESPEnabled and alive and head and root and plr ~= LP
            if show and mate and not C.ESPTeammate then show = false end

            if data.Billboard then
                data.Billboard.Enabled = show
                if show then
                    data.Billboard.Adornee = head
                    if data.NameLbl then data.NameLbl.Visible = C.ESPName end
                    if data.DistLbl then
                        data.DistLbl.Visible = C.ESPDistance
                        data.DistLbl.Text = string.format("%dm", math.floor((camPos - head.Position).Magnitude))
                    end
                    if data.HpBar then
                        data.HpBar.Visible = C.ESPHealth
                        local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                        data.HpBar.Size = UDim2.new(pct, 0, 1, 0)
                    end
                end
            end

            if data.Line and data.Box then
                if show and (C.ESPLines or C.ESPBox) then
                    local headV, onScreen = cam:WorldToViewportPoint(head.Position)
                    local rootV = cam:WorldToViewportPoint(root.Position)
                    if onScreen then
                        if C.ESPLines then
                            data.Line.From = Vector2.new(vp.X / 2, vp.Y)
                            data.Line.To = Vector2.new(headV.X, headV.Y)
                            data.Line.Visible = true
                        else data.Line.Visible = false end
                        if C.ESPBox then
                            local h = math.abs(headV.Y - rootV.Y) * 2.4
                            local w = h * 0.65
                            data.Box.Size = Vector2.new(w, h)
                            data.Box.Position = Vector2.new(headV.X - w / 2, headV.Y - h / 4)
                            data.Box.Visible = true
                        else data.Box.Visible = false end
                    else
                        data.Line.Visible = false
                        data.Box.Visible = false
                    end
                else
                    data.Line.Visible = false
                    data.Box.Visible = false
                end
            end
        end
    end
end))

-- Infinite Jump + Speed watchdog
table.insert(getgenv().LK_AIM_CONNS, UIS.JumpRequest:Connect(function()
    if C.InfJump then
        local _, hum = getChar()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

table.insert(getgenv().LK_AIM_CONNS, RunService.Heartbeat:Connect(function()
    if C.SpeedEnabled then
        local _, hum = getChar()
        if hum then hum.WalkSpeed = C.SpeedValue end
    end
end))

table.insert(getgenv().LK_AIM_CONNS, LP.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and C.SpeedEnabled then hum.WalkSpeed = C.SpeedValue end
end))

pcall(function()
    Rayfield:Notify({
        Title = "LKIMLAMDEV AIM HUB",
        Content = "Đã load! Nhấn K để ẩn/hiện menu.",
        Duration = 5
    })
end)
