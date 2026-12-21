-- =====================================================================
-- lkimlam hub (Built-in Redz-Style UI — Zero HTTP, Anti-Misclick)
-- =====================================================================
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer

local CoreGui = game:GetService("CoreGui")
local GuiParent = (gethui and gethui()) or CoreGui
for _, container in ipairs({GuiParent, CoreGui}) do
    for _, guiName in ipairs({"lkimlam_hub", "lkimlam_notify", "BF_ESP", "BF_ESP_2D", "BF_FOV", "BF_EYE"}) do
        pcall(function()
            local old = container:FindFirstChild(guiName)
            if old then old:Destroy() end
        end)
    end
end

local Players          = game:GetService("Players")
local RS               = game:GetService("ReplicatedStorage")
local RunService       = game:GetService("RunService")
local UIS              = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local VirtualUser      = game:GetService("VirtualUser")
local VirtualInputMgr  = game:GetService("VirtualInputManager")
local Lighting         = game:GetService("Lighting")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

-- Built-in Redz-Style UI Library (lkimlam hub)
local Rayfield = {}
do
    local notifyGui = Instance.new("ScreenGui")
    notifyGui.Name = "lkimlam_notify"
    notifyGui.ResetOnSpawn = false
    notifyGui.IgnoreGuiInset = true
    notifyGui.DisplayOrder = 2147483645
    notifyGui.Parent = GuiParent

    local notifyHolder = Instance.new("Frame")
    notifyHolder.Size = UDim2.new(0, 280, 1, -20)
    notifyHolder.Position = UDim2.new(1, -295, 0, 10)
    notifyHolder.BackgroundTransparency = 1
    notifyHolder.Parent = notifyGui

    local nList = Instance.new("UIListLayout")
    nList.VerticalAlignment = Enum.VerticalAlignment.Bottom
    nList.Padding = UDim.new(0, 6)
    nList.Parent = notifyHolder

    function Rayfield:Notify(opts)
        opts = opts or {}
        while #notifyHolder:GetChildren() >= 6 do
            local first = notifyHolder:FindFirstChildWhichIsA("Frame")
            if first then first:Destroy() else break end
        end
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, 56)
        f.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
        f.BorderSizePixel = 0
        f.Parent = notifyHolder
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
        local st = Instance.new("UIStroke", f)
        st.Color = Color3.fromRGB(220, 45, 70)
        st.Thickness = 1.2

        local t = Instance.new("TextLabel", f)
        t.Size = UDim2.new(1, -16, 0, 20)
        t.Position = UDim2.new(0, 8, 0, 5)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold
        t.TextSize = 13
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextColor3 = Color3.fromRGB(235, 70, 90)
        t.Text = tostring(opts.Title or "lkimlam hub")

        local c = Instance.new("TextLabel", f)
        c.Size = UDim2.new(1, -16, 0, 26)
        c.Position = UDim2.new(0, 8, 0, 24)
        c.BackgroundTransparency = 1
        c.Font = Enum.Font.Gotham
        c.TextSize = 11
        c.TextWrapped = true
        c.TextXAlignment = Enum.TextXAlignment.Left
        c.TextColor3 = Color3.fromRGB(230, 230, 240)
        c.Text = tostring(opts.Content or "")

        task.delay(opts.Duration or 4, function()
            if f and f.Parent then f:Destroy() end
        end)
    end

    function Rayfield:CreateWindow(winOpts)
        winOpts = winOpts or {}
        local sg = Instance.new("ScreenGui")
        sg.Name = "lkimlam_hub"
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 2147483600
        sg.Parent = GuiParent

        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local w = math.min(560, vp.X - 30)
        local h = math.min(370, vp.Y - 40)

        local main = Instance.new("Frame")
        main.Name = "Main"
        main.Size = UDim2.new(0, w, 0, h)
        main.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
        main.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
        main.BorderSizePixel = 0
        main.ClipsDescendants = true
        main.Parent = sg
        Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
        local mStroke = Instance.new("UIStroke", main)
        mStroke.Color = Color3.fromRGB(220, 45, 70)
        mStroke.Thickness = 1.5

        -- Topbar
        local top = Instance.new("Frame", main)
        top.Size = UDim2.new(1, 0, 0, 38)
        top.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
        top.BorderSizePixel = 0

        local title = Instance.new("TextLabel", top)
        title.Size = UDim2.new(1, -135, 1, 0)
        title.Position = UDim2.new(0, 14, 0, 0)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextTruncate = Enum.TextTruncate.AtEnd
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(245, 245, 250)
        title.Text = tostring(winOpts.Name or "lkimlam hub")

        local accentLine = Instance.new("Frame", top)
        accentLine.Size = UDim2.new(1, 0, 0, 2)
        accentLine.Position = UDim2.new(0, 0, 1, -2)
        accentLine.BackgroundColor3 = Color3.fromRGB(220, 45, 70)
        accentLine.BorderSizePixel = 0

        local uiLocked = false
        local lockBtn = Instance.new("TextButton", top)
        lockBtn.Size = UDim2.new(0, 46, 0, 26)
        lockBtn.Position = UDim2.new(1, -122, 0.5, -13)
        lockBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
        lockBtn.Text = "OPEN"
        lockBtn.Font = Enum.Font.GothamBold
        lockBtn.TextSize = 10
        lockBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
        Instance.new("UICorner", lockBtn).CornerRadius = UDim.new(0, 6)

        local minBtn = Instance.new("TextButton", top)
        minBtn.Size = UDim2.new(0, 32, 0, 26)
        minBtn.Position = UDim2.new(1, -72, 0.5, -13)
        minBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 48)
        minBtn.Text = "-"
        minBtn.Font = Enum.Font.GothamBold
        minBtn.TextSize = 16
        minBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
        Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

        local closeBtn = Instance.new("TextButton", top)
        closeBtn.Size = UDim2.new(0, 32, 0, 26)
        closeBtn.Position = UDim2.new(1, -36, 0.5, -13)
        closeBtn.BackgroundColor3 = Color3.fromRGB(190, 40, 60)
        closeBtn.Text = "X"
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 13
        closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

        local function bindSafeTap(btn, allowWhenLocked, onTap)
            local tapStart = nil
            btn.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    tapStart = i.Position
                end
            end)
            btn.InputEnded:Connect(function(i)
                if tapStart and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                    local dist = (i.Position - tapStart).Magnitude
                    tapStart = nil
                    if dist <= 8 then
                        if uiLocked and not allowWhenLocked then
                            Rayfield:Notify({Title = "UI Locked", Content = "Bam nut LOCK tren goc de mo khoa!", Duration = 1.5})
                            return
                        end
                        onTap()
                    end
                end
            end)
        end

        bindSafeTap(lockBtn, true, function()
            uiLocked = not uiLocked
            lockBtn.Text = uiLocked and "LOCK" or "OPEN"
            lockBtn.BackgroundColor3 = uiLocked and Color3.fromRGB(220, 45, 70) or Color3.fromRGB(36, 36, 48)
            Rayfield:Notify({Title = "lkimlam hub", Content = uiLocked and "Menu LOCKED (Anti-Misclick ON)" or "Menu UNLOCKED", Duration = 2})
        end)

        local minimized = false
        bindSafeTap(minBtn, true, function()
            minimized = not minimized
            main.Size = minimized and UDim2.new(0, w, 0, 38) or UDim2.new(0, w, 0, h)
        end)
        bindSafeTap(closeBtn, true, function()
            sg.Enabled = false
        end)

        -- Drag main window (clamped inside screen + safe InputEnded)
        local dragging, dragStart, startPos = false, nil, nil
        top.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true; dragStart = i.Position; startPos = main.Position
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - dragStart
                local curVP = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vp
                local originX = startPos.X.Scale * curVP.X + startPos.X.Offset
                local originY = startPos.Y.Scale * curVP.Y + startPos.Y.Offset
                local nx = math.clamp(originX + d.X, -w + 80, curVP.X - 80)
                local ny = math.clamp(originY + d.Y, 0, curVP.Y - 40)
                main.Position = UDim2.new(0, nx, 0, ny)
            end
        end)

        -- Left Sidebar
        local sidebar = Instance.new("ScrollingFrame", main)
        sidebar.Size = UDim2.new(0, 145, 1, -44)
        sidebar.Position = UDim2.new(0, 6, 0, 42)
        sidebar.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
        sidebar.BorderSizePixel = 0
        sidebar.ScrollBarThickness = 3
        sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
        Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)
        local sbPad = Instance.new("UIPadding", sidebar)
        sbPad.PaddingTop = UDim.new(0, 6); sbPad.PaddingBottom = UDim.new(0, 6)
        sbPad.PaddingLeft = UDim.new(0, 6); sbPad.PaddingRight = UDim.new(0, 6)
        local sbList = Instance.new("UIListLayout", sidebar)
        sbList.Padding = UDim.new(0, 5)

        -- Content Area
        local contentHolder = Instance.new("Frame", main)
        contentHolder.Size = UDim2.new(1, -162, 1, -44)
        contentHolder.Position = UDim2.new(0, 156, 0, 42)
        contentHolder.BackgroundTransparency = 1

        local tabs = {}
        local WinObj = {}

        function WinObj:CreateTab(tabName)
            local tabBtn = Instance.new("TextButton", sidebar)
            tabBtn.Size = UDim2.new(1, 0, 0, 32)
            tabBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
            tabBtn.Text = tostring(tabName)
            tabBtn.Font = Enum.Font.GothamSemibold
            tabBtn.TextSize = 12
            tabBtn.TextColor3 = Color3.fromRGB(200, 200, 215)
            tabBtn.AutoButtonColor = false
            Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)

            local page = Instance.new("ScrollingFrame", contentHolder)
            page.Size = UDim2.new(1, 0, 1, 0)
            page.BackgroundTransparency = 1
            page.BorderSizePixel = 0
            page.ScrollBarThickness = 4
            page.AutomaticCanvasSize = Enum.AutomaticSize.Y
            page.CanvasSize = UDim2.new(0, 0, 0, 0)
            page.Visible = (#tabs == 0)

            local pPad = Instance.new("UIPadding", page)
            pPad.PaddingRight = UDim.new(0, 6); pPad.PaddingBottom = UDim.new(0, 8)
            local pList = Instance.new("UIListLayout", page)
            pList.Padding = UDim.new(0, 6)

            local function activate()
                for _, t in ipairs(tabs) do
                    t.Page.Visible = false
                    t.Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
                    t.Btn.TextColor3 = Color3.fromRGB(200, 200, 215)
                end
                page.Visible = true
                tabBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 70)
                tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
            if #tabs == 0 then
                tabBtn.BackgroundColor3 = Color3.fromRGB(220, 45, 70)
                tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
            bindSafeTap(tabBtn, true, activate)
            table.insert(tabs, {Btn = tabBtn, Page = page})

            local TabObj = {}

            function TabObj:CreateSection(secName)
                local lbl = Instance.new("TextLabel", page)
                lbl.Size = UDim2.new(1, 0, 0, 24)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextColor3 = Color3.fromRGB(235, 75, 95)
                lbl.Text = "  " .. tostring(secName)
                return lbl
            end

            function TabObj:CreateParagraph(opts)
                opts = opts or {}
                local card = Instance.new("Frame", page)
                card.Size = UDim2.new(1, 0, 0, 0)
                card.AutomaticSize = Enum.AutomaticSize.Y
                card.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
                Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
                local cp = Instance.new("UIPadding", card)
                cp.PaddingTop = UDim.new(0, 6); cp.PaddingBottom = UDim.new(0, 6)
                cp.PaddingLeft = UDim.new(0, 8); cp.PaddingRight = UDim.new(0, 8)
                local cl = Instance.new("UIListLayout", card)
                cl.Padding = UDim.new(0, 2)

                local t = Instance.new("TextLabel", card)
                t.Size = UDim2.new(1, 0, 0, 18)
                t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold; t.TextSize = 12
                t.TextXAlignment = Enum.TextXAlignment.Left; t.TextColor3 = Color3.fromRGB(240, 240, 245)
                t.Text = tostring(opts.Title or "")
                local c = Instance.new("TextLabel", card)
                c.Size = UDim2.new(1, 0, 0, 0); c.AutomaticSize = Enum.AutomaticSize.Y
                c.BackgroundTransparency = 1; c.Font = Enum.Font.Gotham
                c.TextSize = 11; c.TextWrapped = true; c.TextXAlignment = Enum.TextXAlignment.Left
                c.TextColor3 = Color3.fromRGB(190, 190, 205)
                c.Text = tostring(opts.Content or "")
                local obj = {}
                function obj:Set(newOpts)
                    if newOpts.Title then t.Text = tostring(newOpts.Title) end
                    if newOpts.Content then c.Text = tostring(newOpts.Content) end
                end
                return obj
            end

            function TabObj:CreateButton(opts)
                opts = opts or {}
                local origText = "  " .. tostring(opts.Name or "Button")
                local btn = Instance.new("TextButton", page)
                btn.Size = UDim2.new(1, 0, 0, 36)
                btn.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
                btn.Text = origText
                btn.Font = Enum.Font.GothamSemibold
                btn.TextSize = 12
                btn.TextXAlignment = Enum.TextXAlignment.Left
                btn.TextColor3 = Color3.fromRGB(235, 235, 245)
                btn.AutoButtonColor = false
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
                local st = Instance.new("UIStroke", btn); st.Color = Color3.fromRGB(45, 45, 60); st.Thickness = 1
                local confirmPending = false
                bindSafeTap(btn, false, function()
                    if opts.Confirm and not confirmPending then
                        confirmPending = true
                        btn.Text = "  [Tap again to confirm] " .. tostring(opts.Name or "")
                        btn.TextColor3 = Color3.fromRGB(255, 200, 70)
                        task.delay(3, function()
                            confirmPending = false
                            if btn and btn.Parent then
                                btn.Text = origText
                                btn.TextColor3 = Color3.fromRGB(235, 235, 245)
                            end
                        end)
                        return
                    end
                    confirmPending = false
                    btn.Text = origText
                    btn.TextColor3 = Color3.fromRGB(235, 235, 245)
                    if opts.Callback then task.spawn(opts.Callback) end
                end)
                return btn
            end

            function TabObj:CreateToggle(opts)
                opts = opts or {}
                local state = opts.CurrentValue == true
                local btn = Instance.new("Frame", page)
                btn.Size = UDim2.new(1, 0, 0, 38)
                btn.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

                local lbl = Instance.new("TextLabel", btn)
                lbl.Size = UDim2.new(1, -76, 1, 0); lbl.Position = UDim2.new(0, 10, 0, 0)
                lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextColor3 = Color3.fromRGB(235, 235, 245)
                lbl.Text = tostring(opts.Name or "Toggle")

                local pill = Instance.new("TextButton", btn)
                pill.Size = UDim2.new(0, 54, 0, 26); pill.Position = UDim2.new(1, -62, 0.5, -13)
                pill.BackgroundColor3 = state and Color3.fromRGB(220, 45, 70) or Color3.fromRGB(55, 55, 70)
                pill.Font = Enum.Font.GothamBold; pill.TextSize = 11
                pill.TextColor3 = Color3.fromRGB(255, 255, 255)
                pill.Text = state and "ON" or "OFF"
                pill.AutoButtonColor = false
                Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

                bindSafeTap(pill, false, function()
                    state = not state
                    pill.BackgroundColor3 = state and Color3.fromRGB(220, 45, 70) or Color3.fromRGB(55, 55, 70)
                    pill.Text = state and "ON" or "OFF"
                    if opts.Callback then task.spawn(opts.Callback, state) end
                end)
                return btn
            end

            function TabObj:CreateSlider(opts)
                opts = opts or {}
                local minV = (opts.Range and opts.Range[1]) or 0
                local maxV = (opts.Range and opts.Range[2]) or 100
                local inc  = opts.Increment or 1
                local val  = math.clamp(opts.CurrentValue or minV, minV, maxV)

                local card = Instance.new("Frame", page)
                card.Size = UDim2.new(1, 0, 0, 48)
                card.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
                Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)

                local lbl = Instance.new("TextLabel", card)
                lbl.Size = UDim2.new(1, -20, 0, 20); lbl.Position = UDim2.new(0, 10, 0, 4)
                lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextColor3 = Color3.fromRGB(235, 235, 245)
                lbl.Text = tostring(opts.Name or "Slider") .. ": " .. tostring(val)

                local bar = Instance.new("TextButton", card)
                bar.Size = UDim2.new(1, -20, 0, 12); bar.Position = UDim2.new(0, 10, 0, 28)
                bar.BackgroundColor3 = Color3.fromRGB(45, 45, 60); bar.Text = ""; bar.AutoButtonColor = false
                Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

                local fill = Instance.new("Frame", bar)
                fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 0.001), 0, 1, 0)
                fill.BackgroundColor3 = Color3.fromRGB(220, 45, 70)
                Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

                local function setFromX(x)
                    local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                    local raw = minV + (maxV - minV) * rel
                    local nextVal = math.clamp(math.floor(raw / inc + 0.5) * inc, minV, maxV)
                    nextVal = math.floor(nextVal * 100 + 0.5) / 100
                    if nextVal == val then return end
                    val = nextVal
                    fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 0.001), 0, 1, 0)
                    lbl.Text = tostring(opts.Name or "Slider") .. ": " .. tostring(val)
                    if opts.Callback then task.spawn(opts.Callback, val) end
                end

                local sDrag = false
                bar.InputBegan:Connect(function(i)
                    if uiLocked then return end
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        sDrag = true
                        page.ScrollingEnabled = false
                        setFromX(i.Position.X)
                    end
                end)
                UIS.InputEnded:Connect(function(i)
                    if sDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                        sDrag = false
                        page.ScrollingEnabled = true
                    end
                end)
                UIS.InputChanged:Connect(function(i)
                    if sDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                        setFromX(i.Position.X)
                    end
                end)
                return card
            end

            function TabObj:CreateDropdown(opts)
                opts = opts or {}
                local options = opts.Options or {}
                local cur = (type(opts.CurrentOption) == "table" and opts.CurrentOption[1]) or opts.CurrentOption or options[1] or ""
                local open = false

                local holder = Instance.new("Frame", page)
                holder.Size = UDim2.new(1, 0, 0, 38)
                holder.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
                holder.ClipsDescendants = true
                Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 7)

                local head = Instance.new("TextButton", holder)
                head.Size = UDim2.new(1, 0, 0, 38)
                head.BackgroundTransparency = 1
                head.Font = Enum.Font.GothamSemibold; head.TextSize = 12
                head.TextXAlignment = Enum.TextXAlignment.Left
                head.TextColor3 = Color3.fromRGB(235, 235, 245)
                head.Text = "  " .. tostring(opts.Name or "Select") .. ": " .. tostring(cur) .. "  ▼"

                local listFrame = Instance.new("ScrollingFrame", holder)
                listFrame.Size = UDim2.new(1, -12, 0, 120)
                listFrame.Position = UDim2.new(0, 6, 0, 40)
                listFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
                listFrame.BorderSizePixel = 0
                listFrame.ScrollBarThickness = 3
                listFrame.Active = true
                listFrame.ZIndex = 5
                listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
                listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
                Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 6)
                local lfPad = Instance.new("UIPadding", listFrame)
                lfPad.PaddingTop = UDim.new(0, 4); lfPad.PaddingBottom = UDim.new(0, 4)
                lfPad.PaddingLeft = UDim.new(0, 4); lfPad.PaddingRight = UDim.new(0, 4)
                local lfLayout = Instance.new("UIListLayout", listFrame)
                lfLayout.Padding = UDim.new(0, 3)

                local function rebuild(newOpts)
                    options = newOpts or options
                    for _, ch in ipairs(listFrame:GetChildren()) do
                        if ch:IsA("TextButton") then ch:Destroy() end
                    end
                    for _, opt in ipairs(options) do
                        local ob = Instance.new("TextButton", listFrame)
                        ob.Size = UDim2.new(1, 0, 0, 26)
                        ob.BackgroundColor3 = Color3.fromRGB(36, 36, 50)
                        ob.Font = Enum.Font.GothamSemibold; ob.TextSize = 11
                        ob.TextColor3 = Color3.fromRGB(240, 240, 250)
                        ob.ZIndex = 6
                        ob.Text = tostring(opt)
                        Instance.new("UICorner", ob).CornerRadius = UDim.new(0, 5)
                        bindSafeTap(ob, false, function()
                            cur = opt
                            open = false
                            holder.Size = UDim2.new(1, 0, 0, 38)
                            head.Text = "  " .. tostring(opts.Name or "Select") .. ": " .. tostring(cur) .. "  ▼"
                            if opts.Callback then task.spawn(opts.Callback, cur) end
                        end)
                    end
                end
                rebuild(options)

                bindSafeTap(head, false, function()
                    open = not open
                    holder.Size = open and UDim2.new(1, 0, 0, 166) or UDim2.new(1, 0, 0, 38)
                end)

                local dObj = {}
                function dObj:Refresh(newOpts)
                    rebuild(newOpts)
                end
                return dObj
            end

            function TabObj:CreateInput(opts)
                opts = opts or {}
                local box = Instance.new("TextBox", page)
                box.Size = UDim2.new(1, 0, 0, 36)
                box.BackgroundColor3 = Color3.fromRGB(26, 26, 36)
                box.PlaceholderText = tostring(opts.PlaceholderText or opts.Name or "")
                box.Text = tostring(opts.Default or "")
                box.Font = Enum.Font.Gotham; box.TextSize = 12
                box.TextColor3 = Color3.fromRGB(240, 240, 245)
                box.PlaceholderColor3 = Color3.fromRGB(130, 130, 150)
                box.ClearTextOnFocus = false
                Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
                box.Focused:Connect(function()
                    if uiLocked then box:ReleaseFocus() end
                end)
                box.FocusLost:Connect(function()
                    if not uiLocked and opts.Callback then task.spawn(opts.Callback, box.Text) end
                end)
                return box
            end

            return TabObj
        end

        return WinObj
    end
end

local Remotes = RS:WaitForChild("Remotes")
local CommF   = Remotes:WaitForChild("CommF_")
local CommE   = Remotes:FindFirstChild("CommE")

-- Executor fallbacks
local newcclosure = newcclosure or function(f) return f end
local checkcaller = checkcaller or function() return false end

