-- Blox Fruits Ultimate v3 (Rayfield)
-- + Observation Dodge + Island TP + Auto Raid + Auto Trial + Advanced Fruit Sniper + Fruit Spam Server Finder
-- Full everything

repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source"))()

local Window = Rayfield:CreateWindow({
    Name = "Blox Fruits | Ultimate v3",
    LoadingTitle = "Ultimate v3-- =====================================================================
-- Blox Fruits Ultimate v6 — COMPLETE EDITION (Rayfield)
-- Full features: Farm, Chest, Buy, Fishing, Sail, Boss, Sea, Material,
-- Raid, Trial, Race, Awaken, ESP, Speed, Anti-Cheat, Codes (CDK),
-- Cursed Dual Katana (Song Kiếm Oden), Config Save/Load, Log Console
-- =====================================================================

repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

-- ================= LOAD RAYFIELD =================
local okRF, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source"))()
end)
if not okRF or not Rayfield then
    okRF, Rayfield = pcall(function()
        return loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/shlexware/Rayfield@main/source.lua"))()
    end)
end
if not okRF or not Rayfield then
    return game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "LỖI", Text = "Không tải được Rayfield!", Duration = 5
    })
end

local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local RunService      = game:GetService("RunService")
local UIS             = game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")
local VirtualUser     = game:GetService("VirtualUser")
local Lighting        = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService     = game:GetService("HttpService")
local CoreGui         = game:GetService("CoreGui")
local player          = Players.LocalPlayer
local camera          = workspace.CurrentCamera
local mouse           = player:GetMouse()

local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")
local CommE = RS:WaitForChild("Remotes"):WaitForChild("CommE")

local newcclosure = newcclosure or function(f) return f end
local checkcaller = checkcaller or function() return false end

-- ================= CONFIG =================
getgenv().BF = getgenv().BF or {}
local BF = getgenv().BF
local defaults = {
    -- Farm
    AutoFarm = false, FarmMode = "Level", SelectWeapon = "Melee",
    AutoQuest = true, BringMob = true, FastAttack = true, AttackDelay = 0.07,
    AutoChest = false, ChestRadius = 500, ChestDelay = 0.25,
    AutoMastery = false,
    -- Buy
    AutoBuyBuso = false, AutoBuyKen = false, AutoBuySword = false, AutoBuyFruit = false,
    AutoBuyDelay = 1,
    -- Boss / Sea / Mat
    AutoBoss = false, SelectedBoss = "Nearest", AutoBossHop = false,
    AutoSeaBeast = false, AutoMaterial = false, SelectedMaterial = "Leather",
    -- Combat
    Aimbot = false, AimbotFOV = 200, AimbotSmooth = 0.12, SilentAim = true,
    AutoHaki = true, AutoKen = true, ObservationDodge = true,
    AutoSkill = false, AutoSkillDelay = 0.15,
    AutoKillAura = false, KillAuraRadius = 25,
    AutoBountyHunt = false, BountyMinValue = 5000,
    -- Player
    WalkSpeed = 16, JumpPower = 50, InfJump = false, SpeedEnabled = false,
    Noclip = false, SpeedBypass = true, FakeSpeed = 16,
    -- ESP
    ESP = false, ESP_Mob = true, ESP_Player = true, ESP_Fruit = true, ESP_Boss = true,
    ESPLine = true, ESPBox = true, ESPHighlight = true, ESPMaxDist = 1500,
    -- Stats
    AutoStats = true, StatPriority = "Melee",
    -- Fruit
    FruitNotifier = true, AutoStoreFruit = true, AdvancedFruitSniper = true,
    FruitNotifyCooldown = 30, SniperRange = 2000,
    AutoStoreInventory = false, AutoDropTrashFruit = false, DropTierMax = "C",
    -- Auto Fishing / Sail
    AutoFishing = false, AutoSail = false,
    -- Raid / Trial / Race / Awaken
    AutoRaid = false, AutoRaidKill = true, RaidChip = "Flame",
    AutoTrial = false,
    AutoRace = false, AutoAwaken = false,
    -- Codes
    AutoRedeemCodesOnLoad = false,
    -- Misc
    SuperLagFix = true, AntiCheatSoft = true, AntiAFK = true,
    AntiKick = true, AntiBreak = true, AntiFling = true,
    AutoRejoin = false, AutoSafe = false, SafeHpPercent = 30, SafeIsland = "Start Island",
    FruitServerHop = false,
    -- UI
    ShowFOV = true, Debug = false, ShowLog = false,
    -- CDK
    AutoCDKSequence = false,
}
for k, v in pairs(defaults) do
    if BF[k] == nil then BF[k] = v end
end

-- Cleanup old ESP
pcall(function()
    local old = CoreGui:FindFirstChild("BF_ESP")
    if old then old:Destroy() end
end)
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "BF_ESP"
ESPFolder.Parent = CoreGui

-- ================= LOG CONSOLE =================
local logGui, logFrame, logLabel
local logLines = {}
local function initLog()
    logGui = Instance.new("ScreenGui")
    logGui.Name = "BF_LOG"
    logGui.ResetOnSpawn = false
    logGui.IgnoreGuiInset = true
    logGui.DisplayOrder = 2147483550
    logGui.Parent = CoreGui

    logFrame = Instance.new("Frame")
    logFrame.Size = UDim2.new(0, 320, 0, 180)
    logFrame.Position = UDim2.new(0, 10, 1, -190)
    logFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
    logFrame.BackgroundTransparency = 0.15
    logFrame.BorderSizePixel = 1
    logFrame.BorderColor3 = Color3.fromRGB(180, 0, 255)
    logFrame.Visible = false
    logFrame.Parent = logGui

    logLabel = Instance.new("TextLabel")
    logLabel.Size = UDim2.new(1, -10, 1, -10)
    logLabel.Position = UDim2.new(0, 5, 0, 5)
    logLabel.BackgroundTransparency = 1
    logLabel.Text = ""
    logLabel.TextColor3 = Color3.fromRGB(200, 220, 255)
    logLabel.TextSize = 11
    logLabel.Font = Enum.Font.Code
    logLabel.TextXAlignment = Enum.TextXAlignment.Left
    logLabel.TextYAlignment = Enum.TextYAlignment.Top
    logLabel.TextWrapped = true
    logLabel.Parent = logFrame
end
initLog()

local function log(msg)
    local t = os.date("%H:%M:%S")
    local line = "[" .. t .. "] " .. tostring(msg)
    table.insert(logLines, 1, line)
    if #logLines > 20 then table.remove(logLines) end
    if logLabel then logLabel.Text = table.concat(logLines, "\n") end
    if BF.Debug then print("[BF] " .. line) end
end

-- ================= UTILS =================
local function getChar() return player.Character or player.CharacterAdded:Wait() end
local function getHRP()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getLevel()
    local ok, lvl = pcall(function() return player.Data.Level.Value end)
    return ok and lvl or 1
end

local tweenConn
local function tweenTo(cf, speed)
    speed = speed or 180
    local hrp = getHRP()
    if not hrp then return end
    if tweenConn then tweenConn:Disconnect(); tweenConn = nil end
    local dist = (hrp.Position - cf.Position).Magnitude
    local t = math.clamp(dist / speed, 0.1, 5)
    local tw = TweenService:Create(hrp, TweenInfo.new(t, Enum.EasingStyle.Linear), {CFrame = cf})
    tw:Play()
    tweenConn = RunService.Heartbeat:Connect(function()
        if hrp and hrp.Parent then
            local v = hrp.AssemblyLinearVelocity
            if v.Magnitude > 160 then
                hrp.AssemblyLinearVelocity = v.Unit * 160
            end
        end
    end)
    tw.Completed:Wait()
    if tweenConn then tweenConn:Disconnect(); tweenConn = nil end
end

local lastBring = 0
local function bringMobs(cf)
    if not BF.BringMob then return end
    if tick() - lastBring < 0.15 then return end
    lastBring = tick()
    if not workspace:FindFirstChild("Enemies") then return end
    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        local hum = mob:FindFirstChild("Humanoid")
        local hrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then
            hrp.CFrame = cf
            hrp.CanCollide = false
            pcall(function() hrp:SetNetworkOwner(player) end)
        end
    end
end

local function noclipLoop()
    if not BF.Noclip then return end
    local c = player.Character
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end

-- ================= METATABLE HOOK =================
local inHook = false
if not getgenv().BF_V6_HOOKED then
    getgenv().BF_V6_HOOKED = true
    pcall(function()
        local mt = getrawmetatable(game)
        local oldIndex, oldNewIndex, oldNamecall = mt.__index, mt.__newindex, mt.__namecall
        setreadonly(mt, false)

        mt.__index = newcclosure(function(self, key)
            if not inHook and not checkcaller() then
                local cfg = getgenv().BF
                if cfg and cfg.SpeedEnabled and cfg.SpeedBypass
                   and typeof(self) == "Instance" and self:IsA("Humanoid") then
                    local mc = player.Character
                    if mc and (self == mc or self:IsDescendantOf(mc)) and key == "WalkSpeed" then
                        return cfg.FakeSpeed
                    end
                end
            end
            return oldIndex(self, key)
        end)

        mt.__newindex = newcclosure(function(self, key, val)
            if not inHook and not checkcaller() then
                local cfg = getgenv().BF
                if cfg and cfg.SpeedEnabled and cfg.SpeedBypass
                   and typeof(self) == "Instance" and self:IsA("Humanoid") then
                    local mc = player.Character
                    if mc and (self == mc or self:IsDescendantOf(mc)) and key == "WalkSpeed" then
                        return oldNewIndex(self, key, cfg.WalkSpeed)
                    end
                end
            end
            return oldNewIndex(self, key, val)
        end)

        mt.__namecall = newcclosure(function(self, ...)
            if not inHook and not checkcaller() then
                local cfg = getgenv().BF
                local method = getnamecallmethod()
                if cfg then
                    if cfg.AntiKick and method == "Kick" and self == player then
                        log("Chặn Kick")
                        return nil
                    end
                    if cfg.AntiBreak and method == "BreakJoints" then
                        local mc = player.Character
                        if mc and typeof(self) == "Instance"
                           and (self == mc or self:IsDescendantOf(mc)) then
                            return nil
                        end
                    end
                    if method == "Destroy" and typeof(self) == "Instance" then
                        local mc = player.Character
                        if mc and (self == mc or (self.Parent == mc)) then
                            return nil
                        end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)

        setreadonly(mt, true)
    end)
end

