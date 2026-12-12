-- =====================================================================
-- LKIMLAMDEV ULTIMATE V3.0 (Hoàn chỉnh - Tương thích Delta Executor)
-- ESP (BillboardGui), Aimbot (Giữ chuột phải), Hitbox
-- =====================================================================

-- Xóa Menu cũ nếu bị kẹt
pcall(function()
    local old = game:GetService("CoreGui"):FindFirstChild("LKIMLAMDEV_Menu")
    if old then old:Destroy() end
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP_Enabled = false,
    Aim_Enabled = false,
    Aim_Smooth = 0.25,
    Aim_FOV = 150,
    TeamCheck = true,
    IsHoldingMouse = false
}

-- ================= GIAO DIỆN (GUI) - Đã fix lỗi khung đen =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LKIMLAMDEV_Menu"
ScreenGui.ResetOnSpawn = false
local success, _ = pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not success then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 230, 0, 300)
MainFrame.Position = UDim2.new(0.5, -115, 0.5, -150)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(170, 0, 255) -- Viền tím thay cho UIStroke
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local TopBar = Instance.new("TextButton")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
TopBar.Text = "  LKIMLAMDEV | V3.0"
TopBar.TextColor3 = Color3.fromRGB(255, 255, 255)
TopBar.Font = Enum.Font.SourceSansBold
TopBar.TextXAlignment = Enum.TextXAlignment.Left
TopBar.AutoButtonColor = false
TopBar.Parent = MainFrame

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -40)
Content.Position = UDim2.new(0, 0, 0, 40)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.Parent = Content

local Pad = Instance.new("UIPadding")
Pad.PaddingTop = UDim.new(0, 10)
Pad.PaddingLeft = UDim.new(0, 10)
Pad.PaddingRight = UDim.new(0, 10)
Pad.Parent = Content

-- Hàm tạo nút bấm
local function CreateToggle(name, default, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 35)
    Btn.BackgroundColor3 = default and Color3.fromRGB(170, 0, 255) or Color3.fromRGB(50, 50, 60)
    Btn.Text = "  " .. name .. " [" .. (default and "ON" or "OFF") .. "]"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 14
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.AutoButtonColor = false
    Btn.Parent = Content
    
    local state = default
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.BackgroundColor3 = state and Color3.fromRGB(170, 0, 255) or Color3.fromRGB(50, 50, 60)
        Btn.Text = "  " .. name .. " [" .. (state and "ON" or "OFF") .. "]"
        callback(state)
    end)
end

-- Kéo thả thủ công (Chống lỗi Draggable)
local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = MainFrame.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
TopBar.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ================= TẠO CÁC NÚT CHỨC NĂNG =================
CreateToggle("ESP (Tên địch)", false, function(v) Config.ESP_Enabled = v end)
CreateToggle("Aimbot (Ghim Camera)", false, function(v) Config.Aim_Enabled = v end)
CreateToggle("Team Check", true, function(v) Config.TeamCheck = v end)

-- ================= ESP BẰNG BILLBOARD GUI (Không dùng Drawing) =================
local ESPs = {}
local function CreateESP(player)
    if player == LocalPlayer then return end
    if ESPs[player] then ESPs[player]:Destroy() end
    
    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "ESP_" .. player.Name
    Billboard.Size = UDim2.new(0, 120, 0, 40)
    Billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    Billboard.AlwaysOnTop = true
    Billboard.Enabled = false
    Billboard.Parent = game:GetService("CoreGui")
    
    local Text = Instance.new("TextLabel")
    Text.Size = UDim2.new(1, 0, 1, 0)
    Text.BackgroundTransparency = 1
    Text.Text = player.Name
    Text.TextColor3 = Color3.fromRGB(255, 0, 0) -- Màu đỏ
    Text.TextStrokeTransparency = 0
    Text.Font = Enum.Font.SourceSansBold
    Text.TextSize = 16
    Text.Parent = Billboard
    
    ESPs[player] = Billboard
end

for _, p in pairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(p) if ESPs[p] then ESPs[p]:Destroy(); ESPs[p] = nil end end)

RunService.RenderStepped:Connect(function()
    for player, esp in pairs(ESPs) do
        local char = player.Character
        local head = char and char:FindFirstChild("Head")
        local hum = char and char:FindFirstChild("Humanoid")
        
        if Config.ESP_Enabled and head and hum and hum.Health > 0 then
            if Config.TeamCheck and player.Team == LocalPlayer.Team then
                esp.Enabled = false
            else
                esp.Enabled = true
                esp.Adornee = head
            end
        else
            esp.Enabled = false
        end
    end
end)

-- ================= AIMBOT (Giữ chuột phải để ngắm) =================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then Config.IsHoldingMouse = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then Config.IsHoldingMouse = false end
end)

local function getClosestPlayer()
    local closest = nil
    local shortest = math.huge
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
            local hum = v.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                if Config.TeamCheck and v.Team == LocalPlayer.Team then continue end
                local screenPos, onScreen = Camera:WorldToViewportPoint(v.Character.Head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist < shortest and dist < Config.Aim_FOV then
                        shortest = dist
                        closest = v
                    end
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if Config.Aim_Enabled and Config.IsHoldingMouse then
        local target = getClosestPlayer()
        if target then
            local targetPos = target.Character.Head.Position
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, targetPos), Config.Aim_Smooth)
        end
    end
end)

-- Thông báo
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "LKIMLAMDEV V3.0",
    Text = "ESP (Tên đỏ) đã hoạt động! Giữ chuột phải để Aimbot.",
    Duration = 5
})
