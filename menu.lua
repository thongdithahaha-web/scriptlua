-- =====================================================================
-- LKIMLAMDEV V9 — FREE FIRE STYLE SNAP AIM
-- Tap anywhere (or right half) → tâm lia ngay vào đầu địch trong FOV
-- Kèm FOV Circle, Snap Lock, Auto Fire, ESP, Speed, InfJump, Magic Bullet
-- ⚠️ REJOIN GAME nếu đã chạy V7/V8
-- =====================================================================

if (getgenv().LK7_HOOKED or getgenv().LK8_HOOKED) and not getgenv().LK9_FORCE then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "LK9: Cần Rejoin",
        Text = "Hook cũ (V7/V8) còn sót. Thoát game vào lại rồi chạy V9.",
        Duration = 8,
    })
    return
end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local WS         = game:GetService("Workspace")
local CG         = game:GetService("CoreGui")
local VU         = game:GetService("VirtualUser")
local LP         = Players.LocalPlayer
local Mouse      = LP:GetMouse()

local newcclosure = newcclosure or function(f) return f end
local checkcaller = checkcaller or function() return false end

-- ============== CLEANUP ==============
if getgenv().LK9_CONNS then
    for _, c in ipairs(getgenv().LK9_CONNS) do pcall(function() c:Disconnect() end) end
end
getgenv().LK9_CONNS = {}

pcall(function() RunService:UnbindFromRenderStep("LK9_SNAP") end)
pcall(function() RunService:UnbindFromRenderStep("LK9_AIM") end)

for _, p in ipairs({CG, LP:FindFirstChild("PlayerGui")}) do
    if p then
        for _, o in ipairs(p:GetChildren()) do
            if o.Name:match("^LK%d?_") or o.Name == "LK8_GUI" or o.Name == "LK8_EYE"
               or o.Name == "LK8_FOV" or o.Name == "LK8_ESP_GUI" then
                pcall(function() o:Destroy() end)
            end
        end
    end
end

-- ============== CONFIG ==============
getgenv().LK9_CFG = getgenv().LK9_CFG or {
    -- SNAP AIM (main feature)
    SnapEnabled = true,
    SnapOnTap = true,           -- tap màn hình → snap
    SnapRightHalf = true,       -- chỉ tap nửa phải (tránh joystick trái); tắt = tap bất kỳ đâu
    SnapFOV = 240,              -- bán kính FOV (pixel từ tâm)
    SnapLockDuration = 0.5,     -- giữ lock bao lâu sau snap (giây)
    SnapSmooth = 0.55,          -- 0 = snap tức thời; 0.55 = mượt nhanh
    SnapPrediction = 0.12,
    SnapCooldown = 0.25,        -- thời gian tối thiểu giữa 2 lần snap
    SnapAutoFire = true,        -- tự bắn sau khi snap
    SnapTeamCheck = true,
    SnapWallCheck = false,

    -- AUTO AIM (kiểu aimbot truyền thống: khoá liên tục khi giữ nút hoặc bật aura)
    AuraEnabled = false,        -- tự khoá liên tục không cần tap
    AuraSmooth = 0.4,
    AuraAutoFire = true,
    AuraFireRate = 0.08,
    AuraPrediction = 0.12,
    AuraTeamCheck = true,

    -- MAGIC BULLET (đạn vào đầu)
    SilentAim = false,
    MagicBullet = false,

    -- ESP
    ESPEnabled = false, ESPLines = true, ESPBox = true,
    ESPName = true, ESPDistance = true, ESPHealth = true,
    ESPTeammate = false, ESPHighlight = true,
    ESPMaxDist = 1500,

    -- MOVE
    SpeedEnabled = false, SpeedValue = 100, FakeSpeed = 16,
    InfJump = false,

    -- UI
    ShowFOV = true,
    Debug = false,
}
local C = getgenv().LK9_CFG

local function notify(t, x, d)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = t, Text = x, Duration = d or 5
        })
    end)
end

local function safeParent()
    local ok, hui = pcall(function()
        if gethui then return gethui() end
        if protect_gui then return protect_gui() end
    end)
    if ok and hui then return hui end
    local ok2, cg = pcall(function() return CG end)
    if ok2 and cg then return cg end
    return LP:WaitForChild("PlayerGui")
end
local PARENT = safeParent()

