-- =====================================================================
-- LKIMLAMDEV HUB V6 (Invisible + Aimbot + ESP + Speed + InfJump + Eye/3-Finger)
-- Tương thích Delta / Xeno / Fluxus (PC + Mobile + LDPlayer)
-- =====================================================================

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local WS         = game:GetService("Workspace")
local CoreGui    = game:GetService("CoreGui")
local LP         = Players.LocalPlayer

local newcclosure = newcclosure or function(f) return f end
local checkcaller = checkcaller or function() return false end

local function getSafeParent()
    local ok, hui = pcall(function()
        if gethui then return gethui() end
    end)
    if ok and hui then return hui end
    local ok2, cg = pcall(function() return CoreGui end)
    if ok2 and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end

local function notify(title, text, dur)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = tostring(title), Text = tostring(text), Duration = dur or 5
        })
    end)
end

-- ================= DỌN DẸP LẦN CHẠY CŨ =================
if getgenv().LK6_CONNS then
    for _, c in ipairs(getgenv().LK6_CONNS) do
        pcall(function() c:Disconnect() end)
    end
end
getgenv().LK6_CONNS = {}

if getgenv().LK6_ESP then
    for _, d in pairs(getgenv().LK6_ESP) do
        for _, key in ipairs({"Billboard", "Line", "Box", "HL"}) do
            local obj = d[key]
            if obj then
                pcall(function() obj:Destroy() end)
                pcall(function() obj:Remove() end)
            end
        end
    end
end
getgenv().LK6_ESP = {}

-- Dọn GUI cũ (V5 & V6)
for _, p in ipairs({CoreGui, LP:FindFirstChild("PlayerGui")}) do
    if p then
        for _, obj in ipairs(p:GetChildren()) do
            if obj.Name == "LK5_GUI" or obj.Name == "LK5_EYE"
               or obj.Name == "LK6_GUI" or obj.Name == "LK6_EYE"
               or obj.Name == "LK_ESP_GUI" then
                pcall(function() obj:Destroy() end)
            end
        end
    end
end

-- ================= CẤU HÌNH =================
getgenv().LK6_CFG = getgenv().LK6_CFG or {
    AimEnabled = false, AimSmooth = 0.25, AimFOV = 200,
    AimHoldKey = false, AimPrediction = 0.12,
    AimTeamCheck = true, AimWallCheck = false,
    SilentAim = false, AuraEnabled = false,

    ESPEnabled = false, ESPLines = true, ESPBox = true,
    ESPName = true, ESPDistance = true, ESPHealth = true,
    ESPTeammate = false, ESPHighlight = true,

    SpeedEnabled = false, SpeedValue = 100, FakeSpeed = 16,
    InfJump = false,

    -- MỚI: Invisible
    Invisible = false,
    InvisHideName = true,
    InvisNoShadow = true,
}
local C = getgenv().LK6_CFG

-- ================= HÀM NHÂN VẬT =================
local function getParts(plr)
    local char = plr.Character
    if not char then return nil end

    local hum = char:FindFirstChildOfClass("Humanoid")
        or char:FindFirstChildWhichIsA("Humanoid", true)
    local head = char:FindFirstChild("Head")
        or char:FindFirstChild("head")
        or char:FindFirstChild("UpperTorso")
    local root = char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("UpperTorso")
        or char.PrimaryPart

    if not root then
        for _, desc in ipairs(char:GetDescendants()) do
            if desc:IsA("BasePart") then
                local n = desc.Name:lower()
                if n:find("root") or n:find("humanoid") or n:find("torso") then
                    root = desc
                    break
                end
            end
        end
    end

    local headPos, rootPos
    if head and head:IsA("BasePart") then
        headPos = head.Position
    else
        local ok, pivot = pcall(function() return char:GetPivot().Position end)
        headPos = ok and (pivot + Vector3.new(0, 1.5, 0)) or nil
    end

    if root and root:IsA("BasePart") then
        rootPos = root.Position
    else
        local ok, pivot = pcall(function() return char:GetPivot().Position end)
        rootPos = ok and pivot or nil
    end

    if not headPos or not rootPos then return nil end
    return char, hum, head, root, headPos, rootPos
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
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)

    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= LP then
            local char, hum, _, _, headPos, _ = getParts(v)
            if char and hum and hum.Health > 0 and headPos then
                if not (C.AimTeamCheck and isTeammate(v)) then
                    local sp, onScreen = cam:WorldToViewportPoint(headPos)
                    if onScreen then
                        local dist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if dist < shortest then
                            if C.AimWallCheck then
                                local dir = headPos - cam.CFrame.Position
                                local okR, hit = pcall(function()
                                    local rp = RaycastParams.new()
                                    rp.FilterDescendantsInstances = {LP.Character}
                                    rp.FilterType = Enum.RaycastFilterType.Exclude
                                    return WS:Raycast(cam.CFrame.Position, dir, rp)
                                end)
                                if okR and hit and not hit.Instance:IsDescendantOf(char) then
                                    dist = math.huge
                                end
                            end
                            if dist < shortest then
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