-- Sea detection (supports Update 30+ new PlaceIds for Sea 1 / Sea 2 / Sea 3)
local PlaceId = game.PlaceId
local Sea1 = (PlaceId == 2753915549)
local Sea2 = (PlaceId == 4442272183)
local Sea3 = (PlaceId == 7449423635)
if not (Sea1 or Sea2 or Sea3) then
    local map = workspace:FindFirstChild("Map")
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    local function hasAny(parent, names)
        if not parent then return false end
        for _, n in ipairs(names) do
            if parent:FindFirstChild(n) then return true end
        end
        return false
    end
    if hasAny(map, {"Tiki Outpost", "Turtle", "Submerged Island", "Hydra Island"})
       or hasAny(locs, {"Tiki Outpost", "Floating Turtle", "Submerged Island", "Castle on the Sea"}) then
        Sea3 = true
    elseif hasAny(map, {"Kingdom of Rose", "Cafe", "Green Zone", "Ice Castle"})
       or hasAny(locs, {"Kingdom of Rose", "Cafe", "Green Zone", "Forgotten Island"}) then
        Sea2 = true
    elseif hasAny(map, {"Jungle", "Windmill", "Pirate Starter", "Marine Starter", "Fountain City", "Magma Village", "Middle Town"})
       or hasAny(locs, {"Jungle", "Starter Island", "Pirate Village", "Fountain City", "Frozen Village", "Marine Fortress", "Middle Town"}) then
        Sea1 = true
    end
end
local CurrentSeaName = Sea1 and "First Sea" or (Sea2 and "Second Sea" or (Sea3 and "Third Sea" or "Unknown Sea"))

-- =====================================================================
-- CONFIG
-- =====================================================================
getgenv().BF = {}
local BF = getgenv().BF

local defaults = {
    -- Farm (tat het mac dinh khi khoi dong)
    AutoFarm = false, FarmMode = "Level", SelectWeapon = "Melee", SpecificWeapon = "Auto (By Type)",
    AutoQuest = false, BringMob = false, SuperBringMob = false, BringRadius = 600, BringAllMobs = false,
    FastAttack = false, AttackDelay = 0.03, FarmHeight = 18,
    AutoChest = false, AutoChestInstantTP = false, AutoChestHop = false, ChestRadius = 800, ChestDelay = 0.35,
    -- Boss / Sea / Mat
    AutoBoss = false, SelectedBoss = "Nearest", AutoBossHop = false,
    AutoSeaBeast = false, AutoMaterial = false, SelectedMaterial = "Leather",
    AutoMastery = false, MasteryKillHP = 25, MasteryWeapon = "Blox Fruit",
    -- Sea Events / Quests
    AutoSailBoat = false, AutoSeaEvents = false, AutoMirage = false,
    AutoKitsune = false, AutoLeviathan = false,
    AutoCakePrince = false, AutoRipIndra = false, AutoEliteHunter = false,
    AutoSaber = false, AutoFarmKen = false,
    -- Auto Buy
    AutoBuy = false, AutoBuyBuso = false, AutoBuyKen = false,
    AutoBuyGeppo = false, AutoBuySoru = false, AutoRandomFruit = false,
    AutoLegendarySword = false, AutoHakiColor = false,
    AutoBuyFruitStock = false, TargetFruit = "Dough-Dough",
    AutoRandomBone = false, SelectedStyle = "Godhuman",
    -- Combat & PvP
    Aimbot = false, AimbotFOV = 200, AimbotSmooth = 0.15, SilentAim = false,
    AutoHaki = false, AutoKen = false, ObservationDodge = false,
    AutoSkill = false, AutoSkillDelay = 0.2,
    AutoKillAura = false, KillAuraRadius = 25,
    AutoBounty = false, BountyRange = 3000,
    -- Player
    WalkSpeed = 16, JumpPower = 50, InfJump = false, SpeedEnabled = false,
    Noclip = false, SpeedBypass = false, FakeSpeed = 16, WalkOnWater = false,
    TweenSpeed = 150, IslandFlySpeed = 200,
    -- ESP
    ESP = false, ESP_Mob = false, ESP_Player = false, ESP_Fruit = false, ESP_Boss = false, ESP_Chest = false,
    ESPLine = false, ESPBox = false, ESPHighlight = false, ESPMaxDist = 1500,
    -- Stats
    AutoStats = false, StatPriority = "Melee",
    -- Fruit
    FruitNotifier = false, AutoStoreFruit = false, AdvancedFruitSniper = false,
    FruitNotifyCooldown = 30, SniperRange = 2000,
    AutoStoreInventory = false, FruitServerHop = false,
    -- Race / Awaken / Raid
    AutoRace = false, AutoAwaken = false,
    AutoRaid = false, AutoTrial = false, AutoRaidKill = false,
    SelectedChip = "Flame", AutoBuyChip = false, AutoTradeFruitChip = false,
    AutoNextRaidIsland = false, AutoTrainV4 = false, AutoPullLever = false, AutoLawRaid = false,
    AutoTushita = false, AutoSoulGuitar = false, AutoCDK = false, AutoDojo = false,
    AutoIslandSecrets = false, AutoSecretAZ = false,
    -- Misc
    SuperLagFix = false, Fullbright = false, AntiCheatSoft = false,
    AntiAFK = true, AntiKick = true, AntiBreak = true,
    ShowFOV = false, AutoSaveConfig = false,
    -- Pro Upgrades
    NoAttackAnim = false, PortalTP = false, InstantTPReset = false,
    AutoFarmNearest = false, AutoFarmBone = false,
    BoatFly = false, AutoPrehistoric = false,
    WhiteScreen = false, AutoRejoin = false, AntiAdmin = false, AutoExecOnHop = false,
    WebhookURL = "https://discord.com/api/webhooks/1583867104355160156/__EIBWSMDwkEQ7KHF_Mp2UCNphEAfbsWbQ7Jhy-tTcGdgYjxBXwyGL4uhSyWUhyZh0Xd", AutoWebhook = false,
}
local ConfigFile = "lkimlam_hub_config.json"
local function loadConfig()
    if not (isfile and readfile) then return end
    pcall(function()
        if isfile(ConfigFile) then
            local data = HttpService:JSONDecode(readfile(ConfigFile))
            if type(data) == "table" then
                for k, v in pairs(data) do
                    if defaults[k] ~= nil and type(v) == type(defaults[k]) then
                        if not (k == "WebhookURL" and v == "") then
                            BF[k] = v
                        end
                    end
                end
            end
        end
    end)
end

local function saveConfig()
    if not writefile then return end
    pcall(function()
        local out = {}
        for k, def in pairs(defaults) do
            local val = BF[k]
            if type(val) == "boolean" or type(val) == "number" or type(val) == "string" then
                out[k] = val
            else
                out[k] = def
            end
        end
        writefile(ConfigFile, HttpService:JSONEncode(out))
    end)
end

local function sendWebhook(title, desc)
    if not BF.WebhookURL or BF.WebhookURL == "" then
        return false, "Chua dan Discord Webhook URL!"
    end
    local reqFn = request or http_request or (http and http.request)
    if not reqFn then
        return false, "Executor khong ho tro request()"
    end
    local fullDesc = tostring(desc or "")
        .. "\n**Sea:** " .. tostring(CurrentSeaName)
        .. "\n**PlaceId:** `" .. tostring(PlaceId) .. "`"
        .. "\n**JobId:** `" .. tostring(game.JobId) .. "`"
    local ok, resp = pcall(function()
        return reqFn({
            Url = BF.WebhookURL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode({
                username = "lkimlam hub",
                embeds = {{
                    title = tostring(title or "lkimlam hub"),
                    description = fullDesc,
                    color = 14429510
                }}
            })
        })
    end)
    if not ok then return false, tostring(resp) end
    local code = type(resp) == "table" and (resp.StatusCode or resp.Status) or 200
    if code and tonumber(code) and tonumber(code) >= 400 then
        return false, "HTTP " .. tostring(code)
    end
    return true, "OK"
end

local queuedOnTeleport = false
local function queueScriptOnTeleport()
    if not BF.AutoExecOnHop or queuedOnTeleport then return end
    local qfn = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
    if not qfn then return end
    queuedOnTeleport = true
    if BF.AutoSaveConfig then saveConfig() end
    pcall(function()
        qfn('repeat task.wait() until game:IsLoaded(); loadstring(game:HttpGet("https://raw.githubusercontent.com/thongdithahaha-web/scriptlua/main/menu.lua", true))()')
    end)
end

player.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Started then
        queueScriptOnTeleport()
    end
end)

local lastServerHopCall = 0
local HopState = { failed = {}, list = {}, mode = "best", retries = 0, cursor = nil, active = false }

local serverHop -- forward declaration

local function tryNextHopServer()
    if not HopState.active then return false end
    local picked = nil
    for i, s in ipairs(HopState.list) do
        if not HopState.failed[s.id] then
            picked = table.remove(HopState.list, i)
            break
        end
    end
    if not picked then
        task.delay(1.5, function()
            if HopState.active then
                serverHop(HopState.mode, true, HopState.cursor)
            end
        end)
        return false
    end
    HopState.failed[picked.id] = true
    Rayfield:Notify({
        Title = "Server Hop",
        Content = string.format("Vao server: %d nguoi | Ping: %dms", picked.playing, picked.ping),
        Duration = 3
    })
    queueScriptOnTeleport()
    TeleportService:TeleportToPlaceInstance(PlaceId, picked.id, player)
    return true
end

TeleportService.TeleportInitFailed:Connect(function(plr, result, errMsg)
    if plr ~= player or not HopState.active then return end
    HopState.retries = HopState.retries + 1
    pcall(function()
        local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
        local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
        local errPrompt = overlay and overlay:FindFirstChild("ErrorPrompt")
        if errPrompt then errPrompt:Destroy() end
    end)
    Rayfield:Notify({
        Title = "Server Hop Retry (#" .. HopState.retries .. ")",
        Content = "Server bi loi/day -> dang thu server khac...",
        Duration = 2
    })
    task.delay(0.5, function()
        tryNextHopServer()
    end)
end)

serverHop = function(mode, force, nextCursor)
    if not force and tick() - lastServerHopCall < 15 then return end
    lastServerHopCall = tick()
    HopState.active = true
    HopState.mode = mode
    if not nextCursor then HopState.retries = 0 end
    HopState.list = {}

    local url = "https://games.roblox.com/v1/games/"..PlaceId.."/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"
    if nextCursor and nextCursor ~= "" then
        url = url .. "&cursor=" .. tostring(nextCursor)
    end
    local ok, req = pcall(function() return game:HttpGet(url) end)
    local ok2, data = ok and pcall(function() return HttpService:JSONDecode(req) end) or false, nil
    if not ok2 or not data or not data.data then
        HopState.cursor = nil
        task.delay(2.5, function()
            if HopState.active then serverHop(HopState.mode, true, nil) end
        end)
        return
    end
    HopState.cursor = data.nextPageCursor

    local preferred, fallback1P = {}, {}
    for _, s in ipairs(data.data) do
        if type(s.playing) == "number" and type(s.maxPlayers) == "number"
           and s.playing < s.maxPlayers and s.id ~= game.JobId and not HopState.failed[s.id] then
            local entry = {
                id = s.id,
                playing = s.playing,
                ping = tonumber(s.ping) or 9999,
            }
            if s.playing >= 2 then
                table.insert(preferred, entry)
            elseif s.playing == 1 then
                table.insert(fallback1P, entry)
            end
        end
    end

    local servers = (#preferred > 0) and preferred or fallback1P
    if #servers == 0 then
        if not HopState.cursor then HopState.failed = {} end
        task.delay(2, function()
            if HopState.active then serverHop(HopState.mode, true, HopState.cursor) end
        end)
        return
    end

    if mode == "best" then
        table.sort(servers, function(a, b)
            return (a.playing * 10 + a.ping) < (b.playing * 10 + b.ping)
        end)
    elseif mode == true or mode == "low" then
        table.sort(servers, function(a, b)
            if a.playing == b.playing then return a.ping < b.ping end
            return a.playing < b.playing
        end)
    else
        for i = #servers, 2, -1 do
            local j = math.random(1, i)
            servers[i], servers[j] = servers[j], servers[i]
        end
    end

    HopState.list = servers
    tryNextHopServer()
end

-- Khong tu load trang thai nut cu khi khoi dong; luon bat dau sach voi defaults (OFF)
for k, v in pairs(defaults) do
    BF[k] = v
end

local function unwrapDropdown(v)
    if type(v) == "table" then return v[1] end
    return v
end

-- =====================================================================
-- CONTAINERS
-- =====================================================================
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "BF_ESP"
ESPFolder.Parent = GuiParent

local ESP2DGui = Instance.new("ScreenGui")
ESP2DGui.Name = "BF_ESP_2D"
ESP2DGui.ResetOnSpawn = false
ESP2DGui.IgnoreGuiInset = true
ESP2DGui.DisplayOrder = 2147483400
ESP2DGui.Parent = GuiParent

-- =====================================================================
-- UTILS
-- =====================================================================
local function getChar()
    return player.Character
end

local function getHRP()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getLevel()
    local ok, lvl = pcall(function()
        return player.Data.Level.Value
    end)
    return ok and lvl or 1
end

-- Heartbeat Step Tween with Portal Shortcut, BodyVelocity, Noclip & instant redirect
local activeBV = nil
local isTweening = false
local tweenTargetCF = nil

local function stopTween()
    isTweening = false
    tweenTargetCF = nil
    if activeBV then
        pcall(function() activeBV:Destroy() end)
        activeBV = nil
    end
    local hum = getHum()
    if hum then
        pcall(function()
            hum.PlatformStand = false
            hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, true)
        end)
    end
end

local Sea3Portals = {
    Vector3.new(-5058, 314, -3155), -- Castle on the Sea
    Vector3.new(5741, 611, -276),   -- Hydra Island
    Vector3.new(-12471, 374, -7551),-- Mansion
    Vector3.new(28286, 14896, 102), -- Temple of Time
}

local lastPortalTP = 0
local function tryPortalShortcut(hrp, destPos)
    if not BF.PortalTP or not Sea3 then return end
    if destPos.Y < -200 then return end
    if tick() - lastPortalTP < 8 then return end
    local curDist = (hrp.Position - destPos).Magnitude
    if curDist < 4500 then return end
    local bestPortal, bestDist = nil, curDist * 0.55
    for _, portalPos in ipairs(Sea3Portals) do
        local d = (portalPos - destPos).Magnitude
        if d < bestDist then
            bestDist = d
            bestPortal = portalPos
        end
    end
    if bestPortal then
        lastPortalTP = tick()
        pcall(function() CommF:InvokeServer("requestEntrance", bestPortal) end)
        task.wait(0.35)
    end
end

local function tweenTo(cf, speed, skipPortal)
    speed = math.max(speed or BF.TweenSpeed or 150, 20)
    local hrp = getHRP()
    local hum = getHum()
    if not hrp or not hrp.Parent then return end

    if not skipPortal then
        tryPortalShortcut(hrp, cf.Position)
    end

    local dist = (hrp.Position - cf.Position).Magnitude
    if dist < 8 then
        hrp.CFrame = cf
        return
    end

    tweenTargetCF = cf
    isTweening = true
    local nearWater = (hrp.Position.Y <= 4 or cf.Position.Y <= 4)
    if hum and nearWater then
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
            hum.PlatformStand = true
        end)
    end
    if not activeBV or not activeBV.Parent then
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        activeBV = bv
    end

    local lastStep = tick()
    while isTweening and tweenTargetCF == cf do
        if not hrp or not hrp.Parent then break end
        local now = tick()
        local dt = math.min(now - lastStep, 0.08)
        lastStep = now

        local c = player.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end

        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero

        local delta = cf.Position - hrp.Position
        local d = delta.Magnitude
        local curSpeed = math.max(speed or BF.TweenSpeed or 150, 20)
        if d <= math.max(curSpeed * dt, 8) then
            hrp.CFrame = cf
            break
        end
        hrp.CFrame = CFrame.new(hrp.Position + delta.Unit * (curSpeed * dt))
        RunService.Heartbeat:Wait()
    end
    if tweenTargetCF == cf then stopTween() end
end

local function instantTPReset(cf)
    stopTween()
    local hrp = getHRP()
    local hum = getHum()
    if not hrp or not hum then return end
    for _ = 1, 5 do
        if hrp and hrp.Parent then
            hrp.CFrame = cf
            hrp.AssemblyLinearVelocity = Vector3.zero
        end
        task.wait(0.05)
    end
    if hum and hum.Parent then
        hum.Health = 0
    end
end

local function moveToTarget(hrp, cf)
    if (hrp.Position - cf.Position).Magnitude > 45 then
        tweenTo(cf, BF.TweenSpeed, true)
    else
        hrp.CFrame = cf
    end
end

local function maintainHoverBV(active)
    local hrp = getHRP()
    if not hrp then return end
    local existing = hrp:FindFirstChild("BF_HoverBV")
    if active then
        if not existing then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "BF_HoverBV"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Velocity = Vector3.zero
            bv.Parent = hrp
        end
    elseif existing then
        existing:Destroy()
    end
end

local function hoverAboveCF(targetHRP, extraY)
    return CFrame.new(targetHRP.Position + Vector3.new(0, (BF.FarmHeight or 18) + (extraY or 0), 0))
end

-- Throttled / Super BringMob (RenderStepped smooth lock)
local lastBring = 0
local ActiveBringCF = nil
local ActiveBringName = nil

local lastSimRadius = 0
local lastBringAnimStop = 0
local function pullMobsNow(cf, targetName)
    if not cf then return end
    local enemies = workspace:FindFirstChild("Enemies")
    if not enemies then return end
    local radius = BF.BringRadius or 600
    local anchorPos = cf.Position
    local anchorCF = CFrame.new(anchorPos)
    local cleanTarget = targetName and targetName:gsub(" %[Lv%. %d+%]", "") or nil
    if tick() - lastSimRadius > 1 then
        lastSimRadius = tick()
        pcall(function() sethiddenproperty(player, "SimulationRadius", math.huge) end)
        pcall(function() player.SimulationRadius = math.huge end)
    end
    local stopAnim = (tick() - lastBringAnimStop > 0.35)
    if stopAnim then lastBringAnimStop = tick() end
    for _, mob in ipairs(enemies:GetChildren()) do
        local cleanMob = mob.Name:gsub(" %[Lv%. %d+%]", "")
        if BF.BringAllMobs or not cleanTarget or cleanMob == cleanTarget then
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and mhrp and hum.Health > 0 and (mhrp.Position - anchorPos).Magnitude <= radius then
                mhrp.CFrame = anchorCF
                mhrp.CanCollide = false
                hum.WalkSpeed = 0
                hum.JumpPower = 0
                mhrp.AssemblyLinearVelocity = Vector3.zero
                mhrp.AssemblyAngularVelocity = Vector3.zero
                if stopAnim then
                    local anim = hum:FindFirstChildOfClass("Animator")
                    if anim then
                        for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
                            tr:Stop(0)
                        end
                    end
                end
            end
        end
    end
end

local function bringMobs(cf, targetName)
    if not BF.BringMob and not BF.SuperBringMob then
        ActiveBringCF = nil
        ActiveBringName = nil
        return
    end
    ActiveBringCF = cf
    ActiveBringName = targetName
    if BF.SuperBringMob then
        pullMobsNow(cf, targetName)
    elseif tick() - lastBring >= 0.12 then
        lastBring = tick()
        pullMobsNow(cf, targetName)
    end
end

-- Noclip (runs on Stepped BEFORE physics collision resolution so flying passes through all walls/water)
local wasNoclip = false
local function noclipStep()
    local c = player.Character
    if not c then return end
    local active = isTweening or BF.Noclip or BF.AutoFarm or BF.AutoFarmNearest or BF.AutoFarmBone
        or BF.AutoBoss or BF.AutoMaterial or BF.AutoMastery or BF.AutoRaid or BF.AutoTrial
    if active then
        wasNoclip = true
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
        if isTweening then
            pcall(function()
                local map = workspace:FindFirstChild("Map")
                local water = map and map:FindFirstChild("WaterBase-Plane")
                if water and water:IsA("BasePart") then water.CanCollide = false end
            end)
        end
    elseif wasNoclip then
        wasNoclip = false
        local hrp = c:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CanCollide = true end
        pcall(function()
            local map = workspace:FindFirstChild("Map")
            local water = map and map:FindFirstChild("WaterBase-Plane")
            if water and water:IsA("BasePart") then water.CanCollide = true end
        end)
    end
end

-- Submerged Island Travel (Tiki Outpost Submarine Worker shortcut + underwater dive)
local function getSubmergedCF()
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local locs = wo and wo:FindFirstChild("Locations")
    if locs then
        for _, l in ipairs(locs:GetChildren()) do
            if l.Name:lower():find("submerged") or (l:IsA("BasePart") and l.Position.Y < -200) then
                return l.CFrame * CFrame.new(0, 30, 0)
            end
        end
    end
    local spawns = wo and wo:FindFirstChild("EnemySpawns")
    if spawns then
        for _, sp in ipairs(spawns:GetChildren()) do
            if sp:IsA("BasePart") and sp.Position.Y < -200 then
                return sp.CFrame * CFrame.new(0, 25, 0)
            end
        end
    end
    return CFrame.new(10800, -1800, 9500)
end

local function clickSubmarineDialogue()
    pcall(function()
        local main = player.PlayerGui:FindFirstChild("Main")
        local dlg = main and main:FindFirstChild("Dialogue")
        if dlg and dlg.Visible then
            for _, optName in ipairs({"Option1", "Option2", "Option3"}) do
                local btn = dlg:FindFirstChild(optName, true)
                if btn and btn:IsA("TextButton") and btn.Visible then
                    local txt = (btn.Text or ""):lower()
                    if txt:find("yes") or txt:find("có") or txt:find("co") or txt:find("go")
                       or txt:find("travel") or txt:find("submerged") or txt:find("đồng ý") or optName == "Option1" then
                        if firesignal then
                            pcall(function() firesignal(btn.MouseButton1Click) end)
                            pcall(function() firesignal(btn.Activated) end)
                        end
                        if getconnections then
                            for _, conn in ipairs(getconnections(btn.MouseButton1Click)) do
                                pcall(function() conn:Fire() end)
                            end
                        end
                        pcall(function()
                            local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
                            VirtualInputMgr:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
                            task.wait(0.03)
                            VirtualInputMgr:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
                        end)
                        break
                    end
                end
            end
        end
    end)
end