-- ============== TARGET COLLECTION (từ V8) ==============
local function getModelParts(model)
    if not model or not model:IsA("Model") then return nil end
    local hum = model:FindFirstChildOfClass("Humanoid")
        or model:FindFirstChildWhichIsA("Humanoid", true)
    local head = model:FindFirstChild("Head")
        or model:FindFirstChild("head")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
    local root = model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Torso")
        or model:FindFirstChild("UpperTorso")
        or model.PrimaryPart

    local parts = {}
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then
            table.insert(parts, d)
            local n = d.Name:lower()
            if not root and (n:find("root") or n:find("torso") or n:find("humanoid")) then root = d end
            if not head and (n:find("head") or n:find("skull")) then head = d end
        end
    end
    if #parts == 0 then return nil end
    if not head then
        table.sort(parts, function(a, b) return a.Position.Y > b.Position.Y end)
        head = parts[1]
    end
    if not root then root = parts[math.ceil(#parts / 2)] end

    local hp, mhp = 100, 100
    if hum then hp, mhp = hum.Health, math.max(hum.MaxHealth, 1)
    else
        local ah = model:GetAttribute("Health") or model:GetAttribute("HP")
        local am = model:GetAttribute("MaxHealth") or model:GetAttribute("MaxHP")
        if type(ah) == "number" then hp = ah end
        if type(am) == "number" and am > 0 then mhp = am end
    end
    local dead = (hum and hum.Health <= 0) or (model:GetAttribute("Dead") == true)
    return {
        model = model, hum = hum, head = head, root = root,
        headPos = head.Position, rootPos = root.Position,
        hp = hp, mhp = mhp, dead = dead
    }
end

local function isMyModel(m)
    local mc = LP.Character
    if not mc or not m then return false end
    if m == mc then return true end
    local ok, r = pcall(function() return m:IsDescendantOf(mc) end)
    return ok and r
end

local function ownerOf(model)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character == model then return p end
    end
    local a = model:GetAttribute("Player") or model:GetAttribute("Owner")
    if typeof(a) == "Instance" and a:IsA("Player") then return a end
    return nil
end

local function isMate(p)
    if not p then return false end
    if not LP.Team or not p.Team then return false end
    return LP.Team == p.Team
end

local function collectTargets()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local info = getModelParts(p.Character)
            if info and not info.dead then
                info.player = p
                t[p.Character] = info
            end
        end
    end
    for _, o in ipairs(WS:GetDescendants()) do
        if o:IsA("Model") and not t[o] and not isMyModel(o) then
            local hasHum = o:FindFirstChildOfClass("Humanoid") ~= nil
            local named = o.Name:find("Character") or o.Name:find("Player") or o.Name:find("Rig")
            if hasHum or named then
                local info = getModelParts(o)
                if info and not info.dead then
                    info.player = ownerOf(o)
                    t[o] = info
                end
            end
        end
    end
    return t
end

-- Tìm địch gần tâm nhất trong vòng FOV (dùng FOV config)
local function bestTarget(useAuraCfg)
    local cam = WS.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local fov = useAuraCfg and C.SnapFOV or C.SnapFOV
    local teamCheck = useAuraCfg and C.AuraTeamCheck or C.SnapTeamCheck
    local wallCheck = C.SnapWallCheck
    local best, bestD = nil, fov

    local t = collectTargets()
    for _, info in pairs(t) do
        if not (teamCheck and info.player and isMate(info.player)) then
            local sp, onS = cam:WorldToViewportPoint(info.headPos)
            if onS then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d < bestD then
                    local pass = true
                    if wallCheck then
                        local dir = info.headPos - cam.CFrame.Position
                        local ok, hit = pcall(function()
                            local rp = RaycastParams.new()
                            rp.FilterDescendantsInstances = {LP.Character}
                            rp.FilterType = Enum.RaycastFilterType.Exclude
                            return WS:Raycast(cam.CFrame.Position, dir, rp)
                        end)
                        if ok and hit and not hit.Instance:IsDescendantOf(info.model) then
                            pass = false
                        end
                    end
                    if pass then
                        bestD = d
                        best = info
                    end
                end
            end
        end
    end
    return best
end

-- ============== HOOKS: SPEED + MAGIC BULLET ==============
local inHook = false
local weaponRemotes = {}

local function refreshWeaponRemotes()
    table.clear(weaponRemotes)
    local char = LP.Character
    if not char then return end
    local kws = {"fire","shoot","attack","hit","damage","bullet","swing","slash","arrow","throw","cast","shot","weapon","gun"}
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            local n = d.Name:lower()
            for _, k in ipairs(kws) do
                if n:find(k) then table.insert(weaponRemotes, d); break end
            end
        end
    end
end
refreshWeaponRemotes()
table.insert(getgenv().LK9_CONNS, LP.CharacterAdded:Connect(function()
    task.wait(0.4); refreshWeaponRemotes()
end))

if not getgenv().LK9_HOOKED then
    getgenv().LK9_HOOKED = true
    pcall(function()
        local mt = getrawmetatable(game)
        local oldIndex, oldNewIndex, oldNamecall = mt.__index, mt.__newindex, mt.__namecall
        setreadonly(mt, false)

        mt.__index = newcclosure(function(self, key)
            if not inHook and not checkcaller() then
                local cfg = getgenv().LK9_CFG
                if cfg and typeof(self) == "Instance" and self:IsA("Humanoid") then
                    local mc = LP.Character
                    if mc and (self == mc or self:IsDescendantOf(mc)) and cfg.SpeedEnabled and key == "WalkSpeed" then
                        return cfg.FakeSpeed
                    end
                end
                if cfg and (cfg.SilentAim or cfg.MagicBullet) and self == Mouse then
                    local t = bestTarget(false)
                    if t then
                        if key == "Hit" then return CFrame.new(t.headPos)
                        elseif key == "Target" then return t.head
                        elseif key == "TargetSurface" then return Enum.NormalId.Front end
                    end
                end
            end
            return oldIndex(self, key)
        end)

        mt.__newindex = newcclosure(function(self, key, val)
            if not inHook and not checkcaller() then
                local cfg = getgenv().LK9_CFG
                if cfg and typeof(self) == "Instance" and self:IsA("Humanoid") then
                    local mc = LP.Character
                    if mc and (self == mc or self:IsDescendantOf(mc)) and cfg.SpeedEnabled and key == "WalkSpeed" then
                        return oldNewIndex(self, key, cfg.SpeedValue)
                    end
                end
            end
            return oldNewIndex(self, key, val)
        end)

        mt.__namecall = newcclosure(function(self, ...)
            if not inHook and not checkcaller() then
                local cfg = getgenv().LK9_CFG
                local method = getnamecallmethod()
                local args = {...}
                if cfg then
                    if (cfg.SilentAim or cfg.MagicBullet)
                       and (method == "Raycast" or method == "FindPartOnRay"
                            or method == "FindPartOnRayWithIgnoreList"
                            or method == "FindPartOnRayWithWhitelist") then
                        local t = bestTarget(false)
                        if t then
                            inHook = true
                            local o, d = args[1], args[2]
                            if typeof(o) == "Vector3" and typeof(d) == "Vector3" then
                                args[2] = (t.headPos - o).Unit * d.Magnitude
                            elseif typeof(o) == "Ray" then
                                args[1] = Ray.new(o.Origin, (t.headPos - o.Origin).Unit * o.Direction.Magnitude)
                            end
                            local res = oldNamecall(self, table.unpack(args))
                            inHook = false
                            return res
                        end
                    end

                    if cfg.MagicBullet and typeof(self) == "Instance"
                       and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction"))
                       and (method == "FireServer" or method == "InvokeServer") then
                        local t = bestTarget(false)
                        if t then
                            local newArgs = table.pack(table.unpack(args))
                            local rewritten = false
                            for i = 1, newArgs.n do
                                local v = newArgs[i]
                                if typeof(v) == "Vector3" then
                                    local nxt = newArgs[i + 1]
                                    if typeof(nxt) == "Vector3" then
                                        newArgs[i + 1] = (t.headPos - v).Unit * nxt.Magnitude
                                        rewritten = true; break
                                    else
                                        newArgs[i] = t.headPos
                                        rewritten = true; break
                                    end
                                elseif typeof(v) == "CFrame" then
                                    newArgs[i] = CFrame.new(t.headPos)
                                    rewritten = true; break
                                elseif typeof(v) == "Instance" and v:IsA("BasePart") then
                                    newArgs[i] = t.head
                                    rewritten = true; break
                                end
                            end
                            if rewritten then
                                inHook = true
                                local res = oldNamecall(self, table.unpack(newArgs, 1, newArgs.n))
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

-- ============== FOV CIRCLE ==============
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "LK9_FOV"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.DisplayOrder = 2147483500
fovGui.Parent = PARENT

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 2
fovCircle.BorderColor3 = Color3.fromRGB(255, 100, 0)
fovCircle.Visible = false
fovCircle.Parent = fovGui
pcall(function()
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = fovCircle
end)

local function updateFOVCircle()
    local size = C.SnapFOV * 2
    fovCircle.Size = UDim2.fromOffset(size, size)
    fovCircle.Visible = C.ShowFOV and (C.SnapEnabled or C.AuraEnabled)
    fovCircle.BorderColor3 = C.AuraEnabled
        and Color3.fromRGB(0, 255, 200)
        or Color3.fromRGB(255, 100, 0)
end
updateFOVCircle()

-- ============== SNAP AIM (MAIN FEATURE) ==============
local lockUntil = 0
local lockedTargetModel = nil
local lastSnapTime = 0

local function trySnap()
    if not C.SnapEnabled then return end
    local now = os.clock()
    if now - lastSnapTime < C.SnapCooldown then return end
    local t = bestTarget(false)
    if not t then return end

    lockedTargetModel = t.model
    lockUntil = now + C.SnapLockDuration
    lastSnapTime = now

    if C.Debug then
        print("[LK9] SNAP → " .. t.model.Name .. " | lock " .. C.SnapLockDuration .. "s")
    end

    -- Auto fire sau khi snap (delay rất ngắn để camera kịp quay)
    if C.SnapAutoFire then
        task.delay(0.02, function()
            pcall(function()
                VU:CaptureController()
                VU:ClickButton1(Vector2.new())
            end)
        end)
    end
end

-- Render loop xử lý lock camera + auto-snap
RunService:BindToRenderStep("LK9_SNAP", Enum.RenderPriority.Camera.Value + 2, function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local cfg = getgenv().LK9_CFG
    if not cfg then return end

    -- Aura: tự khóa liên tục (kiểu aimbot thường)
    if cfg.AuraEnabled then
        local t = bestTarget(true)
        if t then
            local vel = t.root and t.root.AssemblyLinearVelocity or Vector3.zero
            local aimPos = t.headPos + vel * cfg.AuraPrediction
            cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, aimPos), cfg.AuraSmooth)
        end
        return
    end

    -- Snap lock: sau khi tap, bám đầu địch trong thời gian lock
    if os.clock() < lockUntil and lockedTargetModel then
        local info = getModelParts(lockedTargetModel)
        if info and not info.dead and lockedTargetModel.Parent then
            local vel = info.root and info.root.AssemblyLinearVelocity or Vector3.zero
            local aimPos = info.headPos + vel * cfg.SnapPrediction
            local targetCF = CFrame.new(cam.CFrame.Position, aimPos)
            if cfg.SnapSmooth <= 0 then
                cam.CFrame = targetCF
            else
                cam.CFrame = cam.CFrame:Lerp(targetCF, cfg.SnapSmooth)
            end
        else
            lockUntil = 0
            lockedTargetModel = nil
        end
    end
end)

-- ============== INPUT: TAP TO SNAP ==============
local function isPointInGui(pos)
    -- Bỏ qua nếu tap vào menu/eye/snap button (bounds)
    local ok, guiObjs = pcall(function()
        return {
            {parent = PARENT, name = "LK9_GUI"},
            {parent = PARENT, name = "LK9_EYE"},
            {parent = PARENT, name = "LK9_SNAP_BTN"},
        }
    end)
    if not ok then return false end
    for _, g in ipairs(guiObjs) do
        local container = g.parent and g.parent:FindFirstChild(g.name)
        if container then
            for _, child in ipairs(container:GetDescendants()) do
                if child:IsA("GuiObject") and child.Visible then
                    local ap = child.AbsolutePosition
                    local as = child.AbsoluteSize
                    if pos.X >= ap.X and pos.X <= ap.X + as.X
                       and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function handleTap(input)
    if not C.SnapEnabled or not C.SnapOnTap then return end
    local pos = input.Position
    local x, y = pos.X, pos.Y

    -- Bỏ qua nếu tap vào GUI của script
    if isPointInGui(Vector2.new(x, y)) then return end

    if C.SnapRightHalf then
        local cam = WS.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        if x < vp.X / 2 then return end
    end

    trySnap()
end

table.insert(getgenv().LK9_CONNS, UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        handleTap(input)
    end
end))

-- ============== AUTO FIRE CHO AURA ==============
task.spawn(function()
    while true do
        task.wait(math.max(C.AuraFireRate, 0.02))
        local cfg = getgenv().LK9_CFG
        if cfg and cfg.AuraEnabled and cfg.AuraAutoFire then
            local t = bestTarget(true)
            if t then
                pcall(function()
                    VU:CaptureController()
                    VU:ClickButton1(Vector2.new())
                end)
            end
        end
    end
end)

-- ============== INFINITE JUMP + SPEED WATCHDOG ==============
table.insert(getgenv().LK9_CONNS, UIS.JumpRequest:Connect(function()
    if getgenv().LK9_CFG and getgenv().LK9_CFG.InfJump then
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

table.insert(getgenv().LK9_CONNS, RunService.Heartbeat:Connect(function()
    local cfg = getgenv().LK9_CFG
    if not cfg then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if cfg.SpeedEnabled then hum.WalkSpeed = cfg.SpeedValue end
    if cfg.InfJump and UIS:IsKeyDown(Enum.KeyCode.Space)
       and hum:GetState() == Enum.HumanoidStateType.Freefall then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end))

-- ============== ESP (rút gọn, giữ nguyên từ V8) ==============
local ESP = getgenv().LK9_ESP or {}
getgenv().LK9_ESP = ESP

local espScreen = Instance.new("ScreenGui")
espScreen.Name = "LK9_ESP_GUI"
espScreen.ResetOnSpawn = false
espScreen.IgnoreGuiInset = true
espScreen.DisplayOrder = 2147483647
espScreen.Parent = PARENT

local function espEntry(model)
    if ESP[model] then return ESP[model] end
    local d = {}
    local bb = Instance.new("BillboardGui")
    bb.Name = "E_" .. tostring(math.random(10000, 99999))
    bb.Size = UDim2.new(0, 160, 0, 52)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    bb.Parent = PARENT

    local nl = Instance.new("TextLabel")
    nl.Size = UDim2.new(1, 0, 0, 18); nl.BackgroundTransparency = 1
    nl.TextColor3 = Color3.fromRGB(255, 80, 80); nl.TextStrokeTransparency = 0
    nl.Font = Enum.Font.SourceSansBold; nl.TextSize = 15; nl.Parent = bb

    local dl = Instance.new("TextLabel")
    dl.Size = UDim2.new(1, 0, 0, 14); dl.Position = UDim2.new(0, 0, 0, 17)
    dl.BackgroundTransparency = 1; dl.TextColor3 = Color3.fromRGB(255, 255, 0)
    dl.TextStrokeTransparency = 0; dl.Font = Enum.Font.SourceSans; dl.TextSize = 12; dl.Parent = bb

    local hbg = Instance.new("Frame")
    hbg.Size = UDim2.new(1, -20, 0, 5); hbg.Position = UDim2.new(0, 10, 1, -6)
    hbg.BackgroundColor3 = Color3.fromRGB(30, 30, 30); hbg.BorderSizePixel = 1; hbg.Parent = bb

    local hb = Instance.new("Frame")
    hb.Size = UDim2.new(1, 0, 1, 0); hb.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    hb.BorderSizePixel = 0; hb.Parent = hbg

    d.Billboard, d.NameLbl, d.DistLbl, d.HpBar = bb, nl, dl, hb

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5); line.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    line.BorderSizePixel = 0; line.Size = UDim2.new(0, 0, 0, 2); line.Visible = false
    line.ZIndex = 100; line.Parent = espScreen
    d.Line = line

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1; box.BorderSizePixel = 1
    box.BorderColor3 = Color3.fromRGB(0, 255, 255); box.Size = UDim2.new(0, 0, 0, 0)
    box.Visible = false; box.ZIndex = 101; box.Parent = espScreen
    d.Box = box

    pcall(function()
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(255, 0, 0); hl.FillTransparency = 0.65
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = false; hl.Parent = PARENT
        d.HL = hl
    end)

    ESP[model] = d
    return d
end

local targetCount = 0

table.insert(getgenv().LK9_CONNS, RunService.RenderStepped:Connect(function()
    local cfg = getgenv().LK9_CFG
    if not cfg then return end
    local cam = WS.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position
    local vp = cam.ViewportSize
    local from = Vector2.new(vp.X / 2, vp.Y)
    local targets = collectTargets()
    targetCount = 0

    for model, info in pairs(targets) do
        targetCount += 1
        local d = espEntry(model)
        local dist = (camPos - info.headPos).Magnitude
        local mate = info.player and isMate(info.player)
        local show = cfg.ESPEnabled and dist <= cfg.ESPMaxDist
        if show and mate and not cfg.ESPTeammate then show = false end

        d.Billboard.Enabled = show
        if show then
            d.Billboard.Adornee = info.head
            d.NameLbl.Visible = cfg.ESPName
            d.NameLbl.Text = info.player and info.player.Name or model.Name
            d.DistLbl.Visible = cfg.ESPDistance
            d.DistLbl.Text = string.format("%dm", math.floor(dist))
            d.HpBar.Visible = cfg.ESPHealth
            d.HpBar.Size = UDim2.new(math.clamp(info.hp / info.mhp, 0, 1), 0, 1, 0)
        end

        if show then
            local sp, onS = cam:WorldToViewportPoint(info.headPos)
            local rp = cam:WorldToViewportPoint(info.rootPos)
            if onS then
                if cfg.ESPLines then
                    local to = Vector2.new(sp.X, sp.Y)
                    local delta = to - from
                    local len = delta.Magnitude
                    local mid = (from + to) / 2
                    d.Line.Position = UDim2.fromOffset(mid.X, mid.Y)
                    d.Line.Size = UDim2.new(0, len, 0, 2)
                    d.Line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                    d.Line.Visible = true
                    d.Line.BackgroundColor3 = mate and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
                else d.Line.Visible = false end

                if cfg.ESPBox then
                    local h = math.abs(sp.Y - rp.Y) * 2.4
                    local w = h * 0.65
                    if h < 20 then h = 20; w = 13 end
                    d.Box.Position = UDim2.fromOffset(sp.X - w / 2, sp.Y - h / 4)
                    d.Box.Size = UDim2.new(0, w, 0, h)
                    d.Box.BorderColor3 = mate and Color3.fromRGB(0,255,0) or Color3.fromRGB(0,255,255)
                    d.Box.Visible = true
                else d.Box.Visible = false end
            else
                d.Line.Visible = false; d.Box.Visible = false
            end
        else
            d.Line.Visible = false; d.Box.Visible = false
        end

        if d.HL then
            d.HL.Enabled = show and cfg.ESPHighlight
            if show then d.HL.Adornee = model end
        end
    end

    for model, d in pairs(ESP) do
        if not targets[model] then
            d.Billboard.Enabled = false
            d.Line.Visible = false; d.Box.Visible = false
            if d.HL then d.HL.Enabled = false end
        end
    end
end))

-- ============== GUI ==============
local gui = Instance.new("ScreenGui")
gui.Name = "LK9_GUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 2147483600
gui.Parent = PARENT

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 300, 0, 480)
main.Position = UDim2.new(0.5, -150, 0.5, -240)
main.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
main.BorderSizePixel = 2
main.BorderColor3 = Color3.fromRGB(255, 60, 0)
main.Parent = gui
pcall(function() local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,8); c.Parent = main end)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1,0,0,36); topBar.BackgroundColor3 = Color3.fromRGB(36,16,10)
topBar.BorderSizePixel = 0; topBar.Parent = main
pcall(function() local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,8); c.Parent = topBar end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-76,1,0); title.Position = UDim2.new(0,10,0,0)
title.BackgroundTransparency = 1; title.Text = "LKIMLAMDEV V9 | SNAP AIM"
title.TextColor3 = Color3.fromRGB(255,140,60); title.Font = Enum.Font.SourceSansBold
title.TextSize = 13; title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0,30,0,26); minBtn.Position = UDim2.new(1,-68,0,5)
minBtn.BackgroundColor3 = Color3.fromRGB(140,60,20); minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1,1,1); minBtn.Font = Enum.Font.SourceSansBold
minBtn.TextSize = 18; minBtn.AutoButtonColor = false; minBtn.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0,30,0,26); closeBtn.Position = UDim2.new(1,-34,0,5)
closeBtn.BackgroundColor3 = Color3.fromRGB(200,50,50); closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.new(1,1,1); closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.TextSize = 18; closeBtn.AutoButtonColor = false; closeBtn.Parent = topBar

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1,0,0,32); tabBar.Position = UDim2.new(0,0,0,36)
tabBar.BackgroundColor3 = Color3.fromRGB(26,18,14); tabBar.BorderSizePixel = 0; tabBar.Parent = main