-- ================= HỆ THỐNG INVISIBLE =================
local invisSaved = {}
local invisConn = nil

local function hideOneDesc(desc)
    if desc:IsA("BasePart") then
        if not invisSaved[desc] then
            invisSaved[desc] = {
                T = desc.Transparency,
                L = desc.LocalTransparencyModifier,
                S = desc.CastShadow,
            }
        end
        pcall(function() desc.LocalTransparencyModifier = 1 end)
        pcall(function() desc.Transparency = 1 end)
        if C.InvisNoShadow then
            pcall(function() desc.CastShadow = false end)
        end
    elseif desc:IsA("Decal") or desc:IsA("Texture") then
        if not invisSaved[desc] then
            invisSaved[desc] = { T = desc.Transparency }
        end
        pcall(function() desc.Transparency = 1 end)
    elseif desc:IsA("Trail") or desc:IsA("ParticleEmitter") or desc:IsA("Smoke")
        or desc:IsA("Fire") or desc:IsA("Sparkles") or desc:IsA("Beam") then
        if not invisSaved[desc] then
            invisSaved[desc] = { E = desc.Enabled }
        end
        pcall(function() desc.Enabled = false end)
    elseif desc:IsA("ForceField") or desc:IsA("Highlight") then
        if not invisSaved[desc] then
            invisSaved[desc] = { V = desc.Visible or desc.Enabled }
        end
        pcall(function() desc.Visible = false end)
        pcall(function() desc.Enabled = false end)
    elseif desc:IsA("BillboardGui") then
        -- Không đụng tới ESP của người khác; chỉ ẩn GUI con của chính nhân vật mình
        if LP.Character and desc:IsDescendantOf(LP.Character) then
            if not invisSaved[desc] then
                invisSaved[desc] = { E = desc.Enabled }
            end
            pcall(function() desc.Enabled = false end)
        end
    end
end

