-- Blox Fruits Ultimate v3 (Rayfield)
-- + Observation Dodge + Island TP + Auto Raid + Auto Trial + Advanced Fruit Sniper + Fruit Spam Server Finder
-- Full everything

repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source"))()

local Window = Rayfield:CreateWindow({
    Name = "Blox Fruits | Ultimate v3",
    LoadingTitle = "Ultimate v3",
    LoadingSubtitle = "All Features + Fruit Server",
    ConfigurationSaving = {Enabled = true, FolderName = "BFUltimate", FileName = "ConfigV3"},
    KeySystem = false
})

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local CommE = RS:WaitForChild("Remotes"):WaitForChild("CommE")

getgenv().BF = getgenv().BF or {
    AutoFarm = false, FarmMode = "Level", SelectWeapon = "Melee", AutoQuest = true,
    BringMob = true, FastAttack = true, AttackDelay = 0.07,
    AutoBoss = false, SelectedBoss = "Nearest", AutoSeaBeast = false,
    AutoMaterial = false, SelectedMaterial = "Leather",
    Aimbot = false, AimbotFOV = 200, AimbotSmooth = 0.12, SilentAim = true,
    AutoHaki = true, AutoKen = true, ObservationDodge = true,
    WalkSpeed = 16, JumpPower = 50, InfJump = false, SpeedEnabled = false, Noclip = false,
    ESP = false, ESP_Mob = true, ESP_Player = true, ESP_Fruit = true, ESP_Boss = true,
    AutoStats = true, StatPriority = "Melee",
    FruitNotifier = true, AutoStoreFruit = true, AdvancedFruitSniper = true,
    SuperLagFix = true, AntiCheatSoft = true, AntiAFK = true,
    AutoRaid = false, AutoTrial = false,
    FruitServerHop = false, FruitSpamDetect = true,
}

local BF = getgenv().BF
local ESPFolder = Instance.new("Folder", game.CoreGui) ESPFolder.Name = "BF_ESP"

-- ====================== UTIL ======================
local function getChar() return player.Character or player.CharacterAdded:Wait() end
local function getHRP() local c=getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c=getChar() return c and c:FindFirstChildOfClass("Humanoid") end
local function getLevel() return player.Data and player.Data.Level and player.Data.Level.Value or 1 end

local function tweenTo(cf, speed)
    speed = speed or 350
    local hrp = getHRP()
    if not hrp then return end
    local dist = (hrp.Position - cf.Position).Magnitude
    local t = math.clamp(dist / speed, 0.07, 3.2)
    local tw = TweenService:Create(hrp, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = cf})
    tw:Play() tw.Completed:Wait()
end

local function noclipLoop()
    if not BF.Noclip then return end
    local c = getChar()
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
end

-- ====================== LAG FIX + ANTICHEAT ======================
local function superLagFix()
    if not BF.SuperLagFix then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false pcall(function() v:Destroy() end)
        end
    end
    Lighting.GlobalShadows = false Lighting.FogEnd = 9e9
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function() setfpscap(999) end)
end

local function antiCheatSoft()
    if not BF.AntiCheatSoft then return end
    RunService.Heartbeat:Connect(function()
        if not BF.AntiCheatSoft then return end
        local h = getHRP()
        if h and h.AssemblyLinearVelocity.Magnitude > 170 then
            h.AssemblyLinearVelocity = h.AssemblyLinearVelocity.Unit * 150
        end
    end)
end

-- ====================== AIMBOT ======================
local function getClosest()
    local closest, dist = nil, BF.AimbotFOV
    local hrp = getHRP()
    if not hrp then return nil end
    local function check(obj)
        local hum = obj:FindFirstChildOfClass("Humanoid")
        local part = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart")
        if hum and part and hum.Health > 0 then
            local mag = (hrp.Position - part.Position).Magnitude
            local _, onScreen = camera:WorldToViewportPoint(part.Position)
            if onScreen and mag < dist then dist = mag closest = part end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then check(plr.Character) end
    end
    if workspace:FindFirstChild("Enemies") then
        for _, mob in ipairs(workspace.Enemies:GetChildren()) do check(mob) end
    end
    return closest
end

local function aimbotLoop()
    if not BF.Aimbot then return end
    local target = getClosest()
    if not target then return end
    if BF.SilentAim then
        local pos = camera:WorldToViewportPoint(target.Position)
        mousemoverel((pos.X - mouse.X) * BF.AimbotSmooth, (pos.Y - mouse.Y) * BF.AimbotSmooth)
    else
        camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, target.Position), BF.AimbotSmooth)
    end
