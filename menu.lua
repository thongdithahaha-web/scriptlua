
-- =====================================================================
-- ULTIMATE HACK MENU (Custom Draggable & Minimizable GUI)
-- Tích hợp: ESP Line/Box, Aimbot, Silent Aim, Hitbox Expander
-- Dành cho Delta Executor / Roblox
-- =====================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ================= CẤU HÌNH =================
local Config = {
    ESP_Enabled = false, ESP_Lines = true, ESP_Box = true,
    Aim_Enabled = false, Aim_Smooth = 0.25, Aim_FOV = 150,
    SilentAim = false, Hitbox = false, HitboxSize = 5,
    TeamCheck = true
}

-- ================= TẠO GIAO DIỆN (GUI) =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LKIMLAMDEV_Menu"
ScreenGui.ResetOnSpawn = false
-- Dùng gethui() nếu executor hỗ trợ, nếu không dùng CoreGui
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
ScreenGui.Parent = parentGui

-- Frame chính
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 220, 0, 350)
MainFrame.Position = UDim2.new(0.5, -110, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- Tính năng kéo thả có sẵn của Roblox
MainFrame.Parent = ScreenGui

-- Bo góc
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Viền phát sáng
local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(170, 0, 255)
UIStroke.Thickness = 2
UIStroke.Parent = MainFrame

-- Thanh Tiêu Đề (Top Bar)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 8)
TopBarCorner.Parent = TopBar

-- Che góc dưới của TopBar để vuông vức
local TopBarFix = Instance.new("Frame")
TopBarFix.Size = UDim2.new(1, 0, 0.5, 0)
TopBarFix.Position = UDim2.new(0, 0, 0.5, 0)
TopBarFix.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
TopBarFix.BorderSizePixel = 0
TopBarFix.Parent = TopBar

-- Tiêu đề chữ
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -70, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "LKIMLAMDEV | HUB"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

-- Nút Thu Nhỏ / Mở Rộng (Minimize Button)
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 25, 0, 25)
MinBtn.Position = UDim2.new(1, -35, 0, 5)
MinBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

-- Nội dung (Chứa các nút bấm)
local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, 0, 1, -35)
Content.Position = UDim2.new(0, 0, 0, 35)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)
UIListLayout.Parent = Content

local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingTop = UDim.new(0, 10)
UIPadding.PaddingLeft = UDim.new(0, 10)
UIPadding.PaddingRight = UDim.new(0, 10)
UIPadding.Parent = Content

-- Hàm tạo nút Toggle
local function CreateToggle(name, default, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 30)
    Btn.BackgroundColor3 = default and Color3.fromRGB(170, 0, 255) or Color3.fromRGB(45, 45, 55)
    Btn.Text = " " .. name .. " [" .. (default and "ON" or "OFF") .. "]"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Parent = Content
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)
    
    local state = default
    Btn.MouseButton1Click:Connect(function()
        state = not state
        callback(state)
        Btn.BackgroundColor3 = state and Color3.fromRGB(170, 0, 255) or Color3.fromRGB(45, 45, 55)
        Btn.Text = " " .. name .. " [" .. (state and "ON" or "OFF") .. "]"
    end)
    return Btn
end

-- Tính năng Thu Nhỏ
local isMinimized = false
MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        MainFrame.Size = UDim2.new(0, 220, 0, 35)
        Content.Visible = false
        MinBtn.Text = "+"
        MinBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    else
        MainFrame.Size = UDim2.new(0, 220, 0, 350)
        Content.Visible = true
        MinBtn.Text = "-"
        MinBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    end
end)

-- ================= TẠO CÁC NÚT BẤM =================
CreateToggle("ESP Lines (Đường kẻ)", true, function(v) Config.ESP_Lines = v end)
CreateToggle("ESP Box (Khung)", true, function(v) Config.ESP_Box = v end)
CreateToggle("Bật Tổng ESP", false, function(v) Config.ESP_Enabled = v end)
CreateToggle("Aimbot (Ghim Camera)", false, function(v) Config.Aim_Enabled = v end)
CreateToggle("Silent Aim (Đạn ma thuật)", false, function(v) Config.SilentAim = v end)
CreateToggle("Hitbox Expander (Đầu to)", false, function(v) Config.Hitbox = v end)
CreateToggle("Team Check (Bỏ qua đồng đội)", true, function(v) Config.TeamCheck = v end)