local function applyInvisible(enable)
    local char = LP.Character
    if not char then return end

    if enable then
        -- Ẩn toàn bộ part/decal/trail/particle trên nhân vật
        for _, desc in ipairs(char:GetDescendants()) do
            hideOneDesc(desc)
        end

        -- Ẩn tên & thanh máu của bản thân
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and not invisSaved[hum] then
            invisSaved[hum] = {
                D = hum.DisplayDistanceType,
                H = hum.HealthDisplayType,
                ND = hum.NameDisplayDistance,
                HD = hum.HealthDisplayDistance,
            }
        end
        if hum and C.InvisHideName then
            pcall(function()
                hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                hum.NameDisplayDistance = 0
                hum.HealthDisplayDistance = 0
            end)
        end

        -- Lắng nghe DescendantAdded để ẩn cả vũ khí/phụ kiện nhặt thêm sau này
        if invisConn then
            pcall(function() invisConn:Disconnect() end)
            invisConn = nil
        end
        invisConn = char.DescendantAdded:Connect(function(desc)
            if getgenv().LK6_CFG and getgenv().LK6_CFG.Invisible then
                hideOneDesc(desc)
            end
        end)
        table.insert(getgenv().LK6_CONNS, invisConn)
    else
        -- Khôi phục thuộc tính gốc
        for obj, data in pairs(invisSaved) do
            pcall(function()
                if obj:IsA("BasePart") then
                    if data.T ~= nil then obj.Transparency = data.T end
                    if data.L ~= nil then obj.LocalTransparencyModifier = data.L end
                    if data.S ~= nil then obj.CastShadow = data.S end
                elseif obj:IsA("Decal") or obj:IsA("Texture") then
                    if data.T ~= nil then obj.Transparency = data.T end
                elseif obj:IsA("Trail") or obj:IsA("ParticleEmitter") or obj:IsA("Smoke")
                    or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Beam") then
                    if data.E ~= nil then obj.Enabled = data.E end
                elseif obj:IsA("ForceField") or obj:IsA("Highlight") then
                    if data.V ~= nil then obj.Visible = data.V end
                    if data.V ~= nil then obj.Enabled = data.V end
                elseif obj:IsA("BillboardGui") then
                    if data.E ~= nil then obj.Enabled = data.E end
                elseif obj:IsA("Humanoid") then
                    if data.D then obj.DisplayDistanceType = data.D end
                    if data.H then obj.HealthDisplayType = data.H end
                    if data.ND then obj.NameDisplayDistance = data.ND end
                    if data.HD then obj.HealthDisplayDistance = data.HD end
                end
            end)
        end
        invisSaved = {}
        if invisConn then
            pcall(function() invisConn:Disconnect() end)
            invisConn = nil
        end
    end
end

-- ================= METATABLE HOOK =================
local holdingRMB = false
local inHook = false

if not getgenv().LK6_HOOKED then
    getgenv().LK6_HOOKED = true
    pcall(function()
        local mt = getrawmetatable(game)
        local oldIndex, oldNewIndex, oldNamecall = mt.__index, mt.__newindex, mt.__namecall
        setreadonly(mt, false)

        mt.__index = newcclosure(function(self, key)
            if not inHook and not checkcaller() and typeof(self) == "Instance"
               and self:IsA("Humanoid") and isMyChar(self) then
                if C.SpeedEnabled and key == "WalkSpeed" then
                    return C.FakeSpeed
                end
            end
            return oldIndex(self, key)
        end)

        mt.__newindex = newcclosure(function(self, key, val)
            if not inHook and not checkcaller() and typeof(self) == "Instance" then
                local cfg = getgenv().LK6_CFG
                if cfg and cfg.Invisible and isMyChar(self) then
                    if (self:IsA("BasePart")) and (key == "Transparency" or key == "LocalTransparencyModifier") then
                        val = 1
                    elseif self:IsA("BasePart") and key == "CastShadow" and cfg.InvisNoShadow then
                        val = false
                    elseif (self:IsA("Decal") or self:IsA("Texture")) and key == "Transparency" then
                        val = 1
                    end
                end
                if cfg and cfg.SpeedEnabled and self:IsA("Humanoid") and isMyChar(self) and key == "WalkSpeed" then
                    return oldNewIndex(self, key, cfg.SpeedValue)
                end
            end
            return oldNewIndex(self, key, val)
        end)

        mt.__namecall = newcclosure(function(self, ...)
            if not inHook and not checkcaller() then
                local method = getnamecallmethod()
                if C.SilentAim and (method == "Raycast" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList") then
                    local args = {...}
                    local origin, direction = args[1], args[2]
                    if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                        local target = getClosestPlayer()
                        if target then
                            local _, _, _, _, headPos = getParts(target)
                            if headPos then
                                inHook = true
                                args[2] = (headPos - origin).Unit * direction.Magnitude
                                local res = oldNamecall(self, unpack(args))
                                inHook = false
                                return res
                            end
                        end
                    elseif typeof(origin) == "Ray" then
                        local target = getClosestPlayer()
                        if target then
                            local _, _, _, _, headPos = getParts(target)
                            if headPos then
                                inHook = true
                                args[1] = Ray.new(origin.Origin, (headPos - origin.Origin).Unit * origin.Direction.Magnitude)
                                local res = oldNamecall(self, unpack(args))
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

-- ================= AIMBOT / AURA LOOP =================
table.insert(getgenv().LK6_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if not gp and input.UserInputType == Enum.UserInputType.MouseButton2 then
        holdingRMB = true
    end
end))
table.insert(getgenv().LK6_CONNS, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        holdingRMB = false
    end
end))

table.insert(getgenv().LK6_CONNS, RunService.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local shouldAim = C.AuraEnabled or (C.AimEnabled and (not C.AimHoldKey or holdingRMB))
    if not shouldAim then return end
    local target = getClosestPlayer()
    if target then
        local _, _, _, _, headPos = getParts(target)
        local _, _, _, root, _, rootPos = getParts(target)
        if headPos and rootPos then
            local vel = root and root.AssemblyLinearVelocity or Vector3.zero
            local aimPos = headPos + (vel * C.AimPrediction)
            cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, aimPos), C.AimSmooth)
        end
    end