end

-- ====================== INF JUMP / SPEED ======================
local infJumpConn
local function setupInfJump()
    if infJumpConn then infJumpConn:Disconnect() end
    if not BF.InfJump then return end
    infJumpConn = UIS.JumpRequest:Connect(function()
        local hum = getHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
end

local function applySpeed()
    local hum = getHum()
    if not hum then return end
    hum.WalkSpeed = BF.SpeedEnabled and BF.WalkSpeed or 16
    hum.JumpPower = BF.JumpPower
end

-- ====================== WEAPON / HAKI / DODGE ======================
local function equipWeapon()
    local char = getChar() local bp = player.Backpack local hum = getHum()
    if not hum then return end
    local function try(t) if t and t:IsA("Tool") then hum:EquipTool(t) return true end end
    if BF.SelectWeapon == "Melee" then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == "Melee" or t.Name:find("Godhuman") or t.Name:find("Sanguine") or t.Name:find("Dragon") or t.Name:find("Sharkman") or t.Name:find("Electric") or t.Name:find("Death Step") or t.Name:find("Superhuman") or t.Name:find("Combat")) then return try(t) end
        end
    elseif BF.SelectWeapon == "Sword" then
        for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and t.ToolTip == "Sword" then return try(t) end end
    elseif BF.SelectWeapon == "Blox Fruit" then
        for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and t.ToolTip == "Blox Fruit" then return try(t) end end
    end
end

local function enableHaki()
    if BF.AutoHaki then pcall(function() if not getChar():FindFirstChild("HasBuso") then CommF:InvokeServer("Buso") end end) end
end
local function enableKen()
    if BF.AutoKen then pcall(function() CommF:InvokeServer("Ken", true) end) end
end

-- Observation Dodge
local lastDodge = 0
local function observationDodge()
    if not BF.ObservationDodge then return end
    local hum = getHum() local hrp = getHRP()
    if not hum or not hrp then return end
    if hum.Health < hum.MaxHealth * 0.95 and tick() - lastDodge > 0.8 then
        lastDodge = tick()
        local dir = Vector3.new(math.random(-1,1), 0, math.random(-1,1))
        if dir.Magnitude < 0.1 then dir = Vector3.new(1,0,0) end
        hrp.CFrame = hrp.CFrame + dir.Unit * 18
        pcall(function() CommF:InvokeServer("Ken", true) end)
    end
end

local function fastAttack()
    if not BF.FastAttack then return end
    pcall(function()
        local tool = getChar() and getChar():FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
        VirtualUser:CaptureController() VirtualUser:ClickButton1(Vector2.new())
    end)
end
local function bringMobs(cf)
    if not BF.BringMob or not workspace:FindFirstChild("Enemies") then return end
    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        local hum = mob:FindFirstChild("Humanoid") local hrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then
            hrp.CFrame = cf hrp.CanCollide = false
            pcall(function() hrp:SetNetworkOwner(player) end)
        end
    end
end

-- ====================== LEVEL FARM ======================
local QuestTable = {
    {0,9,"BanditQuest1",1,"Bandit",CFrame.new(1060,17,1547)},
    {10,14,"BanditQuest2",1,"Desert Bandit",CFrame.new(944,21,1280)},
    {15,29,"JungleQuest",1,"Monkey",CFrame.new(-1602,37,146)},
    {30,39,"JungleQuest",2,"Gorilla",CFrame.new(-1165,7,-367)},
    {40,59,"BuggyQuest1",1,"Pirate",CFrame.new(-1181,5,3804)},
    {60,74,"BuggyQuest1",2,"Brute",CFrame.new(-1145,15,4350)},
    {75,89,"MarineQuest2",1,"Marine",CFrame.new(-2827,73,-3035)},
    {90,99,"MarineQuest2",2,"Marine Captain",CFrame.new(-2834,73,-2986)},
    {100,119,"SkyQuest",1,"God's Guard",CFrame.new(-4721,845,-1954)},
    {120,149,"SkyQuest",2,"Shanda",CFrame.new(-4752,845,-1898)},
    {150,174,"FountainQuest",1,"Galley Pirate",CFrame.new(5556,11,4012)},
    {175,189,"FountainQuest",2,"Galley Captain",CFrame.new(5656,38,4925)},
    {190,249,"Area1Quest",1,"Raider",CFrame.new(-543,40,93)},
}