-- ================= DATA TABLES =================
local QuestData = {
    {1, 9, "BanditQuest1", 1, "Bandit", CFrame.new(1060, 17, 1547)},
    {10, 14, "BanditQuest2", 1, "Desert Bandit", CFrame.new(944, 21, 1280)},
    {15, 29, "JungleQuest", 1, "Monkey", CFrame.new(-1602, 37, 146)},
    {30, 39, "JungleQuest", 2, "Gorilla", CFrame.new(-1165, 7, -367)},
    {40, 59, "BuggyQuest1", 1, "Pirate", CFrame.new(-1181, 5, 3804)},
    {60, 74, "BuggyQuest1", 2, "Brute", CFrame.new(-1145, 15, 4350)},
    {75, 89, "MarineQuest2", 1, "Marine", CFrame.new(-2827, 73, -3035)},
    {90, 99, "MarineQuest2", 2, "Marine Captain", CFrame.new(-2834, 73, -2986)},
    {100, 119, "SkyQuest", 1, "God's Guard", CFrame.new(-4721, 845, -1954)},
    {120, 149, "SkyQuest", 2, "Shanda", CFrame.new(-4752, 845, -1898)},
    {150, 174, "FountainQuest", 1, "Galley Pirate", CFrame.new(5556, 11, 4012)},
    {175, 189, "FountainQuest", 2, "Galley Captain", CFrame.new(5656, 38, 4925)},
    {190, 249, "Area1Quest", 1, "Raider", CFrame.new(-543, 40, 93)},
    {250, 274, "Area2Quest", 1, "Mercenary", CFrame.new(75, 40, 1445)},
    {275, 299, "Area2Quest", 2, "Swamp Thing", CFrame.new(-240, 33, 1600)},
    {300, 329, "Area3Quest", 1, "Factory Staff", CFrame.new(-270, 50, 400)},
    {330, 374, "Area3Quest", 2, "Factory Staff", CFrame.new(-280, 50, 400)},
    {375, 399, "Area4Quest", 1, "Marine", CFrame.new(-1820, 30, 6500)},
    {400, 449, "Area4Quest", 2, "Marine", CFrame.new(-1820, 30, 6500)},
    {450, 474, "Area5Quest", 1, "Raider", CFrame.new(-5000, 50, 4000)},
    {475, 524, "Area5Quest", 2, "Raider", CFrame.new(-5000, 50, 4000)},
    {525, 549, "Area6Quest", 1, "Swan Pirate", CFrame.new(1000, 10, -5000)},
    {550, 624, "Area6Quest", 2, "Swan Pirate", CFrame.new(1000, 10, -5000)},
    {625, 649, "Area7Quest", 1, "Pirate", CFrame.new(-1000, 10, -5000)},
    {650, 699, "Area7Quest", 2, "Pirate", CFrame.new(-1000, 10, -5000)},
    {700, 724, "Area8Quest", 1, "Marine", CFrame.new(-5000, 50, -5000)},
    {725, 774, "Area8Quest", 2, "Marine", CFrame.new(-5000, 50, -5000)},
    {775, 799, "Area9Quest", 1, "Raider", CFrame.new(5000, 50, 5000)},
    {800, 849, "Area9Quest", 2, "Raider", CFrame.new(5000, 50, 5000)},
    {850, 874, "Area10Quest", 1, "Pirate", CFrame.new(-8000, 50, 8000)},
    {875, 924, "Area10Quest", 2, "Pirate", CFrame.new(-8000, 50, 8000)},
    {925, 949, "Area11Quest", 1, "Marine", CFrame.new(8000, 50, -8000)},
    {950, 999, "Area11Quest", 2, "Marine", CFrame.new(8000, 50, -8000)},
    {1000, 1049, "Area12Quest", 1, "Raider", CFrame.new(-10000, 100, 10000)},
    {1050, 1099, "Area12Quest", 2, "Raider", CFrame.new(-10000, 100, 10000)},
    {1100, 1149, "Area13Quest", 1, "Pirate", CFrame.new(10000, 100, -10000)},
    {1150, 1199, "Area13Quest", 2, "Pirate", CFrame.new(10000, 100, -10000)},
    {1200, 1249, "Area14Quest", 1, "Marine", CFrame.new(-12000, 100, 12000)},
    {1250, 1299, "Area14Quest", 2, "Marine", CFrame.new(-12000, 100, 12000)},
    {1300, 1349, "Area15Quest", 1, "Raider", CFrame.new(12000, 100, -12000)},
    {1350, 1399, "Area15Quest", 2, "Raider", CFrame.new(12000, 100, -12000)},
    {1400, 1449, "Area16Quest", 1, "Pirate", CFrame.new(-14000, 100, 14000)},
    {1450, 1499, "Area16Quest", 2, "Pirate", CFrame.new(-14000, 100, 14000)},
    {1500, 1549, "Area17Quest", 1, "Marine", CFrame.new(14000, 100, -14000)},
    {1550, 1599, "Area17Quest", 2, "Marine", CFrame.new(14000, 100, -14000)},
    {1600, 1649, "Area18Quest", 1, "Raider", CFrame.new(-16000, 100, 16000)},
    {1650, 1699, "Area18Quest", 2, "Raider", CFrame.new(-16000, 100, 16000)},
    {1700, 1749, "Area19Quest", 1, "Pirate", CFrame.new(16000, 100, -16000)},
    {1750, 1799, "Area19Quest", 2, "Pirate", CFrame.new(16000, 100, -16000)},
    {1800, 1849, "Area20Quest", 1, "Marine", CFrame.new(-18000, 100, 18000)},
    {1850, 1899, "Area20Quest", 2, "Marine", CFrame.new(-18000, 100, 18000)},
    {1900, 1949, "Area21Quest", 1, "Raider", CFrame.new(18000, 100, -18000)},
    {1950, 1999, "Area21Quest", 2, "Raider", CFrame.new(18000, 100, -18000)},
    {2000, 2049, "Area22Quest", 1, "Pirate", CFrame.new(-20000, 100, 20000)},
    {2050, 2099, "Area22Quest", 2, "Pirate", CFrame.new(-20000, 100, 20000)},
    {2100, 2149, "Area23Quest", 1, "Marine", CFrame.new(20000, 100, -20000)},
    {2150, 2199, "Area23Quest", 2, "Marine", CFrame.new(20000, 100, -20000)},
    {2200, 2249, "Area24Quest", 1, "Raider", CFrame.new(-22000, 100, 22000)},
    {2250, 2299, "Area24Quest", 2, "Raider", CFrame.new(-22000, 100, 22000)},
    {2300, 2349, "Area25Quest", 1, "Pirate", CFrame.new(22000, 100, -22000)},
    {2350, 2399, "Area25Quest", 2, "Pirate", CFrame.new(22000, 100, -22000)},
    {2400, 2449, "Area26Quest", 1, "Marine", CFrame.new(-24000, 100, 24000)},
    {2450, 2499, "Area26Quest", 2, "Marine", CFrame.new(-24000, 100, 24000)},
    {2500, 99999, "Area26Quest", 2, "Marine", CFrame.new(-24000, 100, 24000)},
}

local BossList = {
    ["Nearest"] = nil,
    ["Saber Expert"] = CFrame.new(-1450, 30, -11800),
    ["Darkbeard"] = CFrame.new(3800, 25, -1500),
    ["Cursed Captain"] = CFrame.new(900, 150, 11000),
    ["Order"] = CFrame.new(-5500, 300, -7000),
    ["Cake Queen"] = CFrame.new(-2000, 50, -12000),
    ["Dough King"] = CFrame.new(-500, 100, -12000),
    ["Rip Indra"] = CFrame.new(-10000, 100, -15000),
    ["Soul Reaper"] = CFrame.new(-5000, 100, -10000),
    ["Stone"] = CFrame.new(-1000, 50, -5000),
    ["Leviathan"] = CFrame.new(0, 0, 0),
    ["The Strongest"] = CFrame.new(0, 0, 0),
    ["Thunder God"] = CFrame.new(0, 0, 0),
    ["Ice Admiral"] = CFrame.new(0, 0, 0),
}

local MaterialMobs = {
    ["Leather"] = {"Bandit", "Pirate", "Brute"},
    ["Scrap Metal"] = {"Machine", "Factory Staff"},
    ["Magma Ore"] = {"Magma Ninja", "Lava Pirate"},
    ["Fish Tail"] = {"Fishman Raider", "Fishman Pirate"},
    ["Bone"] = {"Skeleton", "Skeleton Archer"},
    ["Gunpowder"] = {"Pirate", "Marine"},
    ["Angel Wings"] = {"Angel", "Fallen Angel"},
    ["Dragon Scale"] = {"Dragon", "Dragon Warrior"},
    ["Meteorite"] = {"Meteor", "Meteorite"},
    ["Vampire Fang"] = {"Vampire", "Vampire Bat"},
    ["Ectoplasm"] = {"Ghost", "Ghost Pirate"},
    ["Demonic Wisp"] = {"Demon", "Demon Wisp"},
    ["Conjured Cocoa"] = {"Cocoa", "Conjured Cocoa"},
    ["Mini Tusk"] = {"Tusk", "Mini Tusk"},
    ["Tusk"] = {"Tusk", "Giant Tusk"},
}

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
    ["Third Sea"] = CFrame.new(-10000, 100, -15000),
}

local FruitTier = {
    S = {"Dragon", "Leopard", "Kitsune", "Dough", "Spirit", "Venom", "Shadow", "Control", "Mammoth", "T-Rex"},
    A = {"Buddha", "Portal", "Phoenix", "Rumble", "Blizzard", "Pain", "Gravity", "Quake", "Magma", "Light", "Love", "Spider", "Sound"},
    B = {"Flame", "Ice", "Sand", "Dark", "Rubber", "Diamond", "Falcon", "Bomb", "Spring", "Chop", "Smoke", "Spike", "Barrier"},
    C = {"Rocket", "Spin", "Blade", "Revive", "Tag", "Ghost", "Door", "Kilo"},
}
local TierRank = {S = 1, A = 2, B = 3, C = 4, D = 5}

local function getFruitTier(name)
    for tier, list in pairs(FruitTier) do
        for _, f in ipairs(list) do
            if name:lower():find(f:lower()) then return tier end
        end
    end
    return "D"
end

-- ================= CODES =================
local CODES = {
    "Sub2UncleKizaru", "FruitLover", "Chandler", "Kittgaming", "BluxFruits",
    "Cracked", "Despair", "Bignews", "JCWK", "Magicisland", "StarCode_Star",
    "Starcode_Star", "Sub2Fer999", "Enyu_is_Pro", "Magicbus", "fudd10",
    "fudd10_v2", "TheGreatAce", "Axiore", "Sub2Daigrock", "TantaiGaming",
    "StrawHatMaine", "Sub2OfficialNoobie", "Sunny", "mrfifa", "ThePower",
    "Sub2Jailbreak", "Sub2NoobMaster123", "Sub2KittGaming", "Sub2Toki",
    "Sub2Tanjiro", "Sub2GamerRobot", "Sub2Fshare", "Sub2AlendY", "Sub2Shad",
    "Sub2Flex", "Sub2Dady", "Sub2Zoro", "Sub2Reaper", "Sub2BloxFruits",
    "Sub2Luffy", "FUDD10", "FUDD10_V2", "Sub2CaptainMaui",
    "SUB2GAMERROBOT_EXP1", "SUB2GAMERROBOT_RESET1",
}
do
    local seen, uniq = {}, {}
    for _, c in ipairs(CODES) do
        if not seen[c] then seen[c] = true; table.insert(uniq, c) end
    end
    CODES = uniq
end

-- ================= AIMBOT =================
local function getClosest()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local closest, bestD = nil, BF.AimbotFOV

    local function check(obj)
        local hum = obj:FindFirstChildOfClass("Humanoid")
        local part = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart")
        if hum and part and hum.Health > 0 then
            local sp, onS = cam:WorldToViewportPoint(part.Position)
            if onS then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d < bestD then bestD = d; closest = part end
            end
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
        if mouse then
            pcall(function()
                mousemoverel((pos.X - mouse.X) * BF.AimbotSmooth, (pos.Y - mouse.Y) * BF.AimbotSmooth)
            end)
        end
    else
        camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, target.Position), BF.AimbotSmooth)
    end