end))

-- ================= INFINITE JUMP + SPEED + INVIS WATCHDOG =================
local lastInvisCheck = 0

table.insert(getgenv().LK6_CONNS, UIS.JumpRequest:Connect(function()
    if C.InfJump then
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

table.insert(getgenv().LK6_CONNS, RunService.Heartbeat:Connect(function()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if C.SpeedEnabled then hum.WalkSpeed = C.SpeedValue end
        if C.InfJump and UIS:IsKeyDown(Enum.KeyCode.Space)
           and hum:GetState() == Enum.HumanoidStateType.Freefall then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end

    -- Watchdog invisible: kiểm tra mỗi 0.15s để re-apply nếu game cố đổi lại
    if C.Invisible and char then
        local now = os.clock()
        if now - lastInvisCheck > 0.15 then
            lastInvisCheck = now
            -- Chỉ re-apply nhanh các BasePart chính (tránh lag)
            for _, desc in ipairs(char:GetDescendants()) do
                if desc:IsA("BasePart") and desc.Transparency ~= 1 then
                    hideOneDesc(desc)
                elseif desc:IsA("Decal") and desc.Transparency ~= 1 then
                    hideOneDesc(desc)
                end
            end
            if hum and C.InvisHideName and hum.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
                pcall(function()
                    hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                end)
            end
        end
    end
end))

table.insert(getgenv().LK6_CONNS, LP.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and C.SpeedEnabled then hum.WalkSpeed = C.SpeedValue end
    if C.Invisible then
        invisSaved = {}
        applyInvisible(true)
    end
end))

-- ================= ESP =================
local ESP = getgenv().LK6_ESP
local safeParent = getSafeParent()

local ESPScreen = Instance.new("ScreenGui")
ESPScreen.Name = "LK_ESP_GUI"
ESPScreen.ResetOnSpawn = false
ESPScreen.IgnoreGuiInset = true
ESPScreen.DisplayOrder = 2147483647
ESPScreen.Parent = safeParent

local function createESP(plr)
    if plr == LP or ESP[plr] then return end
    local d = {}

    local bb = Instance.new("BillboardGui")
    bb.Name = "E_" .. tostring(math.random(10000, 99999))
    bb.Size = UDim2.new(0, 150, 0, 50)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    pcall(function() bb.MaxDistance = 100000 end)
    bb.Parent = safeParent

    local nl = Instance.new("TextLabel")
    nl.Size = UDim2.new(1, 0, 0, 18)
    nl.BackgroundTransparency = 1
    nl.Text = plr.Name
    nl.TextColor3 = Color3.fromRGB(255, 80, 80)
    nl.TextStrokeTransparency = 0
    nl.Font = Enum.Font.SourceSansBold
    nl.TextSize = 15
    nl.Parent = bb

    local dl = Instance.new("TextLabel")
    dl.Size = UDim2.new(1, 0, 0, 14)
    dl.Position = UDim2.new(0, 0, 0, 17)
    dl.BackgroundTransparency = 1
    dl.Text = "0m"
    dl.TextColor3 = Color3.fromRGB(255, 255, 0)
    dl.TextStrokeTransparency = 0
    dl.Font = Enum.Font.SourceSans
    dl.TextSize = 12
    dl.Parent = bb

    local hbg = Instance.new("Frame")
    hbg.Size = UDim2.new(1, -20, 0, 5)
    hbg.Position = UDim2.new(0, 10, 1, -6)
    hbg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    hbg.BorderSizePixel = 1
    hbg.Parent = bb

    local hb = Instance.new("Frame")
    hb.Size = UDim2.new(1, 0, 1, 0)
    hb.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    hb.BorderSizePixel = 0
    hb.Parent = hbg

    d.Billboard, d.NameLbl, d.DistLbl, d.HpBar = bb, nl, dl, hb

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    line.BorderSizePixel = 0
    line.Size = UDim2.new(0, 0, 0, 2)
    line.Visible = false
    line.ZIndex = 100
    line.Parent = ESPScreen
    d.Line = line

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 1
    box.BorderColor3 = Color3.fromRGB(0, 255, 255)
    box.Size = UDim2.new(0, 0, 0, 0)
    box.Visible = false
    box.ZIndex = 101
    box.Parent = ESPScreen
    d.Box = box

    pcall(function()
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(255, 0, 0)
        hl.FillTransparency = 0.7
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = false
        hl.Parent = safeParent
        d.HL = hl
    end)

    ESP[plr] = d
end

local function removeESP(plr)
    local d = ESP[plr]
    if not d then return end
    for _, k in ipairs({"Billboard", "Line", "Box", "HL"}) do
        local obj = d[k]
        if obj then pcall(function() obj:Destroy() end) end
    end
    ESP[plr] = nil
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
table.insert(getgenv().LK6_CONNS, Players.PlayerAdded:Connect(function(p)
    task.wait(0.3)
    createESP(p)
end))
table.insert(getgenv().LK6_CONNS, Players.PlayerRemoving:Connect(removeESP))

table.insert(getgenv().LK6_CONNS, RunService.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position
    local vp = cam.ViewportSize
    local from = Vector2.new(vp.X / 2, vp.Y)

    for plr, d in pairs(ESP) do
        if plr.Parent then
            local char, hum, head, root, headPos, rootPos = getParts(plr)
            local alive = hum and hum.Health > 0
            local mate = isTeammate(plr)
            local show = C.ESPEnabled and alive and headPos and rootPos and plr ~= LP
            if show and mate and not C.ESPTeammate then show = false end

            if d.Billboard and not d.Billboard.Parent then
                d.Billboard.Parent = safeParent
            end
            if d.Billboard then
                d.Billboard.Enabled = show
                if show then
                    d.Billboard.Adornee = (head and head:IsA("BasePart")) and head
                        or ((root and root:IsA("BasePart")) and root or nil)
                    if d.NameLbl then d.NameLbl.Visible = C.ESPName; d.NameLbl.Text = plr.Name end
                    if d.DistLbl then
                        d.DistLbl.Visible = C.ESPDistance
                        d.DistLbl.Text = string.format("%dm", math.floor((camPos - headPos).Magnitude))
                    end
                    if d.HpBar and hum then
                        d.HpBar.Visible = C.ESPHealth
                        d.HpBar.Size = UDim2.new(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1), 0, 1, 0)
                    end
                end
            end

            if show then
                local sp, onScreen = cam:WorldToViewportPoint(headPos)
                local rp = cam:WorldToViewportPoint(rootPos)
                if onScreen then
                    if d.Line then
                        if C.ESPLines then
                            local to = Vector2.new(sp.X, sp.Y)
                            local delta = to - from
                            local length = delta.Magnitude
                            local mid = (from + to) / 2
                            d.Line.Position = UDim2.fromOffset(mid.X, mid.Y)
                            d.Line.Size = UDim2.new(0, length, 0, 2)
                            d.Line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                            d.Line.Visible = true
                            d.Line.BackgroundColor3 = mate and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
                        else d.Line.Visible = false end
                    end
                    if d.Box then
                        if C.ESPBox then
                            local h = math.abs(sp.Y - rp.Y) * 2.4
                            local w = h * 0.65
                            if h < 20 then h = 20; w = 13 end
                            d.Box.Position = UDim2.fromOffset(sp.X - w / 2, sp.Y - h / 4)
                            d.Box.Size = UDim2.new(0, w, 0, h)
                            d.Box.BorderColor3 = mate and Color3.fromRGB(0,255,0) or Color3.fromRGB(0,255,255)
                            d.Box.Visible = true
                        else d.Box.Visible = false end
                    end
                else
                    if d.Line then d.Line.Visible = false end
                    if d.Box then d.Box.Visible = false end
                end
            else
                if d.Line then d.Line.Visible = false end
                if d.Box then d.Box.Visible = false end
            end

            if d.HL then
                d.HL.Enabled = show and C.ESPHighlight
                if show and char then d.HL.Adornee = char end
            end
        end
    end
end))