local function getCurrentQuest()
    local lvl = getLevel()
    for _, q in ipairs(QuestTable) do if lvl >= q[1] and lvl <= q[2] then return q end end
    return QuestTable[#QuestTable]
end

local function farmLevel()
    local q = getCurrentQuest()
    if not q then return end
    local questName, questId, mobName, mobCF = q[3], q[4], q[5], q[6]
    if BF.AutoQuest then pcall(function() CommF:InvokeServer("StartQuest", questName, questId) end) end
    if getHRP() and (getHRP().Position - mobCF.Position).Magnitude > 25 then tweenTo(mobCF) end
    while BF.AutoFarm and BF.FarmMode == "Level" and getLevel() <= q[2] do
        enableHaki() enableKen() equipWeapon() noclipLoop() applySpeed() observationDodge()
        local target
        if workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                if mob.Name == mobName and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then target = mob break end
            end
        end
        if target and target:FindFirstChild("HumanoidRootPart") then
            local eHRP = target.HumanoidRootPart
            getHRP().CFrame = eHRP.CFrame * CFrame.new(0,0,3.2)
            bringMobs(eHRP.CFrame) fastAttack()
        else tweenTo(mobCF) end
        task.wait(BF.AttackDelay)
    end
end

-- ====================== BOSS / SEA / MATERIAL ======================
local BossList = {
    ["Nearest"] = nil,
    ["Saber Expert"] = CFrame.new(-1450,30,-11800),
    ["Darkbeard"] = CFrame.new(3800,25,-1500),
    ["Cursed Captain"] = CFrame.new(900,150,11000),
    ["Order"] = CFrame.new(-5500,300,-7000),
    ["Cake Queen"] = CFrame.new(-2000,50,-12000),
}

local function getNearestBoss()
    local nearest, dist = nil, 2000
    local hrp = getHRP()
    if not hrp or not workspace:FindFirstChild("Enemies") then return nil end
    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 and BossList[mob.Name] then
            local d = (hrp.Position - mob.HumanoidRootPart.Position).Magnitude
            if d < dist then dist = d nearest = mob end
        end
    end
    return nearest
end

local function farmBoss()
    while BF.AutoBoss or (BF.AutoFarm and BF.FarmMode == "Boss") do
        enableHaki() enableKen() equipWeapon() noclipLoop() observationDodge()
        local target = getNearestBoss()
        if BF.SelectedBoss ~= "Nearest" then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                if mob.Name == BF.SelectedBoss and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then target = mob break end
            end
        end
        if target and target:FindFirstChild("HumanoidRootPart") then
            getHRP().CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0,0,4)
            bringMobs(target.HumanoidRootPart.CFrame) fastAttack()
        elseif BF.SelectedBoss ~= "Nearest" and BossList[BF.SelectedBoss] then
            tweenTo(BossList[BF.SelectedBoss])
        end
        task.wait(BF.AttackDelay)
    end
end

local function farmSeaBeast()
    while BF.AutoSeaBeast or (BF.AutoFarm and BF.FarmMode == "SeaBeast") do
        enableHaki() enableKen() equipWeapon() noclipLoop()
        local beast
        for _, v in ipairs(workspace:GetChildren()) do
            if (v.Name:find("SeaBeast") or v.Name:find("Sea Beast")) and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then beast = v break end
        end
        if beast and beast:FindFirstChild("HumanoidRootPart") then
            getHRP().CFrame = beast.HumanoidRootPart.CFrame * CFrame.new(0,0,15) fastAttack()
        end
        task.wait(0.15)
    end
end

local MaterialMobs = {
    ["Leather"] = {"Bandit","Pirate","Brute"},
    ["Scrap Metal"] = {"Machine","Factory Staff"},
    ["Magma Ore"] = {"Magma Ninja","Lava Pirate"},
    ["Fish Tail"] = {"Fishman Raider","Fishman Pirate"},
}

local function farmMaterial()
    while BF.AutoMaterial or (BF.AutoFarm and BF.FarmMode == "Material") do
        enableHaki() equipWeapon() noclipLoop()
        local list = MaterialMobs[BF.SelectedMaterial] or {}
        local target
        if workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                for _, name in ipairs(list) do
                    if mob.Name == name and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then target = mob break end
                end
                if target then break end
            end
        end
        if target and target:FindFirstChild("HumanoidRootPart") then
            getHRP().CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
            bringMobs(target.HumanoidRootPart.CFrame) fastAttack()
        end
        task.wait(BF.AttackDelay)
    end