end

-- ================= INF JUMP / SPEED =================
local infJumpConn
local function setupInfJump()
    if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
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

-- ================= WEAPON / HAKI / SKILL / DODGE / KILL AURA =================
local function equipWeapon()
    local char = getChar()
    if not char then return end
    local bp = player.Backpack
    local hum = getHum()
    if not hum then return end
    local function try(t)
        if t and t:IsA("Tool") then
            pcall(function() hum:EquipTool(t) end)
            return true
        end
    end
    if BF.SelectWeapon == "Melee" then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and (t.ToolTip == "Melee" or t.Name:find("Godhuman")
               or t.Name:find("Sanguine") or t.Name:find("Dragon") or t.Name:find("Sharkman")
               or t.Name:find("Electric") or t.Name:find("Death Step") or t.Name:find("Superhuman")
               or t.Name:find("Combat")) then
                return try(t)
            end
        end
    elseif BF.SelectWeapon == "Sword" then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == "Sword" then return try(t) end
        end
    elseif BF.SelectWeapon == "Blox Fruit" then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == "Blox Fruit" then return try(t) end
        end
    end
end

local lastHaki = 0
local function enableHaki()
    if not BF.AutoHaki then return end
    if tick() - lastHaki < 1 then return end
    lastHaki = tick()
    pcall(function()
        local char = getChar()
        if not char then return end
        if not char:FindFirstChild("HasBuso") then
            CommF:InvokeServer("Buso")
        end
    end)
end

local lastKen = 0
local function enableKen()
    if not BF.AutoKen then return end
    if tick() - lastKen < 1 then return end
    lastKen = tick()
    pcall(function() CommF:InvokeServer("Ken", true) end)
end

local lastDodge = 0
local function observationDodge()
    if not BF.ObservationDodge then return end
    local hum = getHum()
    local hrp = getHRP()
    if not hum or not hrp then return end
    if hum.Health < hum.MaxHealth * 0.95 and tick() - lastDodge > 0.8 then
        lastDodge = tick()
        local dir = Vector3.new(math.random(-1,1), 0, math.random(-1,1))
        if dir.Magnitude < 0.1 then dir = Vector3.new(1,0,0) end
        hrp.AssemblyLinearVelocity = dir.Unit * 60
        pcall(function() CommF:InvokeServer("Ken", true) end)
    end
end

local lastAttack = 0
local function fastAttack()
    if not BF.FastAttack then return end
    if tick() - lastAttack < 0.06 then return end
    lastAttack = tick()
    pcall(function()
        local tool = getChar() and getChar():FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new())
    end)
end

local lastSkill = 0
local function autoSkill()
    if not BF.AutoSkill then return end
    if tick() - lastSkill < BF.AutoSkillDelay then return end
    lastSkill = tick()
    local tool = getChar() and getChar():FindFirstChildOfClass("Tool")
    if not tool then return end
    for _, key in ipairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V}) do
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:SendKeyEvent(true, key, false, false)
            task.wait(0.03)
            VirtualUser:SendKeyEvent(false, key, false, false)
        end)
    end
end

local lastAura = 0
local function autoKillAura()
    if not BF.AutoKillAura then return end
    if tick() - lastAura < 0.1 then return end
    lastAura = tick()
    local hrp = getHRP()
    if not hrp then return end
    local hasTarget = false
    if workspace:FindFirstChild("Enemies") then
        for _, mob in ipairs(workspace.Enemies:GetChildren()) do
            local hum = mob:FindFirstChild("Humanoid")
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and mhrp then
                local d = (hrp.Position - mhrp.Position).Magnitude
                if d < BF.KillAuraRadius then hasTarget = true; break end
            end
        end
    end
    if hasTarget then
        fastAttack()
        autoSkill()
    end
end

-- ================= AUTO FARM LEVEL =================
local function getCurrentQuest()
    local lvl = getLevel()
    for _, q in ipairs(QuestData) do
        if lvl >= q[1] and lvl <= q[2] then return q end
    end
    return QuestData[#QuestData]
end

local function farmLevel()
    local q = getCurrentQuest()
    if not q then return end
    local questName, questId, mobName, mobCF = q[3], q[4], q[5], q[6]
    if BF.AutoQuest then
        pcall(function() CommF:InvokeServer("StartQuest", questName, questId) end)
    end
    local hrp = getHRP()
    if hrp and (hrp.Position - mobCF.Position).Magnitude > 25 then tweenTo(mobCF) end
    while BF.AutoFarm and BF.FarmMode == "Level" and getLevel() <= q[2] do
        enableHaki(); enableKen(); equipWeapon(); noclipLoop(); applySpeed()
        observationDodge(); autoSkill(); autoKillAura()
        local target
        if workspace:FindFirstChild("Enemies") then
            local hrp2 = getHRP()
            if hrp2 then
                local best, bestD = nil, 500
                for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                    if mob.Name == mobName then
                        local hum = mob:FindFirstChild("Humanoid")
                        local mhrp = mob:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and mhrp then
                            local d = (hrp2.Position - mhrp.Position).Magnitude
                            if d < bestD then bestD = d; best = mob end
                        end
                    end
                end
                target = best
            end
        end
        if target and target:FindFirstChild("HumanoidRootPart") then
            local eHRP = target.HumanoidRootPart
            getHRP().CFrame = eHRP.CFrame * CFrame.new(0, 0, 3.2)
            bringMobs(eHRP.CFrame)
            fastAttack()
        else tweenTo(mobCF) end
        task.wait(BF.AttackDelay)
    end
end

-- ================= AUTO CHEST =================
local lastChest = 0
local function autoChest()
    if not BF.AutoChest then return end
    if tick() - lastChest < BF.ChestDelay then return end
    local hrp = getHRP()
    if not hrp then return end
    lastChest = tick()
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            local name = (desc.ActionText or ""):lower()
            local obj = (desc.ObjectText or ""):lower()
            if name:find("open") or name:find("chest") or obj:find("chest") or obj:find("treasure") then
                local parent = desc.Parent
                if parent and parent:IsA("BasePart") then
                    local d = (hrp.Position - parent.Position).Magnitude
                    if d < BF.ChestRadius then
                        if d > 10 then
                            pcall(function() hrp.CFrame = CFrame.new(parent.Position + Vector3.new(0, 3, 0)) end)
                        end
                        pcall(function()
                            desc:InputHoldBegin(); task.wait(0.2); desc:InputHoldEnd()
                        end)
                        return
                    end
                end
            end
        end
    end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and (v.Name:lower():find("chest") or v.Name:lower() == "treasure") then
            local root = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            if root then
                local d = (hrp.Position - root.Position).Magnitude
                if d < BF.ChestRadius then
                    tweenTo(CFrame.new(root.Position + Vector3.new(0, 2, 0)), 200)
                    local prompt = v:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then
                        pcall(function() prompt:InputHoldBegin(); task.wait(0.2); prompt:InputHoldEnd() end)
                    end
                    break
                end
            end
        end
    end
end

-- ================= AUTO MASTERY =================
local function farmMastery()
    if not BF.AutoMastery then return end
    if BF.AutoFarm and BF.FarmMode == "Level" then return end
    equipWeapon(); enableHaki(); noclipLoop()
    local target
    if workspace:FindFirstChild("Enemies") then
        local hrp = getHRP()
        if hrp then
            local best, bestD = nil, 300
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                local hum = mob:FindFirstChild("Humanoid")
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and mhrp then
                    local d = (hrp.Position - mhrp.Position).Magnitude
                    if d < bestD then bestD = d; best = mob end
                end
            end
            target = best
        end
    end
    if target and target:FindFirstChild("HumanoidRootPart") then
        getHRP().CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3.2)
        bringMobs(target.HumanoidRootPart.CFrame)
        fastAttack()
    end
end

-- ================= AUTO BUY =================
local lastBuy = 0
local function autoBuy()
    if tick() - lastBuy < BF.AutoBuyDelay then return end
    lastBuy = tick()
    local hrp = getHRP()
    if not hrp then return end

    if BF.AutoBuyBuso or BF.AutoBuyKen then
        for _, npc in ipairs(workspace:GetDescendants()) do
            if npc:IsA("Model") and (npc.Name:lower():find("haki") or npc.Name:lower():find("instructor")) then
                local root = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                if root then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < 40 then
                        local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then
                            pcall(function()
                                prompt:InputHoldBegin(); task.wait(0.3); prompt:InputHoldEnd()
                            end)
                            log("Thử mua Haki tại NPC")
                        end
                    else
                        tweenTo(CFrame.new(root.Position + Vector3.new(0, 3, 0)), 200)
                    end
                    break
                end
            end
        end
    end

    if BF.AutoBuySword then
        for _, npc in ipairs(workspace:GetDescendants()) do
            if npc:IsA("Model") and (npc.Name:lower():find("sword") or npc.Name:lower():find("dealer")) then
                local root = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                if root then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < 40 then
                        local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then
                            pcall(function()
                                prompt:InputHoldBegin(); task.wait(0.3); prompt:InputHoldEnd()
                            end)
                            log("Thử mua Sword tại NPC")
                        end
                    else
                        tweenTo(CFrame.new(root.Position + Vector3.new(0, 3, 0)), 200)
                    end
                    break
                end
            end
        end
    end

    if BF.AutoBuyFruit then
        for _, npc in ipairs(workspace:GetDescendants()) do
            if npc:IsA("Model") and (npc.Name:lower():find("fruit") and npc.Name:lower():find("dealer")) then
                local root = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                if root then
                    local d = (hrp.Position - root.Position).Magnitude
                    if d < 40 then
                        local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then
                            pcall(function()
                                prompt:InputHoldBegin(); task.wait(0.3); prompt:InputHoldEnd()
                            end)
                            log("Thử mua Fruit tại NPC")
                        end
                    else
                        tweenTo(CFrame.new(root.Position + Vector3.new(0, 3, 0)), 200)
                    end
                    break
                end
            end
        end
    end
end

-- ================= AUTO FISHING =================
local lastFish = 0
local function autoFishing()
    if not BF.AutoFishing then return end
    if tick() - lastFish < 2 then return end
    lastFish = tick()
    local hrp = getHRP()
    if not hrp then return end
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            local action = (desc.ActionText or ""):lower()
            local obj = (desc.ObjectText or ""):lower()
            if action:find("fish") or action:find("cast") or action:find("reel") or action:find("catch")
               or obj:find("fish") or obj:find("fishing") then
                local parent = desc.Parent
                if parent and parent:IsA("BasePart") then
                    local d = (hrp.Position - parent.Position).Magnitude
                    if d < 40 then
                        if d > 8 then
                            pcall(function() hrp.CFrame = CFrame.new(parent.Position + Vector3.new(0, 3, 0)) end)
                        end
                        pcall(function()
                            desc:InputHoldBegin(); task.wait(0.3); desc:InputHoldEnd()
                        end)
                        return
                    else
                        tweenTo(CFrame.new(parent.Position + Vector3.new(0, 3, 0)), 200)
                        return
                    end
                end
            end
        end
    end
end