-- ================= GIAO DIỆN =================
local gui = Instance.new("ScreenGui")
gui.Name = "LK6_GUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 2147483600
gui.Parent = safeParent

local main = Instance.new("Frame")
main.Name = "MainFrame"
main.Size = UDim2.new(0, 280, 0, 440)
main.Position = UDim2.new(0.5, -140, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
main.BorderSizePixel = 2
main.BorderColor3 = Color3.fromRGB(170, 0, 255)
main.Active = true
main.Parent = gui
pcall(function()
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = main
end)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.BackgroundColor3 = Color3.fromRGB(30, 22, 42)
topBar.BorderSizePixel = 0
topBar.Parent = main
pcall(function()
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = topBar
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -76, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "LKIMLAMDEV HUB V6"
title.TextColor3 = Color3.fromRGB(210, 140, 255)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 30, 0, 26)
minBtn.Position = UDim2.new(1, -68, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(90, 50, 150)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.SourceSansBold
minBtn.TextSize = 18
minBtn.AutoButtonColor = false
minBtn.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.TextSize = 18
closeBtn.AutoButtonColor = false
closeBtn.Parent = topBar

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 32)
tabBar.Position = UDim2.new(0, 0, 0, 36)
tabBar.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
tabBar.BorderSizePixel = 0
tabBar.Parent = main

local function makeTabButton(name, posX)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 88, 1, 0)
    b.Position = UDim2.new(0, posX, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
    b.Text = name
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 12
    b.AutoButtonColor = false
    b.Parent = tabBar
    return b
end

local tabAim  = makeTabButton("AIM", 2)
local tabEsp  = makeTabButton("ESP", 92)
local tabMove = makeTabButton("MOVE", 182)

local contentHolder = Instance.new("Frame")
contentHolder.Size = UDim2.new(1, 0, 1, -68)
contentHolder.Position = UDim2.new(0, 0, 0, 68)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = main

local function createScrollPage()
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, 0, 1, 0)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 3
    sf.ScrollBarImageColor3 = Color3.fromRGB(170, 0, 255)
    sf.CanvasSize = UDim2.new(0, 0, 0, 400)
    sf.Parent = contentHolder

    local lay = Instance.new("UIListLayout")
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Padding = UDim.new(0, 5)
    lay.Parent = sf

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.Parent = sf

    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        sf.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 20)
    end)
    return sf