local function mkTab(name, x)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 92, 1, 0); b.Position = UDim2.new(0, x, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(50,30,20); b.Text = name
    b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.SourceSansBold
    b.TextSize = 12; b.AutoButtonColor = false; b.Parent = tabBar
    return b
end
local tabSnap = mkTab("SNAP", 2)
local tabAim  = mkTab("AIM", 96)
local tabEsp  = mkTab("ESP", 190)

local holder = Instance.new("Frame")
holder.Size = UDim2.new(1,0,1,-68); holder.Position = UDim2.new(0,0,0,68)
holder.BackgroundTransparency = 1; holder.Parent = main

local function mkScroll()
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1,0,1,0); sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0; sf.ScrollBarThickness = 3
    sf.ScrollBarImageColor3 = Color3.fromRGB(255,90,20)
    sf.CanvasSize = UDim2.new(0,0,0,400); sf.Parent = holder
    local lay = Instance.new("UIListLayout")
    lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Padding = UDim.new(0,5); lay.Parent = sf
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0,8); pad.PaddingLeft = UDim.new(0,8)
    pad.PaddingRight = UDim.new(0,8); pad.PaddingBottom = UDim.new(0,12); pad.Parent = sf
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        sf.CanvasSize = UDim2.new(0,0,0, lay.AbsoluteContentSize.Y + 20)
    end)
    return sf