local function invokeSubmarineRemotes()
    pcall(function()
        local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
        if net then
            for _, rfName in ipairs({"RF/SubmarineWorkerSpeak", "RF/SubmarineTransportation"}) do
                local rf = net:FindFirstChild(rfName)
                if rf and rf:IsA("RemoteFunction") then
                    for _, arg in ipairs({"AskToGoToSubmergedIsland", "TravelToSubmergedIsland", "GoToSubmergedIsland", "Travel"}) do
                        pcall(function() rf:InvokeServer(arg) end)
                    end
                end
            end
        end
    end)
    pcall(function() CommF:InvokeServer("TravelToSubmergedIsland") end)
end

local lastSubmarineAttempt = 0
local function travelToSubmergedIsland()
    local hrp = getHRP()
    if not hrp then return end
    if hrp.Position.Y < -200 then
        tweenTo(getSubmergedCF(), BF.IslandFlySpeed, true)
        return
    end
    if tick() - lastSubmarineAttempt < 10 then return end
    lastSubmarineAttempt = tick()

    -- 1) Thử remote tàu ngầm trực tiếp trước
    invokeSubmarineRemotes()
    for _ = 1, 5 do
        task.wait(0.2)
        clickSubmarineDialogue()
        hrp = getHRP()
        if not hrp or hrp.Position.Y < -200 then return end
    end

    -- 2) Bay thẳng tới NPC Submarine Worker ở Tiki Outpost (không dùng portal)
    local worker = nil
    local npcs = workspace:FindFirstChild("NPCs")
    if npcs then
        for _, n in ipairs(npcs:GetChildren()) do
            local nl = n.Name:lower()
            if nl:find("submarine") or nl:find("worker") then
                worker = n; break
            end
        end
    end
    local targetCF = (worker and worker:FindFirstChild("HumanoidRootPart") and worker.HumanoidRootPart.CFrame)
        or CFrame.new(-16270, 25, 1380)
    tweenTo(targetCF * CFrame.new(0, 3, 4), BF.IslandFlySpeed, true)

    -- 3) Kích hoạt ProximityPrompt / ClickDetector / Dialogue / Remote tại NPC
    pcall(function()
        if worker then
            for _, d in ipairs(worker:GetDescendants()) do
                if d:IsA("ProximityPrompt") and fireproximityprompt then
                    pcall(function() fireproximityprompt(d) end)
                elseif d:IsA("ClickDetector") and fireclickdetector then
                    pcall(function() fireclickdetector(d) end)
                end
            end
        end
        -- Quét thêm ProximityPrompt quanh khu vực bến tàu ngầm (< 30 studs)
        local curHRP = getHRP()
        if curHRP and fireproximityprompt then
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ProximityPrompt") and d.Parent and d.Parent:IsA("BasePart") then
                    if (curHRP.Position - d.Parent.Position).Magnitude < 30 then
                        pcall(function() fireproximityprompt(d) end)
                    end
                end
            end
        end
    end)
    invokeSubmarineRemotes()

    -- 4) Chờ tối đa 2.5s để game tự chuyển cảnh/dịch chuyển + tự bấm Yes/Có trên hộp thoại
    for _ = 1, 12 do
        task.wait(0.2)
        clickSubmarineDialogue()
        hrp = getHRP()
        if not hrp or hrp.Position.Y < -200 then return end
    end

    -- 5) Fallback cuối cùng: bay lặn trực tiếp xuống đáy biển nếu NPC không phản hồi
    hrp = getHRP()
    if hrp and hrp.Position.Y > -200 then
        tweenTo(getSubmergedCF(), BF.IslandFlySpeed, true)
    end
end