end

-- ====================== ADVANCED FRUIT SNIPER ======================
local function advancedFruitSniper()
    if not BF.AdvancedFruitSniper then return end
    local hrp = getHRP()
    if not hrp then return end
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:lower():find("fruit") then
            local dist = (hrp.Position - v.Handle.Position).Magnitude
            Rayfield:Notify({Title="Fruit Sniper", Content=v.Name.." | "..math.floor(dist).." studs", Duration=6})
            if dist < 2000 then
                tweenTo(v.Handle.CFrame)
                if BF.AutoStoreFruit then
                    task.wait(0.4)
                    pcall(function() CommF:InvokeServer("StoreFruit", v.Name) end)
                end
            end
        end
    end
end

-- ====================== FRUIT SPAM SERVER FINDER ======================
local function fruitSpamServerHop()
    local placeId = game.PlaceId
    local servers = {}
    local success, req = pcall(function()
        return game:HttpGet("https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100")
    end)
    if not success then return end
    local data = HttpService:JSONDecode(req)
    for _, s in ipairs(data.data) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
            table.insert(servers, {id = s.id, playing = s.playing})
        end
    end
    table.sort(servers, function(a,b) return a.playing < b.playing end) -- ưu tiên server ít người (dễ spawn fruit)
    if #servers > 0 then
        Rayfield:Notify({Title="Fruit Server", Content="Hopping low-pop server...", Duration=4})
        TeleportService:TeleportToPlaceInstance(placeId, servers[1].id, player)
    end
end

-- ====================== AUTO RAID ======================
local function autoRaid()
    while BF.AutoRaid do
        pcall(function()
            CommF:InvokeServer("RaidsNpc", "Start")
            -- sau khi vào raid thì farm mob trong workspace
            task.wait(3)
            for _, mob in ipairs(workspace:GetDescendants()) do
                if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                    local hrp = mob:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        getHRP().CFrame = hrp.CFrame * CFrame.new(0,0,4)
                        equipWeapon() fastAttack()
                    end
                end
            end
        end)
        task.wait(1)
    end
end

-- ====================== AUTO TRIAL ======================
local function autoTrial()
    while BF.AutoTrial do
        pcall(function()
            -- Trial thường ở 3rd sea, remote hoặc proximity
            CommF:InvokeServer("StartTrial")
            task.wait(2)
            -- farm trong trial area
            for _, mob in ipairs(workspace:GetDescendants()) do
                if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                    local hrp = mob:FindFirstChild("HumanoidRootPart")
                    if hrp and (getHRP().Position - hrp.Position).Magnitude < 500 then
                        getHRP().CFrame = hrp.CFrame * CFrame.new(0,0,3.5)
                        equipWeapon() fastAttack()
                    end
                end
            end
        end)
        task.wait(1.2)
    end
end

-- ====================== ISLAND TELEPORT LIST ======================
local Islands = {
    ["Start Island"] = CFrame.new(1100, 20, 1400),
    ["Jungle"] = CFrame.new(-1600, 40, 100),
    ["Pirate Village"] = CFrame.new(-1200, 10, 3800),
    ["Desert"] = CFrame.new(950, 25, 1300),
    ["Frozen Village"] = CFrame.new(1200, 30, -1200),
    ["Middle Town"] = CFrame.new(-650, 10, 1800),
    ["Colosseum"] = CFrame.new(-1500, 10, -3000),
    ["Prison"] = CFrame.new(5200, 10, 800),
    ["Military Base"] = CFrame.new(-2800, 80, -3100),
    ["Magma Village"] = CFrame.new(-5200, 60, -4000),
    ["Underwater City"] = CFrame.new(3900, -50, -1800),
    ["Fountain City"] = CFrame.new(5500, 20, 4200),
    ["Sky 1"] = CFrame.new(-4700, 850, -1900),
    ["Sky 2"] = CFrame.new(-7800, 5600, -1450),
    ["Cabin"] = CFrame.new(-9500, 10, 4800),
    ["Green Zone"] = CFrame.new(-2300, 80, -3000),
    ["Graveyard"] = CFrame.new(-5400, 10, 850),
    ["Snow Mountain"] = CFrame.new(1200, 430, -4800),
    ["Hot and Cold"] = CFrame.new(-5800, 20, -5000),
    ["Cursed Ship"] = CFrame.new(900, 150, 11000),
    ["Ice Castle"] = CFrame.new(5500, 30, -6000),
    ["Forgotten Island"] = CFrame.new(-3000, 50, -10000),
    ["Usopp Island"] = CFrame.new(4800, 10, 2900),
    ["Third Sea"] = CFrame.new(-10000, 100, -15000), -- ví dụ
}