-- ================= AUTO SAIL =================
local lastSail = 0
local function autoSail()
    if not BF.AutoSail then return end
    if tick() - lastSail < 0.5 then return end
    lastSail = tick()
    local hum = getHum()
    if not hum then return end
    if not hum.SeatPart then
        local hrp = getHRP()
        if not hrp then return end
        for _, seat in ipairs(workspace:GetDescendants()) do
            if seat:IsA("VehicleSeat") then
                local d = (hrp.Position - seat.Position).Magnitude
                if d < 60 then
                    pcall(function() seat:Sit(hum) end)
                    log("Đã ngồi vào ghế lái")
                    break
                end
            end
        end
    end
    if hum.SeatPart then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:SendKeyEvent(true, Enum.KeyCode.W, false, false)
        end)
    end
end

-- ================= BOSS / SEA / MAT =================
local function getNearestBoss()
    local nearest, dist = nil, 2000
    local hrp = getHRP()
    if not hrp or not workspace:FindFirstChild("Enemies") then return nil end
    for _, mob in ipairs(workspace.Enemies:GetChildren()) do
        if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 and BossList[mob.Name] then
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if mhrp then
                local d = (hrp.Position - mhrp.Position).Magnitude
                if d < dist then dist = d; nearest = mob end
            end
        end
    end
    return nearest
end

local function farmBoss()
    while BF.AutoBoss or (BF.AutoFarm and BF.FarmMode == "Boss") do
        enableHaki(); enableKen(); equipWeapon(); noclipLoop()
        observationDodge(); autoSkill(); autoKillAura()
        local target = getNearestBoss()
        if BF.SelectedBoss ~= "Nearest" and workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                if mob.Name == BF.SelectedBoss and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                    target = mob; break
                end
            end
        end
        if target and target:FindFirstChild("HumanoidRootPart") then
            getHRP().CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4)
            bringMobs(target.HumanoidRootPart.CFrame)
            fastAttack()
        elseif BF.SelectedBoss ~= "Nearest" and BossList[BF.SelectedBoss] then
            tweenTo(BossList[BF.SelectedBoss])
            if BF.AutoBossHop then
                pcall(function()
                    local placeId = game.PlaceId
                    local req = game:HttpGet("https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100")
                    local data = HttpService:JSONDecode(req)
                    for _, s in ipairs(data.data) do
                        if s.playing < s.maxPlayers and s.id ~= game.JobId then
                            TeleportService:TeleportToPlaceInstance(placeId, s.id, player)
                            return
                        end
                    end
                end)
            end
        end
        task.wait(BF.AttackDelay)
    end
end

local function farmSeaBeast()
    while BF.AutoSeaBeast or (BF.AutoFarm and BF.FarmMode == "SeaBeast") do
        enableHaki(); enableKen(); equipWeapon(); noclipLoop()
        autoSkill(); autoKillAura()
        local beast
        for _, v in ipairs(workspace:GetChildren()) do
            if (v.Name:find("SeaBeast") or v.Name:find("Sea Beast")) and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                beast = v; break
            end
        end
        if beast and beast:FindFirstChild("HumanoidRootPart") then
            getHRP().CFrame = beast.HumanoidRootPart.CFrame * CFrame.new(0, 0, 15)
            fastAttack()
        end
        task.wait(0.15)
    end
end

local function farmMaterial()
    while BF.AutoMaterial or (BF.AutoFarm and BF.FarmMode == "Material") do
        enableHaki(); equipWeapon(); noclipLoop(); autoSkill(); autoKillAura()
        local list = MaterialMobs[BF.SelectedMaterial] or {}
        local target
        if workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                for _, name in ipairs(list) do
                    if mob.Name == name and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                        target = mob; break
                    end
                end
                if target then break end
            end
        end
        if target and target:FindFirstChild("HumanoidRootPart") then
            getHRP().CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            bringMobs(target.HumanoidRootPart.CFrame)
            fastAttack()
        end
        task.wait(BF.AttackDelay)
    end
end

-- ================= STORE / DROP FRUIT =================
local function storeAllFruit()
    if not BF.AutoStoreInventory then return end
    pcall(function() CommF:InvokeServer("StoreAllFruit") end)
end

local function dropTrashFruit()
    if not BF.AutoDropTrashFruit then return end
    local bp = player.Backpack
    if not bp then return end
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
            local tier = getFruitTier(tool.Name)
            if (TierRank[tier] or 5) >= (TierRank[BF.DropTierMax] or 4) then
                pcall(function() tool.Parent = workspace end)
                log("Drop fruit rác: " .. tool.Name .. " (" .. tier .. ")")
            end
        end
    end
end

-- ================= FRUIT NOTIFIER / SNIPER / SERVER HOP =================
local lastFruitSet = {}
local lastNotify = 0
local function fruitNotifier()
    if not BF.FruitNotifier then return end
    local now = tick()
    local current = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Tool") and v.Name:lower():find("fruit") then
            current[v] = true
            if not lastFruitSet[v] and now - lastNotify > BF.FruitNotifyCooldown then
                lastNotify = now
                pcall(function()
                    Rayfield:Notify({Title = "Fruit Spawn", Content = v.Name, Duration = 5})
                end)
                log("Fruit spawn: " .. v.Name)
            end
        end
    end
    lastFruitSet = current
end

local lastSniper = 0
local function advancedFruitSniper()
    if not BF.AdvancedFruitSniper then return end
    if tick() - lastSniper < 0.5 then return end
    lastSniper = tick()
    local hrp = getHRP()
    if not hrp then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:lower():find("fruit") then
            local d = (hrp.Position - v.Handle.Position).Magnitude
            if d < BF.SniperRange then
                pcall(function()
                    Rayfield:Notify({Title = "Fruit Sniper",
                        Content = v.Name .. " | " .. math.floor(d) .. " studs", Duration = 5})
                end)
                log("Sniper tới fruit: " .. v.Name)
                tweenTo(v.Handle.CFrame)
                if BF.AutoStoreFruit then
                    task.wait(0.4)
                    pcall(function() CommF:InvokeServer("StoreFruit", v.Name) end)
                end
                break
            end
        end
    end
end

local function fruitSpamServerHop()
    local placeId = game.PlaceId
    local servers = {}
    local success, req = pcall(function()
        return game:HttpGet("https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100")
    end)
    if not success then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(req) end)
    if not ok then return end
    for _, s in ipairs(data.data) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
            table.insert(servers, {id = s.id, playing = s.playing})
        end
    end
    table.sort(servers, function(a,b) return a.playing < b.playing end)
    if #servers > 0 then
        pcall(function()
            Rayfield:Notify({Title="Fruit Server", Content="Hopping...", Duration = 4})
        end)
        log("Hop fruit server")
        TeleportService:TeleportToPlaceInstance(placeId, servers[1].id, player)
    end
end

-- ================= REDEEM CODES =================
local function redeemCode(code)
    pcall(function() CommF:InvokeServer("RedeemCode", code) end)
    task.wait(0.5)
    pcall(function() CommF:InvokeServer("Redeem", code) end)
end