end

local pageAim  = createScrollPage()
local pageEsp  = createScrollPage()
local pageMove = createScrollPage()

pageAim.Visible = true
pageEsp.Visible = false
pageMove.Visible = false

local function setActiveTab(active)
    pageAim.Visible  = (active == tabAim)
    pageEsp.Visible  = (active == tabEsp)
    pageMove.Visible = (active == tabMove)
    tabAim.BackgroundColor3  = (active == tabAim)  and Color3.fromRGB(120, 40, 200) or Color3.fromRGB(40, 30, 60)
    tabEsp.BackgroundColor3  = (active == tabEsp)  and Color3.fromRGB(120, 40, 200) or Color3.fromRGB(40, 30, 60)
    tabMove.BackgroundColor3 = (active == tabMove) and Color3.fromRGB(120, 40, 200) or Color3.fromRGB(40, 30, 60)
end
setActiveTab(tabAim)
tabAim.MouseButton1Click:Connect(function() setActiveTab(tabAim) end)
tabEsp.MouseButton1Click:Connect(function() setActiveTab(tabEsp) end)
tabMove.MouseButton1Click:Connect(function() setActiveTab(tabMove) end)

local function addSection(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 22)
    l.BackgroundColor3 = Color3.fromRGB(35, 25, 50)
    l.Text = "  " .. text
    l.TextColor3 = Color3.fromRGB(200, 150, 255)
    l.Font = Enum.Font.SourceSansBold
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function addToggle(parent, label, key, onChanged)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = C[key] and Color3.fromRGB(120, 40, 200) or Color3.fromRGB(45, 45, 55)
    b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 12
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Font = Enum.Font.SourceSans
    b.AutoButtonColor = false
    b.Parent = parent
    b.MouseButton1Click:Connect(function()
        C[key] = not C[key]
        b.BackgroundColor3 = C[key] and Color3.fromRGB(120, 40, 200) or Color3.fromRGB(45, 45, 55)
        b.Text = "  " .. label .. ": " .. (C[key] and "ON" or "OFF")
        if onChanged then pcall(onChanged, C[key]) end
    end)
    return b
