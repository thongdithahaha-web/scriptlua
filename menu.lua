-- =====================================================================
-- LKIMLAMDEV ULTIMATE HUB (Bản Fix 100% Lỗi Giao Diện - Delta Executor)
-- Tính năng: ESP, Aimbot, Silent Aim, Hitbox
-- =====================================================================

-- Xóa Menu cũ nếu bị kẹt (Tránh bấm Execute 2 lần bị chồng chéo)
pcall(function()
    local coreGui = game:GetService("CoreGui")
    local old = coreGui:FindFirstChild("LKIMLAMDEV_Ultimate")
    if old then old:Destroy() end
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ================= CẤU HÌNH =================
local Config = {
    ESP_Enabled = false, ESP_Lines = true, ESP_Box = true, ESP_Name = true,
    Aim_Enabled = false, Aim_Smooth = 0.25, Aim_FOV = 150,
    SilentAim = false, Hitbox = false, HitboxSize = 5,
    TeamCheck = true
}

-- ================= GIAO DIỆN (GUI) =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LKIMLAMDEV_Ultimate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
-- Gắn an toàn vào CoreGui hoặc PlayerGui
local success, _ = pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not success then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Frame chính
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 240, 0, 380)
MainFrame.Position = UDim2.new(0.5, -120, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(170, 0, 255) -- Viền tím
MainFrame.Active = true
MainFrame.Parent = ScreenGui

-- Thanh Tiêu Đề
local TopBar = Instance.new("TextButton")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
TopBar.BorderSizePixel = 0
TopBar.Text = "  LKIMLAMDEV | ULTIMATE"
TopBar.TextColor3 = Color3.fromRGB(255, 255, 255)
TopBar.TextSize = 15
TopBar.Font = Enum.Font.SourceSansBold
TopBar.TextXAlignment = Enum.TextXAlignment.Left
TopBar.AutoButtonColor = false
TopBar.Parent = MainFrame

-- Nút Thu Nhỏ
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -35, 0, 5)
MinBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.TextSize = 20
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.AutoButtonColor = false
MinBtn.Parent = TopBar

-- Nội dung (Dùng ScrollingFrame để vuốt nếu màn hình nhỏ)
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, 0, 1, -40)
Content.Position = UDim2.new(0, 0, 0, 40)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 2
Content.ScrollBarImageColor3 = Color3.fromRGB(170, 0, 255)
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 6)
UIListLayout.Parent = Content

local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingTop = UDim.new(0, 10)
UIPadding.PaddingLeft = UDim.new(0, 10)
UIPadding.PaddingRight = UDim.new(0, 10)
UIPadding.Parent = Content

-- Hàm tạo Nút Toggle
local function CreateToggle(name, default, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 32)
    Btn.BackgroundColor3 = default and Color3.fromRGB(170, 0, 255) or Color3.fromRGB(45, 45, 55)
    Btn.Text = "  " .. name .. " [" .. (default and "ON" or "OFF") .. "]"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 13
    Btn.Font = Enum.Font.SourceSans
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.AutoButtonColor = false
    Btn.Parent = Content
    
    local state = default
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.BackgroundColor3 = state and Color3.fromRGB(170, 0, 255) or Color3.fromRGB(45, 45, 55)
        Btn.Text = "  " .. name .. " [" .. (state and "ON" or "OFF") .. "]"
        callback(state)
    end)
end

-- Hàm Thu Nhỏ / Mở Rộng
local isMinimized = false
MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        MainFrame.Size = UDim2.new(0, 240, 0, 40)
        Content.Visible = false
        MinBtn.Text = "+"
        MinBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    else
        MainFrame.Size = UDim2.new(0, 240, 0, 380)
        Content.Visible = true
        MinBtn.Text = "-"
        MinBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    end
end)

-- HÀM KÉO THẢ TỰ VIẾT (Mượt, chống lỗi chạm)
local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ================= TẠO CÁC NÚT CHỨC NĂNG =================
CreateToggle("ESP Lines (Đường kẻ)", true, function(v) Config.ESP_Lines = v end)
CreateToggle("ESP Box (Khung)", true, function(v) Config.ESP_Box = v end)
CreateToggle("ESP Name (Tên)", true, function(v) Config.ESP_Name = v end)
CreateToggle("Bật Tổng ESP", false, function(v) Config.ESP_Enabled = v end)
CreateToggle("Aimbot (Ghim Camera)", false, function(v) Config.Aim_Enabled = v end)
CreateToggle("Silent Aim (Đạn ma thuật)", false, function(v) Config.SilentAim = v end)
CreateToggle("Hitbox (Đầu to)", false, function(v) Config.Hitbox = v end)
CreateToggle("Team Check (Bỏ qua đồng đội)", true, function(v) Config.TeamCheck = v end)