local function redeemAllCodes()
    log("Bắt đầu redeem " .. #CODES .. " codes")
    for _, code in ipairs(CODES) do
        redeemCode(code)
        task.wait(0.4)
    end
    log("Redeem xong")
end

-- ================= AUTO RAID / TRIAL =================
local lastRaid = 0
local function autoRaid()
    if tick() - lastRaid < 3 then return end
    lastRaid = tick()
    pcall(function() CommF:InvokeServer("RaidsNpc", "Start", BF.RaidChip) end)
    task.wait(1)
    local raidIsland = CFrame.new(5000, 100, -5000)
    if getHRP() then tweenTo(raidIsland, 300) end
    if BF.AutoRaidKill then
        for _, mob in ipairs(workspace:GetDescendants()) do
            if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if mhrp and getHRP() then
                    getHRP().CFrame = mhrp.CFrame * CFrame.new(0, 0, 4)
                    equipWeapon(); fastAttack()
                end
            end
        end
    end
end

local lastTrial = 0
local function autoTrial()
    if tick() - lastTrial < 2 then return end
    lastTrial = tick()
    pcall(function() CommF:InvokeServer("StartTrial") end)
    task.wait(1)
    for _, mob in ipairs(workspace:GetDescendants()) do
        if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if mhrp and getHRP() and (getHRP().Position - mhrp.Position).Magnitude < 500 then
                getHRP().CFrame = mhrp.CFrame * CFrame.new(0, 0, 3.5)
                equipWeapon(); fastAttack()
            end
        end
    end
end

-- ================= AUTO RACE / AWAKEN =================
local lastRace = 0
local function autoRace()
    if tick() - lastRace < 5 then return end
    lastRace = tick()
    local temple = CFrame.new(-10000, 100, -15000)
    if getHRP() then tweenTo(temple, 300) end
    task.wait(1)
    for _, npc in ipairs(workspace:GetDescendants()) do
        if npc:IsA("Model") and (npc.Name:lower():find("race") or npc.Name:lower():find("master")) then
            local root = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
            if root and getHRP() and (getHRP().Position - root.Position).Magnitude < 60 then
                local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
                if prompt then
                    pcall(function()
                        prompt:InputHoldBegin(); task.wait(0.3); prompt:InputHoldEnd()
                    end)
                end
                pcall(function() CommF:InvokeServer("RaceV4") end)
                log("Thử Race V4")
                break
            end
        end
    end
end

local lastAwaken = 0
local function autoAwaken()
    if tick() - lastAwaken < 3 then return end
    lastAwaken = tick()
    local fruitName
    for _, t in ipairs(player.Backpack:GetChildren()) do
        if t:IsA("Tool") and t.ToolTip == "Blox Fruit" then
            fruitName = t.Name; break
        end
    end
    if not fruitName then return end
    for i = 1, 5 do
        pcall(function() CommF:InvokeServer("Awaken", fruitName, i) end)
        task.wait(0.3)
    end
    log("Thử awaken fruit: " .. fruitName)
end

-- ================= ESP =================
local ESP_Entries = {}

local function ensureESPEntry(model)
    if ESP_Entries[model] then return ESP_Entries[model] end
    local d = {}
    local bb = Instance.new("BillboardGui")
    bb.Name = "BF_ESP_" .. tostring(math.random(10000, 99999))
    bb.Size = UDim2.new(0, 140, 0, 44)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    bb.Parent = ESPFolder

    local nl = Instance.new("TextLabel")
    nl.Size = UDim2.new(1, 0, 0, 18); nl.BackgroundTransparency = 1
    nl.TextColor3 = Color3.fromRGB(255, 80, 80); nl.TextStrokeTransparency = 0.25
    nl.Font = Enum.Font.GothamBold; nl.TextSize = 14; nl.Parent = bb

    local dl = Instance.new("TextLabel")
    dl.Size = UDim2.new(1, 0, 0, 14); dl.Position = UDim2.new(0, 0, 0, 17)
    dl.BackgroundTransparency = 1; dl.TextColor3 = Color3.fromRGB(255, 255, 0)
    dl.TextStrokeTransparency = 0.25; dl.Font = Enum.Font.Gotham; dl.TextSize = 12; dl.Parent = bb

    d.Billboard, d.NameLbl, d.DistLbl = bb, nl, dl

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    line.BorderSizePixel = 0
    line.Size = UDim2.new(0, 0, 0, 2)
    line.Visible = false
    line.ZIndex = 100
    line.Parent = ESPFolder
    d.Line = line

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 1
    box.BorderColor3 = Color3.fromRGB(0, 255, 255)
    box.Size = UDim2.new(0, 0, 0, 0)
    box.Visible = false
    box.ZIndex = 101
    box.Parent = ESPFolder
    d.Box = box

    pcall(function()
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(255, 0, 0)
        hl.FillTransparency = 0.65
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = false
        hl.Parent = ESPFolder
        d.HL = hl
    end)

    ESP_Entries[model] = d
    return d
end

local function updateESP()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local camPos = cam.CFrame.Position
    local vp = cam.ViewportSize
    local from = Vector2.new(vp.X / 2, vp.Y)

    local targets = {}
    if BF.ESP then
        if BF.ESP_Player then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= player and plr.Character then
                    targets[plr.Character] = {color = Color3.fromRGB(255, 80, 80), text = plr.Name}
                end
            end
        end
        if workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                    if BF.ESP_Boss and BossList[mob.Name] then
                        targets[mob] = {color = Color3.fromRGB(255, 40, 40), text = "[BOSS] "..mob.Name}
                    elseif BF.ESP_Mob then
                        targets[mob] = {color = Color3.fromRGB(80, 255, 120), text = mob.Name}
                    end
                end
            end
        end
        if BF.ESP_Fruit then
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:lower():find("fruit") then
                    targets[v] = {color = Color3.fromRGB(255, 220, 40), text = v.Name, fruit = true}
                end
            end
        end
    end

    for model, info in pairs(targets) do
        local d = ensureESPEntry(model)
        d.NameLbl.Text = info.text
        d.NameLbl.TextColor3 = info.color

        local part = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Handle") or model:FindFirstChild("Head")
        if part then
            local dist = (camPos - part.Position).Magnitude
            if dist <= BF.ESPMaxDist then
                d.Billboard.Enabled = true
                d.Billboard.Adornee = part
                d.DistLbl.Text = string.format("%dm", math.floor(dist))
                d.DistLbl.Visible = true

                if BF.ESPLine or BF.ESPBox then
                    local sp, onS = cam:WorldToViewportPoint(part.Position)
                    if onS then
                        if BF.ESPLine then
                            local to = Vector2.new(sp.X, sp.Y)
                            local delta = to - from
                            local len = delta.Magnitude
                            local mid = (from + to) / 2
                            d.Line.Position = UDim2.fromOffset(mid.X, mid.Y)
                            d.Line.Size = UDim2.new(0, len, 0, 2)
                            d.Line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                            d.Line.Visible = true
                            d.Line.BackgroundColor3 = info.color
                        else d.Line.Visible = false end
                        if BF.ESPBox then
                            local h = 40
                            local w = h * 0.65
                            d.Box.Position = UDim2.fromOffset(sp.X - w / 2, sp.Y - h / 2)
                            d.Box.Size = UDim2.new(0, w, 0, h)
                            d.Box.Visible = true
                            d.Box.BorderColor3 = info.color
                        else d.Box.Visible = false end
                    else
                        d.Line.Visible = false; d.Box.Visible = false
                    end
                else
                    d.Line.Visible = false; d.Box.Visible = false
                end

                if d.HL then
                    d.HL.Enabled = BF.ESPHighlight
                    d.HL.Adornee = model
                    d.HL.FillColor = info.color
                end
            else
                d.Billboard.Enabled = false
                d.Line.Visible = false; d.Box.Visible = false
                if d.HL then d.HL.Enabled = false end
            end
        else
            d.Billboard.Enabled = false
            d.Line.Visible = false; d.Box.Visible = false
            if d.HL then d.HL.Enabled = false end
        end
    end

    for model, d in pairs(ESP_Entries) do
        if not targets[model] then
            d.Billboard.Enabled = false
            d.Line.Visible = false; d.Box.Visible = false
            if d.HL then d.HL.Enabled = false end
        end
    end
end

-- ================= FOV CIRCLE =================
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "BF_FOV"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.DisplayOrder = 2147483500
fovGui.Parent = CoreGui

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 2
fovCircle.BorderColor3 = Color3.fromRGB(255, 100, 0)
fovCircle.Visible = false
fovCircle.Parent = fovGui
pcall(function()
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = fovCircle
end)

local function updateFOVCircle()
    local size = BF.AimbotFOV * 2
    fovCircle.Size = UDim2.fromOffset(size, size)
    fovCircle.Visible = BF.ShowFOV and BF.Aimbot
    fovCircle.BorderColor3 = BF.Aimbot and Color3.fromRGB(255, 100, 0) or Color3.fromRGB(0, 255, 200)
end
updateFOVCircle()

-- ================= AUTO STATS / LAG FIX / ANTI-CHEAT =================
local function autoStats()
    if not BF.AutoStats then return end
    local points = 0
    pcall(function() points = player.Data.Points.Value end)
    if points > 0 then
        pcall(function() CommF:InvokeServer("AddPoint", BF.StatPriority, points) end)
    end
end

local function superLagFix()
    if not BF.SuperLagFix then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        end
    end
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    pcall(function() setfpscap(999) end)
end

local antiCheatConn
local function antiCheatSoft()
    if antiCheatConn then antiCheatConn:Disconnect(); antiCheatConn = nil end
    if not BF.AntiCheatSoft then return end
    antiCheatConn = RunService.Heartbeat:Connect(function()
        if not BF.AntiCheatSoft then return end
        local h = getHRP()
        if h and h.AssemblyLinearVelocity.Magnitude > 170 then
            h.AssemblyLinearVelocity = h.AssemblyLinearVelocity.Unit * 150
        end
    end)
end

local function antiFling()
    if not BF.AntiFling then return end
    local h = getHRP()
    if not h then return end
    if h.AssemblyLinearVelocity.Magnitude > 500 then
        h.AssemblyLinearVelocity = Vector3.zero
        h.AssemblyAngularVelocity = Vector3.zero
    end
end

local function autoSafe()
    if not BF.AutoSafe then return end
    local hum = getHum()
    local hrp = getHRP()
    if not hum or not hrp then return end
    local hpPct = (hum.Health / hum.MaxHealth) * 100
    if hpPct < BF.SafeHpPercent then
        local safeCf = Islands[BF.SafeIsland]
        if safeCf then
            tweenTo(safeCf, 300)
            log("Auto Safe: TP về " .. BF.SafeIsland)
        end
    end
end

local function autoBountyHunt()
    if not BF.AutoBountyHunt then return end
    local hrp = getHRP()
    if not hrp then return end
    local best, bestD = nil, 3000
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local ls = plr:FindFirstChild("leaderstats")
            local bounty = ls and ls:FindFirstChild("Bounty")
            if bounty and bounty.Value >= BF.BountyMinValue then
                local ph = plr.Character:FindFirstChild("HumanoidRootPart")
                if ph then
                    local d = (hrp.Position - ph.Position).Magnitude
                    if d < bestD then bestD = d; best = ph end
                end
            end
        end
    end
    if best then
        local h = getHum()
        if h and h.Health > 0 then
            tweenTo(best.CFrame * CFrame.new(0, 0, 3), 300)
            equipWeapon(); fastAttack()
        end
    end
end

local function autoRejoin()
    if not BF.AutoRejoin then return end
    pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
end

-- ================= TELEPORT FUNCTIONS =================
local function tpToPlayer(plr)
    if not plr or plr == player then return end
    local c = plr.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if hrp then tweenTo(hrp.CFrame * CFrame.new(0, 0, -3)) end
end

local function tpToNPC(name)
    local target = name:lower()
    for _, npc in ipairs(workspace:GetDescendants()) do
        if npc:IsA("Model") and npc.Name:lower():find(target) then
            local root = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
            if root then tweenTo(CFrame.new(root.Position + Vector3.new(0, 3, 0)), 300); return end
        end
    end
end

local function tpToChest()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name:lower():find("chest") then
            local root = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            if root then tweenTo(CFrame.new(root.Position + Vector3.new(0, 2, 0)), 300); return end
        end
    end
end

local function tpToNearestFruit()
    local hrp = getHRP()
    if not hrp then return end
    local best, bestD = nil, 99999
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:lower():find("fruit") then
            local d = (hrp.Position - v.Handle.Position).Magnitude
            if d < bestD then bestD = d; best = v end
        end
    end
    if best then tweenTo(best.Handle.CFrame, 300) end
end

local function tpCustom(x, y, z)
    tweenTo(CFrame.new(x, y, z), 300)
end

-- ================= CONFIG SAVE / LOAD =================
local CONFIG_FILE = "BF_Ultimate_v6_Config.json"
local function saveConfig()
    local data = {}
    for k, v in pairs(BF) do
        if type(v) ~= "function" and type(v) ~= "userdata" then
            data[k] = v
        end
    end
    local ok = pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(data)) end)
    if ok then log("Đã lưu config vào " .. CONFIG_FILE)
    else log("Không thể lưu config (executor không hỗ trợ writefile)") end
end

local function loadConfig()
    local ok, content = pcall(function() return readfile(CONFIG_FILE) end)
    if not ok or not content then log("Không có config để load"); return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not ok2 or type(data) ~= "table" then log("Config lỗi"); return end
    for k, v in pairs(data) do
        if BF[k] ~= nil then BF[k] = v end
    end
    log("Đã load config")
end