end

local function addSlider(parent, label, key, min, max, suffix)
    suffix = suffix or ""
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 44)
    container.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
    container.BorderSizePixel = 0
    container.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 18)
    lbl.Position = UDim2.new(0, 6, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. ": " .. tostring(C[key]) .. suffix
    lbl.TextColor3 = Color3.fromRGB(210, 220, 255)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.SourceSans
    lbl.Parent = container

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -16, 0, 6)
    track.Position = UDim2.new(0, 8, 0, 26)
    track.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
    track.BorderSizePixel = 0
    track.Parent = container

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(170, 0, 255)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = track

    local draggingS = false
    local function updateFromX(x)
        local absPos = track.AbsolutePosition.X
        local absSize = track.AbsoluteSize.X
        local pct = math.clamp((x - absPos) / math.max(absSize, 1), 0, 1)
        local val = min + (max - min) * pct
        val = math.floor(val + 0.5)
        C[key] = val
        lbl.Text = label .. ": " .. tostring(val) .. suffix
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingS = true
            updateFromX(input.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if draggingS and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if draggingS and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            draggingS = false
        end
    end)

    local initPct = math.clamp((C[key] - min) / math.max(max - min, 1), 0, 1)
    fill.Size = UDim2.new(initPct, 0, 1, 0)
    knob.Position = UDim2.new(initPct, 0, 0.5, 0)
    return container
end

-- ===== TAB AIM =====
addSection(pageAim, "AIMBOT")
addToggle(pageAim, "Bật Aimbot", "AimEnabled")
addToggle(pageAim, "Giữ chuột phải mới Aim", "AimHoldKey")
addSlider(pageAim, "Smooth", "AimSmooth", 0.05, 1, "")
addSlider(pageAim, "FOV", "AimFOV", 50, 600, "px")
addSlider(pageAim, "Prediction", "AimPrediction", 0, 0.5, "s")
addToggle(pageAim, "Bỏ qua đồng đội", "AimTeamCheck")
addToggle(pageAim, "Wall Check", "AimWallCheck")

addSection(pageAim, "AIM AURA (Tự khóa liên tục)")
addToggle(pageAim, "Bật Aim Aura", "AuraEnabled")

addSection(pageAim, "SILENT AIM (Đạn vòng vào đầu)")
addToggle(pageAim, "Bật Silent Aim", "SilentAim")

-- ===== TAB ESP =====
addSection(pageEsp, "ESP")
addToggle(pageEsp, "Bật ESP", "ESPEnabled")
addToggle(pageEsp, "Line (Đường kẻ)", "ESPLines")
addToggle(pageEsp, "Box (Khung bao)", "ESPBox")
addToggle(pageEsp, "Tên người chơi", "ESPName")
addToggle(pageEsp, "Khoảng cách", "ESPDistance")
addToggle(pageEsp, "Thanh máu", "ESPHealth")
addToggle(pageEsp, "Highlight (Chams)", "ESPHighlight")
addToggle(pageEsp, "Hiện cả đồng đội", "ESPTeammate")

-- ===== TAB MOVE + INVISIBLE =====
addSection(pageMove, "SPEED BYPASS")
addToggle(pageMove, "Bật Speed Hack", "SpeedEnabled")
addSlider(pageMove, "Tốc độ", "SpeedValue", 16, 1000, " studs/s")