-- =====================================================================
-- ANTI-CHEAT: METATABLE HOOK (Speed bypass + Anti-Kick/BreakJoints)
-- =====================================================================
if not getgenv().BF_V5_HOOKED then
    getgenv().BF_V5_HOOKED = true
    pcall(function()
        local mt = getrawmetatable(game)
        local oldIndex, oldNewIndex, oldNamecall = mt.__index, mt.__newindex, mt.__namecall
        setreadonly(mt, false)

        mt.__index = newcclosure(function(self, key)
            if not checkcaller() then
                local cfg = getgenv().BF
                if cfg and cfg.SpeedEnabled and cfg.SpeedBypass
                   and typeof(self) == "Instance" and self:IsA("Humanoid") then
                    local mc = player.Character
                    if mc and self:IsDescendantOf(mc) and key == "WalkSpeed" then
                        return cfg.FakeSpeed
                    end
                end
            end
            return oldIndex(self, key)
        end)

        mt.__newindex = newcclosure(function(self, key, val)
            if not checkcaller() then
                local cfg = getgenv().BF
                if cfg and cfg.SpeedEnabled and cfg.SpeedBypass
                   and typeof(self) == "Instance" and self:IsA("Humanoid") then
                    local mc = player.Character
                    if mc and self:IsDescendantOf(mc) and key == "WalkSpeed" then
                        return oldNewIndex(self, key, cfg.WalkSpeed)
                    end
                end
            end
            return oldNewIndex(self, key, val)
        end)

        mt.__namecall = newcclosure(function(self, ...)
            if not checkcaller() then
                local cfg = getgenv().BF
                local method = getnamecallmethod()
                if cfg then
                    if cfg.AntiKick and method == "Kick" and self == player then
                        return nil
                    end
                    if cfg.AntiBreak and method == "BreakJoints" then
                        local mc = player.Character
                        if mc and typeof(self) == "Instance"
                           and (self == mc or self:IsDescendantOf(mc)) then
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

-- =====================================================================
-- DATA TABLES (Sea 1 / Sea 2 / Sea 3)
-- =====================================================================
local QuestData = {
    -- Sea 1
    {1, 9,       "BanditQuest1",     1, "Bandit",               CFrame.new(1060, 17, 1547)},
    {10, 14,     "JungleQuest",      1, "Monkey",               CFrame.new(-1602, 37, 146)},
    {15, 29,     "JungleQuest",      2, "Gorilla",              CFrame.new(-1165, 7, -367)},
    {30, 39,     "BuggyQuest1",      1, "Pirate",               CFrame.new(-1181, 5, 3804)},
    {40, 59,     "BuggyQuest1",      2, "Brute",                CFrame.new(-1145, 15, 4350)},
    {60, 74,     "DesertQuest",      1, "Desert Bandit",        CFrame.new(944, 21, 1280)},
    {75, 89,     "DesertQuest",      2, "Desert Officer",       CFrame.new(1580, 10, 4370)},
    {90, 99,     "SnowQuest",        1, "Snow Bandit",          CFrame.new(1350, 87, -1320)},
    {100, 119,   "SnowQuest",        2, "Snowman",              CFrame.new(1200, 138, -1440)},
    {120, 149,   "MarineQuest2",     1, "Chief Petty Officer",  CFrame.new(-4855, 23, 4320)},
    {150, 174,   "SkyQuest",         1, "Sky Bandit",           CFrame.new(-4980, 295, -2840)},
    {175, 189,   "SkyQuest",         2, "Dark Master",          CFrame.new(-5250, 390, -2280)},
    {190, 209,   "PrisonerQuest",    1, "Prisoner",             CFrame.new(5310, 88, 475)},
    {210, 249,   "PrisonerQuest",    2, "Dangerous Prisoner",   CFrame.new(5415, 96, 690)},
    {250, 274,   "ColosseumQuest",   1, "Toga Warrior",         CFrame.new(-1820, 50, -2740)},
    {275, 299,   "ColosseumQuest",   2, "Gladiator",            CFrame.new(-1290, 80, -3280)},
    {300, 324,   "MagmaQuest",       1, "Military Soldier",     CFrame.new(-5400, 11, 8450)},
    {325, 374,   "MagmaQuest",       2, "Military Spy",         CFrame.new(-5800, 80, 8820)},
    {375, 399,   "FishmanQuest",     1, "Fishman Warrior",      CFrame.new(60850, 19, 1500)},
    {400, 449,   "FishmanQuest",     2, "Fishman Commando",     CFrame.new(61890, 19, 1470)},
    {450, 474,   "SkyExp1Quest",     1, "God's Guard",          CFrame.new(-4721, 845, -1954)},
    {475, 524,   "SkyExp1Quest",     2, "Shanda",               CFrame.new(-7680, 5567, -490)},
    {525, 549,   "SkyExp2Quest",     1, "Royal Squad",          CFrame.new(-7680, 5607, -1440)},
    {550, 624,   "SkyExp2Quest",     2, "Royal Soldier",        CFrame.new(-7830, 5607, -1720)},
    {625, 649,   "FountainQuest",    1, "Galley Pirate",        CFrame.new(5556, 39, 3980)},
    {650, 699,   "FountainQuest",    2, "Galley Captain",       CFrame.new(5656, 39, 4925)},
    -- Sea 2
    {700, 724,   "Area1Quest",       1, "Raider",               CFrame.new(-740, 39, 2390)},
    {725, 774,   "Area1Quest",       2, "Mercenary",            CFrame.new(-980, 73, 1420)},
    {775, 799,   "Area2Quest",       1, "Swan Pirate",          CFrame.new(980, 122, 1220)},
    {800, 874,   "Area2Quest",       2, "Factory Staff",        CFrame.new(300, 73, -50)},
    {875, 899,   "MarineQuest3",     1, "Marine Lieutenant",    CFrame.new(-2800, 73, -3040)},
    {900, 949,   "MarineQuest3",     2, "Marine Captain",       CFrame.new(-1870, 73, -3290)},
    {950, 974,   "ZombieQuest",      1, "Zombie",               CFrame.new(-5630, 49, -650)},
    {975, 999,   "ZombieQuest",      2, "Vampire",              CFrame.new(-6030, 7, -1310)},
    {1000, 1049, "SnowMountainQuest",1, "Snow Trooper",         CFrame.new(530, 402, -5330)},
    {1050, 1099, "SnowMountainQuest",2, "Winter Warrior",       CFrame.new(1220, 455, -5170)},
    {1100, 1124, "IceSideQuest",     1, "Lab Subordinate",      CFrame.new(-5770, 16, -4520)},
    {1125, 1174, "IceSideQuest",     2, "Horned Warrior",       CFrame.new(-6400, 16, -5780)},
    {1175, 1199, "FireSideQuest",    1, "Magma Ninja",          CFrame.new(-5450, 78, -5840)},
    {1200, 1249, "FireSideQuest",    2, "Lava Pirate",          CFrame.new(-5250, 50, -4740)},
    {1250, 1274, "ShipQuest1",       1, "Ship Deckhand",        CFrame.new(1040, 125, 32900)},
    {1275, 1299, "ShipQuest1",       2, "Ship Engineer",        CFrame.new(910, 125, 33100)},
    {1300, 1324, "ShipQuest2",       1, "Ship Steward",         CFrame.new(920, 125, 33400)},
    {1325, 1349, "ShipQuest2",       2, "Ship Officer",         CFrame.new(920, 181, 33300)},
    {1350, 1374, "FrostQuest",       1, "Arctic Warrior",       CFrame.new(5980, 29, -6230)},
    {1375, 1424, "FrostQuest",       2, "Snow Lurker",          CFrame.new(5510, 29, -6740)},
    {1425, 1449, "ForgottenQuest",   1, "Sea Soldier",          CFrame.new(-3030, 67, -9780)},
    {1450, 1499, "ForgottenQuest",   2, "Water Fighter",        CFrame.new(-3350, 239, -10530)},
    -- Sea 3
    {1500, 1524, "PiratePortQuest",  1, "Pirate Millionaire",   CFrame.new(-290, 44, 5580)},
    {1525, 1574, "PiratePortQuest",  2, "Pistol Billionaire",   CFrame.new(-720, 74, 5910)},
    {1575, 1599, "AmazonQuest",      1, "Dragon Crew Warrior",  CFrame.new(6380, 52, -1100)},
    {1600, 1624, "AmazonQuest",      2, "Dragon Crew Archer",   CFrame.new(6690, 378, 330)},
    {1625, 1649, "AmazonQuest2",     1, "Female Islander",      CFrame.new(5360, 602, 740)},
    {1650, 1699, "AmazonQuest2",     2, "Giant Islander",       CFrame.new(4780, 602, 460)},
    {1700, 1724, "MarineTreeIsland", 1, "Marine Commodore",     CFrame.new(2280, 73, -7150)},
    {1725, 1774, "MarineTreeIsland", 2, "Marine Rear Admiral",  CFrame.new(3580, 124, -7000)},
    {1775, 1799, "DeepForestIsland3",1, "Fishman Raider",       CFrame.new(-10580, 332, -8760)},
    {1800, 1824, "DeepForestIsland3",2, "Fishman Captain",      CFrame.new(-10990, 332, -8940)},
    {1825, 1849, "DeepForestIsland", 1, "Forest Pirate",        CFrame.new(-13440, 332, -7760)},
    {1850, 1899, "DeepForestIsland", 2, "Mythological Pirate",  CFrame.new(-13580, 470, -6920)},
    {1900, 1924, "DeepForestIsland2",1, "Jungle Pirate",        CFrame.new(-12250, 332, -10450)},
    {1925, 1974, "DeepForestIsland2",2, "Musketeer Pirate",     CFrame.new(-13290, 392, -9770)},
    {1975, 1999, "HauntedQuest1",    1, "Reborn Skeleton",      CFrame.new(-8760, 142, 6030)},
    {2000, 2024, "HauntedQuest1",    2, "Living Zombie",        CFrame.new(-10140, 139, 5910)},
    {2025, 2049, "HauntedQuest2",    1, "Demonic Soul",         CFrame.new(-9505, 172, 6160)},
    {2050, 2074, "HauntedQuest2",    2, "Posessed Mummy",       CFrame.new(-9580, 6, 6220)},
    {2075, 2099, "NutsIslandQuest",  1, "Peanut Scout",         CFrame.new(-2140, 38, -10190)},
    {2100, 2124, "NutsIslandQuest",  2, "Peanut President",     CFrame.new(-2210, 38, -10590)},
    {2125, 2149, "IceCreamIslandQuest",1,"Ice Cream Chef",      CFrame.new(-880, 66, -10910)},
    {2150, 2199, "IceCreamIslandQuest",2,"Ice Cream Commander", CFrame.new(-620, 127, -11300)},
    {2200, 2224, "CakeQuest1",       1, "Cookie Crafter",       CFrame.new(-2360, 38, -12090)},
    {2225, 2249, "CakeQuest1",       2, "Cake Guard",           CFrame.new(-1650, 38, -12290)},
    {2250, 2274, "CakeQuest2",       1, "Baking Staff",         CFrame.new(-1880, 38, -12980)},
    {2275, 2299, "CakeQuest2",       2, "Head Baker",           CFrame.new(-2200, 53, -12850)},
    {2300, 2324, "ChocQuest1",       1, "Cocoa Warrior",        CFrame.new(230, 25, -12190)},
    {2325, 2349, "ChocQuest1",       2, "Chocolate Bar Battler",CFrame.new(640, 25, -12580)},
    {2350, 2374, "ChocQuest2",       1, "Sweet Thief",          CFrame.new(115, 25, -12770)},
    {2375, 2399, "ChocQuest2",       2, "Candy Rebel",          CFrame.new(47, 25, -12890)},
    {2400, 2449, "CandyQuest1",      1, "Candy Pirate",         CFrame.new(-1310, 60, -14500)},
    {2450, 2474, "CandyQuest1",      2, "Snow Demon",           CFrame.new(-830, 60, -14540)},
    {2475, 2499, "TikiQuest1",       1, "Isle Outlaw",          CFrame.new(-16470, 12, -190)},
    {2500, 2524, "TikiQuest1",       2, "Island Boy",           CFrame.new(-16850, 12, -230)},
    {2525, 2549, "TikiQuest2",       1, "Sun-kissed Warrior",   CFrame.new(-16350, 25, 1080)},
    {2550, 2574, "TikiQuest2",       2, "Isle Champion",        CFrame.new(-16600, 25, 1200)},
    {2575, 2599, "TikiQuest3",       1, "Serpent Hunter",       CFrame.new(-16650, 105, 1520)},
    {2600, 2624, "SubmergedQuest1",  1, "Reef Bandit",          CFrame.new(10800, -1800, 9500)},
    {2625, 2649, "SubmergedQuest1",  2, "Coral Pirate",         CFrame.new(10800, -1800, 9500)},
    {2650, 2674, "SubmergedQuest2",  1, "Sea Chanter",          CFrame.new(10800, -1800, 9500)},
    {2675, 2699, "SubmergedQuest3",  1, "High Disciple",        CFrame.new(10800, -1800, 9500)},
    {2700, 99999,"SubmergedQuest3",  2, "Grand Devotee",        CFrame.new(10800, -1800, 9500)},
}

local BossList = {
    ["Nearest"] = nil,
    ["Saber Expert"] = CFrame.new(-1458, 30, -51),
    ["The Saw"] = CFrame.new(-690, 15, 1580),
    ["Bobby"] = CFrame.new(-1131, 14, 4080),
    ["Yeti"] = CFrame.new(1218, 138, -1488),
    ["Mob Leader"] = CFrame.new(-2850, 7, 5350),
    ["Vice Admiral"] = CFrame.new(-4950, 73, 4340),
    ["Warden"] = CFrame.new(5230, 88, 740),
    ["Chief Warden"] = CFrame.new(5200, 88, 940),
    ["Swan"] = CFrame.new(5230, 88, 750),
    ["Magma Admiral"] = CFrame.new(-5530, 85, 8460),
    ["Fishman Lord"] = CFrame.new(61120, 19, 1560),
    ["Wysper"] = CFrame.new(-7925, 5545, -636),
    ["Thunder God"] = CFrame.new(-7748, 5607, -2305),
    ["Cyborg"] = CFrame.new(6130, 10, 3915),
    -- Sea 2
    ["Diamond"] = CFrame.new(-1570, 198, -2),
    ["Jeremy"] = CFrame.new(2316, 449, 787),
    ["Fajita"] = CFrame.new(-2085, 73, -4200),
    ["Don Swan"] = CFrame.new(2288, 15, 863),
    ["Smoke Admiral"] = CFrame.new(-5078, 24, -5352),
    ["Cursed Captain"] = CFrame.new(912, 186, 33591),
    ["Darkbeard"] = CFrame.new(3677, 62, -3144),
    ["Order"] = CFrame.new(-6220, 16, -5045),
    ["Awakened Ice Admiral"] = CFrame.new(6407, 340, -6891),
    ["Tide Keeper"] = CFrame.new(-3795, 105, -11421),
    -- Sea 3
    ["Stone"] = CFrame.new(-1086, 39, 6768),
    ["Island Empress"] = CFrame.new(5713, 602, 202),
    ["Kilo Admiral"] = CFrame.new(2890, 424, -7230),
    ["Captain Elephant"] = CFrame.new(-13376, 433, -8071),
    ["Beautiful Pirate"] = CFrame.new(5312, 22, -52),
    ["Cake Queen"] = CFrame.new(-709, 381, -11011),
    ["Dough King"] = CFrame.new(-2151, 149, -12404),
    ["Soul Reaper"] = CFrame.new(-9524, 315, 6656),
    ["rip_indra True Form"] = CFrame.new(-5359, 424, -2735),
    ["Tyrant of the Skies"] = CFrame.new(-16250, 150, 1380),
}

local MaterialMobs = {
    ["Leather"] = {"Pirate", "Brute", "Marine Commodore"},
    ["Scrap Metal"] = {"Brute", "Factory Staff", "Pirate Millionaire"},
    ["Magma Ore"] = {"Military Soldier", "Military Spy", "Magma Ninja", "Lava Pirate"},
    ["Fish Tail"] = {"Fishman Warrior", "Fishman Commando", "Fishman Raider", "Fishman Captain"},
    ["Angel Wings"] = {"God's Guard", "Shanda", "Royal Squad", "Royal Soldier"},
    ["Ectoplasm"] = {"Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer"},
    ["Bones"] = {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"},
    ["Conjured Cocoa"] = {"Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief", "Candy Rebel"},
    ["Vampire Fang"] = {"Vampire"},
    ["Demonic Wisp"] = {"Demonic Soul"},
    ["Dragon Scale"] = {"Dragon Crew Warrior", "Dragon Crew Archer"},
    ["Gunpowder"] = {"Pistol Billionaire"},
    ["Mini Tusk"] = {"Mythological Pirate"},
}

local Islands = {
    ["Start Island"] = CFrame.new(1071, 16, 1426),
    ["Middle Town"] = CFrame.new(-655, 7, 1575),
    ["Jungle"] = CFrame.new(-1612, 36, 149),
    ["Pirate Village"] = CFrame.new(-1181, 4, 3803),
    ["Desert"] = CFrame.new(944, 20, 4373),
    ["Frozen Village"] = CFrame.new(1347, 104, -1319),
    ["Marine Fortress"] = CFrame.new(-4914, 50, 4281),
    ["Sky 1"] = CFrame.new(-4969, 717, -2622),
    ["Sky 2"] = CFrame.new(-7894, 5547, -380),
    ["Prison"] = CFrame.new(4875, 5, 734),
    ["Colosseum"] = CFrame.new(-1427, 7, -2792),
    ["Magma Village"] = CFrame.new(-5247, 12, 8504),
    ["Underwater City"] = CFrame.new(61163, 11, 1819),
    ["Fountain City"] = CFrame.new(5127, 59, 4105),
    -- Sea 2
    ["Kingdom of Rose"] = CFrame.new(-429, 72, 1836),
    ["Cafe"] = CFrame.new(-380, 77, 255),
    ["Green Zone"] = CFrame.new(-2448, 73, -3210),
    ["Graveyard"] = CFrame.new(-5411, 48, -721),
    ["Snow Mountain"] = CFrame.new(753, 408, -5274),
    ["Hot and Cold"] = CFrame.new(-5924, 15, -5096),
    ["Cursed Ship"] = CFrame.new(923, 125, 32885),
    ["Ice Castle"] = CFrame.new(6148, 294, -6741),
    ["Forgotten Island"] = CFrame.new(-3032, 317, -10075),
    -- Sea 3
    ["Port Town"] = CFrame.new(-290, 6, 5343),
    ["Hydra Island"] = CFrame.new(5749, 611, -276),
    ["Great Tree"] = CFrame.new(2681, 1682, -7190),
    ["Floating Turtle"] = CFrame.new(-13274, 532, -7579),
    ["Castle on the Sea"] = CFrame.new(-5074, 314, -2991),
    ["Haunted Castle"] = CFrame.new(-9515, 164, 5786),
    ["Sea of Treats"] = CFrame.new(-2021, 37, -12028),
    ["Tiki Outpost"] = CFrame.new(-16220, 9, 440),
    ["Mansion (Turtle)"] = CFrame.new(-12550, 337, -7500),
    ["Temple of Time"] = CFrame.new(28286, 14896, 102),
}

local PromoCodes = {
    "KITT_RESET", "Sub2CaptainMaui", "SUB2GAMERROBOT_RESET1", "Sub2Fer999",
    "Enyu_is_Pro", "Magicbus", "JCWK", "Starcodeheo", "Bluxxy",
    "fudd10_v2", "FUDD10", "BIGNEWS", "THEGREATACE", "SUB2GAMERROBOT_EXP1",
    "StrawHatMaine", "Sub2OfficialNoobie", "SUB2NOOBMASTER123", "Sub2Daigrock",
    "Axiore", "TantaiGaming", "kittgaming", "Sub2UncleKizaru", "Bignews",
    "SECRET_ADMIN", "CHANDLER", "EARN_FRUITS", "FIGHT4FRUIT", "NOEXPLOIT",
    "NOOB2ADMIN", "CODESLIDE", "ADMINHACKED", "ADMINDARES", "fruitconcepts",
    "krazydares", "TRIPLEABUSE", "SEATROLLING", "24NOADMIN", "REWARDFUN",
    "NEWTROLL", "AXIORE", "GIFTS", "JULYUPDATE_RESET"
}

-- =====================================================================
-- AIMBOT (FOV fixed: Z>0 check + mousemoverel guard)
-- =====================================================================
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
            if onS and sp.Z > 0 then
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d < bestD then
                    bestD = d
                    closest = part
                end
            end
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then check(plr.Character) end
    end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do check(mob) end
    end
    return closest
end

local function aimbotLoop()
    if not BF.Aimbot then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local target = getClosest()
    if not target then return end
    if BF.SilentAim and mousemoverel then
        local sp, onS = cam:WorldToViewportPoint(target.Position)
        if onS and sp.Z > 0 then
            local vp = cam.ViewportSize
            local dx = (sp.X - vp.X / 2) * BF.AimbotSmooth
            local dy = (sp.Y - vp.Y / 2) * BF.AimbotSmooth
            mousemoverel(dx, dy)
        end
    else
        cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, target.Position), BF.AimbotSmooth)
    end
end

-- =====================================================================
-- INF JUMP / SPEED / CHARACTER RESPAWN
-- =====================================================================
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

player.CharacterAdded:Connect(function()
    task.wait(0.6)
    applySpeed()
end)

-- =====================================================================
-- WEAPON / HAKI / DODGE / SKILL / KILL AURA
-- =====================================================================
local function equipWeapon()
    local char = getChar()
    local hum = getHum()
    local bp = player:FindFirstChild("Backpack")
    if not char or not hum or not bp then return end

    if BF.SpecificWeapon and BF.SpecificWeapon ~= "" and BF.SpecificWeapon ~= "Auto (By Type)" then
        local eq = char:FindFirstChildOfClass("Tool")
        if eq and eq.Name == BF.SpecificWeapon then return end
        local specTool = bp:FindFirstChild(BF.SpecificWeapon)
        if specTool and specTool:IsA("Tool") then
            pcall(function() hum:EquipTool(specTool) end)
            return
        end
    end

    local function matchesType(t)
        if not t:IsA("Tool") then return false end
        if BF.SelectWeapon == "Melee" then
            return t.ToolTip == "Melee" or t.Name:find("Godhuman") or t.Name:find("Sanguine")
                or t.Name:find("Dragon") or t.Name:find("Sharkman") or t.Name:find("Electric")
                or t.Name:find("Death Step") or t.Name:find("Superhuman") or t.Name:find("Combat")
                or t.Name:find("Dark Step") or t.Name:find("Water Kung Fu") or t.Name:find("Talon")
                or t.Name:find("Karate") or t.Name:find("Claw") or t.Name:find("Step")
        elseif BF.SelectWeapon == "Sword" then
            return t.ToolTip == "Sword"
        elseif BF.SelectWeapon == "Blox Fruit" then
            return t.ToolTip == "Blox Fruit"
        elseif BF.SelectWeapon == "Gun" then
            return t.ToolTip == "Gun"
        end
        return false
    end

    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped and matchesType(equipped) then return end

    for _, t in ipairs(bp:GetChildren()) do
        if matchesType(t) then
            pcall(function() hum:EquipTool(t) end)
            return
        end
    end
end

local lastHaki = 0
local function enableHaki()
    if not BF.AutoHaki or tick() - lastHaki < 1.5 then return end
    lastHaki = tick()
    local char = getChar()
    if char and not char:FindFirstChild("HasBuso") then
        pcall(function() CommF:InvokeServer("Buso") end)
    end
end

local lastKen = 0
local function enableKen()
    if not BF.AutoKen or tick() - lastKen < 2 then return end
    lastKen = tick()
    if CommE then
        pcall(function() CommE:FireServer("Ken", true) end)
    end
end

local lastDodge = 0
local function observationDodge()
    if not BF.ObservationDodge then return end
    local hum = getHum()
    local hrp = getHRP()
    if not hum or not hrp then return end
    if hum.Health < hum.MaxHealth * 0.95 and tick() - lastDodge > 0.8 then
        lastDodge = tick()
        local dir = Vector3.new(math.random(-1, 1), 0, math.random(-1, 1))
        if dir.Magnitude < 0.1 then dir = Vector3.new(1, 0, 0) end
        hrp.CFrame = hrp.CFrame + dir.Unit * 18
        if CommE then pcall(function() CommE:FireServer("Ken", true) end) end
    end
end

local lastAttack = 0
local NetFolder = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
local RegAttack = NetFolder and NetFolder:FindFirstChild("RE/RegisterAttack")
local RegHit    = NetFolder and NetFolder:FindFirstChild("RE/RegisterHit")

local cfModule = nil
local function unlockCombatFramework()
    pcall(function()
        if not cfModule then
            local ps = player:FindFirstChild("PlayerScripts")
            local cf = ps and ps:FindFirstChild("CombatFramework")
            if cf then cfModule = require(cf) end
        end
        if cfModule and getupvalues then
            local up = getupvalues(cfModule)
            local active = up and up[2]
            if type(active) == "table" and active.activeController then
                local ac = active.activeController
                ac.timeToNextAttack = 0
                ac.hitboxMagnitude = 65
                ac.attacking = false
                ac.blocking = false
                if ac.increment then ac.increment = 4 end
            end
        end
    end)
end

local function fastAttack()
    if not BF.FastAttack then return end
    local minDelay = math.max(BF.AttackDelay or 0.03, 0.01)
    if tick() - lastAttack < minDelay then return end
    lastAttack = tick()
    unlockCombatFramework()
    if BF.NoAttackAnim then
        pcall(function()
            local hum = getHum()
            local anim = hum and hum:FindFirstChildOfClass("Animator")
            if anim then
                for _, track in ipairs(anim:GetPlayingAnimationTracks()) do
                    if track.Priority == Enum.AnimationPriority.Action or track.Name:lower():find("attack") or track.Name:lower():find("swing") then
                        track:Stop(0)
                    end
                end
            end
        end)
    end
    pcall(function()
        local char = getChar()
        local hrp = getHRP()
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end

        if RegAttack and RegHit and hrp then
            local hits = {}
            local firstPart = nil
            local enemies = workspace:FindFirstChild("Enemies")
            if enemies then
                for _, mob in ipairs(enemies:GetChildren()) do
                    local hum = mob:FindFirstChildOfClass("Humanoid")
                    local mhrp = mob:FindFirstChild("RightLowerArm") or mob:FindFirstChild("HumanoidRootPart") or mob:FindFirstChild("Head")
                    if hum and hum.Health > 0 and mhrp and (hrp.Position - mhrp.Position).Magnitude < 65 then
                        if not firstPart then firstPart = mhrp end
                        table.insert(hits, {mob, mhrp})
                        if #hits >= 12 then break end
                    end
                end
            end
            if firstPart then
                RegAttack:FireServer(0)
                RegHit:FireServer(firstPart, hits)
            end
        end
    end)
end

local lastSkill = 0
local skillKeys = {Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V}
local function autoSkill()
    if not BF.AutoSkill then return end
    if tick() - lastSkill < BF.AutoSkillDelay then return end
    lastSkill = tick()
    for _, keyCode in ipairs(skillKeys) do
        pcall(function()
            VirtualInputMgr:SendKeyEvent(true, keyCode, false, game)
            task.wait(0.03)
            VirtualInputMgr:SendKeyEvent(false, keyCode, false, game)
        end)
    end
end

local lastAura = 0
local function autoKillAura()
    if not BF.AutoKillAura then return end
    if tick() - lastAura < 0.12 then return end
    lastAura = tick()
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and mhrp then
            if (hrp.Position - mhrp.Position).Magnitude < BF.KillAuraRadius then
                equipWeapon()
                fastAttack()
                break
            end
        end
    end
end

-- =====================================================================
-- AUTO CHEST (Cached scan to avoid workspace:GetDescendants lag)
-- =====================================================================
local chestCache = {}
local lastChestScan = 0
local lastChest = 0

local function refreshChestCache()
    chestCache = {}
    local container = workspace:FindFirstChild("ChestModels") or workspace
    for _, v in ipairs(container:GetDescendants()) do
        if v:IsA("BasePart") and v.Name:lower():find("chest") then
            table.insert(chestCache, v)
        elseif v:IsA("Model") and (v.Name:lower():find("chest") or v.Name:lower() == "treasure") then
            local root = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            if root then table.insert(chestCache, root) end
        end
    end
end

local function stepAutoChest()
    if not BF.AutoChest then return end
    if tick() - lastChest < BF.ChestDelay then return end
    local hrp = getHRP()
    if not hrp then return end

    if tick() - lastChestScan > 5 or #chestCache == 0 then
        lastChestScan = tick()
        refreshChestCache()
    end

    for i = #chestCache, 1, -1 do
        local part = chestCache[i]
        if not part or not part.Parent or part.Transparency >= 1 then
            table.remove(chestCache, i)
        else
            local d = (hrp.Position - part.Position).Magnitude
            if d < BF.ChestRadius then
                lastChest = tick()
                local chestCF = CFrame.new(part.Position + Vector3.new(0, 2, 0))
                if BF.AutoChestInstantTP then
                    stopTween()
                    hrp.CFrame = chestCF
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    task.wait(0.05)
                else
                    tweenTo(chestCF, BF.TweenSpeed, true)
                end
                if firetouchinterest then
                    pcall(function()
                        firetouchinterest(hrp, part, 0)
                        task.wait(0.05)
                        firetouchinterest(hrp, part, 1)
                    end)
                end
                table.remove(chestCache, i)
                break
            end
        end
    end
end

-- =====================================================================
-- AUTO BUY
-- =====================================================================
local function rollRandomFruitRemote(showNotify)
    local resMsg = "Sent roll request"
    local ok, res = pcall(function()
        CommF:InvokeServer("Cousin", "Check")
        return CommF:InvokeServer("Cousin", "Buy")
    end)
    if ok and res ~= nil then
        resMsg = tostring(res)
    end
    pcall(function()
        local net = RS:FindFirstChild("Modules") and RS.Modules:FindFirstChild("Net")
        local gachaRF = net and net:FindFirstChild("RF/GachaNetwork")
        if gachaRF and gachaRF:IsA("RemoteFunction") then
            gachaRF:InvokeServer("Buy")
        end
    end)
    if showNotify then
        Rayfield:Notify({Title="Random Fruit (Any Distance)", Content=resMsg, Duration=4})
    end
    if BF.AutoStoreFruit then
        task.delay(0.5, function()
            pcall(function() CommF:InvokeServer("StoreAllFruit") end)
        end)
    end
end

local lastBuy = 0
local function stepAutoBuy()
    if not BF.AutoBuy then return end
    if tick() - lastBuy < 3 then return end
    lastBuy = tick()
    if BF.AutoBuyBuso then pcall(function() CommF:InvokeServer("BuyHaki", "Buso") end) end
    if BF.AutoBuyGeppo then pcall(function() CommF:InvokeServer("BuyHaki", "Geppo") end) end
    if BF.AutoBuySoru then pcall(function() CommF:InvokeServer("BuyHaki", "Soru") end) end
    if BF.AutoBuyKen then pcall(function() CommF:InvokeServer("KenTalk", "Buy") end) end
    if BF.AutoRandomFruit then rollRandomFruitRemote(false) end
    if BF.AutoRandomBone then pcall(function() CommF:InvokeServer("Bones", "Buy", 1, 1) end) end
    if BF.AutoLegendarySword then
        for i = 1, 3 do pcall(function() CommF:InvokeServer("LegendarySwordDealer", tostring(i)) end) end
    end
    if BF.AutoHakiColor then
        for i = 1, 3 do pcall(function() CommF:InvokeServer("ColorsDealer", tostring(i)) end) end
    end
    if BF.AutoBuyFruitStock and BF.TargetFruit then
        pcall(function() CommF:InvokeServer("PurchaseRawFruit", BF.TargetFruit, false) end)
    end
end

-- =====================================================================
-- FARM STEPS (Non-blocking per tick)
-- =====================================================================
local function cleanMobName(name)
    return (tostring(name or ""):gsub("%s*%[Lv%.?%s*[%d,]+%]", ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function findMobSpawnCF(mobName, fallbackCF)
    local targetClean = cleanMobName(mobName)
    local wo = workspace:FindFirstChild("_WorldOrigin")
    local spawns = wo and wo:FindFirstChild("EnemySpawns")
    if spawns then
        for _, sp in ipairs(spawns:GetChildren()) do
            local clean = cleanMobName(sp.Name)
            if clean == targetClean or sp.Name:find(targetClean, 1, true) then
                if sp:IsA("BasePart") then return sp.CFrame end
                if sp:IsA("Model") and sp.PrimaryPart then return sp.PrimaryPart.CFrame end
            end
        end
    end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            local clean = cleanMobName(mob.Name)
            if clean == targetClean then
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if mhrp then return mhrp.CFrame end
            end
        end
    end
    return fallbackCF
end

local cachedQuestsModule = nil
local lastQM = 0
local lastQuestLevel = -1
local cachedLiveQuest = nil
local function getLiveQuest(lvl)
    if lastQuestLevel == lvl and cachedLiveQuest then
        local liveSpawn = findMobSpawnCF(cachedLiveQuest[5], nil)
        if liveSpawn then cachedLiveQuest[6] = liveSpawn end
        return cachedLiveQuest
    end
    if cachedQuestsModule == false and tick() - lastQM < 30 then return nil end
    if not cachedQuestsModule then
        lastQM = tick()
        local ok, mod = pcall(function()
            local qm = RS:FindFirstChild("Quests")
            return qm and require(qm) or false
        end)
        cachedQuestsModule = (ok and type(mod) == "table") and mod or false
    end
    if not cachedQuestsModule then return nil end

    local minSeaLvl, maxSeaLvl = 1, 99999
    if Sea1 then minSeaLvl, maxSeaLvl = 1, 699
    elseif Sea2 then minSeaLvl, maxSeaLvl = 700, 1499
    elseif Sea3 then minSeaLvl, maxSeaLvl = 1500, 99999 end

    local skip = {BartiloQuest=true, CitizenQuest=true, MarineQuest=true}
    local bestReq, bestQ = -1, nil
    for qName, qList in pairs(cachedQuestsModule) do
        if not skip[qName] and type(qList) == "table" then
            for qId, info in pairs(qList) do
                if type(info) == "table" and type(info.LevelReq) == "number"
                   and info.LevelReq <= lvl and info.LevelReq >= minSeaLvl and info.LevelReq <= maxSeaLvl
                   and type(info.Task) == "table" then
                    local mobName, count = next(info.Task)
                    if mobName and type(count) == "number" and count >= 5 then
                        local better = info.LevelReq > bestReq
                        if not better and info.LevelReq == bestReq and bestQ then
                            better = (tostring(qName) > tostring(bestQ[3])) or (qName == bestQ[3] and tonumber(qId) and tonumber(bestQ[4]) and tonumber(qId) > tonumber(bestQ[4]))
                        end
                        if better then
                            bestReq = info.LevelReq
                            bestQ = {info.LevelReq, 99999, qName, qId, mobName, findMobSpawnCF(mobName, nil)}
                        end
                    end
                end
            end
        end
    end
    lastQuestLevel = lvl
    cachedLiveQuest = bestQ
    return bestQ
end

local function getCurrentQuest()
    local lvl = getLevel()
    local fallback = QuestData[#QuestData]
    for _, q in ipairs(QuestData) do
        if lvl >= q[1] and lvl <= q[2] then fallback = q; break end
    end
    local live = getLiveQuest(lvl)
    if live then
        if not live[6] then
            local qn = type(live[3]) == "string" and live[3]:lower() or ""
            if qn:find("submerged") or qn:find("deep") or qn:find("abyss") or (lvl >= 2650 and not qn:find("tiki")) then
                live[6] = getSubmergedCF()
            else
                live[6] = fallback[6]
            end
        end
        return live
    end
    return fallback
end

local lockedFarmMob = nil
local lastFarmAnchorCF = nil
local lastFarmAnchorMob = nil
local lastAcceptedQuestKey = nil
local lastQuestInvoke = 0
local function stepFarmLevel()
    local q = getCurrentQuest()
    if not q then return end
    local questName, questId, mobName, mobCF = q[3], q[4], q[5], q[6]
    local questKey = tostring(questName) .. ":" .. tostring(questId)
    if lastFarmAnchorMob ~= mobName then
        lastFarmAnchorMob = mobName
        lastFarmAnchorCF = nil
        lockedFarmMob = nil
    end

    if BF.AutoQuest and tick() - lastQuestInvoke >= 1.5 then
        pcall(function()
            local questUI = player.PlayerGui:FindFirstChild("Main")
            local questFrame = questUI and questUI:FindFirstChild("Quest")
            if questFrame and questFrame.Visible then
                if lastAcceptedQuestKey and lastAcceptedQuestKey ~= questKey then
                    lastQuestInvoke = tick()
                    CommF:InvokeServer("AbandonQuest")
                    task.wait(0.15)
                    CommF:InvokeServer("StartQuest", questName, questId)
                    task.wait(0.1)
                    if questFrame.Visible then
                        lastAcceptedQuestKey = questKey
                    end
                elseif not lastAcceptedQuestKey then
                    lastAcceptedQuestKey = questKey
                end
            else
                lastQuestInvoke = tick()
                CommF:InvokeServer("StartQuest", questName, questId)
                task.wait(0.1)
                if questFrame and questFrame.Visible then
                    lastAcceptedQuestKey = questKey
                end
            end
        end)
    end
    enableHaki()
    enableKen()
    equipWeapon()
    applySpeed()

    local hrp = getHRP()
    if not hrp then return end

    local target = nil
    if lockedFarmMob and lockedFarmMob.Parent then
        local lhum = lockedFarmMob:FindFirstChildOfClass("Humanoid")
        local lhrp = lockedFarmMob:FindFirstChild("HumanoidRootPart")
        local lclean = cleanMobName(lockedFarmMob.Name)
        if lhum and lhum.Health > 0 and lhrp and (lclean == mobName or lockedFarmMob.Name == mobName) then
            target = lockedFarmMob
        else
            lockedFarmMob = nil
        end
    end

    if not target then
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            local bestD = 2500
            for _, mob in ipairs(enemies:GetChildren()) do
                local cleanName = cleanMobName(mob.Name)
                if cleanName == mobName or mob.Name == mobName then
                    local hum = mob:FindFirstChildOfClass("Humanoid")
                    local mhrp = mob:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and mhrp then
                        local d = (hrp.Position - mhrp.Position).Magnitude
                        if d < bestD then bestD = d; target = mob end
                    end
                end
            end
        end
        lockedFarmMob = target
    end

    if target and target:FindFirstChild("HumanoidRootPart") then
        local eHRP = target.HumanoidRootPart
        if not lastFarmAnchorCF or (eHRP.Position - lastFarmAnchorCF.Position).Magnitude > 300 then
            lastFarmAnchorCF = CFrame.new(eHRP.Position)
        end
        local anchorCF = lastFarmAnchorCF
        local hoverCF = CFrame.new(anchorCF.Position + Vector3.new(0, BF.FarmHeight or 18, 0))
        moveToTarget(hrp, hoverCF)
        bringMobs(anchorCF, mobName)
        fastAttack()
        autoSkill()
    else
        if lastFarmAnchorCF and (hrp.Position - lastFarmAnchorCF.Position).Magnitude > 1500 then
            lastFarmAnchorCF = nil
        end
        local qn = type(questName) == "string" and questName:lower() or ""
        local isSubmerged = (mobCF and mobCF.Position.Y < -200) or qn:find("submerged") or qn:find("deep") or qn:find("abyss")
        if isSubmerged and hrp.Position.Y > -200 then
            travelToSubmergedIsland()
            return
        end
        local liveSpawnCF = findMobSpawnCF(mobName, nil)
        local waitBase = lastFarmAnchorCF or liveSpawnCF or mobCF
        if waitBase then
            local waitCF = CFrame.new(waitBase.Position + Vector3.new(0, BF.FarmHeight or 18, 0))
            if (hrp.Position - waitCF.Position).Magnitude > 35 then
                tweenTo(waitCF, BF.TweenSpeed, true)
            else
                hrp.CFrame = waitCF
            end
        end
    end
end

local function getNearestBoss()
    local nearest, dist = nil, 5000
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return nil end
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 and BossList[mob.Name] then
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if mhrp then
                local d = (hrp.Position - mhrp.Position).Magnitude
                if d < dist then dist = d; nearest = mob end
            end
        end
    end
    return nearest
end

local function stepFarmBoss()
    enableHaki()
    enableKen()
    equipWeapon()
    local hrp = getHRP()
    if not hrp then return end

    local target = getNearestBoss()
    local enemies = workspace:FindFirstChild("Enemies")
    if BF.SelectedBoss ~= "Nearest" and enemies then
        target = nil
        for _, mob in ipairs(enemies:GetChildren()) do
            if mob.Name == BF.SelectedBoss then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then target = mob; break end
            end
        end
    end

    if target and target:FindFirstChild("HumanoidRootPart") then
        local tHRP = target.HumanoidRootPart
        moveToTarget(hrp, hoverAboveCF(tHRP))
        fastAttack()
        autoSkill()
    elseif BF.SelectedBoss ~= "Nearest" and BossList[BF.SelectedBoss] then
        tweenTo(BossList[BF.SelectedBoss])
        if BF.AutoBossHop and tick() - (getgenv().BF_LastBossHop or 0) > 8 then
            getgenv().BF_LastBossHop = tick()
            serverHop(false)
        end
    end
end

local function stepFarmSeaBeast()
    enableHaki()
    enableKen()
    equipWeapon()
    local hrp = getHRP()
    if not hrp then return end

    local sbFolder = workspace:FindFirstChild("SeaBeasts") or workspace
    for _, v in ipairs(sbFolder:GetChildren()) do
        if v.Name:find("SeaBeast") or v.Name:find("Sea Beast") then
            local hum = v:FindFirstChildOfClass("Humanoid")
            local vhrp = v:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and vhrp then
                moveToTarget(hrp, hoverAboveCF(vhrp, 15))
                fastAttack()
                autoSkill()
                return
            end
        end
    end
end

local function stepFarmMaterial()
    enableHaki()
    equipWeapon()
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end

    local list = MaterialMobs[BF.SelectedMaterial] or {}
    local target
    for _, mob in ipairs(enemies:GetChildren()) do
        for _, name in ipairs(list) do
            if mob.Name == name then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then target = mob; break end
            end
        end
        if target then break end
    end

    if target and target:FindFirstChild("HumanoidRootPart") then
        local tHRP = target.HumanoidRootPart
        moveToTarget(hrp, hoverAboveCF(tHRP))
        bringMobs(tHRP.CFrame, target.Name)
        fastAttack()
        autoSkill()
    end
end

local function stepFarmNearest()
    enableHaki(); enableKen(); equipWeapon()
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end
    local best, bestD = nil, 1500
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and mhrp and not BossList[mob.Name] then
            local d = (hrp.Position - mhrp.Position).Magnitude
            if d < bestD then bestD = d; best = mob end
        end
    end
    if best and best:FindFirstChild("HumanoidRootPart") then
        moveToTarget(hrp, hoverAboveCF(best.HumanoidRootPart))
        bringMobs(best.HumanoidRootPart.CFrame, best.Name)
        fastAttack(); autoSkill()
    end
end

local function stepFarmBone()
    enableHaki(); enableKen(); equipWeapon()
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end
    local boneMobs = {["Reborn Skeleton"]=true, ["Living Zombie"]=true, ["Demonic Soul"]=true, ["Posessed Mummy"]=true}
    local target
    for _, mob in ipairs(enemies:GetChildren()) do
        if boneMobs[mob.Name] then
            local hum = mob:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then target = mob; break end
        end
    end
    if target and target:FindFirstChild("HumanoidRootPart") then
        moveToTarget(hrp, hoverAboveCF(target.HumanoidRootPart))
        bringMobs(target.HumanoidRootPart.CFrame, target.Name)
        fastAttack(); autoSkill()
    else
        tweenTo(CFrame.new(-9505, 172, 6160))
    end
end

local function stepFarmMastery()
    if BF.AutoFarm and BF.FarmMode == "Level" then return end
    equipWeapon()
    enableHaki()
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end

    local best, bestD = nil, 400
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and mhrp then
            local d = (hrp.Position - mhrp.Position).Magnitude
            if d < bestD then bestD = d; best = mob end
        end
    end
    if best and best:FindFirstChild("HumanoidRootPart") then
        local hum = best:FindFirstChildOfClass("Humanoid")
        local hpPct = hum and ((hum.Health / math.max(hum.MaxHealth, 1)) * 100) or 100
        if hpPct <= (BF.MasteryKillHP or 25) then
            local prev = BF.SelectWeapon
            BF.SelectWeapon = BF.MasteryWeapon or "Blox Fruit"
            equipWeapon()
            BF.SelectWeapon = prev
        end
        moveToTarget(hrp, hoverAboveCF(best.HumanoidRootPart))
        bringMobs(best.HumanoidRootPart.CFrame, best.Name)
        fastAttack()
        autoSkill()
    end
end

-- =====================================================================
-- AUTO RAID / TRIAL / RACE / AWAKEN
-- =====================================================================
local lastRaidStart = 0
local lastChipBuy = 0
local function stepAutoRaid()
    if BF.AutoTradeFruitChip and tick() - lastChipBuy > 5 then
        local cheapFruits = {
            ["Rocket-Rocket"]=true, ["Spin-Spin"]=true, ["Blade-Blade"]=true,
            ["Bomb-Bomb"]=true, ["Smoke-Smoke"]=true, ["Spike-Spike"]=true,
            ["Flame-Flame"]=true, ["Ice-Ice"]=true, ["Sand-Sand"]=true, ["Dark-Dark"]=true
        }
        pcall(function()
            local inv = CommF:InvokeServer("getInventory")
            if type(inv) == "table" then
                for _, item in ipairs(inv) do
                    if type(item) == "table" and item.Type == "Blox Fruit" and cheapFruits[item.Name] then
                        CommF:InvokeServer("LoadFruit", item.Name)
                        break
                    end
                end
            end
        end)
    end
    if BF.AutoBuyChip and tick() - lastChipBuy > 5 then
        lastChipBuy = tick()
        pcall(function() CommF:InvokeServer("RaidsNpc", "Select", BF.SelectedChip or "Flame") end)
    end
    if tick() - lastRaidStart > 4 then
        lastRaidStart = tick()
        pcall(function() CommF:InvokeServer("RaidsNpc", "Start") end)
    end
    if not BF.AutoRaidKill then return end
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end

    local foundEnemy = false
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and mhrp then
            foundEnemy = true
            moveToTarget(hrp, hoverAboveCF(mhrp))
            equipWeapon()
            fastAttack()
            autoSkill()
            break
        end
    end

    if not foundEnemy and BF.AutoNextRaidIsland then
        local wo = workspace:FindFirstChild("_WorldOrigin")
        local locs = wo and wo:FindFirstChild("Locations")
        if locs then
            for i = 5, 1, -1 do
                local isl = locs:FindFirstChild("Island " .. i)
                if isl then
                    local islCF = isl:IsA("BasePart") and isl.CFrame or (isl:IsA("Model") and isl.PrimaryPart and isl.PrimaryPart.CFrame)
                    if islCF then moveToTarget(hrp, islCF * CFrame.new(0, 60, 0)) end
                    break
                end
            end
        end
    end
end

-- =====================================================================
-- SEA EVENTS / MIRAGE / KITSUNE / LEVIATHAN / QUESTS / PVP / KEN
-- =====================================================================
local lastBoatBuy = 0
local webhookSent = {}
local function notifyEventWebhook(key, title, desc)
    if not BF.AutoWebhook or webhookSent[key] then return end
    webhookSent[key] = true
    sendWebhook(title, desc)
end

local function stepSeaEvents()
    local hrp = getHRP()
    if not hrp then return end
    if BF.AutoSailBoat then
        local boats = workspace:FindFirstChild("Boats")
        local myBoat
        if boats then
            for _, b in ipairs(boats:GetChildren()) do
                local owner = b:FindFirstChild("Owner")
                if owner and tostring(owner.Value) == player.Name then
                    myBoat = b; break
                end
            end
        end
        if not myBoat and tick() - lastBoatBuy > 6 then
            lastBoatBuy = tick()
            pcall(function() CommF:InvokeServer("BuyBoat", "GrandBrigade") end)
        elseif myBoat and myBoat:FindFirstChild("VehicleSeat") then
            local seat = myBoat.VehicleSeat
            local hum = getHum()
            if hum and hum.SeatPart ~= seat then
                moveToTarget(hrp, seat.CFrame * CFrame.new(0, 3, 0))
            else
                local baseCF = seat.CFrame * CFrame.new(0, 0, -5)
                if BF.BoatFly then
                    seat.CFrame = CFrame.new(baseCF.X, 38, baseCF.Z) * baseCF.Rotation
                else
                    seat.CFrame = baseCF
                end
            end
        end
    end
    if BF.AutoSeaEvents then
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, mob in ipairs(enemies:GetChildren()) do
                local n = mob.Name
                if n:find("Terror") or n:find("Shark") or n:find("Piranha") or n:find("FishCrew") or n:find("Ghost") then
                    local hum = mob:FindFirstChildOfClass("Humanoid")
                    local mhrp = mob:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and mhrp then
                        equipWeapon(); enableHaki()
                        moveToTarget(hrp, hoverAboveCF(mhrp, 8))
                        fastAttack(); autoSkill()
                        return
                    end
                end
            end
        end
    end

    if BF.AutoMirage then
        local map = workspace:FindFirstChild("Map")
        local mirage = map and map:FindFirstChild("Mirage Island")
        if mirage then
            notifyEventWebhook("Mirage", "Mirage Island Spawned!", "Detected in " .. CurrentSeaName)
            local gear = mirage:FindFirstChild("BlueGear", true) or workspace:FindFirstChild("BlueGear", true)
            if gear and gear:IsA("BasePart") then
                moveToTarget(hrp, gear.CFrame)
            else
                local cam = workspace.CurrentCamera
                if cam then
                    cam.CFrame = CFrame.new(cam.CFrame.Position, cam.CFrame.Position - Lighting:GetSunDirection())
                end
                if CommE then pcall(function() CommE:FireServer("ActivateAbility") end) end
            end
        else
            webhookSent["Mirage"] = nil
        end
    end
    if BF.AutoKitsune then
        local map = workspace:FindFirstChild("Map")
        local kit = map and (map:FindFirstChild("KitsuneIsland") or map:FindFirstChild("Kitsune Island"))
        if kit then
            notifyEventWebhook("Kitsune", "Kitsune Island Spawned!", "Detected in " .. CurrentSeaName)
            local ember = workspace:FindFirstChild("EmberTemplate", true) or kit:FindFirstChild("AzureEmber", true)
            local kitPart = kit.PrimaryPart or kit:FindFirstChildWhichIsA("BasePart")
            if ember and ember:IsA("BasePart") then
                moveToTarget(hrp, ember.CFrame)
            elseif kitPart then
                moveToTarget(hrp, kitPart.CFrame * CFrame.new(0, 30, 0))
            end
        else
            webhookSent["Kitsune"] = nil
        end
    end
    if BF.AutoPrehistoric then
        local map = workspace:FindFirstChild("Map")
        local pre = map and (map:FindFirstChild("PrehistoricIsland") or map:FindFirstChild("Prehistoric Island"))
        if pre then
            notifyEventWebhook("Prehistoric", "Prehistoric Island Spawned!", "Detected in " .. CurrentSeaName)
            local egg = pre:FindFirstChild("DragonEgg", true) or workspace:FindFirstChild("DragonEgg", true)
            if egg and egg:IsA("BasePart") then
                moveToTarget(hrp, egg.CFrame)
            else
                local enemies = workspace:FindFirstChild("Enemies")
                local foundLava = false
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        if mob.Name:find("Lava") or mob.Name:find("Golem") or mob.Name:find("Dino") then
                            local hum = mob:FindFirstChildOfClass("Humanoid")
                            local mhrp = mob:FindFirstChild("HumanoidRootPart")
                            if hum and hum.Health > 0 and mhrp then
                                foundLava = true
                                equipWeapon(); enableHaki()
                                moveToTarget(hrp, hoverAboveCF(mhrp))
                                fastAttack(); autoSkill()
                                break
                            end
                        end
                    end
                end
                local prePart = pre.PrimaryPart or pre:FindFirstChildWhichIsA("BasePart")
                if not foundLava and prePart then
                    moveToTarget(hrp, prePart.CFrame * CFrame.new(0, 45, 0))
                end
            end
        else
            webhookSent["Prehistoric"] = nil
        end
    end
    if BF.AutoLeviathan then
        local sb = workspace:FindFirstChild("SeaBeasts")
        local lev = sb and sb:FindFirstChild("Leviathan", true)
        if lev and lev:FindFirstChild("HumanoidRootPart") then
            equipWeapon(); enableHaki()
            moveToTarget(hrp, hoverAboveCF(lev.HumanoidRootPart, 15))
            fastAttack(); autoSkill()
        end
    end
end

local lastTushita = 0
local function stepSpecialQuests()
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp then return end

    if BF.AutoCakePrince and enemies then
        pcall(function() CommF:InvokeServer("CakePrinceSpawner") end)
        for _, mob in ipairs(enemies:GetChildren()) do
            if mob.Name == "Cake Prince" or mob.Name == "Dough King" then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and mhrp then
                    equipWeapon(); enableHaki()
                    moveToTarget(hrp, hoverAboveCF(mhrp))
                    fastAttack(); autoSkill()
                    return
                end
            end
        end
        for _, mob in ipairs(enemies:GetChildren()) do
            if mob.Name == "Cookie Crafter" or mob.Name == "Cake Guard" or mob.Name == "Baking Staff" or mob.Name == "Head Baker" then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and mhrp then
                    equipWeapon(); enableHaki()
                    moveToTarget(hrp, hoverAboveCF(mhrp))
                    bringMobs(mhrp.CFrame, mob.Name)
                    fastAttack(); autoSkill()
                    return
                end
            end
        end
    end

    if BF.AutoRipIndra and enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            if mob.Name == "rip_indra True Form" or mob.Name == "rip_indra" then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and mhrp then
                    equipWeapon(); enableHaki()
                    moveToTarget(hrp, hoverAboveCF(mhrp))
                    fastAttack(); autoSkill()
                    return
                end
            end
        end
    end

    if BF.AutoEliteHunter and enemies then
        pcall(function() CommF:InvokeServer("EliteHunter") end)
        for _, mob in ipairs(enemies:GetChildren()) do
            if mob.Name == "Deandre" or mob.Name == "Diablo" or mob.Name == "Urban" then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and mhrp then
                    equipWeapon(); enableHaki()
                    moveToTarget(hrp, hoverAboveCF(mhrp))
                    fastAttack(); autoSkill()
                    return
                end
            end
        end
    end

    if BF.AutoSaber and enemies then
        pcall(function() CommF:InvokeServer("ProQuestProgress", "GetPlate") end)
        for _, mob in ipairs(enemies:GetChildren()) do
            if mob.Name == "Saber Expert" then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and mhrp then
                    equipWeapon(); enableHaki()
                    moveToTarget(hrp, hoverAboveCF(mhrp))
                    fastAttack(); autoSkill()
                    return
                end
            end
        end
    end

    if BF.AutoTushita and tick() - lastTushita > 10 then
        lastTushita = tick()
        local torches = {
            CFrame.new(5715, 25, 290),
            CFrame.new(5500, 50, -390),
            CFrame.new(5200, 140, -140),
            CFrame.new(5800, 35, -720),
            CFrame.new(5150, 260, -820),
        }
        for _, tCF in ipairs(torches) do
            if not BF.AutoTushita then break end
            moveToTarget(hrp, tCF)
            task.wait(0.25)
            local bestP, bestD = nil, 25
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ProximityPrompt") and d.Parent and d.Parent:IsA("BasePart") then
                    local dist = (hrp.Position - d.Parent.Position).Magnitude
                    if dist < bestD then bestD = dist; bestP = d end
                end
            end
            if bestP and fireproximityprompt then pcall(function() fireproximityprompt(bestP) end) end
        end
    end

    if BF.AutoSoulGuitar then
        -- Bước 1: Cầu nguyện bia mộ (Full Moon)
        if tick() - (getgenv().BF_LastSGStep or 0) > 4 then
            getgenv().BF_LastSGStep = tick()
            pcall(function() CommF:InvokeServer("gravestoneEvent", 2) end)
            pcall(function() CommF:InvokeServer("soulGuitarBuy", true) end)
        end
        -- Bước 2: Gom & diệt 6 Living Zombie cùng lúc tại Haunted Castle
        if enemies then
            local zombies = {}
            for _, mob in ipairs(enemies:GetChildren()) do
                if mob.Name == "Living Zombie" then
                    local hum = mob:FindFirstChildOfClass("Humanoid")
                    local mhrp = mob:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and mhrp then
                        table.insert(zombies, mob)
                    end
                end
            end
            if #zombies > 0 then
                local anchor = zombies[1].HumanoidRootPart
                equipWeapon(); enableHaki()
                moveToTarget(hrp, hoverAboveCF(anchor))
                bringMobs(anchor.CFrame, "Living Zombie")
                fastAttack(); autoSkill()
                return
            end
        end
        -- Bước 3 & 4: Kích hoạt biển báo / bảng màu / nến / cúp trong Haunted Castle
        pcall(function()
            local map = workspace:FindFirstChild("Map")
            local hc = map and map:FindFirstChild("Haunted Castle")
            if hc then
                for _, d in ipairs(hc:GetDescendants()) do
                    local nl = d.Name:lower()
                    if nl:find("tablet") or nl:find("segment") or nl:find("sign") or nl:find("trophy") or nl:find("candle") then
                        local cd = d:FindFirstChildOfClass("ClickDetector") or (d:IsA("ClickDetector") and d)
                        local pp = d:FindFirstChildOfClass("ProximityPrompt") or (d:IsA("ProximityPrompt") and d)
                        if cd and fireclickdetector then
                            pcall(function() fireclickdetector(cd) end)
                        end
                        if pp and fireproximityprompt then
                            pcall(function() fireproximityprompt(pp) end)
                        end
                    end
                end
            end
        end)
    end

    if BF.AutoCDK then
        -- Bước 1: Kiểm tra & khởi động tiến độ 2 cuộn giấy Good (Tushita) & Evil (Yama)
        if tick() - (getgenv().BF_LastCDKStep or 0) > 4 then
            getgenv().BF_LastCDKStep = tick()
            pcall(function() CommF:InvokeServer("CDKQuest", "Progress", "Good") end)
            pcall(function() CommF:InvokeServer("CDKQuest", "Progress", "Evil") end)
            pcall(function() CommF:InvokeServer("CDKQuest", "StartTrial", "Good") end)
            pcall(function() CommF:InvokeServer("CDKQuest", "StartTrial", "Evil") end)
            pcall(function() CommF:InvokeServer("EliteHunter") end)
        end
        -- Bước 2: Xử lý HellDimension / HeavenlyDimension (thắp đuốc + diệt quái + thoát cổng)
        local map = workspace:FindFirstChild("Map")
        local dim = map and (map:FindFirstChild("HellDimension") or map:FindFirstChild("HeavenlyDimension"))
        if dim then
            for _, d in ipairs(dim:GetDescendants()) do
                if d:IsA("ProximityPrompt") and fireproximityprompt then
                    local p = d.Parent
                    if p and p:IsA("BasePart") then
                        moveToTarget(hrp, p.CFrame * CFrame.new(0, 3, 2))
                        pcall(function() fireproximityprompt(d) end)
                        task.wait(0.15)
                    end
                end
            end
            if enemies then
                for _, mob in ipairs(enemies:GetChildren()) do
                    local hum = mob:FindFirstChildOfClass("Humanoid")
                    local mhrp = mob:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and mhrp then
                        equipWeapon(); enableHaki()
                        moveToTarget(hrp, hoverAboveCF(mhrp))
                        bringMobs(mhrp.CFrame, mob.Name)
                        fastAttack(); autoSkill()
                        return
                    end
                end
            end
            local exit = dim:FindFirstChild("Exit", true)
            if exit and exit:IsA("BasePart") then
                moveToTarget(hrp, exit.CFrame)
            end
            return
        end
        -- Bước 3: Diệt Boss CDK / Quái Haze of Misery / Soul Reaper / Cursed Skeleton
        if enemies then
            for _, mob in ipairs(enemies:GetChildren()) do
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local mhrp = mob:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health > 0 and mhrp then
                    local isHaze = mob:FindFirstChild("HazeESP") or mob:FindFirstChild("Hazed")
                    local isCDKBoss = (mob.Name == "Soul Reaper" or mob.Name == "Cursed Skeleton" or mob.Name == "Cake Queen")
                    if isHaze or isCDKBoss then
                        equipWeapon(); enableHaki()
                        moveToTarget(hrp, hoverAboveCF(mhrp))
                        fastAttack(); autoSkill()
                        return
                    end
                end
            end
        end
    end

    if BF.AutoDojo then
        pcall(function() CommF:InvokeServer("DojoTrainer", "Check") end)
        pcall(function() CommF:InvokeServer("DojoTrainer", "Claim") end)
    end

    if BF.AutoPullLever then
        local leverCF = CFrame.new(28575, 14936, 72)
        moveToTarget(hrp, leverCF)
        local pp = workspace:FindFirstChild("Lever", true)
        local prompt = pp and pp:FindFirstChildWhichIsA("ProximityPrompt", true)
        if prompt and fireproximityprompt then pcall(function() fireproximityprompt(prompt) end) end
    end

    if BF.AutoTrainV4 then
        local char = getChar()
        if char then
            local eVal = char:GetAttribute("RaceEnergy")
                or (char:FindFirstChild("RaceEnergy") and char.RaceEnergy:IsA("NumberValue") and char.RaceEnergy.Value)
            local tVal = char:GetAttribute("RaceTransformed")
                or (char:FindFirstChild("RaceTransformed") and char.RaceTransformed:IsA("BoolValue") and char.RaceTransformed.Value)
            if type(eVal) == "number" and eVal >= 1 and not tVal then
                pcall(function()
                    VirtualInputMgr:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
                    task.wait(0.05)
                    VirtualInputMgr:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
                end)
            end
        end
    end
end

local lastSecretScan = 0
local lastSecretWarn = 0
local FirstSeaSecretRoute = {
    "Middle Town", "Jungle", "Pirate Village", "Desert", "Frozen Village",
    "Marine Fortress", "Sky 1", "Prison", "Colosseum", "Magma Village",
    "Underwater City", "Sky 2", "Fountain City"
}

local function triggerNearbySecretInteractions(hrp, range, flyToEach)
    range = range or 180
    local triggered = 0
    local targets = {}
    local keywords = {
        "secret", "puzzle", "button", "plate", "torch", "lever", "relic", "orb",
        "book", "scroll", "crystal", "chest", "valve", "crane", "snowman", "zipline",
        "cannon", "pearl", "computer", "terminal", "statue", "window", "door",
        "secrets master", "janus", "captain"
    }
    local function matchesKeyword(str)
        local low = str:lower()
        for _, kw in ipairs(keywords) do
            if low:find(kw, 1, true) then return true end
        end
        return false
    end

    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") or d:IsA("TouchTransmitter") then
            local p = d.Parent
            local pos = nil
            if p and p:IsA("BasePart") then
                pos = p.Position
            elseif p and p:IsA("Model") and p.PrimaryPart then
                pos = p.PrimaryPart.Position
            end
            if pos and (hrp.Position - pos).Magnitude <= range then
                local fullName = (p and p.Name or "") .. " " .. (p and p.Parent and p.Parent.Name or "")
                if matchesKeyword(fullName) then
                    table.insert(targets, {obj = d, part = p, pos = pos})
                end
            end
        end
    end
    for _, t in ipairs(targets) do
        if flyToEach and (BF.AutoSecretAZ or BF.AutoIslandSecrets) then
            tweenTo(CFrame.new(t.pos + Vector3.new(0, 3, 0)), BF.TweenSpeed, true)
            task.wait(0.1)
        end
        if t.obj:IsA("ProximityPrompt") and fireproximityprompt then
            pcall(function() fireproximityprompt(t.obj) end)
            triggered = triggered + 1
        elseif t.obj:IsA("ClickDetector") and fireclickdetector then
            pcall(function() fireclickdetector(t.obj) end)
            triggered = triggered + 1
        elseif t.obj:IsA("TouchTransmitter") and t.part and t.part:IsA("BasePart") and firetouchinterest then
            pcall(function()
                firetouchinterest(hrp, t.part, 0)
                task.wait(0.05)
                firetouchinterest(hrp, t.part, 1)
            end)
            triggered = triggered + 1
        end
        clickSubmarineDialogue()
    end
    return triggered
end

local function stepAutoIslandSecrets()
    if not BF.AutoIslandSecrets and not BF.AutoSecretAZ then return end
    if not Sea1 then
        if tick() - lastSecretWarn > 8 then
            lastSecretWarn = tick()
            Rayfield:Notify({
                Title = "Island Secrets (2800->3000)",
                Content = "Dang chuyen ve First Sea (Bien 1)...",
                Duration = 4
            })
            if BF.AutoSecretAZ then
                pcall(function() CommF:InvokeServer("TravelMain") end)
            end
        end
        return
    end
    local hrp = getHRP()
    if not hrp then return end

    if BF.AutoSecretAZ then
        local idx = (getgenv().BF_SecretRouteIdx or 1)
        local islName = FirstSeaSecretRoute[idx] or "Middle Town"
        local cf = Islands[islName]
        if cf then
            Rayfield:Notify({Title="Secrets A->Z", Content="Dang bay toi: " .. islName, Duration=2})
            tweenTo(cf, BF.IslandFlySpeed, true)
            hrp = getHRP()
            if hrp and BF.AutoSecretAZ then
                triggerNearbySecretInteractions(hrp, 450, true)
                local enemies = workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        if not BF.AutoSecretAZ then break end
                        local hum = mob:FindFirstChildOfClass("Humanoid")
                        local mhrp = mob:FindFirstChild("HumanoidRootPart")
                        local ml = mob.Name:lower()
                        if hum and hum.Health > 0 and mhrp and (hrp.Position - mhrp.Position).Magnitude < 450
                           and (ml:find("awakened") or ml:find("warlord") or ml:find("general") or ml:find("slime") or ml:find("boss")) then
                            equipWeapon(); enableHaki()
                            while BF.AutoSecretAZ and hum and hum.Health > 0 and mhrp and mhrp.Parent do
                                moveToTarget(hrp, hoverAboveCF(mhrp))
                                fastAttack(); autoSkill()
                                task.wait(0.05)
                            end
                        end
                    end
                end
            end
        end
        getgenv().BF_SecretRouteIdx = (idx % #FirstSeaSecretRoute) + 1
        return
    end

    if tick() - lastSecretScan >= 0.8 then
        lastSecretScan = tick()
        local count = triggerNearbySecretInteractions(hrp, 180, false)
        if count > 0 then
            Rayfield:Notify({Title="Island Secrets", Content="Da kich hoat " .. count .. " object!", Duration=2})
        end
    end
    -- Neu co quai/boss secret gan do thi tu danh luon
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local mhrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and mhrp and (hrp.Position - mhrp.Position).Magnitude < 180 then
                equipWeapon(); enableHaki()
                moveToTarget(hrp, hoverAboveCF(mhrp))
                fastAttack(); autoSkill()
                break
            end
        end
    end
end

local function stepAutoBounty()
    if not BF.AutoBounty then return end
    local hrp = getHRP()
    if not hrp then return end
    local bestPlr, bestD = nil, BF.BountyRange or 3000
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local phum = plr.Character:FindFirstChildOfClass("Humanoid")
            local phrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if phum and phum.Health > 0 and phrp and not plr.Character:FindFirstChildOfClass("ForceField") then
                local d = (hrp.Position - phrp.Position).Magnitude
                if d < bestD then bestD = d; bestPlr = phrp end
            end
        end
    end
    if bestPlr then
        equipWeapon(); enableHaki(); enableKen()
        moveToTarget(hrp, hoverAboveCF(bestPlr))
        fastAttack(); autoSkill()
    end
end

local function stepAutoFarmKen()
    if not BF.AutoFarmKen then return end
    if CommE then pcall(function() CommE:FireServer("Ken", true) end) end
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and mhrp then
            moveToTarget(hrp, mhrp.CFrame * CFrame.new(0, 0, 5))
            break
        end
    end
end

local lastTrialStart = 0
local function stepAutoTrial()
    if tick() - lastTrialStart > 3 then
        lastTrialStart = tick()
        pcall(function() CommF:InvokeServer("StartTrial") end)
    end
    local hrp = getHRP()
    local enemies = workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return end
    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mhrp = mob:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and mhrp and (hrp.Position - mhrp.Position).Magnitude < 500 then
            moveToTarget(hrp, hoverAboveCF(mhrp))
            equipWeapon()
            fastAttack()
            autoSkill()
            break
        end
    end
end

local lastRace = 0
local function stepAutoRace()
    if tick() - lastRace < 2 then return end
    lastRace = tick()
    pcall(function() CommF:InvokeServer("RaceV4") end)
end

local lastAwaken = 0
local function stepAutoAwaken()
    if tick() - lastAwaken < 2 then return end
    lastAwaken = tick()
    pcall(function() CommF:InvokeServer("Awakener", "Awaken") end)
end

-- =====================================================================
-- FRUIT NOTIFIER / SNIPER / STORE / SERVER HOP
-- =====================================================================
local function storeAllFruit()
    if not BF.AutoStoreInventory then return end
    pcall(function() CommF:InvokeServer("StoreAllFruit") end)
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("fruit") then
                local orig = t:GetAttribute("OriginalName") or t.Name:gsub(" Fruit", "")
                pcall(function() CommF:InvokeServer("StoreFruit", orig, t) end)
            end
        end
    end
end

local lastFruitSet = {}
local lastNotify = 0
local function fruitNotifier()
    if not BF.FruitNotifier then return end
    local now = tick()
    local current = {}
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Tool") and v.Name:lower():find("fruit") then
            current[v] = true
            if not lastFruitSet[v] and now - lastNotify > BF.FruitNotifyCooldown then
                lastNotify = now
                pcall(function()
                    Rayfield:Notify({Title = "Fruit Spawn", Content = v.Name, Duration = 5})
                end)
                if BF.AutoWebhook then
                    sendWebhook("Fruit Spawned!", "**" .. v.Name .. "** spawned in " .. CurrentSeaName)
                end
            end
        end
    end
    lastFruitSet = current
end

local lastSniper = 0
local function advancedFruitSniper()
    if not BF.AdvancedFruitSniper then return end
    if tick() - lastSniper < 0.8 then return end
    lastSniper = tick()
    local hrp = getHRP()
    if not hrp then return end
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:lower():find("fruit") then
            local d = (hrp.Position - v.Handle.Position).Magnitude
            if d < BF.SniperRange then
                pcall(function()
                    Rayfield:Notify({Title = "Fruit Sniper", Content = v.Name .. " | " .. math.floor(d) .. "m", Duration = 4})
                end)
                tweenTo(v.Handle.CFrame)
                if BF.AutoStoreFruit then
                    task.wait(0.4)
                    storeAllFruit()
                end
                break
            end
        end
    end
end

-- =====================================================================
-- ESP (2D Line/Box on ScreenGui + Billboard/Highlight + dead cleanup)
-- =====================================================================
local ESP_Entries = {}

local function destroyESPEntry(model)
    local d = ESP_Entries[model]
    if not d then return end
    pcall(function() d.Billboard:Destroy() end)
    pcall(function() d.Line:Destroy() end)
    pcall(function() d.Box:Destroy() end)
    pcall(function() if d.HL then d.HL:Destroy() end end)
    ESP_Entries[model] = nil
end

local function ensureESPEntry(model)
    if ESP_Entries[model] then return ESP_Entries[model] end
    local d = {}

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 140, 0, 44)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Enabled = false
    bb.Parent = ESPFolder

    local nl = Instance.new("TextLabel")
    nl.Size = UDim2.new(1, 0, 0, 18)
    nl.BackgroundTransparency = 1
    nl.TextColor3 = Color3.fromRGB(255, 80, 80)
    nl.TextStrokeTransparency = 0.25
    nl.Font = Enum.Font.GothamBold
    nl.TextSize = 13
    nl.Parent = bb

    local dl = Instance.new("TextLabel")
    dl.Size = UDim2.new(1, 0, 0, 14)
    dl.Position = UDim2.new(0, 0, 0, 17)
    dl.BackgroundTransparency = 1
    dl.TextColor3 = Color3.fromRGB(255, 255, 0)
    dl.TextStrokeTransparency = 0.25
    dl.Font = Enum.Font.Gotham
    dl.TextSize = 11
    dl.Parent = bb

    d.Billboard, d.NameLbl, d.DistLbl = bb, nl, dl

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    line.BorderSizePixel = 0
    line.Size = UDim2.new(0, 0, 0, 2)
    line.Visible = false
    line.Parent = ESP2DGui
    d.Line = line

    local box = Instance.new("Frame")
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 1
    box.BorderColor3 = Color3.fromRGB(0, 255, 255)
    box.Size = UDim2.new(0, 0, 0, 0)
    box.Visible = false
    box.Parent = ESP2DGui
    d.Box = box

    pcall(function()
        local hl = Instance.new("Highlight")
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
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            for _, mob in ipairs(enemies:GetChildren()) do
                local hum = mob:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    if BF.ESP_Boss and BossList[mob.Name] then
                        targets[mob] = {color = Color3.fromRGB(255, 40, 40), text = "[BOSS] "..mob.Name}
                    elseif BF.ESP_Mob then
                        targets[mob] = {color = Color3.fromRGB(80, 255, 120), text = mob.Name}
                    end
                end
            end
        end
        if BF.ESP_Fruit then
            for _, v in ipairs(workspace:GetChildren()) do
                if v:IsA("Tool") and v:FindFirstChild("Handle") and v.Name:lower():find("fruit") then
                    targets[v] = {color = Color3.fromRGB(255, 220, 40), text = v.Name}
                end
            end
        end
        if BF.ESP_Chest then
            if tick() - lastChestScan > 5 or #chestCache == 0 then
                lastChestScan = tick()
                refreshChestCache()
            end
            for _, part in ipairs(chestCache) do
                if part and part.Parent and part.Transparency < 1 then
                    targets[part] = {color = Color3.fromRGB(255, 195, 40), text = "[CHEST]"}
                end
            end
        end
    end

    for model, info in pairs(targets) do
        local d = ensureESPEntry(model)
        d.NameLbl.Text = info.text
        d.NameLbl.TextColor3 = info.color
        local part = model:IsA("BasePart") and model or (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Handle") or model:FindFirstChild("Head"))
        if part then
            local dist = (camPos - part.Position).Magnitude
            if dist <= BF.ESPMaxDist then
                d.Billboard.Enabled = true
                d.Billboard.Adornee = part
                d.DistLbl.Text = string.format("%dm", math.floor(dist))

                local sp, onS = cam:WorldToViewportPoint(part.Position)
                if onS and sp.Z > 0 then
                    if BF.ESPLine then
                        local to = Vector2.new(sp.X, sp.Y)
                        local delta = to - from
                        local mid = (from + to) / 2
                        d.Line.Position = UDim2.fromOffset(mid.X, mid.Y)
                        d.Line.Size = UDim2.new(0, delta.Magnitude, 0, 2)
                        d.Line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                        d.Line.BackgroundColor3 = info.color
                        d.Line.Visible = true
                    else
                        d.Line.Visible = false
                    end
                    if BF.ESPBox then
                        local h = math.clamp(2200 / math.max(dist, 1), 16, 120)
                        local w = h * 0.65
                        d.Box.Position = UDim2.fromOffset(sp.X - w / 2, sp.Y - h / 2)
                        d.Box.Size = UDim2.new(0, w, 0, h)
                        d.Box.BorderColor3 = info.color
                        d.Box.Visible = true
                    else
                        d.Box.Visible = false
                    end
                else
                    d.Line.Visible = false
                    d.Box.Visible = false
                end

                if d.HL then
                    d.HL.Enabled = BF.ESPHighlight
                    d.HL.Adornee = model
                    d.HL.FillColor = info.color
                end
            else
                d.Billboard.Enabled = false
                d.Line.Visible = false
                d.Box.Visible = false
                if d.HL then d.HL.Enabled = false end
            end
        end
    end

    for model, d in pairs(ESP_Entries) do
        if not model or not model.Parent then
            destroyESPEntry(model)
        elseif not targets[model] then
            d.Billboard.Enabled = false
            d.Line.Visible = false
            d.Box.Visible = false
            if d.HL then d.HL.Enabled = false end
        end
    end
end

-- =====================================================================
-- FOV CIRCLE
-- =====================================================================
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "BF_FOV"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.DisplayOrder = 2147483500
fovGui.Parent = GuiParent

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
end
updateFOVCircle()

-- =====================================================================
-- STATS / LAG FIX / FULLBRIGHT / WATER WALK / ANTI-CHEAT SOFT
-- =====================================================================
local function autoStats()
    if not BF.AutoStats then return end
    local ok, points = pcall(function() return player.Data.Points.Value end)
    if ok and points and points > 0 then
        pcall(function() CommF:InvokeServer("AddPoint", BF.StatPriority, points) end)
    end
end

local function superLagFix()
    if not BF.SuperLagFix then return end
    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
            pcall(function() terrain.Decoration = false end)
        end
    end)
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Clouds") or v:IsA("Sky") then
            pcall(function() v:Destroy() end)
        end
    end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire")
           or v:IsA("Sparkles") or v:IsA("Beam") or v:IsA("Explosion") then
            pcall(function() v.Enabled = false; v:Destroy() end)
        elseif v:IsA("Decal") or v:IsA("Texture") or v:IsA("SurfaceAppearance") then
            pcall(function() v:Destroy() end)
        elseif v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            v.CastShadow = false
        end
    end
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.Brightness = 1
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
end

local function applyFullbright()
    if BF.Fullbright then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    end
end

local function applyWalkOnWater()
    pcall(function()
        local map = workspace:FindFirstChild("Map")
        local water = map and map:FindFirstChild("WaterBase-Plane")
        if water and water:IsA("BasePart") then
            water.Size = BF.WalkOnWater and Vector3.new(1000, 112, 1000) or Vector3.new(1000, 80, 1000)
        end
    end)
end

local antiCheatConn
local function antiCheatSoft()
    if antiCheatConn then antiCheatConn:Disconnect(); antiCheatConn = nil end
    if not BF.AntiCheatSoft then return end
    antiCheatConn = RunService.Heartbeat:Connect(function()
        if not BF.AntiCheatSoft or isTweening then return end
        local h = getHRP()
        if h and h.AssemblyLinearVelocity.Magnitude > 175 then
            h.AssemblyLinearVelocity = h.AssemblyLinearVelocity.Unit * 155
        end
    end)
end

local function tpToPlayerName(name)
    local target = Players:FindFirstChild(name)
    if not target or target == player then return end
    local c = target.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if hrp then task.spawn(function() tweenTo(hrp.CFrame * CFrame.new(0, 0, -3)) end) end
end

-- =====================================================================
-- GUI
-- =====================================================================
local StatusPara
do
local Window = Rayfield:CreateWindow({
    Name = "lkimlam hub | " .. CurrentSeaName,
})

local FarmTab   = Window:CreateTab("Farm", 4483362458)
local BossTab   = Window:CreateTab("Boss / Sea / Mat", 4483362458)
local BuyTab    = Window:CreateTab("Auto Buy", 4483362458)
local CombatTab = Window:CreateTab("Combat", 4483362458)
local PlayerTab = Window:CreateTab("Player", 4483362458)
local TPTab     = Window:CreateTab("Teleport", 4483362458)
local ESPTab    = Window:CreateTab("ESP", 4483362458)
local RaidTab   = Window:CreateTab("Raid / Trial", 4483362458)
local SeaTab    = Window:CreateTab("Sea & Quests", 4483362458)
local FruitTab  = Window:CreateTab("Fruit / Server", 4483362458)
local MiscTab   = Window:CreateTab("Misc", 4483362458)

-- Farm
FarmTab:CreateToggle({Name="Auto Farm Level", CurrentValue=BF.AutoFarm, Flag="AF",
    Callback=function(v) BF.AutoFarm=v; BF.FarmMode="Level"; if not v then stopTween() end end})
FarmTab:CreateToggle({Name="Auto Farm Nearest (No Quest)", CurrentValue=BF.AutoFarmNearest, Flag="AFN",
    Callback=function(v) BF.AutoFarmNearest=v end})
FarmTab:CreateToggle({Name="Auto Farm Bone (Haunted)", CurrentValue=BF.AutoFarmBone, Flag="AFB",
    Callback=function(v) BF.AutoFarmBone=v end})
FarmTab:CreateToggle({Name="No Attack Animation (Fast)", CurrentValue=BF.NoAttackAnim, Flag="NAA",
    Callback=function(v) BF.NoAttackAnim=v end})
FarmTab:CreateToggle({Name="Auto Quest", CurrentValue=BF.AutoQuest, Flag="AQ",
    Callback=function(v) BF.AutoQuest=v end})
FarmTab:CreateToggle({Name="Bring Mob", CurrentValue=BF.BringMob, Flag="BM",
    Callback=function(v) BF.BringMob=v end})
FarmTab:CreateToggle({Name="Super Bring Mob (Ultra Smooth)", CurrentValue=BF.SuperBringMob, Flag="SBM",
    Callback=function(v) BF.SuperBringMob=v end})
FarmTab:CreateToggle({Name="Bring All Nearby Mobs", CurrentValue=BF.BringAllMobs, Flag="BAM",
    Callback=function(v) BF.BringAllMobs=v end})
FarmTab:CreateSlider({Name="Bring Radius", Range={200,1000}, Increment=25, CurrentValue=BF.BringRadius, Flag="BRad",
    Callback=function(v) BF.BringRadius=v end})
FarmTab:CreateToggle({Name="Fast Attack", CurrentValue=BF.FastAttack, Flag="FA",
    Callback=function(v) BF.FastAttack=v end})
FarmTab:CreateToggle({Name="Auto Chest", CurrentValue=BF.AutoChest, Flag="AC",
    Callback=function(v) BF.AutoChest=v end})
FarmTab:CreateToggle({Name="Auto Chest Instant TP", CurrentValue=BF.AutoChestInstantTP, Flag="ACITP",
    Callback=function(v) BF.AutoChestInstantTP=v end})
FarmTab:CreateToggle({Name="Auto Chest Hop", CurrentValue=BF.AutoChestHop, Flag="ACHop",
    Callback=function(v) BF.AutoChestHop=v end})
FarmTab:CreateSlider({Name="Chest Radius", Range={100,2500}, Increment=50, CurrentValue=BF.ChestRadius, Flag="CR",
    Callback=function(v) BF.ChestRadius=v end})
FarmTab:CreateSlider({Name="Chest Delay", Range={0.1,2}, Increment=0.05, CurrentValue=BF.ChestDelay, Flag="CD",
    Callback=function(v) BF.ChestDelay=v end})
FarmTab:CreateToggle({Name="Auto Mastery", CurrentValue=BF.AutoMastery, Flag="AMastery",
    Callback=function(v) BF.AutoMastery=v end})
FarmTab:CreateSlider({Name="Mastery Kill HP %", Range={10,60}, Increment=5, CurrentValue=BF.MasteryKillHP, Flag="MKHP",
    Callback=function(v) BF.MasteryKillHP=v end})
FarmTab:CreateDropdown({Name="Mastery Finish Weapon", Options={"Blox Fruit","Gun","Sword"},
    CurrentOption={BF.MasteryWeapon}, Flag="MWep", Callback=function(v) BF.MasteryWeapon=unwrapDropdown(v) end})
FarmTab:CreateDropdown({Name="Weapon", Options={"Melee","Sword","Blox Fruit","Gun"},
    CurrentOption={BF.SelectWeapon}, Flag="Wep", Callback=function(v) BF.SelectWeapon=unwrapDropdown(v) end})
local function getOwnedWeapons()
    local list = {"Auto (By Type)"}
    local seen = {}
    local function scan(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and not seen[t.Name] then
                seen[t.Name] = true
                table.insert(list, t.Name)
            end
        end
    end
    scan(player.Character)
    scan(player:FindFirstChild("Backpack"))
    return list
end
local specWepDrop = FarmTab:CreateDropdown({Name="Specific Weapon", Options=getOwnedWeapons(),
    CurrentOption={BF.SpecificWeapon}, Flag="SpecWep", Callback=function(v) BF.SpecificWeapon=unwrapDropdown(v) end})
FarmTab:CreateButton({Name="Refresh Weapon List", Callback=function()
    pcall(function() specWepDrop:Refresh(getOwnedWeapons(), true) end)
end})
FarmTab:CreateSlider({Name="Attack Delay", Range={0.01,0.25}, Increment=0.01,
    CurrentValue=BF.AttackDelay, Flag="AD", Callback=function(v) BF.AttackDelay=v end})
FarmTab:CreateSlider({Name="Farm Height (Above Head)", Range={6,40}, Increment=1,
    CurrentValue=BF.FarmHeight, Flag="FH", Callback=function(v) BF.FarmHeight=v end})

-- Boss / Sea / Mat
BossTab:CreateToggle({Name="Auto Boss", CurrentValue=BF.AutoBoss, Flag="AB",
    Callback=function(v) BF.AutoBoss=v end})
BossTab:CreateDropdown({Name="Boss",
    Options={"Nearest","Saber Expert","Vice Admiral","Warden","Chief Warden","Swan","Magma Admiral",
             "Fishman Lord","Thunder God","Cyborg","Diamond","Jeremy","Fajita","Don Swan",
             "Smoke Admiral","Cursed Captain","Darkbeard","Order","Awakened Ice Admiral","Tide Keeper",
             "Stone","Island Empress","Kilo Admiral","Captain Elephant","Beautiful Pirate",
             "Cake Queen","Dough King","Soul Reaper","rip_indra True Form","Tyrant of the Skies"},
    CurrentOption={BF.SelectedBoss}, Flag="SB", Callback=function(v) BF.SelectedBoss=unwrapDropdown(v) end})
BossTab:CreateToggle({Name="Auto Boss Hop", CurrentValue=BF.AutoBossHop, Flag="ABH",
    Callback=function(v) BF.AutoBossHop=v end})
BossTab:CreateToggle({Name="Auto Sea Beast", CurrentValue=BF.AutoSeaBeast, Flag="ASB",
    Callback=function(v) BF.AutoSeaBeast=v end})
BossTab:CreateToggle({Name="Auto Material", CurrentValue=BF.AutoMaterial, Flag="AM",
    Callback=function(v) BF.AutoMaterial=v end})
BossTab:CreateDropdown({Name="Material",
    Options={"Leather","Scrap Metal","Magma Ore","Fish Tail","Angel Wings","Ectoplasm",
             "Bones","Conjured Cocoa","Vampire Fang","Demonic Wisp","Dragon Scale","Gunpowder","Mini Tusk"},
    CurrentOption={BF.SelectedMaterial}, Flag="Mat", Callback=function(v) BF.SelectedMaterial=unwrapDropdown(v) end})

-- Auto Buy
BuyTab:CreateToggle({Name="Enable Auto Buy Loop", CurrentValue=BF.AutoBuy, Flag="ABuy",
    Callback=function(v) BF.AutoBuy=v end})
BuyTab:CreateToggle({Name="Auto Buy Buso (Aura)", CurrentValue=BF.AutoBuyBuso, Flag="ABBuso",
    Callback=function(v) BF.AutoBuyBuso=v end})
BuyTab:CreateToggle({Name="Auto Buy Ken (Instinct)", CurrentValue=BF.AutoBuyKen, Flag="ABKen",
    Callback=function(v) BF.AutoBuyKen=v end})
BuyTab:CreateToggle({Name="Auto Buy Geppo (Sky Jump)", CurrentValue=BF.AutoBuyGeppo, Flag="ABGeppo",
    Callback=function(v) BF.AutoBuyGeppo=v end})
BuyTab:CreateToggle({Name="Auto Buy Soru (Flash Step)", CurrentValue=BF.AutoBuySoru, Flag="ABSoru",
    Callback=function(v) BF.AutoBuySoru=v end})
BuyTab:CreateToggle({Name="Auto Random Fruit (Cousin)", CurrentValue=BF.AutoRandomFruit, Flag="ABRF",
    Callback=function(v) BF.AutoRandomFruit=v end})
BuyTab:CreateButton({Name="Roll Random Fruit Now (Any Distance)", Callback=function()
    rollRandomFruitRemote(true)
end})
BuyTab:CreateToggle({Name="Auto Random Bone (Death King)", CurrentValue=BF.AutoRandomBone, Flag="ABBone",
    Callback=function(v) BF.AutoRandomBone=v end})
BuyTab:CreateToggle({Name="Auto Legendary Sword Dealer", CurrentValue=BF.AutoLegendarySword, Flag="ABLS",
    Callback=function(v) BF.AutoLegendarySword=v end})
BuyTab:CreateToggle({Name="Auto Haki Color Dealer", CurrentValue=BF.AutoHakiColor, Flag="ABHC",
    Callback=function(v) BF.AutoHakiColor=v end})
BuyTab:CreateToggle({Name="Auto Buy Target Fruit Stock", CurrentValue=BF.AutoBuyFruitStock, Flag="ABFS",
    Callback=function(v) BF.AutoBuyFruitStock=v end})
BuyTab:CreateDropdown({Name="Target Stock Fruit",
    Options={"Rocket-Rocket","Spin-Spin","Blade-Blade","Bomb-Bomb","Smoke-Smoke","Spike-Spike","Flame-Flame",
             "Ice-Ice","Sand-Sand","Dark-Dark","Light-Light","Magma-Magma","Quake-Quake","Buddha-Buddha",
             "Love-Love","Spider-Spider","Sound-Sound","Phoenix-Phoenix","Portal-Portal","Rumble-Rumble",
             "Pain-Pain","Blizzard-Blizzard","Gravity-Gravity","Mammoth-Mammoth","T-Rex-T-Rex",
             "Dough-Dough","Shadow-Shadow","Venom-Venom","Control-Control","Spirit-Spirit","Dragon-Dragon",
             "Leopard-Leopard","Kitsune-Kitsune","Gas-Gas","Yeti-Yeti","Creation-Creation","Eagle-Eagle"},
    CurrentOption={BF.TargetFruit}, Flag="TFruit", Callback=function(v) BF.TargetFruit=unwrapDropdown(v) end})
BuyTab:CreateSection("Fighting Styles & Race")
BuyTab:CreateDropdown({Name="Fighting Style",
    Options={"BlackLeg","Electro","FishmanKarate","DragonClaw","Superhuman","DeathStep",
             "SharkmanKarate","ElectricClaw","DragonTalon","Godhuman","SanguineArt"},
    CurrentOption={BF.SelectedStyle}, Flag="FStyle", Callback=function(v) BF.SelectedStyle=unwrapDropdown(v) end})
BuyTab:CreateButton({Name="Buy Selected Fighting Style", Callback=function()
    local map = {
        BlackLeg="BuyBlackLeg", Electro="BuyElectro", FishmanKarate="BuyFishmanKarate",
        DragonClaw="BuyDragonClaw", Superhuman="BuySuperhuman", DeathStep="BuyDeathStep",
        SharkmanKarate="BuySharkmanKarate", ElectricClaw="BuyElectricClaw",
        DragonTalon="BuyDragonTalon", Godhuman="BuyGodhuman", SanguineArt="BuySanguineArt"
    }
    local cmd = map[BF.SelectedStyle]
    if cmd then pcall(function() CommF:InvokeServer(cmd) end) end
end})
BuyTab:CreateButton({Name="Reroll Race (Fragments)", Confirm=true, Callback=function()
    pcall(function() CommF:InvokeServer("BlackbeardReward", "Reroll", "2") end)
end})

-- Combat
CombatTab:CreateToggle({Name="Aimbot", CurrentValue=BF.Aimbot, Flag="Aim",
    Callback=function(v) BF.Aimbot=v; updateFOVCircle() end})
CombatTab:CreateToggle({Name="Silent Aim (mousemoverel)", CurrentValue=BF.SilentAim, Flag="Sil",
    Callback=function(v) BF.SilentAim=v end})
CombatTab:CreateSlider({Name="FOV", Range={50,600}, Increment=5, CurrentValue=BF.AimbotFOV, Flag="FOV",
    Callback=function(v) BF.AimbotFOV=v; updateFOVCircle() end})
CombatTab:CreateSlider({Name="Smooth", Range={0.05,0.5}, Increment=0.01, CurrentValue=BF.AimbotSmooth, Flag="Sm",
    Callback=function(v) BF.AimbotSmooth=v end})
CombatTab:CreateToggle({Name="Auto Buso", CurrentValue=BF.AutoHaki, Flag="Hak",
    Callback=function(v) BF.AutoHaki=v end})
CombatTab:CreateToggle({Name="Auto Ken", CurrentValue=BF.AutoKen, Flag="Ken",
    Callback=function(v) BF.AutoKen=v end})
CombatTab:CreateToggle({Name="Observation Dodge", CurrentValue=BF.ObservationDodge, Flag="OD",
    Callback=function(v) BF.ObservationDodge=v end})
CombatTab:CreateToggle({Name="Auto Skill (Z/X/C/V)", CurrentValue=BF.AutoSkill, Flag="ASkill",
    Callback=function(v) BF.AutoSkill=v end})
CombatTab:CreateSlider({Name="Skill Delay", Range={0.08,0.8}, Increment=0.02, CurrentValue=BF.AutoSkillDelay, Flag="SD",
    Callback=function(v) BF.AutoSkillDelay=v end})
CombatTab:CreateToggle({Name="Auto Kill Aura", CurrentValue=BF.AutoKillAura, Flag="AKA",
    Callback=function(v) BF.AutoKillAura=v end})
CombatTab:CreateSlider({Name="Kill Aura Radius", Range={5,60}, Increment=1, CurrentValue=BF.KillAuraRadius, Flag="KAR",
    Callback=function(v) BF.KillAuraRadius=v end})
CombatTab:CreateSection("PvP & Ken")
CombatTab:CreateToggle({Name="Auto Bounty Hunt", CurrentValue=BF.AutoBounty, Flag="ABounty",
    Callback=function(v) BF.AutoBounty=v end})
CombatTab:CreateSlider({Name="Bounty Hunt Range", Range={500,5000}, Increment=100, CurrentValue=BF.BountyRange, Flag="BRng",
    Callback=function(v) BF.BountyRange=v end})
CombatTab:CreateToggle({Name="Auto Farm Ken (Observation)", CurrentValue=BF.AutoFarmKen, Flag="AFKen",
    Callback=function(v) BF.AutoFarmKen=v end})

-- Player
PlayerTab:CreateToggle({Name="Speed", CurrentValue=BF.SpeedEnabled, Flag="Sp",
    Callback=function(v) BF.SpeedEnabled=v; applySpeed() end})
PlayerTab:CreateSlider({Name="WalkSpeed", Range={16,350}, Increment=1, CurrentValue=BF.WalkSpeed, Flag="WS",
    Callback=function(v) BF.WalkSpeed=v; applySpeed() end})
PlayerTab:CreateToggle({Name="Speed Bypass (Fake 16)", CurrentValue=BF.SpeedBypass, Flag="SBP",
    Callback=function(v) BF.SpeedBypass=v end})
PlayerTab:CreateSlider({Name="JumpPower", Range={50,350}, Increment=1, CurrentValue=BF.JumpPower, Flag="JP",
    Callback=function(v) BF.JumpPower=v; applySpeed() end})
PlayerTab:CreateToggle({Name="Infinity Jump", CurrentValue=BF.InfJump, Flag="IJ",
    Callback=function(v) BF.InfJump=v; setupInfJump() end})
PlayerTab:CreateToggle({Name="Noclip", CurrentValue=BF.Noclip, Flag="NC",
    Callback=function(v) BF.Noclip=v end})
PlayerTab:CreateToggle({Name="Walk on Water", CurrentValue=BF.WalkOnWater, Flag="WOW",
    Callback=function(v) BF.WalkOnWater=v; applyWalkOnWater() end})
PlayerTab:CreateToggle({Name="Anti-Kick", CurrentValue=BF.AntiKick, Flag="AK",
    Callback=function(v) BF.AntiKick=v end})
PlayerTab:CreateToggle({Name="Anti-BreakJoints", CurrentValue=BF.AntiBreak, Flag="ABJ",
    Callback=function(v) BF.AntiBreak=v end})

-- Teleport (Speed Control + Sea Travel + Player TP + Islands)
TPTab:CreateSection("Teleport Settings")
TPTab:CreateSlider({Name="Teleport / Tween Speed", Range={50,400}, Increment=5, CurrentValue=BF.TweenSpeed, Flag="TPSpd",
    Callback=function(v) BF.TweenSpeed=v end})
TPTab:CreateSlider({Name="Island Fly Speed", Range={50,500}, Increment=5, CurrentValue=BF.IslandFlySpeed, Flag="IslSpd",
    Callback=function(v) BF.IslandFlySpeed=v end})
TPTab:CreateToggle({Name="Use Sea 3 Portals (Fast TP)", CurrentValue=BF.PortalTP, Flag="PTP",
    Callback=function(v) BF.PortalTP=v end})
TPTab:CreateToggle({Name="Instant TP + Reset (All Islands)", CurrentValue=BF.InstantTPReset, Flag="ITPR",
    Callback=function(v) BF.InstantTPReset=v end})
TPTab:CreateButton({Name="Stop Teleport", Callback=stopTween})

TPTab:CreateSection("Sea Travel")
TPTab:CreateButton({Name="Travel to First Sea", Confirm=true, Callback=function() pcall(function() CommF:InvokeServer("TravelMain") end) end})
TPTab:CreateButton({Name="Travel to Second Sea", Confirm=true, Callback=function() pcall(function() CommF:InvokeServer("TravelDressrosa") end) end})
TPTab:CreateButton({Name="Travel to Third Sea", Confirm=true, Callback=function() pcall(function() CommF:InvokeServer("TravelZou") end) end})
TPTab:CreateButton({Name="Submerged Island (Tiki NPC / Dive)", Callback=function() task.spawn(travelToSubmergedIsland) end})
TPTab:CreateButton({Name="Instant TP (Reset) -> Submerged Island", Callback=function() task.spawn(function() instantTPReset(getSubmergedCF()) end) end})

TPTab:CreateSection("Teleport to Player")
local selectedTPPlayer = ""
local function getPlayerNames()
    local t = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then table.insert(t, plr.Name) end
    end
    if #t == 0 then table.insert(t, "None") end
    return t
end
local tpDrop = TPTab:CreateDropdown({
    Name="Select Player", Options=getPlayerNames(), CurrentOption={getPlayerNames()[1]},
    Flag="TPPlr", Callback=function(v) selectedTPPlayer=unwrapDropdown(v) end
})
TPTab:CreateButton({Name="Teleport to Selected Player", Callback=function() tpToPlayerName(selectedTPPlayer) end})
TPTab:CreateButton({Name="Spectate Selected Player", Callback=function()
    local target = Players:FindFirstChild(selectedTPPlayer)
    local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
    if hum and workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = hum end
end})
TPTab:CreateButton({Name="Stop Spectate", Callback=function()
    local hum = getHum()
    if hum and workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = hum end
end})
TPTab:CreateButton({Name="Refresh Player List", Callback=function()
    pcall(function() tpDrop:Refresh(getPlayerNames(), true) end)
end})

TPTab:CreateSection("Islands")
local islandNames = {}
for name in pairs(Islands) do table.insert(islandNames, name) end
table.sort(islandNames)
for _, name in ipairs(islandNames) do
    TPTab:CreateButton({Name=name, Callback=function()
        task.spawn(function()
            if BF.InstantTPReset then
                instantTPReset(Islands[name])
            else
                tweenTo(Islands[name], BF.IslandFlySpeed, true)
            end
        end)
    end})
end

-- ESP
ESPTab:CreateToggle({Name="ESP Master", CurrentValue=BF.ESP, Flag="ESP",
    Callback=function(v) BF.ESP=v end})
ESPTab:CreateToggle({Name="ESP Player", CurrentValue=BF.ESP_Player, Flag="EP",
    Callback=function(v) BF.ESP_Player=v end})
ESPTab:CreateToggle({Name="ESP Mob", CurrentValue=BF.ESP_Mob, Flag="EM",
    Callback=function(v) BF.ESP_Mob=v end})
ESPTab:CreateToggle({Name="ESP Boss", CurrentValue=BF.ESP_Boss, Flag="EB",
    Callback=function(v) BF.ESP_Boss=v end})
ESPTab:CreateToggle({Name="ESP Fruit", CurrentValue=BF.ESP_Fruit, Flag="EF",
    Callback=function(v) BF.ESP_Fruit=v end})
ESPTab:CreateToggle({Name="ESP Chest", CurrentValue=BF.ESP_Chest, Flag="EC",
    Callback=function(v) BF.ESP_Chest=v end})
ESPTab:CreateToggle({Name="ESP Line", CurrentValue=BF.ESPLine, Flag="EL",
    Callback=function(v) BF.ESPLine=v end})
ESPTab:CreateToggle({Name="ESP Box", CurrentValue=BF.ESPBox, Flag="EBox",
    Callback=function(v) BF.ESPBox=v end})
ESPTab:CreateToggle({Name="ESP Highlight", CurrentValue=BF.ESPHighlight, Flag="EHL",
    Callback=function(v) BF.ESPHighlight=v end})
ESPTab:CreateSlider({Name="ESP Max Dist", Range={100,5000}, Increment=50, CurrentValue=BF.ESPMaxDist, Flag="EMD",
    Callback=function(v) BF.ESPMaxDist=v end})

-- Raid / Trial
RaidTab:CreateDropdown({Name="Raid Chip",
    Options={"Flame","Ice","Quake","Light","Dark","Spider","Rumble","Magma","Buddha","Sand","Phoenix","Dough"},
    CurrentOption={BF.SelectedChip}, Flag="RChip", Callback=function(v) BF.SelectedChip=unwrapDropdown(v) end})
RaidTab:CreateToggle({Name="Auto Buy Raid Chip", CurrentValue=BF.AutoBuyChip, Flag="ABChip",
    Callback=function(v) BF.AutoBuyChip=v end})
RaidTab:CreateToggle({Name="Auto Trade Cheap Fruit for Chip", CurrentValue=BF.AutoTradeFruitChip, Flag="ATFChip",
    Callback=function(v) BF.AutoTradeFruitChip=v end})
RaidTab:CreateToggle({Name="Auto Raid", CurrentValue=BF.AutoRaid, Flag="AR",
    Callback=function(v) BF.AutoRaid=v end})
RaidTab:CreateToggle({Name="Auto Raid Kill", CurrentValue=BF.AutoRaidKill, Flag="ARK",
    Callback=function(v) BF.AutoRaidKill=v end})
RaidTab:CreateToggle({Name="Auto Next Raid Island", CurrentValue=BF.AutoNextRaidIsland, Flag="ANRI",
    Callback=function(v) BF.AutoNextRaidIsland=v end})
RaidTab:CreateToggle({Name="Auto Trial", CurrentValue=BF.AutoTrial, Flag="AT",
    Callback=function(v) BF.AutoTrial=v end})
RaidTab:CreateToggle({Name="Auto Train V4 (Auto Transform Y)", CurrentValue=BF.AutoTrainV4, Flag="ATV4",
    Callback=function(v) BF.AutoTrainV4=v end})
RaidTab:CreateToggle({Name="Auto Pull Lever (Temple)", CurrentValue=BF.AutoPullLever, Flag="APL",
    Callback=function(v) BF.AutoPullLever=v end})
RaidTab:CreateToggle({Name="Auto Law Raid (Order Boss)", CurrentValue=BF.AutoLawRaid, Flag="ALaw",
    Callback=function(v) BF.AutoLawRaid=v end})

-- Sea Events & Special Quests
SeaTab:CreateSection("Sea 3 Events")
SeaTab:CreateToggle({Name="Auto Sail Boat (Danger Zone)", CurrentValue=BF.AutoSailBoat, Flag="ASBoat",
    Callback=function(v) BF.AutoSailBoat=v end})
SeaTab:CreateToggle({Name="Boat Fly (Avoid Rocks)", CurrentValue=BF.BoatFly, Flag="BFly",
    Callback=function(v) BF.BoatFly=v end})
SeaTab:CreateToggle({Name="Auto Sea Events (Terror/Shark/Ghost)", CurrentValue=BF.AutoSeaEvents, Flag="ASEvt",
    Callback=function(v) BF.AutoSeaEvents=v end})
SeaTab:CreateToggle({Name="Auto Mirage & Blue Gear", CurrentValue=BF.AutoMirage, Flag="AMir",
    Callback=function(v) BF.AutoMirage=v end})
SeaTab:CreateToggle({Name="Auto Kitsune Island", CurrentValue=BF.AutoKitsune, Flag="AKit",
    Callback=function(v) BF.AutoKitsune=v end})
SeaTab:CreateToggle({Name="Auto Prehistoric Island", CurrentValue=BF.AutoPrehistoric, Flag="APre",
    Callback=function(v) BF.AutoPrehistoric=v end})
SeaTab:CreateToggle({Name="Auto Leviathan", CurrentValue=BF.AutoLeviathan, Flag="ALev",
    Callback=function(v) BF.AutoLeviathan=v end})
SeaTab:CreateSection("Special Bosses & Puzzles")
SeaTab:CreateToggle({Name="Auto Cake Prince / Dough King", CurrentValue=BF.AutoCakePrince, Flag="ACP",
    Callback=function(v) BF.AutoCakePrince=v end})
SeaTab:CreateToggle({Name="Auto Rip Indra", CurrentValue=BF.AutoRipIndra, Flag="ARI",
    Callback=function(v) BF.AutoRipIndra=v end})
SeaTab:CreateToggle({Name="Auto Elite Hunter", CurrentValue=BF.AutoEliteHunter, Flag="AEH",
    Callback=function(v) BF.AutoEliteHunter=v end})
SeaTab:CreateToggle({Name="Auto Saber Quest", CurrentValue=BF.AutoSaber, Flag="ASab",
    Callback=function(v) BF.AutoSaber=v end})
SeaTab:CreateToggle({Name="Auto Tushita Torches", CurrentValue=BF.AutoTushita, Flag="ATush",
    Callback=function(v) BF.AutoTushita=v end})
SeaTab:CreateToggle({Name="Auto Soul Guitar Puzzle", CurrentValue=BF.AutoSoulGuitar, Flag="ASG",
    Callback=function(v) BF.AutoSoulGuitar=v end})
SeaTab:CreateToggle({Name="Auto CDK Progress", CurrentValue=BF.AutoCDK, Flag="ACDK",
    Callback=function(v) BF.AutoCDK=v end})
SeaTab:CreateToggle({Name="Auto Dojo Trainer / Belts", CurrentValue=BF.AutoDojo, Flag="ADojo",
    Callback=function(v) BF.AutoDojo=v end})
SeaTab:CreateSection("Lv 2800 -> 3000 (First Sea Secrets)")
SeaTab:CreateParagraph({
    Title = "Huong dan len Lv 2800 -> 3000",
    Content = "Quai thuong dung tang EXP o Lv 2800. Quay ve First Sea giai 40 Island Secrets (+5 Secret Levels/Secret) de dat max Lv 3000."
})
SeaTab:CreateButton({Name="Travel to First Sea (Bien 1)", Confirm=true, Callback=function()
    pcall(function() CommF:InvokeServer("TravelMain") end)
end})
SeaTab:CreateToggle({Name="Auto Farm Secrets (A -> Z Bay 13 Dao)", CurrentValue=BF.AutoSecretAZ, Flag="ASAZ",
    Callback=function(v) BF.AutoSecretAZ=v; if not v then stopTween() end end})
SeaTab:CreateToggle({Name="Auto Interact Nearby Secrets (Sea 1)", CurrentValue=BF.AutoIslandSecrets, Flag="AISec",
    Callback=function(v) BF.AutoIslandSecrets=v end})
SeaTab:CreateDropdown({Name="Bay nhanh toi Dao Secret (Sea 1)", Options=FirstSeaSecretRoute, CurrentOption={"Middle Town"}, Flag="TPSSec",
    Callback=function(v)
        local isl = unwrapDropdown(v)
        local cf = Islands[isl]
        if cf then task.spawn(function() tweenTo(cf, BF.IslandFlySpeed, true) end) end
    end})
SeaTab:CreateButton({Name="Auto Tour 13 First Sea Islands (Scan)", Callback=function()
    if not Sea1 then
        Rayfield:Notify({Title="Island Secrets", Content="Ban can o First Sea (Bien 1) truoc!", Duration=4})
        return
    end
    BF.AutoIslandSecrets = true
    task.spawn(function()
        for _, islName in ipairs(FirstSeaSecretRoute) do
            if not BF.AutoIslandSecrets then break end
            local cf = Islands[islName]
            if cf then
                Rayfield:Notify({Title="Secrets Tour", Content="Bay toi: " .. islName, Duration=2})
                tweenTo(cf, BF.IslandFlySpeed, true)
                local hrp = getHRP()
                if hrp then
                    local count = triggerNearbySecretInteractions(hrp, 250)
                    if count > 0 then
                        Rayfield:Notify({Title="Secrets Tour", Content="Da kich hoat " .. count .. " object tai " .. islName, Duration=2})
                    end
                end
                task.wait(0.8)
            end
        end
        Rayfield:Notify({Title="Secrets Tour", Content="Hoan thanh tour 13 dao First Sea!", Duration=4})
    end)
end})

-- Fruit / Server
FruitTab:CreateToggle({Name="Fruit Sniper", CurrentValue=BF.AdvancedFruitSniper, Flag="AFS",
    Callback=function(v) BF.AdvancedFruitSniper=v end})
FruitTab:CreateToggle({Name="Fruit Notifier", CurrentValue=BF.FruitNotifier, Flag="FN",
    Callback=function(v) BF.FruitNotifier=v end})
FruitTab:CreateToggle({Name="Auto Store Fruit", CurrentValue=BF.AutoStoreFruit, Flag="SF",
    Callback=function(v) BF.AutoStoreFruit=v end})
FruitTab:CreateToggle({Name="Auto Store Inventory", CurrentValue=BF.AutoStoreInventory, Flag="ASI",
    Callback=function(v) BF.AutoStoreInventory=v end})
FruitTab:CreateButton({Name="Store All Fruit Now", Callback=storeAllFruit})
FruitTab:CreateButton({Name="Roll Random Fruit (Any Distance)", Callback=function()
    rollRandomFruitRemote(true)
end})
FruitTab:CreateToggle({Name="Fruit Hop (No Fruit)", CurrentValue=BF.FruitServerHop, Flag="FSH",
    Callback=function(v) BF.FruitServerHop=v end})
FruitTab:CreateButton({Name="Hop Best Server (Smooth + Low)", Confirm=true, Callback=function() serverHop("best") end})
FruitTab:CreateButton({Name="Hop Low-Player Server", Confirm=true, Callback=function() serverHop(true) end})
FruitTab:CreateButton({Name="Hop Random Server", Confirm=true, Callback=function() serverHop(false) end})
FruitTab:CreateButton({Name="Rejoin Server", Confirm=true, Callback=function()
    TeleportService:TeleportToPlaceInstance(PlaceId, game.JobId, player)
end})
FruitTab:CreateSection("JobId (Join Server by ID)")
local targetJobId = ""
FruitTab:CreateInput({Name="Server JobId", PlaceholderText="Dan JobId vao day...",
    RemoveTextAfterFocusLost=false, Callback=function(t) targetJobId = tostring(t or ""):gsub("%s+", "") end})
FruitTab:CreateButton({Name="Join JobId", Confirm=true, Callback=function()
    if targetJobId ~= "" then
        TeleportService:TeleportToPlaceInstance(PlaceId, targetJobId, player)
    else
        Rayfield:Notify({Title="Server Hop", Content="Chua nhap JobId!", Duration=3})
    end
end})
FruitTab:CreateButton({Name="Copy Current JobId", Callback=function()
    if setclipboard then
        setclipboard(tostring(game.JobId))
        Rayfield:Notify({Title="JobId", Content="Da copy JobId hien tai!", Duration=2})
    else
        Rayfield:Notify({Title="JobId", Content=tostring(game.JobId), Duration=5})
    end
end})
FruitTab:CreateSlider({Name="Sniper Range", Range={500,5000}, Increment=50, CurrentValue=BF.SniperRange, Flag="SR",
    Callback=function(v) BF.SniperRange=v end})

local function applyWhiteScreen()
    pcall(function()
        RunService:Set3dRenderingEnabled(not BF.WhiteScreen)
    end)
end

local function ultraFPSBoost()
    local prev = BF.SuperLagFix
    BF.SuperLagFix = true
    superLagFix()
    BF.SuperLagFix = prev
    pcall(function()
        local map = workspace:FindFirstChild("Map")
        if map then
            for _, v in ipairs(map:GetDescendants()) do
                if v:IsA("BasePart") and not v.CanCollide then
                    v.Transparency = 1
                elseif v:IsA("MeshPart") then
                    v.TextureID = ""
                end
            end
        end
    end)
    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then terrain:Clear() end
    end)
    pcall(function()
        Rayfield:Notify({Title="Ultra FPS Boost", Content="Da xoa hieu ung, texture, sky & terrain!", Duration=3})
    end)
end

-- Auto Rejoin on disconnect prompt
pcall(function()
    local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
    if overlay then
        overlay.ChildAdded:Connect(function(child)
            if BF.AutoRejoin and child.Name == "ErrorPrompt" then
                queueScriptOnTeleport()
                task.wait(1.5)
                TeleportService:TeleportToPlaceInstance(PlaceId, game.JobId, player)
            end
        end)
    end
end)

-- Misc
StatusPara = MiscTab:CreateParagraph({Title = "Player Status", Content = "Loading..."})
MiscTab:CreateToggle({Name="Auto Stats", CurrentValue=BF.AutoStats, Flag="AS",
    Callback=function(v) BF.AutoStats=v end})
MiscTab:CreateDropdown({Name="Stat", Options={"Melee","Defense","Sword","Gun","Demon Fruit"},
    CurrentOption={BF.StatPriority}, Flag="ST", Callback=function(v) BF.StatPriority=unwrapDropdown(v) end})
MiscTab:CreateButton({Name="Redeem All Codes", Callback=function()
    local redeem = Remotes:FindFirstChild("Redeem")
    if not redeem then return end
    task.spawn(function()
        for _, code in ipairs(PromoCodes) do
            pcall(function() redeem:InvokeServer(code) end)
            task.wait(0.15)
        end
        pcall(function() Rayfield:Notify({Title="Codes", Content="Finished redeeming codes!", Duration=4}) end)
    end)
end})
MiscTab:CreateToggle({Name="Super Lag Fix", CurrentValue=BF.SuperLagFix, Flag="LF",
    Callback=function(v) BF.SuperLagFix=v; if v then superLagFix() end end})
MiscTab:CreateButton({Name="Ultra FPS Boost (Clear Textures)", Callback=ultraFPSBoost})
MiscTab:CreateToggle({Name="White Screen (AFK 0% GPU)", CurrentValue=BF.WhiteScreen, Flag="WScr",
    Callback=function(v) BF.WhiteScreen=v; applyWhiteScreen() end})
MiscTab:CreateToggle({Name="Auto Rejoin on Disconnect", CurrentValue=BF.AutoRejoin, Flag="ARJ",
    Callback=function(v) BF.AutoRejoin=v end})
MiscTab:CreateToggle({Name="Auto Execute After Hop (queue_on_teleport)", CurrentValue=BF.AutoExecOnHop, Flag="AEHop",
    Callback=function(v) BF.AutoExecOnHop=v end})
local function checkIsAdmin(plr)
    if not plr or plr == player then return false end
    if plr.UserId == game.CreatorId then return true end
    local ok1, r1 = pcall(function() return plr:GetRankInGroup(2830050) end)
    if ok1 and type(r1) == "number" and r1 >= 2 then return true end
    if game.CreatorType == Enum.CreatorType.Group then
        local ok2, r2 = pcall(function() return plr:GetRankInGroup(game.CreatorId) end)
        if ok2 and type(r2) == "number" and r2 >= 2 then return true end
    end
    return false
end

local lastAdminHop = 0
local function handleAdminCheck(plr)
    if not BF.AntiAdmin or not plr or plr == player then return end
    if tick() - lastAdminHop < 10 then return end
    task.spawn(function()
        if BF.AntiAdmin and checkIsAdmin(plr) then
            lastAdminHop = tick()
            pcall(function()
                Rayfield:Notify({Title="Anti-Admin", Content="Phat hien " .. plr.Name .. " -> Doi server!", Duration=4})
            end)
            if BF.AutoWebhook then
                sendWebhook("Admin Detected!", "Detected **" .. plr.Name .. "** in " .. CurrentSeaName .. " — hopping server.")
            end
            task.wait(0.5)
            serverHop(false)
        end
    end)
end

Players.PlayerAdded:Connect(handleAdminCheck)
MiscTab:CreateToggle({Name="Anti-Admin (Auto Hop Server)", CurrentValue=BF.AntiAdmin, Flag="AAdm",
    Callback=function(v)
        BF.AntiAdmin = v
        if v then
            for _, plr in ipairs(Players:GetPlayers()) do
                handleAdminCheck(plr)
            end
        end
    end})
MiscTab:CreateSection("Discord Webhook Bot")
MiscTab:CreateParagraph({
    Title = "Huong dan tao Webhook trong 30s",
    Content = "Discord -> Edit Channel -> Integrations -> Webhooks -> New Webhook -> Copy URL -> Dan vao o duoi"
})
MiscTab:CreateInput({Name="Discord Webhook URL", Default=BF.WebhookURL, PlaceholderText="https://discord.com/api/webhooks/...",
    RemoveTextAfterFocusLost=false, Callback=function(t)
        BF.WebhookURL = t
        if BF.AutoSaveConfig then saveConfig() end
    end})
MiscTab:CreateToggle({Name="Auto Webhook Notify", CurrentValue=BF.AutoWebhook, Flag="AWH",
    Callback=function(v) BF.AutoWebhook=v end})
MiscTab:CreateButton({Name="Test Webhook", Callback=function()
    local ok, msg = sendWebhook("lkimlam hub", "Webhook connected! (" .. CurrentSeaName .. ")")
    Rayfield:Notify({
        Title = ok and "Webhook OK" or "Webhook Loi",
        Content = ok and "Da gui tin nhan thu toi Discord!" or tostring(msg),
        Duration = 4
    })
end})
MiscTab:CreateToggle({Name="Fullbright", CurrentValue=BF.Fullbright, Flag="FB",
    Callback=function(v) BF.Fullbright=v; applyFullbright() end})
MiscTab:CreateToggle({Name="Anti-Cheat Soft", CurrentValue=BF.AntiCheatSoft, Flag="ACSoft",
    Callback=function(v) BF.AntiCheatSoft=v; antiCheatSoft() end})
MiscTab:CreateToggle({Name="Anti AFK", CurrentValue=BF.AntiAFK, Flag="AA",
    Callback=function(v) BF.AntiAFK=v end})
MiscTab:CreateToggle({Name="Show FOV Circle", CurrentValue=BF.ShowFOV, Flag="SFC",
    Callback=function(v) BF.ShowFOV=v; updateFOVCircle() end})
MiscTab:CreateToggle({Name="Auto Race V4", CurrentValue=BF.AutoRace, Flag="AR4",
    Callback=function(v) BF.AutoRace=v end})
MiscTab:CreateToggle({Name="Auto Awaken", CurrentValue=BF.AutoAwaken, Flag="AAW",
    Callback=function(v) BF.AutoAwaken=v end})
MiscTab:CreateToggle({Name="Auto Save Config", CurrentValue=BF.AutoSaveConfig, Flag="ASCfg",
    Callback=function(v) BF.AutoSaveConfig=v end})
MiscTab:CreateButton({Name="Save Config Now", Callback=function()
    saveConfig()
    Rayfield:Notify({Title="lkimlam hub", Content="Saved config!", Duration=2})
end})
MiscTab:CreateButton({Name="Reset Config to Default", Confirm=true, Callback=function()
    for k, v in pairs(defaults) do BF[k] = v end
    saveConfig()
    Rayfield:Notify({Title="lkimlam hub", Content="Config reset! Re-execute script to refresh UI.", Duration=4})
end})
MiscTab:CreateSection("Server Hop")
MiscTab:CreateButton({Name="Hop Best Server (Smooth + Low)", Confirm=true, Callback=function() serverHop("best", true) end})
MiscTab:CreateButton({Name="Hop Low-Player Server", Confirm=true, Callback=function() serverHop(true, true) end})
MiscTab:CreateButton({Name="Hop Random Server", Confirm=true, Callback=function() serverHop(false, true) end})
MiscTab:CreateButton({Name="Rejoin Server", Confirm=true, Callback=function()
    TeleportService:TeleportToPlaceInstance(PlaceId, game.JobId, player)
end})
MiscTab:CreateButton({Name="Stop Server Hop", Callback=function()
    HopState.active = false
    HopState.list = {}
    Rayfield:Notify({Title="Server Hop", Content="Da dung Hop Server!", Duration=2})
end})
end

-- =====================================================================
-- EYE BUTTON + 3-FINGER + K KEYBIND
-- =====================================================================
do
local eyeGui = Instance.new("ScreenGui")
eyeGui.Name = "BF_EYE"
eyeGui.ResetOnSpawn = false
eyeGui.IgnoreGuiInset = true
eyeGui.DisplayOrder = 2147483640
eyeGui.Parent = GuiParent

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
    for _, container in ipairs({GuiParent, CoreGui}) do
        local hubGui = container:FindFirstChild("lkimlam_hub")
        if hubGui and hubGui:IsA("ScreenGui") then
            hubGui.Enabled = not hubGui.Enabled
            return
        end
    end
end

local eyeDrag, eyeMoved, eyeStart, eyePos = false, false, nil, nil
eyeBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        eyeDrag = true; eyeMoved = false; eyeStart = i.Position; eyePos = eyeBtn.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then eyeDrag = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(i)
    if eyeDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - eyeStart
        if d.Magnitude > 6 then
            eyeMoved = true
            eyeBtn.Position = UDim2.new(eyePos.X.Scale, eyePos.X.Offset + d.X, eyePos.Y.Scale, eyePos.Y.Offset + d.Y)
        end
    end
end)
eyeBtn.MouseButton1Click:Connect(function()
    if not eyeMoved then toggleMenuVisibility() end
end)

local activeTouches, threeLock = {}, false
local function countTouches() local c = 0; for _ in pairs(activeTouches) do c = c + 1 end; return c end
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
end

-- =====================================================================
-- NON-BLOCKING LOOPS (pcall protected)
-- =====================================================================
task.spawn(function()
    while true do
        pcall(function()
            local anyFarm = BF.AutoFarm or BF.AutoFarmNearest or BF.AutoFarmBone
                or BF.AutoBoss or BF.AutoSeaBeast
                or BF.AutoMaterial or BF.AutoRaid or BF.AutoTrial or BF.AutoMastery
                or BF.AutoSeaEvents or BF.AutoCakePrince or BF.AutoRipIndra
                or BF.AutoEliteHunter or BF.AutoSaber or BF.AutoBounty or BF.AutoLeviathan
            maintainHoverBV(anyFarm)
            if not anyFarm then
                ActiveBringCF = nil
                ActiveBringName = nil
            end

            if BF.AutoFarm and BF.FarmMode == "Level" then stepFarmLevel() end
            if BF.AutoFarmNearest then stepFarmNearest() end
            if BF.AutoFarmBone then stepFarmBone() end
            if BF.AutoBoss then stepFarmBoss() end
            if BF.AutoSeaBeast then stepFarmSeaBeast() end
            if BF.AutoMaterial then stepFarmMaterial() end
            if BF.AutoRaid then stepAutoRaid() end
            if BF.AutoLawRaid then
                pcall(function()
                    CommF:InvokeServer("BlackbeardReward", "Microchip", "2")
                    CommF:InvokeServer("RaidingRoom", "Start")
                end)
                local enemies = workspace:FindFirstChild("Enemies")
                local hrp = getHRP()
                if enemies and hrp then
                    local order = enemies:FindFirstChild("Order")
                    local hum = order and order:FindFirstChildOfClass("Humanoid")
                    local mhrp = order and order:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and mhrp then
                        equipWeapon(); enableHaki()
                        moveToTarget(hrp, hoverAboveCF(mhrp))
                        fastAttack(); autoSkill()
                    end
                end
            end
            if BF.AutoTrial then stepAutoTrial() end
            if BF.AutoMastery then stepFarmMastery() end
            if BF.AutoChest then
                stepAutoChest()
                if BF.AutoChestHop and #chestCache == 0 then serverHop(true) end
            end
            if BF.AutoRace then stepAutoRace() end
            if BF.AutoAwaken then stepAutoAwaken() end
            if BF.AutoSailBoat or BF.AutoSeaEvents or BF.AutoMirage or BF.AutoKitsune or BF.AutoPrehistoric or BF.AutoLeviathan then
                stepSeaEvents()
            end
            if BF.AutoCakePrince or BF.AutoRipIndra or BF.AutoEliteHunter or BF.AutoSaber
                or BF.AutoTushita or BF.AutoSoulGuitar or BF.AutoCDK or BF.AutoDojo
                or BF.AutoPullLever or BF.AutoTrainV4 then
                stepSpecialQuests()
            end
            if BF.AutoBounty then stepAutoBounty() end
            if BF.AutoFarmKen then stepAutoFarmKen() end
            if BF.AutoIslandSecrets or BF.AutoSecretAZ then stepAutoIslandSecrets() end
            autoKillAura()
        end)
        task.wait(math.max(BF.AttackDelay or 0.03, 0.02))
    end
end)

-- Dedicated Fast Attack loop (independent of tween/quest yields)
task.spawn(function()
    while true do
        if BF.FastAttack and (BF.AutoFarm or BF.AutoFarmNearest or BF.AutoFarmBone
            or BF.AutoBoss or BF.AutoSeaBeast or BF.AutoMaterial
            or BF.AutoRaid or BF.AutoTrial or BF.AutoMastery or BF.AutoSeaEvents
            or BF.AutoCakePrince or BF.AutoRipIndra or BF.AutoEliteHunter
            or BF.AutoSaber or BF.AutoBounty or BF.AutoLeviathan or BF.AutoKillAura) then
            pcall(fastAttack)
        end
        task.wait(math.max(BF.AttackDelay or 0.03, 0.01))
    end
end)

RunService.Stepped:Connect(function()
    pcall(noclipStep)
end)

local currentFPS = 60
do
local fpsCounter, lastFPSReset = 0, tick()
local lastBringRender = 0
local lastESPRender = 0
local wasESPOff = true
RunService.RenderStepped:Connect(function()
    fpsCounter = fpsCounter + 1
    if tick() - lastFPSReset >= 1 then
        currentFPS = fpsCounter
        fpsCounter = 0
        lastFPSReset = tick()
    end
    if BF.Aimbot then pcall(aimbotLoop) end
    if BF.ObservationDodge then pcall(observationDodge) end
    if BF.SuperBringMob and ActiveBringCF and tick() - lastBringRender >= 0.05 then
        lastBringRender = tick()
        pcall(pullMobsNow, ActiveBringCF, ActiveBringName)
    end
    if BF.ESP then
        wasESPOff = false
        if tick() - lastESPRender >= 0.05 then
            lastESPRender = tick()
            pcall(updateESP)
        end
    elseif not wasESPOff then
        wasESPOff = true
        pcall(updateESP)
    end
end)
end

task.spawn(function()
    while true do
        pcall(function()
            autoStats()
            stepAutoBuy()
            advancedFruitSniper()
            fruitNotifier()
            storeAllFruit()
            if BF.FruitServerHop then
                local found = false
                for _, v in ipairs(workspace:GetChildren()) do
                    if v:IsA("Tool") and v.Name:lower():find("fruit") then found = true; break end
                end
                if not found then serverHop(true) end
            end
            pcall(function()
                local data = player:FindFirstChild("Data")
                local lvl = data and data:FindFirstChild("Level") and data.Level.Value or 0
                local beli = data and data:FindFirstChild("Beli") and data.Beli.Value or 0
                local frags = data and data:FindFirstChild("Fragments") and data.Fragments.Value or 0
                local race = data and data:FindFirstChild("Race") and data.Race.Value or "?"
                local mirage = (workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Mirage Island")) and "YES" or "NO"
                local ping = 0
                pcall(function()
                    ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
                end)
                StatusPara:Set({
                    Title = string.format("Player Status (%s) | FPS: %d | Ping: %dms", CurrentSeaName, currentFPS, ping),
                    Content = string.format("Lv: %s | Beli: %s | Frags: %s | Race: %s | Mirage: %s",
                        tostring(lvl), tostring(beli), tostring(frags), tostring(race), mirage)
                })
            end)
            if BF.AutoSaveConfig then saveConfig() end
        end)
        task.wait(1.5)
    end
end)

player.Idled:Connect(function()
    if BF.AntiAFK and workspace.CurrentCamera then
        pcall(function()
            VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            task.wait(0.1)
            VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        end)
    end
end)

setupInfJump()
antiCheatSoft()
if BF.SuperLagFix then superLagFix() end
if BF.Fullbright then applyFullbright() end

pcall(function()
    Rayfield:Notify({
        Title = "lkimlam hub Ready",
        Content = CurrentSeaName .. " | Redz UI + Noclip Stepped + Submerged Island loaded!",
        Duration = 6
    })
end)
print("[lkimlam hub] Loaded for " .. CurrentSeaName)