-- ====================== ESP ======================
local function clearESP() for _, v in ipairs(ESPFolder:GetChildren()) do v:Destroy() end end
local function createESP(obj, text, color)
    if not obj or not obj:FindFirstChild("HumanoidRootPart") then return end
    local bill = Instance.new("BillboardGui")
    bill.Adornee = obj.HumanoidRootPart bill.Size = UDim2.new(0,130,0,40) bill.AlwaysOnTop = true bill.Parent = ESPFolder
    local label = Instance.new("TextLabel", bill)
    label.Size = UDim2.new(1,0,1,0) label.BackgroundTransparency = 1
    label.Text = text label.TextColor3 = color label.TextStrokeTransparency = 0.25
    label.Font = Enum.Font.GothamBold label.TextSize = 14
end

local function updateESP()
    if not BF.ESP then clearESP() return end
    clearESP()
    if BF.ESP_Player then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                createESP(plr.Character, plr.Name, Color3.fromRGB(255,80,80))
            end
        end
    end
    if workspace:FindFirstChild("Enemies") then
        for _, mob in ipairs(workspace.Enemies:GetChildren()) do
            if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                if BF.ESP_Boss and BossList[mob.Name] then createESP(mob, "[BOSS] "..mob.Name, Color3.fromRGB(255,40,40))
                elseif BF.ESP_Mob then createESP(mob, mob.Name, Color3.fromRGB(80,255,120)) end
            end
        end
    end
    if BF.ESP_Fruit then
        for _, v in ipairs(workspace:GetChildren()) do
            if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:lower():find("fruit") then
                local bill = Instance.new("BillboardGui")
                bill.Adornee = v.Handle bill.Size = UDim2.new(0,110,0,32) bill.AlwaysOnTop = true bill.Parent = ESPFolder
                local label = Instance.new("TextLabel", bill)
                label.Size = UDim2.new(1,0,1,0) label.BackgroundTransparency = 1
                label.Text = v.Name label.TextColor3 = Color3.fromRGB(255,220,40)
                label.TextStrokeTransparency = 0.2 label.Font = Enum.Font.GothamBold label.TextSize = 13
            end
        end
    end
end

-- ====================== AUTO STATS ======================
local function autoStats()
    if not BF.AutoStats then return end
    local points = player.Data and player.Data.Points and player.Data.Points.Value or 0
    if points > 0 then pcall(function() CommF:InvokeServer("AddPoint", BF.StatPriority, points) end) end
end

-- ====================== UI ======================
local FarmTab = Window:CreateTab("Farm", 4483362458)
local BossTab = Window:CreateTab("Boss / Sea / Mat", 4483362458)
local CombatTab = Window:CreateTab("Combat", 4483362458)
local PlayerTab = Window:CreateTab("Player", 4483362458)
local TPTab = Window:CreateTab("Teleport", 4483362458)
local ESPTab = Window:CreateTab("ESP", 4483362458)
local RaidTab = Window:CreateTab("Raid / Trial", 4483362458)
local FruitTab = Window:CreateTab("Fruit / Server", 4483362458)
local MiscTab = Window:CreateTab("Misc", 4483362458)

-- Farm
FarmTab:CreateToggle({Name="Auto Farm Level", CurrentValue=false, Flag="AF", Callback=function(v) BF.AutoFarm=v BF.FarmMode="Level" end})
FarmTab:CreateToggle({Name="Auto Quest", CurrentValue=true, Flag="AQ", Callback=function(v) BF.AutoQuest=v end})
FarmTab:CreateToggle({Name="Bring Mob", CurrentValue=true, Flag="BM", Callback=function(v) BF.BringMob=v end})
FarmTab:CreateToggle({Name="Fast Attack", CurrentValue=true, Flag="FA", Callback=function(v) BF.FastAttack=v end})
FarmTab:CreateDropdown({Name="Weapon", Options={"Melee","Sword","Blox Fruit","Gun"}, CurrentOption="Melee", Flag="Wep", Callback=function(v) BF.SelectWeapon=v end})
FarmTab:CreateSlider({Name="Attack Delay", Range={0.03,0.2}, Increment=0.01, CurrentValue=0.07, Flag="AD", Callback=function(v) BF.AttackDelay=v end})