end

local pageSnap = mkScroll()
local pageAim  = mkScroll()
local pageEsp  = mkScroll()
pageSnap.Visible = true

local function setTab(active)
    pageSnap.Visible = active == tabSnap
    pageAim.Visible  = active == tabAim
    pageEsp.Visible  = active == tabEsp
    tabSnap.BackgroundColor3 = active == tabSnap and Color3.fromRGB(200,80,20) or Color3.fromRGB(50,30,20)
    tabAim.BackgroundColor3  = active == tabAim  and Color3.fromRGB(200,80,20) or Color3.fromRGB(50,30,20)
    tabEsp.BackgroundColor3  = active == tabEsp  and Color3.fromRGB(200,80,20) or Color3.fromRGB(50,30,20)
end
setTab(tabSnap)
tabSnap.MouseButton1Click:Connect(function() setTab(tabSnap) end)
tabAim.MouseButton1Click:Connect(function() setTab(tabAim) end)
tabEsp.MouseButton1Click:Connect(function() setTab(tabEsp) end)

local function section(p, t)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1,0,0,22); l.BackgroundColor3 = Color3.fromRGB(45,22,12)
    l.Text = "  "..t; l.TextColor3 = Color3.fromRGB(255,150,80)
    l.Font = Enum.Font.SourceSansBold; l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = p
