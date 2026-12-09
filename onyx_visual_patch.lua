-- =========================================================
-- ONYX VISUAL PATCH v1 | VISUAL ONLY
-- Tidak mengubah logika fitur, event Activated, atau state apa pun.
-- Dijalankan di task.spawn baru, setiap modul di dalam pcall sendiri.
-- =========================================================
task.spawn(function()
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local gui = playerGui:WaitForChild("RaelsTricksV18", 30)
    if not gui then return end
    if gui:GetAttribute("OnyxVisualV1") then return end
    gui:SetAttribute("OnyxVisualV1", true)

    -- Beri waktu patch lain (logo, Santa, Farm bridge) selesai membangun GUI.
    task.wait(2.5)

    local function alive()
        if not gui.Parent then return false end
        local okEnv, env = pcall(function() return getgenv() end)
        if okEnv and type(env) == "table" and env.ONYX_HUB_SHUTDOWN then return false end
        return true
    end

    local function safe(label, fn, ...)
        local ok, err = pcall(fn, ...)
        if not ok then warn("[ONYX VISUAL] " .. label .. ": " .. tostring(err)) end
        return ok
    end

    -- ---------- Palet (diambil dari logo OnyxHub) ----------
    local P = {
        bg = Color3.fromRGB(8, 8, 20),
        bgTop = Color3.fromRGB(16, 13, 38),
        header = Color3.fromRGB(11, 10, 28),
        violet = Color3.fromRGB(124, 72, 255),
        violetSoft = Color3.fromRGB(167, 139, 250),
        violetDeep = Color3.fromRGB(54, 22, 130),
        blue = Color3.fromRGB(56, 170, 255),
        silver = Color3.fromRGB(190, 196, 214),
        silverDim = Color3.fromRGB(150, 156, 184),
        white = Color3.fromRGB(240, 243, 252),
        offBg = Color3.fromRGB(17, 16, 38),
        offStroke = Color3.fromRGB(74, 68, 132),
        onBg = Color3.fromRGB(70, 46, 196),
        onStroke = Color3.fromRGB(150, 190, 255),
        black = Color3.fromRGB(3, 3, 9),
    }

    local NEW_LOGO = "rbxthumb://type=Asset&id=97902402035454&w=420&h=420"
    local NEW_LOGO_FALLBACK = "rbxassetid://97902402035454"
    local OLD_LOGO_ID = "95978775515481"

    -- ---------- Helper ----------
    local function new(class, props, parent)
        local object = Instance.new(class)
        object:SetAttribute("OnyxVisual", true)
        for key, value in pairs(props or {}) do object[key] = value end
        object.Parent = parent
        return object
    end

    local function tween(object, seconds, props, style, direction)
        local info = TweenInfo.new(
            seconds,
            style or Enum.EasingStyle.Quad,
            direction or Enum.EasingDirection.Out
        )
        local t = TweenService:Create(object, info, props)
        t:Play()
        return t
    end

    local function loopTween(object, seconds, props, style, reverses)
        local info = TweenInfo.new(
            seconds,
            style or Enum.EasingStyle.Linear,
            Enum.EasingDirection.InOut,
            -1,
            reverses == true
        )
        local t = TweenService:Create(object, info, props)
        t:Play()
        return t
    end

    local function cornerRadius(object, fallback)
        local c = object and object:FindFirstChildOfClass("UICorner")
        if c and c.CornerRadius.Offset > 0 then return c.CornerRadius.Offset end
        return fallback
    end

    -- Gradient "komet": kepala ungu terang, ekor memudar, lalu hitam.
    local function cometSequence()
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, P.black),
            ColorSequenceKeypoint.new(0.42, P.black),
            ColorSequenceKeypoint.new(0.60, P.violetDeep),
            ColorSequenceKeypoint.new(0.70, P.violet),
            ColorSequenceKeypoint.new(0.735, Color3.fromRGB(205, 178, 255)),
            ColorSequenceKeypoint.new(0.7352, P.black),
            ColorSequenceKeypoint.new(1, P.black),
        })
    end

    -- Cincin komet yang mengelilingi sebuah objek (stroke di luar tepi objek).
    local function addCometRing(parent, radius, thickness, seconds, zIndex)
        local ring = new("Frame", {
            Name = "OnyxCometRing",
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = false,
            ZIndex = zIndex,
        }, parent)
        new("UICorner", { CornerRadius = UDim.new(0, radius) }, ring)
        local stroke = new("UIStroke", {
            Thickness = thickness,
            Color = Color3.new(1, 1, 1),
            Transparency = 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, ring)
        local grad = new("UIGradient", { Color = cometSequence(), Rotation = 0 }, stroke)
        loopTween(grad, seconds, { Rotation = 360 })
        return ring
    end

    -- Cincin cahaya lembut (denyut) di luar objek.
    local function addAura(parent, radius, grow, zIndex)
        local aura = new("Frame", {
            Name = "OnyxAura",
            Size = UDim2.new(1, grow * 2, 1, grow * 2),
            Position = UDim2.fromOffset(-grow, -grow),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = false,
            ZIndex = zIndex,
        }, parent)
        new("UICorner", { CornerRadius = UDim.new(0, radius + grow) }, aura)
        local stroke = new("UIStroke", {
            Thickness = 5,
            Color = Color3.new(1, 1, 1),
            Transparency = 0.6,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, aura)
        local grad = new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, P.violet),
                ColorSequenceKeypoint.new(0.5, P.blue),
                ColorSequenceKeypoint.new(1, P.violet),
            }),
            Rotation = 360,
        }, stroke)
        loopTween(grad, 7, { Rotation = 0 })
        loopTween(stroke, 2.4, { Transparency = 0.84 }, Enum.EasingStyle.Sine, true)
        return aura
    end

    -- ---------- Referensi elemen ----------
    local frame = gui:FindFirstChild("Main")
    local header = frame and frame:FindFirstChild("Header")
    local scroll = gui:FindFirstChild("FeatureScroll", true)
    local rail = gui:FindFirstChild("OnyxIconRail", true)
    local mini = gui:FindFirstChild("RaelMiniButton")
    local exitButton = gui:FindFirstChild("OnyxExitButton", true)
    local minimizeButton = gui:FindFirstChild("MinimizeButton", true)
    local fxButton = gui:FindFirstChild("AmbientFxToggle", true)

    local shines = {}
    local sparks = {}

    -- ---------- 1. Remap warna lama (teal/hijau/cyan) ke palet logo ----------
    local function themeColor(c)
        local h, s, v = c:ToHSV()
        if s < 0.22 then return c end
        if h >= 0.30 and h <= 0.56 then
            if v > 0.62 then
                return Color3.fromHSV(0.585, math.clamp(s, 0.45, 0.85), math.min(1, v + 0.05))
            end
            return Color3.fromHSV(0.72, math.clamp(s, 0.45, 0.9), v)
        end
        return c
    end

    local function themeSequence(seq)
        local points = {}
        for _, k in ipairs(seq.Keypoints) do
            table.insert(points, ColorSequenceKeypoint.new(k.Time, themeColor(k.Value)))
        end
        return ColorSequence.new(points)
    end

    local function themeInstance(object)
        if object:GetAttribute("OnyxVisual") then return end
        if object:IsA("UIStroke") then
            object.Color = themeColor(object.Color)
        elseif object:IsA("UIGradient") then
            object.Color = themeSequence(object.Color)
        elseif object:IsA("GuiObject") then
            object.BackgroundColor3 = themeColor(object.BackgroundColor3)
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                object.TextColor3 = themeColor(object.TextColor3)
            end
            if object:IsA("ImageLabel") or object:IsA("ImageButton") then
                object.ImageColor3 = themeColor(object.ImageColor3)
            end
            if object:IsA("ScrollingFrame") then
                object.ScrollBarImageColor3 = themeColor(object.ScrollBarImageColor3)
            end
        end
    end

    safe("theme", function()
        for _, object in ipairs(gui:GetDescendants()) do
            safe("theme item", themeInstance, object)
        end
    end)

    -- ---------- 2. Frame utama: warna, tepi komet, aura ----------
    safe("frame", function()
        if not frame then return end
        local radius = cornerRadius(frame, 12)
        frame.BackgroundColor3 = P.bg
        local frameGradient = frame:FindFirstChildOfClass("UIGradient")
        if frameGradient then
            frameGradient.Color = ColorSequence.new(P.bgTop, P.bg)
        end
        -- Matikan stroke lama; tepi baru memakai frame terpisah agar tidak bentrok dengan tween lama.
        local oldStroke = frame:FindFirstChildOfClass("UIStroke")
        if oldStroke and not oldStroke:GetAttribute("OnyxVisual") then oldStroke.Enabled = false end
        addAura(frame, radius, 6, 0)
        addCometRing(frame, radius, 2.4, 3.6, 60)
    end)

    -- ---------- 3. Header, tombol FX / minimize / X ----------
    local function attachPress(button, scaleTarget)
        if button:GetAttribute("OnyxPressStyled") then return nil end
        button:SetAttribute("OnyxPressStyled", true)
        local scale = new("UIScale", { Scale = 1 }, button)
        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                tween(scale, 0.07, { Scale = scaleTarget or 0.95 })
            end
        end)
        button.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                tween(scale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
            end
        end)
        return scale
    end

    local function styleControl(button, bg, strokeColor, textColor, x)
        if not button then return end
        button.AnchorPoint = Vector2.new(1, 0.5)
        button.Size = UDim2.fromOffset(30, 30)
        button.Position = UDim2.new(1, x, 0.5, 0)
        button.BackgroundColor3 = bg
        button.TextColor3 = textColor
        button.AutoButtonColor = false
        local corner = button:FindFirstChildOfClass("UICorner")
        if corner then corner.CornerRadius = UDim.new(0, 9) end
        local stroke = button:FindFirstChildOfClass("UIStroke")
            or new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
        stroke.Thickness = 1.2
        stroke.Color = strokeColor
        stroke.Transparency = 0.25
        attachPress(button, 0.9)
    end

    safe("header", function()
        if not header then return end
        header.BackgroundColor3 = P.header
        local line = new("Frame", {
            Name = "OnyxHeaderLine",
            Size = UDim2.new(1, -24, 0, 2),
            Position = UDim2.new(0, 12, 1, -2),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Active = false,
            ZIndex = (header.ZIndex or 1) + 1,
        }, header)
        local lineGradient = new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, P.black),
                ColorSequenceKeypoint.new(0.35, P.violet),
                ColorSequenceKeypoint.new(0.65, P.blue),
                ColorSequenceKeypoint.new(1, P.black),
            }),
            Offset = Vector2.new(-1, 0),
        }, line)
        loopTween(lineGradient, 2.6, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine, true)

        styleControl(exitButton, Color3.fromRGB(52, 16, 58), Color3.fromRGB(214, 80, 150),
            Color3.fromRGB(255, 216, 236), -10)
        styleControl(minimizeButton, Color3.fromRGB(20, 18, 50), P.violet, P.white, -46)
        if fxButton and (fxButton.Parent == header or fxButton.Parent == frame) then
            styleControl(fxButton, Color3.fromRGB(20, 18, 50), P.blue, P.white, -82)
        end
    end)

    -- ---------- 4. Tombol fitur (toggle ON/OFF) ----------
    local function toggleState(button)
        local text = button.Text or ""
        if text:match(":%s*ON%s*$") then return true end
        if text:match(":%s*OFF%s*$") then return false end
        return nil
    end

    local function styleToggle(button)
        if button:GetAttribute("OnyxToggleStyled") then return end
        button:SetAttribute("OnyxToggleStyled", true)
        button.AutoButtonColor = false
        button.ClipsDescendants = true
        local corner = button:FindFirstChildOfClass("UICorner")
            or new("UICorner", {}, button)
        corner.CornerRadius = UDim.new(0, 10)
        local stroke = button:FindFirstChildOfClass("UIStroke")
            or new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
        stroke.Thickness = 1.3
        local led = new("Frame", {
            Name = "OnyxLed",
            AnchorPoint = Vector2.new(0, 0.5),
            Size = UDim2.fromOffset(8, 8),
            Position = UDim2.new(0, 12, 0.5, 0),
            BorderSizePixel = 0,
            Active = false,
            ZIndex = (button.ZIndex or 1) + 1,
        }, button)
        new("UICorner", { CornerRadius = UDim.new(1, 0) }, led)
        local sheen = new("Frame", {
            Name = "OnyxSheen",
            Size = UDim2.new(0.32, 0, 2, 0),
            Position = UDim2.new(-0.5, 0, -0.5, 0),
            Rotation = 18,
            BackgroundColor3 = Color3.fromRGB(200, 215, 255),
            BorderSizePixel = 0,
            Active = false,
            Visible = false,
            ZIndex = (button.ZIndex or 1) + 1,
        }, button)
        new("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, sheen)
        local scale = attachPress(button, 0.96)
        local entry = { sheen = sheen, btn = button, on = false, phase = math.random() * 2.4 }
        table.insert(shines, entry)

        local applying = false
        local lastState = nil
        local function apply()
            if applying then return end
            local state = toggleState(button)
            if state == nil then return end
            applying = true
            entry.on = state
            if state then
                button.BackgroundColor3 = P.onBg
                button.TextColor3 = P.white
                stroke.Color = P.onStroke
                stroke.Transparency = 0.2
                led.BackgroundColor3 = Color3.fromRGB(110, 225, 255)
            else
                button.BackgroundColor3 = P.offBg
                button.TextColor3 = P.silver
                stroke.Color = P.offStroke
                stroke.Transparency = 0.55
                led.BackgroundColor3 = Color3.fromRGB(78, 78, 118)
            end
            applying = false
            if lastState ~= nil and lastState ~= state and scale then
                scale.Scale = 1.06
                tween(scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
            end
            lastState = state
        end
        button:GetPropertyChangedSignal("Text"):Connect(apply)
        button:GetPropertyChangedSignal("BackgroundColor3"):Connect(apply)
        apply()
    end

    -- ---------- 5. Navigasi: teks tanpa ikon rusak + indikator ----------
    local function styleNav(button)
        if button:GetAttribute("OnyxNavStyled") then return end
        button:SetAttribute("OnyxNavStyled", true)
        -- Ikon unicode (mis. dua glyph) tampil sebagai kotak di sebagian perangkat: pakai label saja.
        local label = (button.Text or ""):match("^%S+%s+(.+)$")
        if label then button.Text = label end
        button.TextSize = 9
        button.TextXAlignment = Enum.TextXAlignment.Left
        button.AutoButtonColor = false
        new("UIPadding", { PaddingLeft = UDim.new(0, 18) }, button)
        local dot = new("Frame", {
            Name = "OnyxNavDot",
            AnchorPoint = Vector2.new(0, 0.5),
            Size = UDim2.fromOffset(6, 6),
            Position = UDim2.new(0, -12, 0.5, 0),
            BorderSizePixel = 0,
            Active = false,
            ZIndex = (button.ZIndex or 1) + 1,
        }, button)
        new("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
        local stroke = button:FindFirstChildOfClass("UIStroke")
        local function apply(selected)
            if selected then
                button.BackgroundColor3 = Color3.fromRGB(44, 28, 110)
                button.TextColor3 = P.white
                dot.BackgroundColor3 = Color3.fromRGB(110, 225, 255)
                tween(dot, 0.25, { Size = UDim2.fromOffset(8, 8) }, Enum.EasingStyle.Back)
                if stroke then
                    stroke.Color = P.violetSoft
                    stroke.Transparency = 0.2
                end
            else
                button.BackgroundColor3 = Color3.fromRGB(12, 12, 30)
                button.TextColor3 = P.silverDim
                dot.BackgroundColor3 = Color3.fromRGB(70, 70, 110)
                tween(dot, 0.2, { Size = UDim2.fromOffset(6, 6) })
                if stroke then
                    stroke.Color = Color3.fromRGB(58, 54, 104)
                    stroke.Transparency = 0.7
                end
            end
        end
        local function readSelected()
            if not stroke then return nil end
            local t = stroke.Transparency
            if math.abs(t - 0.12) < 0.01 then return true end
            if math.abs(t - 0.78) < 0.01 then return false end
            return nil
        end
        if stroke then
            stroke:GetPropertyChangedSignal("Transparency"):Connect(function()
                local selected = readSelected()
                if selected ~= nil then apply(selected) end
            end)
        end
        local initial = readSelected()
        apply(initial == true)
        attachPress(button, 0.96)
    end

    -- ---------- 6. Logo baru + gerak + cahaya ----------
    local function swapLogo(image)
        if image.Name == "OnyxBackgroundLogo" then return false end
        if image.Image:find(OLD_LOGO_ID, 1, true) == nil then return false end
        image.Image = NEW_LOGO
        task.delay(6, function()
            if image.Parent and not image.IsLoaded then image.Image = NEW_LOGO_FALLBACK end
        end)
        image:GetPropertyChangedSignal("Image"):Connect(function()
            if image.Image:find(OLD_LOGO_ID, 1, true) then image.Image = NEW_LOGO end
        end)
        return true
    end

    local function animateBrandLogo(image)
        if image:GetAttribute("OnyxLogoAnimated") then return end
        image:SetAttribute("OnyxLogoAnimated", true)
        local holder = image.Parent
        if not holder then return end
        local scale = new("UIScale", { Scale = 1 }, image)
        loopTween(scale, 2.2, { Scale = 1.07 }, Enum.EasingStyle.Sine, true)
        local ring = new("Frame", {
            Name = "OnyxLogoRing",
            AnchorPoint = image.AnchorPoint,
            Size = image.Size,
            Position = image.Position,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Active = false,
            ZIndex = (image.ZIndex or 1) + 1,
        }, holder)
        new("UICorner", { CornerRadius = UDim.new(0, 10) }, ring)
        local stroke = new("UIStroke", {
            Thickness = 2,
            Color = Color3.new(1, 1, 1),
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, ring)
        local grad = new("UIGradient", { Color = cometSequence() }, stroke)
        loopTween(grad, 3.2, { Rotation = 360 })
    end

    local function decorateMini(button)
        if button:GetAttribute("OnyxMiniStyled") then return end
        button:SetAttribute("OnyxMiniStyled", true)
        button.ClipsDescendants = false
        local oldStroke = button:FindFirstChildOfClass("UIStroke")
        if oldStroke and not oldStroke:GetAttribute("OnyxVisual") then oldStroke.Enabled = false end
        local half = math.max(button.Size.X.Offset, 46) / 2
        local logo = button:FindFirstChild("OnyxMiniLogo")
        if logo and logo:IsA("ImageLabel") then
            if not logo:FindFirstChildOfClass("UICorner") then
                new("UICorner", { CornerRadius = UDim.new(1, 0) }, logo)
            end
            local scale = new("UIScale", { Scale = 1 }, logo)
            loopTween(scale, 2.0, { Scale = 1.08 }, Enum.EasingStyle.Sine, true)
            logo.Rotation = -5
            loopTween(logo, 3.0, { Rotation = 5 }, Enum.EasingStyle.Sine, true)
        end
        addAura(button, half, 7, 49)
        addCometRing(button, half, 2.4, 2.6, 52)
        local palette = { Color3.fromRGB(210, 190, 255), P.blue, Color3.fromRGB(255, 255, 255) }
        for index = 1, 3 do
            local dot = new("Frame", {
                Name = "OnyxSpark" .. index,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(5, 5),
                BackgroundColor3 = palette[index],
                BorderSizePixel = 0,
                Active = false,
                ZIndex = 54,
            }, button)
            new("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
            table.insert(sparks, {
                dot = dot,
                r = half + 10,
                speed = ({ 1.6, -1.1, 2.1 })[index],
                phase = (index - 1) * 2.1,
            })
        end
        attachPress(button, 0.92)
    end

    safe("logos", function()
        local swapped = 0
        for _, object in ipairs(gui:GetDescendants()) do
            if object:IsA("ImageLabel") or object:IsA("ImageButton") then
                if swapLogo(object) then
                    swapped = swapped + 1
                    if not (mini and object:IsDescendantOf(mini)) then
                        safe("brand logo", animateBrandLogo, object)
                    end
                end
            end
        end
        -- Jika rail belum punya logo gambar sama sekali, tambahkan satu di slot BrandMark.
        local brand = gui:FindFirstChild("BrandMark", true)
        local hasBrandImage = false
        if rail then
            for _, object in ipairs(rail:GetDescendants()) do
                if object:IsA("ImageLabel") and object.Name ~= "OnyxBackgroundLogo" then
                    hasBrandImage = true
                end
            end
        end
        if brand and rail and not hasBrandImage and not rail:FindFirstChild("OnyxBrandLogo") then
            local logo = new("ImageLabel", {
                Name = "OnyxBrandLogo",
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.fromOffset(38, 38),
                Position = UDim2.new(0.5, 0, 0, 6),
                BackgroundTransparency = 1,
                Image = NEW_LOGO,
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = (brand.ZIndex or 41) + 1,
            }, rail)
            brand.TextTransparency = 1
            task.delay(6, function()
                if logo.Parent and not logo.IsLoaded then logo.Image = NEW_LOGO_FALLBACK end
            end)
            safe("brand logo new", animateBrandLogo, logo)
        end
        if mini then safe("mini", decorateMini, mini) end
    end)

    -- ---------- 7. Hero card ----------
    safe("hero", function()
        local hero = gui:FindFirstChild("OnyxDashboardHero", true)
        if not hero then return end
        local gradient = hero:FindFirstChildOfClass("UIGradient")
        if gradient then
            gradient.Color = ColorSequence.new(Color3.fromRGB(44, 26, 112), Color3.fromRGB(16, 46, 108))
            gradient.Offset = Vector2.new(-0.25, 0)
            loopTween(gradient, 4.5, { Offset = Vector2.new(0.25, 0) }, Enum.EasingStyle.Sine, true)
        end
    end)

    if rail then
        safe("rail", function()
            rail.BackgroundColor3 = Color3.fromRGB(9, 8, 22)
        end)
    end

    -- ---------- 8. Terapkan ke tombol yang sudah ada ----------
    local function styleControlIfNeeded(object)
        if not object:IsA("TextButton") then return end
        if object:GetAttribute("OnyxVisual") then return end
        if object.Name:match("^Nav_") then
            safe("nav", styleNav, object)
        elseif scroll and object:IsDescendantOf(scroll) then
            if toggleState(object) ~= nil then
                safe("toggle", styleToggle, object)
            else
                safe("press", attachPress, object, 0.97)
            end
        end
    end

    safe("buttons", function()
        for _, object in ipairs(gui:GetDescendants()) do
            styleControlIfNeeded(object)
        end
    end)

    -- Kontrol yang baru muncul belakangan (Santa, Farm bridge, dst).
    gui.DescendantAdded:Connect(function(object)
        task.defer(function()
            if not alive() or not object.Parent then return end
            safe("theme new", themeInstance, object)
            styleControlIfNeeded(object)
            if (object:IsA("ImageLabel") or object:IsA("ImageButton")) and swapLogo(object) then
                if not (mini and object:IsDescendantOf(mini)) then
                    safe("brand logo late", animateBrandLogo, object)
                end
            end
        end)
    end)

    -- ---------- 9. Loop ringan: kilau tombol ON + percikan logo ----------
    local startedAt = os.clock()
    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not alive() then
            connection:Disconnect()
            return
        end
        local t = os.clock() - startedAt
        for index = #shines, 1, -1 do
            local entry = shines[index]
            if not entry.sheen.Parent then
                table.remove(shines, index)
            elseif entry.on and entry.btn.Visible then
                local p = (t * 0.45 + entry.phase) % 2.4
                if p < 1 then
                    entry.sheen.Visible = true
                    entry.sheen.Position = UDim2.new(-0.45 + p * 1.7, 0, -0.5, 0)
                else
                    entry.sheen.Visible = false
                end
            else
                entry.sheen.Visible = false
            end
        end
        for _, spark in ipairs(sparks) do
            if spark.dot.Parent then
                local a = t * spark.speed + spark.phase
                spark.dot.Position = UDim2.new(0.5, math.cos(a) * spark.r, 0.5, math.sin(a) * spark.r)
                spark.dot.BackgroundTransparency = 0.15 + 0.45 * (0.5 + 0.5 * math.sin(t * 3 + spark.phase))
            end
        end
    end)
end)