-- ================= HÀM LOGIC TÌM ĐỊCH =================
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

-- ================= LOGIC ESP =================
local Drawings = {}
local function CreateESP(player)
    if Drawings[player] then return end
    -- Dùng pcall chống crash nếu Delta không hỗ trợ thư viện Drawing
    Drawings[player] = {
        Line = pcall(function() return Drawing.new("Line") end) and Drawing.new("Line") or nil,
        Box = pcall(function() return Drawing.new("Square") end) and Drawing.new("Square") or nil,
        Name = pcall(function() return Drawing.new("Text") end) and Drawing.new("Text") or nil
    }
end

for _, p in pairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(p)
    if Drawings[p] then
        for _, d in pairs(Drawings[p]) do if d then d:Remove() end end
        Drawings[p] = nil
    end
end)

RunService.RenderStepped:Connect(function()
    for player, drawings in pairs(Drawings) do
        local char = player.Character
        local hum = char and char:FindFirstChild("Humanoid")
        local head = char and char:FindFirstChild("Head")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if Config.ESP_Enabled and char and hum and head and root and hum.Health > 0 and player ~= LocalPlayer then
            if Config.TeamCheck and player.Team == LocalPlayer.Team then
                for _, d in pairs(drawings) do if d then d.Visible = false end end
            else
                local headPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                local rootPos = Camera:WorldToViewportPoint(root.Position)

                if onScreen then
                    if drawings.Line then
                        drawings.Line.Visible = Config.ESP_Lines
                        drawings.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                        drawings.Line.To = Vector2.new(headPos.X, headPos.Y)
                        drawings.Line.Color = Color3.fromRGB(255, 0, 0)
                        drawings.Line.Thickness = 1
                    end
                    if drawings.Box then
                        drawings.Box.Visible = Config.ESP_Box
                        drawings.Box.Size = Vector2.new(math.abs(headPos.Y - rootPos.Y) * 1.5, math.abs(headPos.Y - rootPos.Y) * 2.5)
                        drawings.Box.Position = Vector2.new(headPos.X - drawings.Box.Size.X / 2, headPos.Y - drawings.Box.Size.Y / 4)
                        drawings.Box.Color = Color3.fromRGB(0, 255, 255)
                        drawings.Box.Thickness = 1
                    end
                    if drawings.Name then
                        drawings.Name.Visible = Config.ESP_Name
                        drawings.Name.Text = player.Name
                        drawings.Name.Position = Vector2.new(headPos.X, headPos.Y - 15)
                        drawings.Name.Size = 14
                        drawings.Name.Center = true
                        drawings.Name.Outline = true
                        drawings.Name.Color = Color3.fromRGB(255, 255, 255)
                    end
                else
                    for _, d in pairs(drawings) do if d then d.Visible = false end end
                end
            end
        else
            for _, d in pairs(drawings) do if d then d.Visible = false end end
        end
    end
end)

-- ================= LOGIC AIMBOT =================
RunService.RenderStepped:Connect(function()
    if Config.Aim_Enabled then
        local target = getClosestPlayer()
        if target then
            local aimPos = target.Character.Head.Position
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, aimPos), Config.Aim_Smooth)
        end
    end
end)

-- ================= LOGIC SILENT AIM =================
local oldRaycast = Workspace.Raycast
Workspace.Raycast = newcclosure(function(self, origin, direction, params)
    local target = getClosestPlayer()
    if Config.SilentAim and target then
        direction = (target.Character.Head.Position - origin).Unit * direction.Magnitude
    end
    return oldRaycast(self, origin, direction, params)
end)

-- ================= LOGIC HITBOX =================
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
    Title = "LKIMLAMDEV ULTIMATE",
    Text = "Menu đã hoàn thiện 100%! Không còn lỗi khung đen.",
    Duration = 5
})