end

local function toggle(p, label, key, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,0,0,30)
    b.BackgroundColor3 = C[key] and Color3.fromRGB(200,80,20) or Color3.fromRGB(45,35,30)
    b.Text = "  "..label..": "..(C[key] and "ON" or "OFF")
    b.TextColor3 = Color3.new(1,1,1); b.TextSize = 12
    b.TextXAlignment = Enum.TextXAlignment.Left; b.Font = Enum.Font.SourceSans
    b.AutoButtonColor = false; b.Parent = p
    b.MouseButton1Click:Connect(function()
        C[key] = not C[key]
        b.BackgroundColor3 = C[key] and Color3.fromRGB(200,80,20) or Color3.fromRGB(45,35,30)
        b.Text = "  "..label..": "..(C[key] and "ON" or "OFF")
        if cb then pcall(cb, C[key]) end
    end)
end

local function slider(p, label, key, min, max, suffix)
    suffix = suffix or ""
    local cont = Instance.new("Frame")
    cont.Size = UDim2.new(1,0,0,44); cont.BackgroundColor3 = Color3.fromRGB(28,22,20)
    cont.BorderSizePixel = 0; cont.Parent = p
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,-10,0,18); lbl.Position = UDim2.new(0,6,0,2)
    lbl.BackgroundTransparency = 1; lbl.Text = label..": "..tostring(C[key])..suffix
    lbl.TextColor3 = Color3.fromRGB(255,220,200); lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Font = Enum.Font.SourceSans; lbl.Parent = cont
    local track = Instance.new("Frame")
    track.Size = UDim2.new(1,-16,0,6); track.Position = UDim2.new(0,8,0,26)
    track.BackgroundColor3 = Color3.fromRGB(70,55,50); track.BorderSizePixel = 0; track.Parent = cont
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0,0,1,0); fill.BackgroundColor3 = Color3.fromRGB(255,100,20)
    fill.BorderSizePixel = 0; fill.Parent = track
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0,12,0,12); knob.AnchorPoint = Vector2.new(0.5,0.5)
    knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0; knob.ZIndex = 2; knob.Parent = track
    local drag = false
    local function upd(x)
        local p0 = math.clamp((x - track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
        local v = min + (max-min)*p0
        if key == "SnapSmooth" or key == "AuraSmooth" or key == "SnapPrediction"
           or key == "AuraPrediction" or key == "AuraFireRate" or key == "SnapLockDuration"
           or key == "SnapCooldown" then
            v = math.floor(v * 100 + 0.5) / 100
        else
            v = math.floor(v + 0.5)
        end
        C[key] = v
        lbl.Text = label..": "..tostring(v)..suffix
        fill.Size = UDim2.new(p0,0,1,0); knob.Position = UDim2.new(p0,0,0.5,0)
        if key == "SnapFOV" then updateFOVCircle() end
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true; upd(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then drag = false end
    end)
    local p0 = math.clamp((C[key]-min)/math.max(max-min,1),0,1)
    fill.Size = UDim2.new(p0,0,1,0); knob.Position = UDim2.new(p0,0,0.5,0)
end

-- TAB SNAP
section(pageSnap, "SNAP AIM (FREE FIRE STYLE)")
toggle(pageSnap, "Bật Snap Aim", "SnapEnabled", function() updateFOVCircle() end)
toggle(pageSnap, "Tap màn hình → snap", "SnapOnTap")
toggle(pageSnap, "Chỉ tap nửa phải (tránh joystick)", "SnapRightHalf")
toggle(pageSnap, "Tự bắn sau khi snap", "SnapAutoFire")
toggle(pageSnap, "Bỏ qua đồng đội", "SnapTeamCheck")
toggle(pageSnap, "Wall Check (chống aim xuyên tường)", "SnapWallCheck")
slider(pageSnap, "FOV (bán kính)", "SnapFOV", 50, 600, "px")
slider(pageSnap, "Lock Duration (giữ lock)", "SnapLockDuration", 0.05, 2.0, "s")
slider(pageSnap, "Snap Smooth (0 = tức thời)", "SnapSmooth", 0, 1, "")
slider(pageSnap, "Prediction (bắn đón đầu)", "SnapPrediction", 0, 0.5, "s")
slider(pageSnap, "Cooldown giữa 2 lần snap", "SnapCooldown", 0.05, 1, "s")
toggle(pageSnap, "Hiển thị vòng FOV", "ShowFOV", function() updateFOVCircle() end)

local counter = Instance.new("TextLabel")
counter.Size = UDim2.new(1,0,0,22); counter.BackgroundTransparency = 1
counter.Text = "Mục tiêu trong game: 0"; counter.TextColor3 = Color3.fromRGB(255,220,0)
counter.Font = Enum.Font.SourceSansBold; counter.TextSize = 13
counter.TextXAlignment = Enum.TextXAlignment.Left; counter.Parent = pageSnap
task.spawn(function()
    while task.wait(0.5) do
        pcall(function() counter.Text = "Mục tiêu trong game: "..tostring(targetCount) end)
    end
end)

-- TAB AIM (Aura + Magic Bullet)
section(pageAim, "AIM AURA (khóa liên tục, không cần tap)")
toggle(pageAim, "Bật Aim Aura", "AuraEnabled", function() updateFOVCircle() end)
toggle(pageAim, "Auto Fire (tự bắn)", "AuraAutoFire")
toggle(pageAim, "Bỏ qua đồng đội", "AuraTeamCheck")
slider(pageAim, "Aura Smooth", "AuraSmooth", 0.05, 1, "")
slider(pageAim, "Aura Prediction", "AuraPrediction", 0, 0.5, "s")
slider(pageAim, "Nhịp bắn", "AuraFireRate", 0.02, 0.5, "s")

section(pageAim, "MAGIC BULLET (đạn vào đầu)")
toggle(pageAim, "Silent Aim (Raycast/Mouse)", "SilentAim")
toggle(pageAim, "Magic Bullet (Remote Weapon)", "MagicBullet")

-- TAB ESP
section(pageEsp, "ESP")
toggle(pageEsp, "Bật ESP", "ESPEnabled")
toggle(pageEsp, "Line", "ESPLines")
toggle(pageEsp, "Box", "ESPBox")
toggle(pageEsp, "Tên", "ESPName")
toggle(pageEsp, "Khoảng cách", "ESPDistance")
toggle(pageEsp, "Thanh máu", "ESPHealth")
toggle(pageEsp, "Highlight", "ESPHighlight")
toggle(pageEsp, "Hiện đồng đội", "ESPTeammate")
slider(pageEsp, "Max Distance", "ESPMaxDist", 100, 5000, " studs")

section(pageEsp, "SPEED + INFINITE JUMP")
toggle(pageEsp, "Bật Speed Hack", "SpeedEnabled")
slider(pageEsp, "Tốc độ", "SpeedValue", 16, 1000, " studs/s")
toggle(pageEsp, "Bật Infinite Jump", "InfJump")

-- MIN/HIDE
local minimized = false
local function setMin(s)
    minimized = s
    main.Size = s and UDim2.new(0,300,0,36) or UDim2.new(0,300,0,480)
    holder.Visible = not s; tabBar.Visible = not s
    minBtn.Text = s and "+" or "-"
end
minBtn.MouseButton1Click:Connect(function() setMin(not minimized) end)
local function toggleMenu() main.Visible = not main.Visible end
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)

local dragging, dragStart, startPos
topBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = main.Position
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-- EYE BUTTON
local eyeGui = Instance.new("ScreenGui")
eyeGui.Name = "LK9_EYE"; eyeGui.ResetOnSpawn = false
eyeGui.IgnoreGuiInset = true; eyeGui.DisplayOrder = 2147483640; eyeGui.Parent = PARENT
local eyeBtn = Instance.new("TextButton")
eyeBtn.Size = UDim2.new(0,46,0,46); eyeBtn.Position = UDim2.new(0,20,0.5,-23)
eyeBtn.BackgroundColor3 = Color3.fromRGB(30,20,15); eyeBtn.BorderSizePixel = 2
eyeBtn.BorderColor3 = Color3.fromRGB(255,120,30); eyeBtn.Text = "👁"
eyeBtn.TextColor3 = Color3.fromRGB(255,150,60); eyeBtn.TextSize = 22
eyeBtn.Font = Enum.Font.SourceSansBold; eyeBtn.AutoButtonColor = false; eyeBtn.Parent = eyeGui
pcall(function() local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5,0); c.Parent = eyeBtn end)