local function serverHopNormal()
    local placeId = game.PlaceId
    local ok, req = pcall(function()
        return game:HttpGet("https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100")
    end)
    if not ok then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(req) end)
    if not ok2 then return end
    local servers = {}
    for _, s in ipairs(data.servers or data.data or {}) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
            table.insert(servers, s.id)
        end
    end
    if #servers > 0 then
        TeleportService:TeleportToPlaceInstance(placeId, servers[math.random(1,#servers)], player)
    end
end

-- ================= CDK (CURSED DUAL KATANA) FUNCTIONS =================
local function findPromptByKeywords(keywords)
    local results = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            local action = (d.ActionText or ""):lower()
            local obj = (d.ObjectText or ""):lower()
            for _, kw in ipairs(keywords) do
                if action:find(kw:lower()) or obj:find(kw:lower()) then
                    table.insert(results, d); break
                end
            end
        end
    end
    return results
end

local function interactPrompt(prompt, holdTime)
    if not prompt then return false end
    local parent = prompt.Parent
    if not parent or not parent:IsA("BasePart") then
        local bp = parent and parent:FindFirstChildWhichIsA("BasePart", true)
        if bp then parent = bp else return false end
    end
    local hrp = getHRP()
    if not hrp then return false end
    local d = (hrp.Position - parent.Position).Magnitude
    if d > 8 then
        tweenTo(CFrame.new(parent.Position + Vector3.new(0, 3, 0)), 200)
        task.wait(0.3)
    end
    local ok = pcall(function()
        prompt:InputHoldBegin()
        task.wait(holdTime or 0.3)
        prompt:InputHoldEnd()
    end)
    if ok then log("Tương tác prompt: " .. tostring(prompt.ActionText) .. " | " .. tostring(prompt.ObjectText)) end
    return ok
end

local function checkCDKPrerequisites()
    local errors = {}
    local lvl = getLevel()
    if lvl < 2200 then table.insert(errors, "Level cần 2200+ (hiện " .. lvl .. ")") end
    local hasYama, hasTushita = false, false
    for _, t in ipairs(player.Backpack:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            if n:find("yama") then hasYama = true end
            if n:find("tushita") then hasTushita = true end
        end
    end
    if not hasYama then table.insert(errors, "Chưa có Yama") end
    if not hasTushita then table.insert(errors, "Chưa có Tushita") end
    if #errors > 0 then
        log("THIẾU ĐIỀU KIỆN:")
        for _, e in ipairs(errors) do log("  - " .. e) end
        return false
    end
    log("Đủ điều kiện CDK: Level " .. lvl .. ", Yama + Tushita")
    return true
end

local function step_CDKCryptMaster()
    log("CDK Bước 1: Tìm Crypt Master...")
    local prompts = findPromptByKeywords({"crypt", "master", "scroll", "trial", "dual", "oden"})
    if #prompts == 0 then log("Không tìm thấy prompt Crypt Master."); return false end
    for _, prompt in ipairs(prompts) do
        interactPrompt(prompt, 0.3); task.wait(0.5)
    end
    return true
end

local function step_CDKTushitaNPCs()
    log("CDK Bước 2a: 3 NPC ở cảng...")
    local prompts = findPromptByKeywords({"port", "dock", "captain", "harbor", "sailor", "piece", "tushita"})
    local count = 0
    for _, prompt in ipairs(prompts) do
        if interactPrompt(prompt, 0.3) then count = count + 1 end
        if count >= 3 then break end
        task.wait(0.5)
    end
    log("Đã tương tác " .. count .. "/3 NPC cảng")
    return count >= 3
end

local function step_CDKTushitaRaid()
    log("CDK Bước 2b: Pirate Raid — PHẢI THỦ CÔNG (chờ raid spawn).")
    while task.wait(1) do
        local mobsFound = false
        if workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                local hum = mob:FindFirstChild("Humanoid")
                if hum and hum.Health > 0 then
                    mobsFound = true
                    local mhrp = mob:FindFirstChild("HumanoidRootPart")
                    local hrp = getHRP()
                    if mhrp and hrp then
                        hrp.CFrame = mhrp.CFrame * CFrame.new(0, 0, 3.2)
                        fastAttack()
                    end
                end
            end
        end
        if not mobsFound then
            log("Không có mob raid. Thoát (tự vào raid thủ công).")
            break
        end
        task.wait(0.2)
    end
end

local function step_CDKTushitaBigMom()
    log("CDK Bước 2c: Đánh Big Mom...")
    return killMob("Big Mom", 60)
end

local function step_CDKTushitaTorch()
    log("CDK Bước 2d: Thắp đuốc Tushita...")
    local torchPrompts = findPromptByKeywords({"torch", "light", "ignite", "flame", "fire"})
    if #torchPrompts == 0 then log("Không tìm thấy đuốc."); return false end
    for _, prompt in ipairs(torchPrompts) do
        interactPrompt(prompt, 0.3); task.wait(0.5)
    end
    log("Đã thắp " .. #torchPrompts .. " đuốc")
    return true
end

local function step_CDKYamaPain()
    log("CDK Bước 3a: Pain and Suffering — PHẢI THỦ CÔNG (nhờ bạn đánh PvP).")
    local prompts = findPromptByKeywords({"pain", "suffering", "yama", "trial"})
    for _, prompt in ipairs(prompts) do
        interactPrompt(prompt, 0.3); task.wait(0.5)
    end
    return true
end

local function step_CDKYamaPurple()
    log("CDK Bước 3b: Diệt mob dấu tím...")
    local mobKeywords = {"cursed", "marked", "purple", "yama", "spirit", "ghost"}
    local start = tick()
    while tick() - start < 120 do
        local found = false
        if workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                local n = mob.Name:lower()
                for _, kw in ipairs(mobKeywords) do
                    if n:find(kw) then
                        local hum = mob:FindFirstChild("Humanoid")
                        local mhrp = mob:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and mhrp then
                            found = true
                            local hrp = getHRP()
                            if hrp then
                                hrp.CFrame = mhrp.CFrame * CFrame.new(0, 0, 3.2)
                                fastAttack()
                            end
                            break
                        end
                    end
                end
                if found then break end
            end
        end
        if not found then
            task.wait(1)
            if tick() - start > 30 then
                log("Không thấy mob dấu tím. TP sang đảo khác thủ công.")
                break
            end
        end
        task.wait(0.2)
    end
end

local function step_CDKStoneTablet()
    log("CDK Bước 4: Bệ đá + Alucard Gems...")
    local prompts = findPromptByKeywords({"tablet", "stone", "pedestal", "alucard", "gem", "secret", "dual", "cursed"})
    local interacted = false
    for _, prompt in ipairs(prompts) do
        interactPrompt(prompt, 0.4); interacted = true; task.wait(0.5)
    end
    if not interacted then log("Không tìm thấy bệ đá.") end
    local gems = 0
    for _, item in ipairs(player.Backpack:GetChildren()) do
        if item.Name:lower():find("alucard") and item.Name:lower():find("gem") then
            gems = gems + 1
        end
    end
    log("Đang có " .. gems .. " Alucard Gems")
    return interacted
end

local function step_CDKFinalBoss()
    log("CDK Bước 5: Boss Cursed Skeleton...")
    local start = tick()
    while tick() - start < 180 do
        local found = false
        if workspace:FindFirstChild("Enemies") then
            for _, mob in ipairs(workspace.Enemies:GetChildren()) do
                local n = mob.Name:lower()
                if n:find("skeleton") or n:find("cursed") or n:find("oden") or n:find("boss") then
                    local hum = mob:FindFirstChild("Humanoid")
                    local mhrp = mob:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and mhrp then
                        found = true
                        local hrp = getHRP()
                        if hrp then
                            hrp.CFrame = mhrp.CFrame * CFrame.new(0, 0, 4)
                            fastAttack()
                            for _, key in ipairs({Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C}) do
                                pcall(function()
                                    VirtualUser:CaptureController()
                                    VirtualUser:SendKeyEvent(true, key, false, false)
                                    task.wait(0.05)
                                    VirtualUser:SendKeyEvent(false, key, false, false)
                                end)
                            end
                        end
                        break
                    end
                end
            end
        end
        if not found then log("Không thấy boss Cursed Skeleton. Vào đấu trường thủ công."); break end
        task.wait(0.15)
    end
    task.wait(1)
    for _, t in ipairs(player.Backpack:GetChildren()) do
        if t:IsA("Tool") and (t.Name:lower():find("cursed") or t.Name:lower():find("dual") or t.Name:lower():find("katana")) then
            log("ĐÃ NHẬN: " .. t.Name .. " — Song Kiếm Oden!")
            return true
        end
    end
    log("Chưa thấy Cursed Dual Katana trong Backpack.")
    return false
end

local function runCDKFullSequence()
    if not checkCDKPrerequisites() then return end
    log("=== BẮT ĐẦU TỰ ĐỘNG LẤY SONG KIẾM ODEN ===")
    step_CDKCryptMaster(); task.wait(2)
    step_CDKTushitaNPCs(); task.wait(2)
    step_CDKTushitaRaid()
    step_CDKTushitaBigMom()
    step_CDKTushitaTorch(); task.wait(2)
    step_CDKYamaPain(); task.wait(2)
    step_CDKYamaPurple(); task.wait(2)
    step_CDKStoneTablet(); task.wait(2)
    step_CDKFinalBoss()
    log("=== KẾT THÚC SEQUENCE CDK ===")
end

-- ================= GUI =================
local Window = Rayfield:CreateWindow({
    Name = "Blox Fruits | Ultimate v6 COMPLETE",
    LoadingTitle = "Ultimate v6 COMPLETE",
    LoadingSubtitle = "ALL FEATURES + CODES + CDK",
    ConfigurationSaving = {Enabled = false},
    KeySystem = false
})

local FarmTab   = Window:CreateTab("Farm", 4483362458)
local BuyTab    = Window:CreateTab("Buy / Fish / Sail", 4483362458)
local BossTab   = Window:CreateTab("Boss / Sea / Mat", 4483362458)
local CombatTab = Window:CreateTab("Combat", 4483362458)
local PlayerTab = Window:CreateTab("Player", 4483362458)
local TPTab     = Window:CreateTab("Teleport", 4483362458)
local ESPTab    = Window:CreateTab("ESP", 4483362458)
local RaidTab   = Window:CreateTab("Raid / Trial / Race", 4483362458)
local FruitTab  = Window:CreateTab("Fruit / Server", 4483362458)
local CodesTab  = Window:CreateTab("Codes (CDK)", 4483362458)
local OdenTab   = Window:CreateTab("Oden's Swords", 4483362458)
local MiscTab   = Window:CreateTab("Misc", 4483362458)
local TPPlayTab = Window:CreateTab("TP Player", 4483362458)

-- ========== FARM ==========
FarmTab:CreateToggle({Name="Auto Farm Level", CurrentValue=false, Flag="AF",
    Callback=function(v) BF.AutoFarm=v; BF.FarmMode="Level" end})
FarmTab:CreateToggle({Name="Auto Quest", CurrentValue=true, Flag="AQ",
    Callback=function(v) BF.AutoQuest=v end})
FarmTab:CreateToggle({Name="Bring Mob", CurrentValue=true, Flag="BM",
    Callback=function(v) BF.BringMob=v end})
FarmTab:CreateToggle({Name="Fast Attack", CurrentValue=true, Flag="FA",
    Callback=function(v) BF.FastAttack=v end})
FarmTab:CreateToggle({Name="Auto Chest", CurrentValue=false, Flag="AC",
    Callback=function(v) BF.AutoChest=v end})
FarmTab:CreateSlider({Name="Chest Radius", Range={100,2000}, Increment=50, CurrentValue=500, Flag="CR",
    Callback=function(v) BF.ChestRadius=v end})
FarmTab:CreateSlider({Name="Chest Delay", Range={0.05,1}, Increment=0.05, CurrentValue=0.25, Flag="CD",
    Callback=function(v) BF.ChestDelay=v end})
FarmTab:CreateToggle({Name="Auto Mastery", CurrentValue=false, Flag="AMastery",
    Callback=function(v) BF.AutoMastery=v end})
FarmTab:CreateDropdown({Name="Weapon", Options={"Melee","Sword","Blox Fruit","Gun"},
    CurrentOption="Melee", Flag="Wep", Callback=function(v) BF.SelectWeapon=v end})
FarmTab:CreateSlider({Name="Attack Delay", Range={0.03,0.2}, Increment=0.01,
    CurrentValue=0.07, Flag="AD", Callback=function(v) BF.AttackDelay=v end})

-- ========== BUY / FISH / SAIL ==========
BuyTab:CreateToggle({Name="Auto Buy Buso", CurrentValue=false, Flag="ABB",
    Callback=function(v) BF.AutoBuyBuso=v end})
BuyTab:CreateToggle({Name="Auto Buy Ken", CurrentValue=false, Flag="ABK",
    Callback=function(v) BF.AutoBuyKen=v end})
BuyTab:CreateToggle({Name="Auto Buy Sword", CurrentValue=false, Flag="ABS",
    Callback=function(v) BF.AutoBuySword=v end})
BuyTab:CreateToggle({Name="Auto Buy Fruit", CurrentValue=false, Flag="ABF",
    Callback=function(v) BF.AutoBuyFruit=v end})
BuyTab:CreateSlider({Name="Buy Delay", Range={0.5,3}, Increment=0.1, CurrentValue=1, Flag="ABD",
    Callback=function(v) BF.AutoBuyDelay=v end})
BuyTab:CreateToggle({Name="Auto Fishing", CurrentValue=false, Flag="AFish",
    Callback=function(v) BF.AutoFishing=v end})
BuyTab:CreateToggle({Name="Auto Sail", CurrentValue=false, Flag="ASail",
    Callback=function(v) BF.AutoSail=v end})

-- ========== BOSS / SEA / MAT ==========
BossTab:CreateToggle({Name="Auto Boss", CurrentValue=false, Flag="AB",
    Callback=function(v) BF.AutoBoss=v; BF.FarmMode="Boss" end})
BossTab:CreateDropdown({Name="Boss",
    Options={"Nearest","Saber Expert","Darkbeard","Cursed Captain","Order","Cake Queen",
             "Dough King","Rip Indra","Soul Reaper","Stone"},
    CurrentOption="Nearest", Flag="SB", Callback=function(v) BF.SelectedBoss=v end})
BossTab:CreateToggle({Name="Auto Boss Hop", CurrentValue=false, Flag="ABH",
    Callback=function(v) BF.AutoBossHop=v end})
BossTab:CreateToggle({Name="Auto Sea Beast", CurrentValue=false, Flag="ASB",
    Callback=function(v) BF.AutoSeaBeast=v; BF.FarmMode="SeaBeast" end})
BossTab:CreateToggle({Name="Auto Material", CurrentValue=false, Flag="AM",
    Callback=function(v) BF.AutoMaterial=v; BF.FarmMode="Material" end})
BossTab:CreateDropdown({Name="Material",
    Options={"Leather","Scrap Metal","Magma Ore","Fish Tail","Bone","Gunpowder",
             "Angel Wings","Dragon Scale","Meteorite","Vampire Fang","Ectoplasm",
             "Demonic Wisp","Conjured Cocoa","Mini Tusk","Tusk"},
    CurrentOption="Leather", Flag="Mat", Callback=function(v) BF.SelectedMaterial=v end})

-- ========== COMBAT ==========
CombatTab:CreateToggle({Name="Aimbot Never Miss", CurrentValue=false, Flag="Aim",
    Callback=function(v) BF.Aimbot=v; updateFOVCircle() end})
CombatTab:CreateToggle({Name="Silent Aim", CurrentValue=true, Flag="Sil",
    Callback=function(v) BF.SilentAim=v end})
CombatTab:CreateSlider({Name="FOV", Range={50,600}, Increment=5, CurrentValue=200, Flag="FOV",
    Callback=function(v) BF.AimbotFOV=v; updateFOVCircle() end})
CombatTab:CreateSlider({Name="Smooth", Range={0.05,0.4}, Increment=0.01, CurrentValue=0.12, Flag="Sm",
    Callback=function(v) BF.AimbotSmooth=v end})
CombatTab:CreateToggle({Name="Auto Buso", CurrentValue=true, Flag="Hak",
    Callback=function(v) BF.AutoHaki=v end})
CombatTab:CreateToggle({Name="Auto Ken", CurrentValue=true, Flag="Ken",
    Callback=function(v) BF.AutoKen=v end})
CombatTab:CreateToggle({Name="Observation Dodge", CurrentValue=true, Flag="OD",
    Callback=function(v) BF.ObservationDodge=v end})
CombatTab:CreateToggle({Name="Auto Skill (Z/X/C/V)", CurrentValue=false, Flag="ASkill",
    Callback=function(v) BF.AutoSkill=v end})
CombatTab:CreateSlider({Name="Skill Delay", Range={0.05,0.5}, Increment=0.05, CurrentValue=0.15, Flag="SD",
    Callback=function(v) BF.AutoSkillDelay=v end})
CombatTab:CreateToggle({Name="Auto Kill Aura", CurrentValue=false, Flag="AKA",
    Callback=function(v) BF.AutoKillAura=v end})
CombatTab:CreateSlider({Name="Kill Aura Radius", Range={5,60}, Increment=1, CurrentValue=25, Flag="KAR",
    Callback=function(v) BF.KillAuraRadius=v end})
CombatTab:CreateToggle({Name="Auto Bounty Hunt", CurrentValue=false, Flag="ABH2",
    Callback=function(v) BF.AutoBountyHunt=v end})
CombatTab:CreateInput({Name="Bounty Min Value", PlaceholderText="5000", CurrentValue="5000", Flag="BMV",
    Callback=function(v) BF.BountyMinValue = tonumber(v) or 5000 end})

-- ========== PLAYER ==========
PlayerTab:CreateToggle({Name="Speed", CurrentValue=false, Flag="Sp",
    Callback=function(v) BF.SpeedEnabled=v; applySpeed() end})
PlayerTab:CreateSlider({Name="WalkSpeed", Range={16,500}, Increment=1, CurrentValue=16, Flag="WS",
    Callback=function(v) BF.WalkSpeed=v; applySpeed() end})
PlayerTab:CreateToggle({Name="Speed Bypass (Fake 16)", CurrentValue=true, Flag="SBP",
    Callback=function(v) BF.SpeedBypass=v end})
PlayerTab:CreateSlider({Name="JumpPower", Range={50,350}, Increment=1, CurrentValue=50, Flag="JP",
    Callback=function(v) BF.JumpPower=v; applySpeed() end})
PlayerTab:CreateToggle({Name="Infinity Jump", CurrentValue=false, Flag="IJ",
    Callback=function(v) BF.InfJump=v; setupInfJump() end})
PlayerTab:CreateToggle({Name="Noclip", CurrentValue=false, Flag="NC",
    Callback=function(v) BF.Noclip=v end})
PlayerTab:CreateToggle({Name="Anti-Kick", CurrentValue=true, Flag="AK",
    Callback=function(v) BF.AntiKick=v end})
PlayerTab:CreateToggle({Name="Anti-BreakJoints", CurrentValue=true, Flag="ABJ",
    Callback=function(v) BF.AntiBreak=v end})
PlayerTab:CreateToggle({Name="Anti-Fling", CurrentValue=true, Flag="AFling",
    Callback=function(v) BF.AntiFling=v end})

-- ========== TELEPORT ISLANDS ==========
for name, cf in pairs(Islands) do
    TPTab:CreateButton({Name=name, Callback=function() tweenTo(cf) end})
end

-- Custom TP
TPTab:CreateSection("Custom Teleport (X, Y, Z)")
local customX, customY, customZ = 0, 50, 0
TPTab:CreateInput({Name="X", PlaceholderText="0", CurrentValue="0", Flag="CX",
    Callback=function(v) customX = tonumber(v) or 0 end})
TPTab:CreateInput({Name="Y", PlaceholderText="50", CurrentValue="50", Flag="CY",
    Callback=function(v) customY = tonumber(v) or 50 end})
TPTab:CreateInput({Name="Z", PlaceholderText="0", CurrentValue="0", Flag="CZ",
    Callback=function(v) customZ = tonumber(v) or 0 end})
TPTab:CreateButton({Name="TP Tới Tọa Độ", Callback=function() tpCustom(customX, customY, customZ) end})

-- TP NPC / Chest / Fruit
TPTab:CreateSection("TP Tới NPC / Chest / Fruit")
TPTab:CreateInput({Name="Tên NPC", PlaceholderText="haki / sword / fruit / race", CurrentValue="", Flag="NPCName",
    Callback=function(v) BF.TPNPCName = v end})
TPTab:CreateButton({Name="TP Tới NPC", Callback=function() tpToNPC(BF.TPNPCName or "") end})
TPTab:CreateButton({Name="TP Tới Chest Gần Nhất", Callback=function() tpToChest() end})
TPTab:CreateButton({Name="TP Tới Fruit Gần Nhất", Callback=function() tpToNearestFruit() end})

-- ========== ESP ==========
ESPTab:CreateToggle({Name="ESP Master", CurrentValue=false, Flag="ESP",
    Callback=function(v) BF.ESP=v end})
ESPTab:CreateToggle({Name="ESP Player", CurrentValue=true, Flag="EP",
    Callback=function(v) BF.ESP_Player=v end})
ESPTab:CreateToggle({Name="ESP Mob", CurrentValue=true, Flag="EM",
    Callback=function(v) BF.ESP_Mob=v end})
ESPTab:CreateToggle({Name="ESP Boss", CurrentValue=true, Flag="EB",
    Callback=function(v) BF.ESP_Boss=v end})
ESPTab:CreateToggle({Name="ESP Fruit", CurrentValue=true, Flag="EF",
    Callback=function(v) BF.ESP_Fruit=v end})
ESPTab:CreateToggle({Name="ESP Line", CurrentValue=true, Flag="EL",
    Callback=function(v) BF.ESPLine=v end})
ESPTab:CreateToggle({Name="ESP Box", CurrentValue=true, Flag="EBox",
    Callback=function(v) BF.ESPBox=v end})
ESPTab:CreateToggle({Name="ESP Highlight", CurrentValue=true, Flag="EHL",
    Callback=function(v) BF.ESPHighlight=v end})
ESPTab:CreateSlider({Name="ESP Max Dist", Range={100,5000}, Increment=50, CurrentValue=1500, Flag="EMD",
    Callback=function(v) BF.ESPMaxDist=v end})

-- ========== RAID / TRIAL / RACE / AWAKEN ==========
RaidTab:CreateToggle({Name="Auto Raid", CurrentValue=false, Flag="AR",
    Callback=function(v) BF.AutoRaid=v end})
RaidTab:CreateToggle({Name="Auto Raid Kill", CurrentValue=true, Flag="ARK",
    Callback=function(v) BF.AutoRaidKill=v end})
RaidTab:CreateDropdown({Name="Raid Chip", Options={"Flame","Ice","Quake","Light","Dark","Spider","Blizzard"},
    CurrentOption="Flame", Flag="RaidChip", Callback=function(v) BF.RaidChip=v end})
RaidTab:CreateToggle({Name="Auto Trial", CurrentValue=false, Flag="AT",
    Callback=function(v) BF.AutoTrial=v end})
RaidTab:CreateToggle({Name="Auto Race V4", CurrentValue=false, Flag="AR4",
    Callback=function(v) BF.AutoRace=v end})
RaidTab:CreateToggle({Name="Auto Awaken", CurrentValue=false, Flag="AAW",
    Callback=function(v) BF.AutoAwaken=v end})

-- ========== FRUIT / SERVER ==========
FruitTab:CreateToggle({Name="Advanced Fruit Sniper", CurrentValue=true, Flag="AFS",
    Callback=function(v) BF.AdvancedFruitSniper=v end})
FruitTab:CreateToggle({Name="Fruit Notifier", CurrentValue=true, Flag="FN",
    Callback=function(v) BF.FruitNotifier=v end})
FruitTab:CreateToggle({Name="Auto Store Fruit", CurrentValue=true, Flag="SF",
    Callback=function(v) BF.AutoStoreFruit=v end})
FruitTab:CreateToggle({Name="Auto Store Inventory", CurrentValue=false, Flag="ASI",
    Callback=function(v) BF.AutoStoreInventory=v end})
FruitTab:CreateButton({Name="Store All Fruit Now", Callback=function()
    pcall(function() CommF:InvokeServer("StoreAllFruit") end)
end})
FruitTab:CreateToggle({Name="Auto Drop Trash Fruit", CurrentValue=false, Flag="ADTF",
    Callback=function(v) BF.AutoDropTrashFruit=v end})
FruitTab:CreateDropdown({Name="Drop Tier Max (C = drop C và thấp hơn)", Options={"S","A","B","C"},
    CurrentOption="C", Flag="DTM", Callback=function(v) BF.DropTierMax=v end})
FruitTab:CreateToggle({Name="Fruit Spam Server Hop", CurrentValue=false, Flag="FSH",
    Callback=function(v) BF.FruitServerHop=v end})
FruitTab:CreateButton({Name="Hop Fruit Server Now", Callback=function() fruitSpamServerHop() end})
FruitTab:CreateSlider({Name="Sniper Range", Range={500,5000}, Increment=50, CurrentValue=2000, Flag="SR",
    Callback=function(v) BF.SniperRange=v end})
FruitTab:CreateSlider({Name="Notify Cooldown", Range={5,60}, Increment=1, CurrentValue=30, Flag="NC",
    Callback=function(v) BF.FruitNotifyCooldown=v end})

-- ========== CODES (CDK) ==========
CodesTab:CreateSection("Auto Redeem Blox Fruits Codes")
CodesTab:CreateButton({Name="Redeem ALL Codes Ngay", Callback=function() redeemAllCodes() end})
CodesTab:CreateToggle({Name="Auto Redeem on Load", CurrentValue=false, Flag="AROL",
    Callback=function(v) BF.AutoRedeemCodesOnLoad=v end})
local customCode = ""
CodesTab:CreateInput({Name="Nhập Code Thủ Công", PlaceholderText="Vd: Sub2UncleKizaru", CurrentValue="", Flag="CustomCode",
    Callback=function(v) customCode = v end})
CodesTab:CreateButton({Name="Redeem Code Thủ Công", Callback=function()
    if customCode ~= "" then
        redeemCode(customCode)
        log("Redeem code: " .. customCode)
    end
end})
CodesTab:CreateButton({Name="Xóa Log Codes", Callback=function()
    logLines = {}
    if logLabel then logLabel.Text = "" end
end})

-- ========== ODEN'S SWORDS (CDK) ==========
OdenTab:CreateSection("Cursed Dual Katana — Auto Get (Cần Yama + Tushita + Level 2200+)")
OdenTab:CreateButton({Name="Kiểm tra điều kiện", Callback=function() checkCDKPrerequisites() end})
OdenTab:CreateButton({Name="Bước 1: Crypt Master", Callback=function() step_CDKCryptMaster() end})
OdenTab:CreateButton({Name="Bước 2a: 3 NPC cảng", Callback=function() step_CDKTushitaNPCs() end})
OdenTab:CreateButton({Name="Bước 2b: Pirate Raid (tự đánh mob)", Callback=function() step_CDKTushitaRaid() end})
OdenTab:CreateButton({Name="Bước 2c: Big Mom", Callback=function() step_CDKTushitaBigMom() end})
OdenTab:CreateButton({Name="Bước 2d: Thắp đuốc Tushita", Callback=function() step_CDKTushitaTorch() end})
OdenTab:CreateButton({Name="Bước 3a: Pain & Suffering", Callback=function() step_CDKYamaPain() end})
OdenTab:CreateButton({Name="Bước 3b: Mob dấu tím Yama", Callback=function() step_CDKYamaPurple() end})
OdenTab:CreateButton({Name="Bước 4: Bệ đá + Alucard Gems", Callback=function() step_CDKStoneTablet() end})
OdenTab:CreateButton({Name="Bước 5: Boss Cursed Skeleton", Callback=function() step_CDKFinalBoss() end})
OdenTab:CreateButton({Name="⚔️ CHẠY TOÀN BỘ SEQUENCE", Callback=function() runCDKFullSequence() end})
OdenTab:CreateParagraph({Title = "Lưu ý",
    Content = "3 bước PHẢI THỦ CÔNG: Pirate Raid (chờ spawn), Pain & Suffering (nhờ bạn đánh PvP), Alucard Gems (đủ số lượng)."})

-- ========== MISC ==========
MiscTab:CreateToggle({Name="Auto Stats", CurrentValue=true, Flag="AS",
    Callback=function(v) BF.AutoStats=v end})
MiscTab:CreateDropdown({Name="Stat",
    Options={"Melee","Defense","Sword","Gun","Demon Fruit"},
    CurrentOption="Melee", Flag="ST", Callback=function(v) BF.StatPriority=v end})
MiscTab:CreateToggle({Name="Super Lag Fix", CurrentValue=true, Flag="LF",
    Callback=function(v) BF.SuperLagFix=v; if v then superLagFix() end end})
MiscTab:CreateToggle({Name="Anti-Cheat Soft", CurrentValue=true, Flag="AC",
    Callback=function(v) BF.AntiCheatSoft=v; antiCheatSoft() end})
MiscTab:CreateToggle({Name="Anti AFK", CurrentValue=true, Flag="AA",
    Callback=function(v) BF.AntiAFK=v end})
MiscTab:CreateToggle({Name="Show FOV Circle", CurrentValue=true, Flag="SFC",
    Callback=function(v) BF.ShowFOV=v; updateFOVCircle() end})
MiscTab:CreateToggle({Name="Auto Rejoin", CurrentValue=false, Flag="ARJ",
    Callback=function(v) BF.AutoRejoin=v end})
MiscTab:CreateToggle({Name="Auto Safe (HP thấp → TP về đảo an toàn)", CurrentValue=false, Flag="ASF",
    Callback=function(v) BF.AutoSafe=v end})
MiscTab:CreateSlider({Name="Safe HP %", Range={5,50}, Increment=1, CurrentValue=30, Flag="SHP",
    Callback=function(v) BF.SafeHpPercent=v end})
MiscTab:CreateDropdown({Name="Safe Island", Options=(function()
    local list = {}
    for k in pairs(Islands) do table.insert(list, k) end
    table.sort(list)
    return list
end)(), CurrentOption="Start Island", Flag="SI", Callback=function(v) BF.SafeIsland=v end})
MiscTab:CreateToggle({Name="Show Log Console", CurrentValue=false, Flag="SLC",
    Callback=function(v) BF.ShowLog=v; if logFrame then logFrame.Visible=v end end})
MiscTab:CreateButton({Name="Save Config", Callback=function() saveConfig() end})
MiscTab:CreateButton({Name="Load Config", Callback=function() loadConfig() end})
MiscTab:CreateButton({Name="Server Hop Normal", Callback=function() serverHopNormal() end})
MiscTab:CreateButton({Name="Stop All (Panic)", Callback=function()
    BF.AutoFarm = false; BF.AutoBoss = false; BF.AutoSeaBeast = false
    BF.AutoMaterial = false; BF.AutoRaid = false; BF.AutoTrial = false
    BF.AutoMastery = false; BF.AutoChest = false; BF.AutoRace = false
    BF.AutoAwaken = false; BF.AutoFishing = false; BF.AutoSail = false
    BF.AutoBountyHunt = false; BF.AutoDropTrashFruit = false
    BF.AutoStoreInventory = false
    log("Đã tắt tất cả tính năng (Panic).")
end})

-- ========== TP PLAYER ==========
local TPPlaySection = TPPlayTab:CreateSection("Danh sách người chơi")
local tpPlayerButtons = {}
local function refreshTPPlayerList()
    for _, b in ipairs(tpPlayerButtons) do
        pcall(function() b:Destroy() end)
    end
    tpPlayerButtons = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local btn = TPPlayTab:CreateButton({
                Name = "TP → " .. plr.Name,
                Callback = function() tpToPlayer(plr) end
            })
            table.insert(tpPlayerButtons, btn)
        end
    end
end
refreshTPPlayerList()
Players.PlayerAdded:Connect(function() task.wait(0.3); refreshTPPlayerList() end)
Players.PlayerRemoving:Connect(function() task.wait(0.3); refreshTPPlayerList() end)

-- ================= EYE BUTTON / 3-FINGER / KEY K =================
local eyeGui = Instance.new("ScreenGui")
eyeGui.Name = "BF_EYE"
eyeGui.ResetOnSpawn = false
eyeGui.IgnoreGuiInset = true
eyeGui.DisplayOrder = 2147483640
eyeGui.Parent = CoreGui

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

local function toggleMenuVisibility()
    local rfGui = CoreGui:FindFirstChild("Rayfield")
    if rfGui and rfGui:IsA("ScreenGui") then
        rfGui.Enabled = not rfGui.Enabled
    end
end

local eyeDrag, eyeStart, eyePos
eyeBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        eyeDrag = true; eyeStart = i.Position; eyePos = eyeBtn.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then eyeDrag = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if eyeDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - eyeStart
        if d.Magnitude > 5 then
            eyeBtn.Position = UDim2.new(eyePos.X.Scale, eyePos.X.Offset + d.X, eyePos.Y.Scale, eyePos.Y.Offset + d.Y)
        end
    end
end)
eyeBtn.MouseButton1Click:Connect(toggleMenuVisibility)

local activeTouches, threeLock = {}, false
local function countTouches() local c=0; for _ in pairs(activeTouches) do c+=1 end; return c end
UIS.TouchStarted:Connect(function(i)
    activeTouches[i] = true
    if countTouches() >= 3 and not threeLock then
        threeLock = true; toggleMenuVisibility()
    end
end)
UIS.TouchEnded:Connect(function(i)
    activeTouches[i] = nil
    if countTouches() < 3 then threeLock = false end
end)
UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.K then toggleMenuVisibility() end
end)

-- ================= LOOPS =================
task.spawn(function()
    while true do
        if BF.AutoFarm and BF.FarmMode == "Level" then farmLevel() end
        if BF.AutoBoss or (BF.AutoFarm and BF.FarmMode == "Boss") then farmBoss() end
        if BF.AutoSeaBeast or (BF.AutoFarm and BF.FarmMode == "SeaBeast") then farmSeaBeast() end
        if BF.AutoMaterial or (BF.AutoFarm and BF.FarmMode == "Material") then farmMaterial() end
        if BF.AutoRaid then autoRaid() end
        if BF.AutoTrial then autoTrial() end
        if BF.AutoMastery then farmMastery() end
        if BF.AutoChest then autoChest() end
        if BF.AutoRace then autoRace() end
        if BF.AutoAwaken then autoAwaken() end
        if BF.AutoFishing then autoFishing() end
        if BF.AutoSail then autoSail() end
        task.wait(0.3)
    end
end)

RunService.RenderStepped:Connect(function()
    if BF.Aimbot then aimbotLoop() end
    if BF.Noclip then noclipLoop() end
    if BF.ObservationDodge then observationDodge() end
    if BF.AutoFling then antiFling() end
end)

task.spawn(function()
    while true do
        autoStats()
        autoBuy()
        advancedFruitSniper()
        fruitNotifier()
        updateESP()
        storeAllFruit()
        dropTrashFruit()
        autoSafe()
        autoBountyHunt()
        if BF.FruitServerHop then
            local found = false
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("Tool") and v.Name:lower():find("fruit") then found = true; break end
            end
            if not found then fruitSpamServerHop() end
        end
        task.wait(2)
    end
end)

-- Anti-AFK
player.Idled:Connect(function()
    if BF.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- Auto redeem codes on load
if BF.AutoRedeemCodesOnLoad then
    task.spawn(function()
        task.wait(3)
        redeemAllCodes()
    end)
end

setupInfJump()
antiCheatSoft()
if BF.SuperLagFix then superLagFix() end

pcall(function()
    Rayfield:Notify({
        Title = "Ultimate v6 COMPLETE",
        Content = "ALL READY: Farm, Boss, Chest, Buy, Fishing, Sail, Fruit, Codes, CDK (Oden's Swords), ESP, TP Player, Config",
        Duration = 8
    })
end)
print("[BF Ultimate v6] COMPLETE — all features loaded")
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