-- Boss Sea Mat
BossTab:CreateToggle({Name="Auto Boss", CurrentValue=false, Flag="AB", Callback=function(v) BF.AutoBoss=v end})
BossTab:CreateDropdown({Name="Boss", Options={"Nearest","Saber Expert","Darkbeard","Cursed Captain","Order","Cake Queen"}, CurrentOption="Nearest", Flag="SB", Callback=function(v) BF.SelectedBoss=v end})
BossTab:CreateToggle({Name="Auto Sea Beast", CurrentValue=false, Flag="ASB", Callback=function(v) BF.AutoSeaBeast=v end})
BossTab:CreateToggle({Name="Auto Material", CurrentValue=false, Flag="AM", Callback=function(v) BF.AutoMaterial=v end})
BossTab:CreateDropdown({Name="Material", Options={"Leather","Scrap Metal","Magma Ore","Fish Tail"}, CurrentOption="Leather", Flag="Mat", Callback=function(v) BF.SelectedMaterial=v end})

-- Combat
CombatTab:CreateToggle({Name="Aimbot Never Miss", CurrentValue=false, Flag="Aim", Callback=function(v) BF.Aimbot=v end})
CombatTab:CreateToggle({Name="Silent Aim", CurrentValue=true, Flag="Sil", Callback=function(v) BF.SilentAim=v end})
CombatTab:CreateSlider({Name="FOV", Range={50,360}, Increment=5, CurrentValue=200, Flag="FOV", Callback=function(v) BF.AimbotFOV=v end})
CombatTab:CreateSlider({Name="Smooth", Range={0.05,0.4}, Increment=0.01, CurrentValue=0.12, Flag="Sm", Callback=function(v) BF.AimbotSmooth=v end})
CombatTab:CreateToggle({Name="Auto Buso", CurrentValue=true, Flag="Hak", Callback=function(v) BF.AutoHaki=v end})
CombatTab:CreateToggle({Name="Auto Ken", CurrentValue=true, Flag="Ken", Callback=function(v) BF.AutoKen=v end})
CombatTab:CreateToggle({Name="Observation Dodge", CurrentValue=true, Flag="OD", Callback=function(v) BF.ObservationDodge=v end})

-- Player
PlayerTab:CreateToggle({Name="Speed", CurrentValue=false, Flag="Sp", Callback=function(v) BF.SpeedEnabled=v applySpeed() end})
PlayerTab:CreateSlider({Name="WalkSpeed", Range={16,350}, Increment=1, CurrentValue=16, Flag="WS", Callback=function(v) BF.WalkSpeed=v applySpeed() end})
PlayerTab:CreateSlider({Name="JumpPower", Range={50,350}, Increment=1, CurrentValue=50, Flag="JP", Callback=function(v) BF.JumpPower=v applySpeed() end})
PlayerTab:CreateToggle({Name="Infinity Jump", CurrentValue=false, Flag="IJ", Callback=function(v) BF.InfJump=v setupInfJump() end})
PlayerTab:CreateToggle({Name="Noclip", CurrentValue=false, Flag="NC", Callback=function(v) BF.Noclip=v end})

-- Teleport Islands
for name, cf in pairs(Islands) do
    TPTab:CreateButton({Name=name, Callback=function() tweenTo(cf) end})
end

-- ESP
ESPTab:CreateToggle({Name="ESP Master", CurrentValue=false, Flag="ESP", Callback=function(v) BF.ESP=v end})
ESPTab:CreateToggle({Name="ESP Player", CurrentValue=true, Flag="EP", Callback=function(v) BF.ESP_Player=v end})
ESPTab:CreateToggle({Name="ESP Mob", CurrentValue=true, Flag="EM", Callback=function(v) BF.ESP_Mob=v end})
ESPTab:CreateToggle({Name="ESP Boss", CurrentValue=true, Flag="EB", Callback=function(v) BF.ESP_Boss=v end})
ESPTab:CreateToggle({Name="ESP Fruit", CurrentValue=true, Flag="EF", Callback=function(v) BF.ESP_Fruit=v end})

