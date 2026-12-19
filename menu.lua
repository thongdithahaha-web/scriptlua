-- ================= UI NỘI BỘ v2 (thay Rayfield, không HTTP) =================
local Rayfield = (function()
    local UIS      = game:GetService("UserInputService")
    local TweenSvc = game:GetService("TweenService")
    local HttpSvc  = game:GetService("HttpService")
    local CG       = game:GetService("CoreGui")
    local LP       = game:GetService("Players").LocalPlayer

    local env = (getgenv and getgenv()) or _G
    if env._LKCUI_Cleanup then
        pcall(env._LKCUI_Cleanup)
    end

    local UI = {}
    UI.Flags = {}
    local connections = {}
    local screenGuis  = {}
    local configFile  = nil
    local theme = {
        Bg          = Color3.fromRGB(16, 16, 22),
        Top         = Color3.fromRGB(28, 20, 42),
        Bar         = Color3.fromRGB(22, 18, 30),
        Card        = Color3.fromRGB(32, 24, 46),
        CardHover   = Color3.fromRGB(46, 34, 66),
        Accent      = Color3.fromRGB(140, 70, 225),
        AccentSoft  = Color3.fromRGB(190, 130, 255),
        Text        = Color3.fromRGB(240, 240, 248),
        SubText     = Color3.fromRGB(170, 155, 195),
        Stroke      = Color3.fromRGB(110, 55, 185),
        StrokeDim   = Color3.fromRGB(62, 46, 90),
        Danger      = Color3.fromRGB(205, 58, 68),
        Success     = Color3.fromRGB(58, 175, 105),
        Warn        = Color3.fromRGB(255, 185, 95),
    }

    local function track(conn)
        table.insert(connections, conn)
        return conn
    end

    local function getRoot()
        local ok, r = pcall(function() if gethui then return gethui() end end)
        if ok and r then return r end
        local ok2, r2 = pcall(function() return CG end)
        if ok2 and r2 then return r2 end
        return LP:WaitForChild("PlayerGui")
    end

    local ROOT = getRoot()

    local function new(cls, props, parent)
        local inst = Instance.new(cls)
        if props then
            for k, v in pairs(props) do
                pcall(function() inst[k] = v end)
            end
        end
        if parent then inst.Parent = parent end
        return inst
    end

    local function corner(inst, r)
        return new("UICorner", {CornerRadius = UDim.new(0, r or 6)}, inst)
    end

    local function stroke(inst, color, thickness, transparency)
        return new("UIStroke", {
            Color = color or theme.Stroke,
            Thickness = thickness or 1,
            Transparency = transparency or 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, inst)
    end

    local function tween(inst, time, props)
        local t = TweenSvc:Create(inst, TweenInfo.new(time or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
        t:Play()
        return t
    end

    local function makeHandle(rootInst, extras)
        local h = extras or {}
        h.Instance = rootInst
        function h:Destroy()
            if rootInst and rootInst.Parent then
                pcall(function() rootInst:Destroy() end)
            end
        end
        return h
    end

    local function cleanup()
        for _, c in ipairs(connections) do
            pcall(function() c:Disconnect() end)
        end
        table.clear(connections)
        for _, g in ipairs(screenGuis) do
            pcall(function() g:Destroy() end)
        end
        table.clear(screenGuis)
        for _, name in ipairs({"LKCUI_Root", "LKCUI_Eye", "LKCUI_Notify"}) do
            local old = ROOT:FindFirstChild(name)
            if old then pcall(function() old:Destroy() end) end
        end
        if env._LKCUI_Cleanup == cleanup then
            env._LKCUI_Cleanup = nil
        end
    end
    env._LKCUI_Cleanup = cleanup

    function UI:Destroy()
        cleanup()
    end

    function UI:DestroyElement(el)
        if el and el.Destroy then
            pcall(function() el:Destroy() end)
        end
    end

    function UI:SaveConfiguration()
        if not configFile or not writefile then return false end
        local data = {}
        for k, flag in pairs(UI.Flags) do
            if type(flag) == "table" and flag.CurrentValue ~= nil then
                data[k] = flag.CurrentValue
            elseif type(flag) == "table" and flag.CurrentOption ~= nil then
                data[k] = flag.CurrentOption
            elseif type(flag) == "table" and flag.CurrentKeybind ~= nil then
                data[k] = flag.CurrentKeybind
            end
        end
        local ok, encoded = pcall(function() return HttpSvc:JSONEncode(data) end)
        if ok and encoded then
            return pcall(function() writefile(configFile, encoded) end)
        end
        return false
    end

    function UI:LoadConfiguration()
        if not configFile or not readfile or not isfile then return false end
        local okExists, exists = pcall(function() return isfile(configFile) end)
        if not okExists or not exists then return false end
        local okRead, raw = pcall(function() return readfile(configFile) end)
        if not okRead or not raw then return false end
        local okDec, data = pcall(function() return HttpSvc:JSONDecode(raw) end)
        if not okDec or type(data) ~= "table" then return false end
        for k, val in pairs(data) do
            local flag = UI.Flags[k]
            if flag and flag.Set then
                pcall(function() flag:Set(val) end)
            end
        end
        return true
    end

    local notifyGui
    local notifyList
    local function ensureNotify()
        if notifyGui and notifyGui.Parent then return notifyList end
        notifyGui = new("ScreenGui", {
            Name = "LKCUI_Notify",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 2147483647,
        }, ROOT)
        table.insert(screenGuis, notifyGui)
        notifyList = new("Frame", {
            Name = "Stack",
            Size = UDim2.new(0, 310, 1, -24),
            Position = UDim2.new(1, -326, 0, 12),
            BackgroundTransparency = 1,
        }, notifyGui)
        new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Top,
            Padding = UDim.new(0, 8),
        }, notifyList)
        return notifyList
    end

    function UI:Notify(o)
        o = o or {}
        pcall(function()
            local list = ensureNotify()
            local duration = tonumber(o.Duration) or 4
            local holder = new("Frame", {
                Size = UDim2.new(1, 0, 0, 74),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
            }, list)
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(1, 20, 0, 0),
                BackgroundColor3 = theme.Bg,
                BorderSizePixel = 0,
            }, holder)
            corner(card, 7)
            stroke(card, theme.Stroke, 1, 0.15)
            new("TextLabel", {
                Size = UDim2.new(1, -20, 0, 22),
                Position = UDim2.new(0, 10, 0, 6),
                BackgroundTransparency = 1,
                Text = tostring(o.Title or "Notify"),
                TextColor3 = theme.AccentSoft,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.SourceSansBold,
                TextSize = 14,
            }, card)
            new("TextLabel", {
                Size = UDim2.new(1, -20, 0, 36),
                Position = UDim2.new(0, 10, 0, 26),
                BackgroundTransparency = 1,
                Text = tostring(o.Content or ""),
                TextColor3 = theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                Font = Enum.Font.SourceSans,
                TextSize = 12,
            }, card)
            local barBg = new("Frame", {
                Size = UDim2.new(1, 0, 0, 3),
                Position = UDim2.new(0, 0, 1, -3),
                BackgroundColor3 = theme.Bar,
                BorderSizePixel = 0,
            }, card)
            local bar = new("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = theme.Accent,
                BorderSizePixel = 0,
            }, barBg)
            tween(card, 0.22, {Position = UDim2.new(0, 0, 0, 0)})
            tween(bar, duration, {Size = UDim2.new(0, 0, 1, 0)})
            task.delay(duration, function()
                if not card or not card.Parent then return end
                local tw = tween(card, 0.2, {Position = UDim2.new(1, 20, 0, 0)})
                tw.Completed:Connect(function()
                    pcall(function() holder:Destroy() end)
                end)
            end)
        end)
    end

    function UI:CreateWindow(o)
        o = o or {}
        local win = setmetatable({}, {__index = UI})
        win.Name = o.Name or "Menu"
        win.Tabs = {}
        win.Visible = true

        if o.ConfigurationSaving and o.ConfigurationSaving.Enabled then
            local folder = tostring(o.ConfigurationSaving.FolderName or "LKCUI")
            local file   = tostring(o.ConfigurationSaving.FileName or "config")
            configFile   = folder .. "_" .. file .. ".json"
        end

        local root = new("ScreenGui", {
            Name = "LKCUI_Root",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 2147483600,
        }, ROOT)
        table.insert(screenGuis, root)

        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local winW = math.clamp(math.floor(o.Width or 440), 300, math.max(300, vp.X - 24))
        local winH = math.clamp(math.floor(o.Height or 520), 280, math.max(280, vp.Y - 40))

        local main = new("Frame", {
            Name = "Main",
            Size = UDim2.new(0, winW, 0, winH),
            Position = UDim2.new(0.5, -math.floor(winW / 2), 0.5, -math.floor(winH / 2)),
            BackgroundColor3 = theme.Bg,
            BorderSizePixel = 0,
            Active = true,
            ClipsDescendants = true,
        }, root)
        corner(main, 9)
        stroke(main, theme.Stroke, 1.2, 0.1)

        local top = new("Frame", {
            Name = "TopBar",
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = theme.Top,
            BorderSizePixel = 0,
        }, main)
        new("TextLabel", {
            Size = UDim2.new(1, -120, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = win.Name,
            TextColor3 = theme.AccentSoft,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSansBold,
            TextSize = 15,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, top)

        local minBtn = new("TextButton", {
            Size = UDim2.new(0, 28, 0, 24),
            Position = UDim2.new(1, -68, 0, 8),
            BackgroundColor3 = Color3.fromRGB(78, 46, 132),
            BorderSizePixel = 0,
            Text = "-",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.SourceSansBold,
            TextSize = 17,
            AutoButtonColor = false,
        }, top)
        corner(minBtn, 5)

        local closeBtn = new("TextButton", {
            Size = UDim2.new(0, 28, 0, 24),
            Position = UDim2.new(1, -34, 0, 8),
            BackgroundColor3 = theme.Danger,
            BorderSizePixel = 0,
            Text = "×",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.SourceSansBold,
            TextSize = 17,
            AutoButtonColor = false,
        }, top)
        corner(closeBtn, 5)

        local tabBar = new("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            Position = UDim2.new(0, 0, 0, 40),
            BackgroundColor3 = theme.Bar,
            BorderSizePixel = 0,
        }, main)
        new("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, 1, -1),
            BackgroundColor3 = theme.StrokeDim,
            BorderSizePixel = 0,
        }, tabBar)

        local tabScroll = new("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, -1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            ScrollingDirection = Enum.ScrollingDirection.X,
        }, tabBar)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
        }, tabScroll)
        new("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, tabScroll)

        local content = new("Frame", {
            Size = UDim2.new(1, 0, 1, -74),
            Position = UDim2.new(0, 0, 0, 74),
            BackgroundTransparency = 1,
        }, main)

        -- Kéo thả thanh title bar (không leak connection)
        local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
        top.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragInput = i
                dragStart = i.Position
                startPos = main.Position
            end
        end)
        track(UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        track(UIS.InputEnded:Connect(function(i)
            if i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    dragInput = nil
                end
            end
        end))

        local function setVisible(v)
            win.Visible = v
            root.Enabled = v
        end

        local minimized = false
        minBtn.MouseButton1Click:Connect(function()
            minimized = not minimized
            tween(main, 0.18, {Size = minimized and UDim2.new(0, winW, 0, 40) or UDim2.new(0, winW, 0, winH)})
            tabBar.Visible = not minimized
            content.Visible = not minimized
            minBtn.Text = minimized and "+" or "-"
            tween(minBtn, 0.15, {BackgroundColor3 = minimized and theme.Success or Color3.fromRGB(78, 46, 132)})
        end)
        closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)

        -- Nút mắt nổi (kéo thả + tap toggle)
        local eyeGui = new("ScreenGui", {
            Name = "LKCUI_Eye",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 2147483640,
        }, ROOT)
        table.insert(screenGuis, eyeGui)

        local eye = new("TextButton", {
            Size = UDim2.new(0, 44, 0, 44),
            Position = UDim2.new(0, 16, 0.5, -22),
            BackgroundColor3 = Color3.fromRGB(24, 18, 36),
            BorderSizePixel = 0,
            Text = "👁",
            TextColor3 = theme.AccentSoft,
            Font = Enum.Font.SourceSansBold,
            TextSize = 21,
            AutoButtonColor = false,
        }, eyeGui)
        corner(eye, 22)
        stroke(eye, theme.Accent, 1.2, 0.1)

        local eyeDrag, eyeMoved, eyeStart, eyePos = false, false, nil, nil
        eye.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                eyeDrag = true
                eyeMoved = false
                eyeStart = i.Position
                eyePos = eye.Position
            end
        end)
        track(UIS.InputChanged:Connect(function(i)
            if eyeDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - eyeStart
                if d.Magnitude > 6 then eyeMoved = true end
                eye.Position = UDim2.new(eyePos.X.Scale, eyePos.X.Offset + d.X, eyePos.Y.Scale, eyePos.Y.Offset + d.Y)
            end
        end))
        track(UIS.InputEnded:Connect(function(i)
            if eyeDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                eyeDrag = false
                if not eyeMoved then setVisible(not win.Visible) end
            end
        end))

        -- 3 ngón tay (mobile) & phím toggle (mặc định K)
        local toggleKey = o.ToggleKey or Enum.KeyCode.K
        local touches, threeLock = {}, false
        local function countTouches()
            local n = 0
            for _ in pairs(touches) do n += 1 end
            return n
        end
        track(UIS.TouchStarted:Connect(function(i)
            touches[i] = true
            if countTouches() >= 3 and not threeLock then
                threeLock = true
                setVisible(not win.Visible)
            end
        end))
        track(UIS.TouchEnded:Connect(function(i)
            touches[i] = nil
            if countTouches() < 3 then threeLock = false end
        end))
        track(UIS.InputBegan:Connect(function(i, gp)
            if not gp and i.KeyCode == toggleKey then
                setVisible(not win.Visible)
            end
        end))

        function win:Toggle()
            setVisible(not win.Visible)
        end

        function win:CreateTab(name, icon)
            local tab = setmetatable({}, {__index = UI})
            tab.Name = name
            tab.Window = self

            local label = tostring(name)
            if type(icon) == "string" and icon ~= "" then
                label = icon .. " " .. label
            end

            local btn = new("TextButton", {
                Size = UDim2.new(0, 0, 0, 24),
                AutomaticSize = Enum.AutomaticSize.X,
                BorderSizePixel = 0,
                BackgroundColor3 = theme.Card,
                Text = "  " .. label .. "  ",
                TextColor3 = theme.SubText,
                Font = Enum.Font.SourceSansBold,
                TextSize = 12,
                AutoButtonColor = false,
            }, tabScroll)
            corner(btn, 5)
            tab.TabBtn = btn

            local scroll = new("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = theme.Accent,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
            }, content)
            tab.Scroll = scroll
            new("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 6),
            }, scroll)
            new("UIPadding", {
                PaddingTop = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 10),
                PaddingBottom = UDim.new(0, 12),
            }, scroll)
            scroll.Visible = false

            table.insert(self.Tabs, tab)
            local function activate()
                for _, t in ipairs(self.Tabs) do
                    local active = (t == tab)
                    t.Scroll.Visible = active
                    tween(t.TabBtn, 0.14, {
                        BackgroundColor3 = active and theme.Accent or theme.Card,
                        TextColor3 = active and Color3.new(1, 1, 1) or theme.SubText,
                    })
                end
            end
            btn.MouseButton1Click:Connect(activate)
            if #self.Tabs == 1 then
                scroll.Visible = true
                btn.BackgroundColor3 = theme.Accent
                btn.TextColor3 = Color3.new(1, 1, 1)
            end
            return tab
        end

        return win
    end

    function UI:CreateSection(text)
        local lbl = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundColor3 = Color3.fromRGB(30, 21, 44),
            BorderSizePixel = 0,
            Text = "  " .. tostring(text),
            TextColor3 = theme.AccentSoft,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSansBold,
            TextSize = 12,
        }, self.Scroll)
        corner(lbl, 5)
        stroke(lbl, theme.StrokeDim, 1, 0.25)
        return makeHandle(lbl, {
            Set = function(_, newText) lbl.Text = "  " .. tostring(newText) end,
        })
    end

    function UI:CreateLabel(text)
        local lbl = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = "  " .. tostring(text),
            TextColor3 = theme.SubText,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSans,
            TextSize = 12,
            TextWrapped = true,
            AutomaticSize = Enum.AutomaticSize.Y,
        }, self.Scroll)
        return makeHandle(lbl, {
            Set = function(_, newText) lbl.Text = "  " .. tostring(newText) end,
        })
    end

    function UI:CreateParagraph(o)
        o = o or {}
        local f = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
        }, self.Scroll)
        corner(f, 5)
        stroke(f, theme.StrokeDim, 1, 0.35)
        new("UIPadding", {
            PaddingTop = UDim.new(0, 6),
            PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
        }, f)
        new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 3),
        }, f)
        local titleLbl = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = tostring(o.Title or ""),
            TextColor3 = theme.Warn,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSansBold,
            TextSize = 12,
        }, f)
        local bodyLbl = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = tostring(o.Content or ""),
            TextColor3 = theme.Text,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSans,
            TextSize = 11,
        }, f)
        return makeHandle(f, {
            Set = function(_, opts)
                if type(opts) == "table" then
                    if opts.Title ~= nil then titleLbl.Text = tostring(opts.Title) end
                    if opts.Content ~= nil then bodyLbl.Text = tostring(opts.Content) end
                end
            end,
        })
    end

    function UI:CreateToggle(o)
        o = o or {}
        local state = o.CurrentValue and true or false
        local row = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
        }, self.Scroll)
        corner(row, 5)
        local st = stroke(row, state and theme.Accent or theme.StrokeDim, 1, 0.25)

        new("TextLabel", {
            Size = UDim2.new(1, -60, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(o.Name or "Toggle"),
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSans,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)

        local pill = new("Frame", {
            Size = UDim2.new(0, 38, 0, 20),
            Position = UDim2.new(1, -48, 0.5, -10),
            BackgroundColor3 = state and theme.Accent or Color3.fromRGB(58, 48, 76),
            BorderSizePixel = 0,
        }, row)
        corner(pill, 10)
        local dot = new("Frame", {
            Size = UDim2.new(0, 14, 0, 14),
            Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
        }, pill)
        corner(dot, 7)

        local handle
        local function apply(val, silent)
            state = val and true or false
            handle.CurrentValue = state
            tween(pill, 0.14, {BackgroundColor3 = state and theme.Accent or Color3.fromRGB(58, 48, 76)})
            tween(dot, 0.14, {Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)})
            tween(st, 0.14, {Color = state and theme.Accent or theme.StrokeDim})
            if not silent and o.Callback then
                pcall(o.Callback, state)
            end
        end

        handle = makeHandle(row, {
            CurrentValue = state,
            Set = function(_, v, silent) apply(v, silent) end,
            Get = function() return state end,
        })
        if o.Flag then UI.Flags[o.Flag] = handle end

        row.MouseButton1Click:Connect(function() apply(not state, false) end)
        return handle
    end

    function UI:CreateButton(o)
        o = o or {}
        local btn = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Color3.fromRGB(64, 42, 108),
            BorderSizePixel = 0,
            Text = "  " .. tostring(o.Name or "Button"),
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSansSemibold,
            TextSize = 13,
            AutoButtonColor = false,
        }, self.Scroll)
        corner(btn, 5)
        stroke(btn, theme.Stroke, 1, 0.35)
        btn.MouseEnter:Connect(function() tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(84, 54, 140)}) end)
        btn.MouseLeave:Connect(function() tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(64, 42, 108)}) end)
        btn.MouseButton1Click:Connect(function()
            tween(btn, 0.08, {BackgroundColor3 = theme.Accent})
            task.delay(0.1, function()
                if btn and btn.Parent then tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(64, 42, 108)}) end
            end)
            if o.Callback then pcall(o.Callback) end
        end)
        return makeHandle(btn, {
            Set = function(_, newName) btn.Text = "  " .. tostring(newName) end,
        })
    end

    function UI:CreateSlider(o)
        o = o or {}
        local range = o.Range or {0, 100}
        local minV, maxV = range[1] or 0, range[2] or 100
        local inc = o.Increment or 1
        local suffix = o.Suffix or ""
        local val = math.clamp(o.CurrentValue or minV, minV, maxV)

        local function roundStep(v)
            if inc <= 0 then return v end
            local snapped = math.floor((v - minV) / inc + 0.5) * inc + minV
            snapped = math.clamp(snapped, minV, maxV)
            local dec = 0
            local s = tostring(inc)
            local dotPos = s:find("%.")
            if dotPos then dec = #s - dotPos end
            local mult = 10 ^ dec
            return math.floor(snapped * mult + 0.5) / mult
        end

        local cont = new("Frame", {
            Size = UDim2.new(1, 0, 0, 48),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
        }, self.Scroll)
        corner(cont, 5)
        stroke(cont, theme.StrokeDim, 1, 0.3)

        local lbl = new("TextLabel", {
            Size = UDim2.new(1, -16, 0, 18),
            Position = UDim2.new(0, 8, 0, 4),
            BackgroundTransparency = 1,
            Text = tostring(o.Name or "Slider") .. ": " .. tostring(val) .. suffix,
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSans,
            TextSize = 12,
        }, cont)

        local hitbox = new("TextButton", {
            Size = UDim2.new(1, -16, 0, 22),
            Position = UDim2.new(0, 8, 0, 22),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
        }, cont)
        local trackBar = new("Frame", {
            Size = UDim2.new(1, 0, 0, 6),
            Position = UDim2.new(0, 0, 0.5, -3),
            BackgroundColor3 = Color3.fromRGB(62, 50, 92),
            BorderSizePixel = 0,
        }, hitbox)
        corner(trackBar, 3)

        local pct0 = math.clamp((val - minV) / math.max(maxV - minV, 1e-6), 0, 1)
        local fill = new("Frame", {
            Size = UDim2.new(pct0, 0, 1, 0),
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
        }, trackBar)
        corner(fill, 3)

        local knob = new("Frame", {
            Size = UDim2.new(0, 14, 0, 14),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(pct0, 0, 0.5, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 2,
        }, trackBar)
        corner(knob, 7)

        local handle
        local function applyValue(v, silent)
            v = roundStep(v)
            val = v
            handle.CurrentValue = v
            local pct = math.clamp((v - minV) / math.max(maxV - minV, 1e-6), 0, 1)
            lbl.Text = tostring(o.Name or "Slider") .. ": " .. tostring(v) .. suffix
            fill.Size = UDim2.new(pct, 0, 1, 0)
            knob.Position = UDim2.new(pct, 0, 0.5, 0)
            if not silent and o.Callback then pcall(o.Callback, v) end
        end

        local dragging = false
        local function updateFromX(x)
            local abs, w = trackBar.AbsolutePosition.X, math.max(trackBar.AbsoluteSize.X, 1)
            local pct = math.clamp((x - abs) / w, 0, 1)
            applyValue(minV + (maxV - minV) * pct, false)
        end
        hitbox.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                updateFromX(i.Position.X)
            end
        end)
        track(UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                updateFromX(i.Position.X)
            end
        end))
        track(UIS.InputEnded:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
            end
        end))

        handle = makeHandle(cont, {
            CurrentValue = val,
            Set = function(_, v, silent) applyValue(tonumber(v) or minV, silent) end,
            Get = function() return val end,
        })
        if o.Flag then UI.Flags[o.Flag] = handle end
        return handle
    end

    function UI:CreateDropdown(o)
        o = o or {}
        local options = o.Options or {}
        local multi = o.MultipleOptions and true or false
        local selected = multi
            and (type(o.CurrentOption) == "table" and table.clone(o.CurrentOption) or {})
            or (o.CurrentOption or options[1] or "")

        local cont = new("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        }, self.Scroll)
        corner(cont, 5)
        local st = stroke(cont, theme.StrokeDim, 1, 0.25)

        local function displayText()
            if multi then
                return #selected > 0 and table.concat(selected, ", ") or "None"
            end
            return tostring(selected)
        end

        local header = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            Text = "  " .. tostring(o.Name or "Dropdown") .. ": " .. displayText(),
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSans,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
        }, cont)

        local arrow = new("TextLabel", {
            Size = UDim2.new(0, 24, 0, 34),
            Position = UDim2.new(1, -28, 0, 0),
            BackgroundTransparency = 1,
            Text = "▾",
            TextColor3 = theme.AccentSoft,
            Font = Enum.Font.SourceSansBold,
            TextSize = 14,
        }, cont)

        local listScroll = new("ScrollingFrame", {
            Size = UDim2.new(1, -10, 0, 0),
            Position = UDim2.new(0, 5, 0, 36),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, cont)
        new("UIListLayout", {
            Padding = UDim.new(0, 3),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, listScroll)

        local open = false
        local handle

        local function isSelected(opt)
            if not multi then return selected == opt end
            for _, v in ipairs(selected) do
                if v == opt then return true end
            end
            return false
        end

        local function listHeight()
            return math.min(#options, 5) * 29 + 6
        end

        local function setOpen(v)
            open = v
            arrow.Text = open and "▴" or "▾"
            local lh = open and listHeight() or 0
            listScroll.Size = UDim2.new(1, -10, 0, lh)
            tween(cont, 0.16, {Size = UDim2.new(1, 0, 0, open and (38 + lh) or 34)})
            tween(st, 0.14, {Color = open and theme.Accent or theme.StrokeDim})
        end

        local function rebuild()
            for _, ch in ipairs(listScroll:GetChildren()) do
                if ch:IsA("TextButton") then ch:Destroy() end
            end
            for _, opt in ipairs(options) do
                local active = isSelected(opt)
                local item = new("TextButton", {
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundColor3 = active and theme.Accent or theme.CardHover,
                    BorderSizePixel = 0,
                    Text = "  " .. tostring(opt),
                    TextColor3 = Color3.new(1, 1, 1),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.SourceSans,
                    TextSize = 12,
                    AutoButtonColor = false,
                }, listScroll)
                corner(item, 4)
                item.MouseButton1Click:Connect(function()
                    if multi then
                        local idx
                        for i, v in ipairs(selected) do
                            if v == opt then idx = i; break end
                        end
                        if idx then table.remove(selected, idx) else table.insert(selected, opt) end
                        handle.CurrentOption = selected
                        header.Text = "  " .. tostring(o.Name or "Dropdown") .. ": " .. displayText()
                        rebuild()
                        if o.Callback then pcall(o.Callback, selected) end
                    else
                        selected = opt
                        handle.CurrentOption = selected
                        header.Text = "  " .. tostring(o.Name or "Dropdown") .. ": " .. displayText()
                        rebuild()
                        setOpen(false)
                        if o.Callback then pcall(o.Callback, opt) end
                    end
                end)
            end
        end

        header.MouseButton1Click:Connect(function() setOpen(not open) end)

        handle = makeHandle(cont, {
            CurrentOption = selected,
            Refresh = function(_, newOptions, newCurrent)
                options = newOptions or {}
                if newCurrent ~= nil then selected = newCurrent end
                handle.CurrentOption = selected
                header.Text = "  " .. tostring(o.Name or "Dropdown") .. ": " .. displayText()
                rebuild()
                if open then setOpen(true) end
            end,
            Set = function(_, val, silent)
                selected = val
                handle.CurrentOption = selected
                header.Text = "  " .. tostring(o.Name or "Dropdown") .. ": " .. displayText()
                rebuild()
                if not silent and o.Callback then pcall(o.Callback, selected) end
            end,
            Get = function() return selected end,
        })
        if o.Flag then UI.Flags[o.Flag] = handle end
        rebuild()
        return handle
    end

    function UI:CreateInput(o)
        o = o or {}
        local hasTitle = (o.Name ~= nil and o.Name ~= "")
        local cont = new("Frame", {
            Size = UDim2.new(1, 0, 0, hasTitle and 52 or 36),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
        }, self.Scroll)
        corner(cont, 5)
        local st = stroke(cont, theme.StrokeDim, 1, 0.3)

        if hasTitle then
            new("TextLabel", {
                Size = UDim2.new(1, -16, 0, 16),
                Position = UDim2.new(0, 8, 0, 4),
                BackgroundTransparency = 1,
                Text = tostring(o.Name),
                TextColor3 = theme.SubText,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.SourceSansBold,
                TextSize = 11,
            }, cont)
        end

        local box = new("TextBox", {
            Size = UDim2.new(1, -16, 0, 26),
            Position = UDim2.new(0, 8, 0, hasTitle and 21 or 5),
            BackgroundColor3 = Color3.fromRGB(22, 18, 32),
            BorderSizePixel = 0,
            Text = tostring(o.CurrentValue or ""),
            PlaceholderText = tostring(o.PlaceholderText or ""),
            PlaceholderColor3 = Color3.fromRGB(130, 115, 165),
            TextColor3 = theme.Text,
            Font = Enum.Font.SourceSans,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
        }, cont)
        corner(box, 4)
        new("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, box)

        local handle
        box.Focused:Connect(function() tween(st, 0.12, {Color = theme.Accent}) end)
        box.FocusLost:Connect(function()
            tween(st, 0.12, {Color = theme.StrokeDim})
            local txt = box.Text
            handle.CurrentValue = txt
            if o.Callback then pcall(o.Callback, txt) end
            if o.RemoveTextAfterFocusLost then box.Text = "" end
        end)

        handle = makeHandle(cont, {
            CurrentValue = tostring(o.CurrentValue or ""),
            Set = function(_, v, silent)
                local txt = tostring(v or "")
                box.Text = txt
                handle.CurrentValue = txt
                if not silent and o.Callback then pcall(o.Callback, txt) end
            end,
            Get = function() return box.Text end,
        })
        if o.Flag then UI.Flags[o.Flag] = handle end
        return handle
    end

    function UI:CreateKeybind(o)
        o = o or {}
        local keyName = tostring(o.CurrentKeybind or "None")
        local listening = false

        local btn = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = theme.Card,
            BorderSizePixel = 0,
            Text = "  " .. tostring(o.Name or "Keybind") .. ":  " .. keyName,
            TextColor3 = theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.SourceSans,
            TextSize = 13,
            AutoButtonColor = false,
        }, self.Scroll)
        corner(btn, 5)
        local st = stroke(btn, theme.StrokeDim, 1, 0.25)

        local handle
        local function refreshText()
            btn.Text = "  " .. tostring(o.Name or "Keybind") .. ":  " .. (listening and "[...]" or keyName)
            tween(st, 0.12, {Color = listening and theme.Accent or theme.StrokeDim})
        end

        btn.MouseButton1Click:Connect(function()
            listening = true
            refreshText()
        end)

        track(UIS.InputBegan:Connect(function(i, gp)
            if listening then
                if i.UserInputType == Enum.UserInputType.Keyboard then
                    if i.KeyCode == Enum.KeyCode.Escape or i.KeyCode == Enum.KeyCode.Backspace then
                        keyName = "None"
                    else
                        keyName = i.KeyCode.Name
                    end
                    listening = false
                    handle.CurrentKeybind = keyName
                    refreshText()
                end
                return
            end
            if not gp and keyName ~= "None" and i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode.Name == keyName then
                if o.Callback then pcall(o.Callback, keyName) end
            end
        end))

        handle = makeHandle(btn, {
            CurrentKeybind = keyName,
            Set = function(_, k)
                keyName = tostring(k or "None")
                handle.CurrentKeybind = keyName
                refreshText()
            end,
            Get = function() return keyName end,
        })
        if o.Flag then UI.Flags[o.Flag] = handle end
        return handle
    end

    return UI
end)()
-- ================= HẾT UI NỘI BỘ v2 =================