addSection(pageMove, "INFINITE JUMP")
addToggle(pageMove, "Bật Infinite Jump", "InfJump")

addSection(pageMove, "INVISIBLE / STEALTH")
addToggle(pageMove, "Bật Invisible (Tàng hình)", "Invisible", function(state)
    if state then
        invisSaved = {}
        applyInvisible(true)
    else
        applyInvisible(false)
    end
end)
addToggle(pageMove, "Ẩn tên & thanh máu bản thân", "InvisHideName", function()
    if C.Invisible then applyInvisible(true) end
end)
addToggle(pageMove, "Tắt bóng đổ (No Shadow)", "InvisNoShadow", function()
    if C.Invisible then applyInvisible(true) end
end)

-- ================= THU NHỎ / ẨN MENU / EYE BUTTON =================
local minimized = false
local function setMinimized(state)
    minimized = state
    main.Size = state and UDim2.new(0, 280, 0, 36) or UDim2.new(0, 280, 0, 440)
    contentHolder.Visible = not state
    tabBar.Visible = not state
    minBtn.Text = state and "+" or "-"
end
minBtn.MouseButton1Click:Connect(function() setMinimized(not minimized) end)

local function toggleMenuVisibility()
    main.Visible = not main.Visible
end
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)

-- Kéo thả menu
local dragging, dragStart, startPos
topBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Eye button nổi
local eyeGui = Instance.new("ScreenGui")
eyeGui.Name = "LK6_EYE"
eyeGui.ResetOnSpawn = false
eyeGui.IgnoreGuiInset = true
eyeGui.DisplayOrder = 2147483640
eyeGui.Parent = safeParent

local eyeBtn = Instance.new("TextButton")
eyeBtn.Size = UDim2.new(0, 46, 0, 46)
eyeBtn.Position = UDim2.new(0, 20, 0.5, -23)
eyeBtn.BackgroundColor3 = Color3.fromRGB(25, 20, 35)
eyeBtn.BorderSizePixel = 2
eyeBtn.BorderColor3 = Color3.fromRGB(180, 0, 255)
eyeBtn.Text = "👁"
eyeBtn.TextColor3 = Color3.fromRGB(210, 140, 255)
eyeBtn.TextSize = 22
eyeBtn.Font = Enum.Font.SourceSansBold
eyeBtn.AutoButtonColor = false
eyeBtn.Parent = eyeGui
pcall(function()
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5, 0); c.Parent = eyeBtn
end)

local eyeDrag, eyeDragStart, eyeStartPos
eyeBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        eyeDrag = true; eyeDragStart = input.Position; eyeStartPos = eyeBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then eyeDrag = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if eyeDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - eyeDragStart
        if d.Magnitude > 5 then
            eyeBtn.Position = UDim2.new(eyeStartPos.X.Scale, eyeStartPos.X.Offset + d.X, eyeStartPos.Y.Scale, eyeStartPos.Y.Offset + d.Y)
        end
    end
end)
eyeBtn.MouseButton1Click:Connect(toggleMenuVisibility)

-- 3-finger toggle
local activeTouches = {}
local threeFingerLock = false
local function countTouches()
    local c = 0
    for _ in pairs(activeTouches) do c += 1 end
    return c
end
table.insert(getgenv().LK6_CONNS, UIS.TouchStarted:Connect(function(input)
    activeTouches[input] = true
    if countTouches() >= 3 and not threeFingerLock then
        threeFingerLock = true
        toggleMenuVisibility()
    end
end))
table.insert(getgenv().LK6_CONNS, UIS.TouchEnded:Connect(function(input)
    activeTouches[input] = nil
    if countTouches() < 3 then threeFingerLock = false end
end))
table.insert(getgenv().LK6_CONNS, UIS.WindowFocusReleased:Connect(function()
    activeTouches = {}; threeFingerLock = false
end))

table.insert(getgenv().LK6_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.K then
        toggleMenuVisibility()
    end
end))

notify("LKIMLAMDEV HUB V6", "Đã thêm Invisible! Bật ở tab MOVE. Nút 👁 hoặc chạm 3 ngón để ẩn/hiện menu.")