-- Raid / Trial
RaidTab:CreateToggle({Name="Auto Raid", CurrentValue=false, Flag="AR", Callback=function(v) BF.AutoRaid=v end})
RaidTab:CreateToggle({Name="Auto Trial", CurrentValue=false, Flag="AT", Callback=function(v) BF.AutoTrial=v end})

-- Fruit / Server
FruitTab:CreateToggle({Name="Advanced Fruit Sniper", CurrentValue=true, Flag="AFS", Callback=function(v) BF.AdvancedFruitSniper=v end})
FruitTab:CreateToggle({Name="Fruit Notifier", CurrentValue=true, Flag="FN", Callback=function(v) BF.FruitNotifier=v end})
FruitTab:CreateToggle({Name="Auto Store Fruit", CurrentValue=true, Flag="SF", Callback=function(v) BF.AutoStoreFruit=v end})
FruitTab:CreateToggle({Name="Fruit Spam Server Hop", CurrentValue=false, Flag="FSH", Callback=function(v) BF.FruitServerHop=v end})
FruitTab:CreateButton({Name="Hop Fruit Server Now", Callback=function() fruitSpamServerHop() end})

-- Misc
MiscTab:CreateToggle({Name="Auto Stats", CurrentValue=true, Flag="AS", Callback=function(v) BF.AutoStats=v end})
MiscTab:CreateDropdown({Name="Stat", Options={"Melee","Defense","Sword","Gun","Demon Fruit"}, CurrentOption="Melee", Flag="ST", Callback=function(v) BF.StatPriority=v end})
MiscTab:CreateToggle({Name="Super Lag Fix", CurrentValue=true, Flag="LF", Callback=function(v) BF.SuperLagFix=v if v then superLagFix() end end})
MiscTab:CreateToggle({Name="Anti-Cheat Soft", CurrentValue=true, Flag="AC", Callback=function(v) BF.AntiCheatSoft=v if v then antiCheatSoft() end end})
MiscTab:CreateToggle({Name="Anti AFK", CurrentValue=true, Flag="AA", Callback=function(v) BF.AntiAFK=v end})
MiscTab:CreateButton({Name="Server Hop Normal", Callback=function()
    local placeId = game.PlaceId
    local servers = {}
    local req = game:HttpGet("https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100")
    local data = HttpService:JSONDecode(req)
    for _, s in ipairs(data.data) do if s.playing < s.maxPlayers and s.id ~= game.JobId then table.insert(servers, s.id) end end
    if #servers > 0 then TeleportService:TeleportToPlaceInstance(placeId, servers[math.random(1,#servers)], player) end
end})

-- ====================== LOOPS ======================
task.spawn(function()
    while true do
        if BF.AutoFarm and BF.FarmMode == "Level" then farmLevel() end
        if BF.AutoBoss or (BF.AutoFarm and BF.FarmMode == "Boss") then farmBoss() end
        if BF.AutoSeaBeast or (BF.AutoFarm and BF.FarmMode == "SeaBeast") then farmSeaBeast() end
        if BF.AutoMaterial or (BF.AutoFarm and BF.FarmMode == "Material") then farmMaterial() end
        if BF.AutoRaid then autoRaid() end
        if BF.AutoTrial then autoTrial() end
        task.wait(0.3)
    end
end)

RunService.RenderStepped:Connect(function()
    if BF.Aimbot then aimbotLoop() end
    if BF.Noclip then noclipLoop() end
    if BF.ObservationDodge then observationDodge() end
end)

task.spawn(function()
    while true do
        autoStats()
        advancedFruitSniper()
        updateESP()
        if BF.SuperLagFix then superLagFix() end
        if BF.FruitServerHop then
            -- nếu không thấy fruit trong 45s thì hop
            local found = false
            for _, v in ipairs(workspace:GetChildren()) do
                if v:IsA("Tool") and v.Name:lower():find("fruit") then found = true break end
            end
            if not found then fruitSpamServerHop() end
        end
        task.wait(4)
    end
end)

if BF.AntiAFK then
    player.Idled:Connect(function()
        VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new())
    end)
end

setupInfJump()
antiCheatSoft()
if BF.SuperLagFix then superLagFix() end

Rayfield:Notify({Title="Ultimate v3", Content="Observation Dodge • Island TP • Raid • Trial • Fruit Sniper • Fruit Server ready", Duration=7})
print("[BF Ultimate v3] everything loaded")