local eyeDrag, eyeStart, eyePos
eyeBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        eyeDrag = true; eyeStart = i.Position; eyePos = eyeBtn.Position
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then eyeDrag = false end end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if eyeDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - eyeStart
        if d.Magnitude > 5 then eyeBtn.Position = UDim2.new(eyePos.X.Scale, eyePos.X.Offset + d.X, eyePos.Y.Scale, eyePos.Y.Offset + d.Y) end
    end
end)
eyeBtn.MouseButton1Click:Connect(toggleMenu)

-- SNAP BUTTON (nút 🎯 nổi để bấm nhanh)
local snapGui = Instance.new("ScreenGui")
snapGui.Name = "LK9_SNAP_BTN"; snapGui.ResetOnSpawn = false
snapGui.IgnoreGuiInset = true; snapGui.DisplayOrder = 2147483641; snapGui.Parent = PARENT
local snapBtn = Instance.new("TextButton")
snapBtn.Size = UDim2.new(0,60,0,60); snapBtn.Position = UDim2.new(1,-90,0.5,-30)
snapBtn.BackgroundColor3 = Color3.fromRGB(40,15,10); snapBtn.BorderSizePixel = 2
snapBtn.BorderColor3 = Color3.fromRGB(255,80,0); snapBtn.Text = "🎯"
snapBtn.TextColor3 = Color3.fromRGB(255,150,60); snapBtn.TextSize = 26
snapBtn.Font = Enum.Font.SourceSansBold; snapBtn.AutoButtonColor = false; snapBtn.Parent = snapGui
pcall(function() local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.5,0); c.Parent = snapBtn end)

local sDrag, sStart, sPos
snapBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        sDrag = true; sStart = i.Position; sPos = snapBtn.Position
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then sDrag = false end end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if sDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - sStart
        if d.Magnitude > 5 then snapBtn.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y) end
    end
end)
snapBtn.MouseButton1Click:Connect(function()
    trySnap()
end)

-- 3-FINGER + PHÍM K
local activeTouches, threeLock = {}, false
local function countTouches() local c=0; for _ in pairs(activeTouches) do c+=1 end; return c end
table.insert(getgenv().LK9_CONNS, UIS.TouchStarted:Connect(function(i)
    activeTouches[i] = true
    if countTouches() >= 3 and not threeLock then threeLock = true; toggleMenu() end
end))
table.insert(getgenv().LK9_CONNS, UIS.TouchEnded:Connect(function(i)
    activeTouches[i] = nil
    if countTouches() < 3 then threeLock = false end
end))
table.insert(getgenv().LK9_CONNS, UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.K then toggleMenu() end
end))

notify("LKIMLAMDEV V9 SNAP AIM",
    "Tap nửa phải màn hình để snap tâm vào đầu địch! Nút 🎯 để bấm nhanh. Phím K / 👁 / 3 ngón để ẩn hiện menu.")