-- ================= HÀM LẤY MỤC TIÊU =================
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDist = math.huge
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and v.Character:FindFirstChild("Head") then
            local hum = v.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                if Config.TeamCheck and v.Team == LocalPlayer.Team then continue end
                local headPos = v.Character.Head.Position
                local screenPos, onScreen = Camera:WorldToViewportPoint(headPos)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist < shortestDist and dist < Config.Aim_FOV then
                        shortestDist = dist
                        closestPlayer = v
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- ================= LOGIC ESP (VẼ ĐƯỜNG) =================
local Drawings = {}
local function CreateESP(player)
    if Drawings[player] then return end
    Drawings[player] = {
        Line = Drawing.new("Line"),
        Box = Drawing.new("Square"),
        Name = Drawing.new("Text")
    }
end
local function ClearESP(player)
    if Drawings[player] then
        for _, d in pairs(Drawings[player]) do d:Remove() end
        Drawings[player] = nil
    end
end

for _, p in pairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(ClearESP)

RunService.RenderStepped:Connect(function()
    for player, drawings in pairs(Drawings) do
        local char = player.Character
        local hum = char and char:FindFirstChild("Humanoid")
        local head = char and char:FindFirstChild("Head")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if Config.ESP_Enabled and char and hum and head and root and hum.Health > 0 and player ~= LocalPlayer then
            if Config.TeamCheck and player.Team == LocalPlayer.Team then
                for _, d in pairs(drawings) do d.Visible = false end
            else
                local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                local rootPos = Camera:WorldToViewportPoint(root.Position)

                if onScreen then
                    -- Line
                    drawings.Line.Visible = Config.ESP_Lines
                    drawings.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    drawings.Line.To = Vector2.new(headPos.X, headPos.Y)
                    drawings.Line.Color = Color3.fromRGB(255, 0, 0)
                    drawings.Line.Thickness = 1

                    -- Box
                    drawings.Box.Visible = Config.ESP_Box
                    drawings.Box.Size = Vector2.new(math.abs(headPos.Y - rootPos.Y) * 1.5, math.abs(headPos.Y - rootPos.Y) * 2.5)
                    drawings.Box.Position = Vector2.new(headPos.X - drawings.Box.Size.X / 2, headPos.Y - drawings.Box.Size.Y / 4)
                    drawings.Box.Color = Color3.fromRGB(0, 255, 255)
                    drawings.Box.Thickness = 1

                    -- Name
                    drawings.Name.Visible = true
                    drawings.Name.Text = player.Name
                    drawings.Name.Position = Vector2.new(headPos.X, headPos.Y - 15)
                    drawings.Name.Size = 14
                    drawings.Name.Center = true
                    drawings.Name.Outline = true
                    drawings.Name.Color = Color3.fromRGB(255, 255, 255)
                else
                    for _, d in pairs(drawings) do d.Visible = false end
                end
            end
        else
            for _, d in pairs(drawings) do d.Visible = false end
        end
    end
end)

-- ================= LOGIC AIMBOT & SILENT AIM =================
RunService.RenderStepped:Connect(function()
    if Config.Aim_Enabled then
        local target = getClosestPlayer()
        if target then
            local aimPos = target.Character.Head.Position
            local currentCFrame = Camera.CFrame
            local targetCFrame = CFrame.new(currentCFrame.Position, aimPos)
            Camera.CFrame = currentCFrame:Lerp(targetCFrame, Config.Aim_Smooth)
        end
    end
end)

local oldRaycast = Workspace.Raycast
Workspace.Raycast = newcclosure(function(self, origin, direction, params)
    local target = getClosestPlayer()
    if Config.SilentAim and target then
        local headPos = target.Character.Head.Position
        direction = (headPos - origin).Unit * (direction.Magnitude)
    end
    return oldRaycast(self, origin, direction, params)
end)

-- ================= HITBOX EXPANDER =================
RunService.Heartbeat:Connect(function()
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
            if v.Team ~= LocalPlayer.Team or not Config.TeamCheck then
                if Config.Hitbox then
                    v.Character.Head.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
                    v.Character.Head.Transparency = 0.5
                    v.Character.Head.CanCollide = false
                else
                    v.Character.Head.Size = Vector3.new(2, 1, 1)
                    v.Character.Head.Transparency = 0
                end
            end
        end
    end
end)

-- Thông báo
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "LKIMLAMDEV HUB",
    Text = "Menu đã load thành công! Kéo thả thanh tiêu đề để di chuyển.",
    Duration = 5
})
