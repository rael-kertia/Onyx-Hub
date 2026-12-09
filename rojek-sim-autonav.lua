-- ROJEK SIMULATOR | ONYX AUTO NAV
-- Standalone Onyx-styled UI. Does not require the main Onyx Hub.
-- Uses the game's accepted order and road waypoints; never accepts/rejects orders.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts", 15)
if not PlayerScripts then error("ROJEK AUTO NAV: PlayerScripts tidak ditemukan", 0) end

local RojekClient = PlayerScripts:WaitForChild("RojekClient", 15)
if not RojekClient then error("ROJEK AUTO NAV: RojekClient tidak ditemukan", 0) end

local function loadModule(name)
    local module = RojekClient:WaitForChild(name, 10)
    if not module or not module:IsA("ModuleScript") then
        error("ROJEK AUTO NAV: ModuleScript " .. name .. " tidak ditemukan", 0)
    end
    local ok, result = pcall(require, module)
    if not ok then error("ROJEK AUTO NAV: gagal require " .. name .. ": " .. tostring(result), 0) end
    return result
end

local AppController = loadModule("AppController")
local NavigationController = loadModule("NavigationController")
local VehicleInputController = loadModule("VehicleInputController")

local GUI_NAME = "OnyxRojekAutoNav"
local BIND_NAME = "OnyxRojekAutoNavDrive"
local previous = nil
pcall(function()
    local root = type(gethui) == "function" and gethui() or LocalPlayer:WaitForChild("PlayerGui")
    previous = root:FindFirstChild(GUI_NAME)
    if previous then previous:Destroy() end
end)

local enabled = false
local alive = true
local maxSpeed = 48
local routeKey = nil
local progressIndex = 1
local lastRootPosition = nil
local lastSpeedSampleAt = nil
local measuredSpeed = 0
local renderBound = false
pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)

local function setInputs(throttle, steer, brake)
    VehicleInputController.TouchThrottle = throttle
    VehicleInputController.TouchSteer = steer
    VehicleInputController.KeyBrake = brake
end

local function stopDrive()
    setInputs(0, 0, true)
end

local function getVehicle()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local seat = humanoid and humanoid.SeatPart
    local model = seat and seat.Parent
    if model and model:IsA("Model") and model.PrimaryPart
        and model:GetAttribute("EffectiveSpeed") ~= nil then
        return model, model.PrimaryPart
    end
    return nil, nil
end

local function activeTarget(order, state)
    if not order then return nil, "TIDAK ADA ORDER", nil end
    if state == "ToPickup" then
        return order.PickupPosition, "MENUJU JEMPUT", "pickup"
    elseif state == "ToDropoff" then
        return order.DropoffPosition, "MENUJU TUJUAN", "dropoff"
    elseif state == "AtPickup" or state == "PickupProcessing" then
        return nil, "MENUNGGU PESANAN", "hold"
    elseif state == "AtDropoff" then
        return nil, "MENYELESAIKAN ORDER", "hold"
    end
    return nil, "STATE: " .. tostring(state), nil
end

local function flat(v)
    return Vector3.new(v.X, 0, v.Z)
end

local function routeSnapshot(target, order)
    local source = NavigationController.ActiveWaypoints
    if type(source) ~= "table" or #source < 2 then return nil end
    local points = {}
    for _, point in ipairs(source) do
        if typeof(point) == "Vector3" then
            points[#points + 1] = flat(point)
        end
    end
    if #points < 2 then return nil end
    if target and (points[#points] - flat(target)).Magnitude > 5 then
        points[#points + 1] = flat(target)
    end
    local keyParts = {tostring(order and order.OrderId), tostring(#points)}
    for _, point in ipairs(points) do
        keyParts[#keyParts + 1] = tostring(point)
    end
    local key = table.concat(keyParts, "|")
    if key ~= routeKey then
        routeKey = key
        progressIndex = 1
    end
    return points
end

local function pointAlong(points, segmentIndex, startPoint, distance)
    local current = startPoint
    local index = segmentIndex
    while index < #points do
        local nextPoint = points[index + 1]
        local delta = nextPoint - current
        local length = delta.Magnitude
        if length > 0.01 then
            if distance <= length then
                return current + delta.Unit * distance, delta.Unit
            end
            distance = distance - length
        end
        current = nextPoint
        index = index + 1
    end
    local finalDelta = points[#points] - points[math.max(1, #points - 1)]
    return points[#points], finalDelta.Magnitude > 0.01 and finalDelta.Unit or Vector3.new(0, 0, 1)
end

local function findProgress(points, position)
    local bestDistance = math.huge
    local bestIndex = progressIndex
    local bestPoint = points[math.clamp(progressIndex, 1, #points)]
    local first = math.max(1, progressIndex - 1)
    local last = math.min(#points - 1, progressIndex + 7)
    for i = first, last do
        local a, b = points[i], points[i + 1]
        local delta = b - a
        local length2 = delta:Dot(delta)
        if length2 > 0.01 then
            local t = math.clamp((position - a):Dot(delta) / length2, 0, 1)
            local projected = a + delta * t
            local distance = (position - projected).Magnitude
            if distance < bestDistance then
                bestDistance = distance
                bestIndex = i
                bestPoint = projected
            end
        end
    end
    progressIndex = math.max(progressIndex, bestIndex)
    return progressIndex, bestPoint, bestDistance
end

local function driveStep()
    if not enabled or not alive then
        return "NONAKTIF"
    end

    -- The stock controller is disabled while this controller owns the inputs.
    if LocalPlayer:GetAttribute("AutoDrive") ~= false then
        LocalPlayer:SetAttribute("AutoDrive", false)
    end

    local order = AppController.CurrentOrder
    local state = AppController.JobState
    local target, label, mode = activeTarget(order, state)
    if mode == "hold" then
        stopDrive()
        return label
    end
    if not target or typeof(target) ~= "Vector3" then
        setInputs(0, 0, false)
        return label
    end

    local vehicle, root = getVehicle()
    if not vehicle then
        setInputs(0, 0, false)
        return "NAIK MOTOR TERLEBIH DAHULU"
    end

    local points = routeSnapshot(target, order)
    if not points then
        stopDrive()
        return "MENUNGGU RUTE JALAN"
    end

    local position = flat(root.Position)
    local destinationDistance = (flat(target) - position).Magnitude
    if destinationDistance <= 5 then
        stopDrive()
        return "TIBA DI TITIK"
    end

    local index, projected, crossTrack = findProgress(points, position)
    -- Chassis pada kendaraan game ini dapat Anchored; AssemblyLinearVelocity
    -- tidak selalu mencerminkan gerak. Ukur perpindahan PrimaryPart langsung.
    local now = os.clock()
    if lastRootPosition and lastSpeedSampleAt and now > lastSpeedSampleAt then
        local deltaTime = now - lastSpeedSampleAt
        local instantaneous = (position - lastRootPosition).Magnitude / deltaTime
        measuredSpeed = measuredSpeed + (instantaneous - measuredSpeed) * math.clamp(deltaTime * 5, 0, 1)
    else
        measuredSpeed = 0
    end
    lastRootPosition = position
    lastSpeedSampleAt = now
    local speed = measuredSpeed
    local lookAhead = math.clamp(8 + speed * 0.55, 9, 20)
    local aimPoint, pathDirection = pointAlong(points, index, projected, lookAhead)

    local forward = flat(root.CFrame.LookVector)
    if forward.Magnitude < 0.01 then
        stopDrive()
        return "ARAH MOTOR TIDAK TERBACA"
    end
    forward = forward.Unit

    local toAim = aimPoint - position
    if toAim.Magnitude < 0.5 then toAim = pathDirection end
    local desired = toAim.Unit
    local cross = forward.X * desired.Z - forward.Z * desired.X
    local dot = math.clamp(forward:Dot(desired), -1, 1)
    local headingError = math.atan2(cross, dot)

    -- Progressive steering with a small cross-track correction; clamp to avoid snap turns.
    local crossTrackCorrection = math.clamp(crossTrack * 0.025, 0, 0.35)
    local steer = math.clamp(headingError * 1.45, -1, 1)
    if crossTrack > 3 then
        steer = math.clamp(steer + math.sign(cross) * crossTrackCorrection, -1, 1)
    end

    -- Reduce speed for corners and the final approach.
    local cornerFactor = math.clamp(1 - math.abs(headingError) * 0.42, 0.48, 1)
    local approachFactor = math.clamp(destinationDistance / 24, 0.35, 1)
    local targetSpeed = math.min(maxSpeed, tonumber(vehicle:GetAttribute("EffectiveSpeed")) or maxSpeed)
        * math.min(cornerFactor, approachFactor)

    -- Stop if the route is obstructed; do not blindly accelerate into traffic.
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclusions = {vehicle}
    if LocalPlayer.Character then exclusions[#exclusions + 1] = LocalPlayer.Character end
    params.FilterDescendantsInstances = exclusions
    local obstruction = workspace:Raycast(root.Position + Vector3.new(0, 2, 0),
        forward * math.clamp(speed * 0.65 + 8, 10, 24), params)
    if obstruction and obstruction.Normal.Y < 0.65 then
        local distance = (obstruction.Position - root.Position).Magnitude
        if distance < 9 then
            stopDrive()
            return "TERHALANG - MENUNGGU"
        end
        targetSpeed = math.min(targetSpeed, math.max(5, distance * 1.2))
    end

    if speed > targetSpeed + 3 then
        setInputs(0, steer, true)
    else
        local throttle = math.clamp((targetSpeed - speed + 4) / math.max(maxSpeed, 10), 0.12, 1)
        setInputs(throttle, math.abs(steer) < 0.035 and 0 or steer, false)
    end

    return string.format("%s | %.0f/%.0f | belok %.0f°", label, speed, targetSpeed,
        math.deg(headingError))
end

-- Standalone Onyx dashboard. Palette and hierarchy follow the actual Onyx core.
local guiRoot
if type(gethui) == "function" then
    local ok, hidden = pcall(gethui)
    if ok and hidden then guiRoot = hidden end
end
guiRoot = guiRoot or LocalPlayer:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui")
screen.Name = GUI_NAME
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 100000
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = guiRoot

local function round(obj, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px)
    c.Parent = obj
end

local function addStroke(obj, color, thickness)
    local st = Instance.new("UIStroke")
    st.Color = color
    st.Thickness = thickness or 1
    st.Parent = obj
end

local function makeLabel(parent, name, value, pos, size, font, textSize, color)
    local obj = Instance.new("TextLabel")
    obj.Name = name
    obj.BackgroundTransparency = 1
    obj.Position = pos
    obj.Size = size
    obj.Font = font
    obj.Text = value
    obj.TextSize = textSize
    obj.TextColor3 = color
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.Parent = parent
    return obj
end

local panel = Instance.new("Frame")
panel.Name = "OnyxDashboard"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Size = UDim2.fromOffset(350, 370)
panel.Position = UDim2.new(0.5, 0, 0.52, 0)
panel.BackgroundColor3 = Color3.fromRGB(9, 14, 25)
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Parent = screen
round(panel, 13)
addStroke(panel, Color3.fromRGB(42, 65, 88), 1.4)
local bgGradient = Instance.new("UIGradient")
bgGradient.Rotation = 90
bgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(17, 29, 47)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 13, 23))
})
bgGradient.Parent = panel

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(13, 23, 37)
header.BorderSizePixel = 0
header.Parent = panel

local logo = Instance.new("Frame")
logo.Size = UDim2.fromOffset(30, 30)
logo.Position = UDim2.fromOffset(12, 9)
logo.BackgroundColor3 = Color3.fromRGB(13, 148, 136)
logo.BorderSizePixel = 0
logo.Parent = header
round(logo, 9)
local logoText = makeLabel(logo, "LogoText", "O", UDim2.fromScale(0, 0),
    UDim2.fromScale(1, 1), Enum.Font.GothamBlack, 18, Color3.fromRGB(240, 255, 252))
logoText.TextXAlignment = Enum.TextXAlignment.Center
makeLabel(header, "Brand", "ONYX", UDim2.fromOffset(51, 6),
    UDim2.fromOffset(90, 19), Enum.Font.GothamBlack, 14, Color3.fromRGB(238, 244, 255))
makeLabel(header, "Subtitle", "ROJEK AUTO NAV", UDim2.fromOffset(52, 25),
    UDim2.fromOffset(140, 13), Enum.Font.GothamBold, 8, Color3.fromRGB(106, 190, 183))

local minimize = Instance.new("TextButton")
minimize.Name = "Minimize"
minimize.Size = UDim2.fromOffset(28, 27)
minimize.Position = UDim2.new(1, -65, 0, 10)
minimize.BackgroundColor3 = Color3.fromRGB(31, 49, 66)
minimize.BorderSizePixel = 0
minimize.Text = "—"
minimize.TextColor3 = Color3.fromRGB(220, 230, 240)
minimize.TextSize = 15
minimize.Font = Enum.Font.GothamBlack
minimize.Parent = header
round(minimize, 7)

local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.fromOffset(28, 27)
close.Position = UDim2.new(1, -32, 0, 10)
close.BackgroundColor3 = Color3.fromRGB(145, 45, 55)
close.BorderSizePixel = 0
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 18
close.Font = Enum.Font.GothamBold
close.Parent = header
round(close, 7)

local rail = Instance.new("Frame")
rail.Name = "SideRail"
rail.Position = UDim2.fromOffset(0, 48)
rail.Size = UDim2.new(0, 56, 1, -48)
rail.BackgroundColor3 = Color3.fromRGB(11, 20, 33)
rail.BorderSizePixel = 0
rail.Parent = panel
local railAccent = Instance.new("Frame")
railAccent.Position = UDim2.fromOffset(0, 12)
railAccent.Size = UDim2.fromOffset(3, 34)
railAccent.BackgroundColor3 = Color3.fromRGB(13, 180, 157)
railAccent.BorderSizePixel = 0
railAccent.Parent = rail
round(railAccent, 2)
local railIcon = makeLabel(rail, "NavigationIcon", "⌖", UDim2.fromOffset(0, 10),
    UDim2.new(1, 0, 0, 36), Enum.Font.GothamBold, 22, Color3.fromRGB(104, 235, 205))
railIcon.TextXAlignment = Enum.TextXAlignment.Center
makeLabel(rail, "ToolsLabel", "TOOLS", UDim2.fromOffset(0, 48),
    UDim2.new(1, 0, 0, 14), Enum.Font.GothamBold, 7, Color3.fromRGB(100, 125, 148)).TextXAlignment = Enum.TextXAlignment.Center

local content = Instance.new("Frame")
content.Name = "Content"
content.Position = UDim2.fromOffset(56, 48)
content.Size = UDim2.new(1, -56, 1, -48)
content.BackgroundTransparency = 1
content.Parent = panel

makeLabel(content, "Eyebrow", "AUTOMATION  /  ROJEK SIMULATOR",
    UDim2.fromOffset(14, 12), UDim2.new(1, -28, 0, 14),
    Enum.Font.GothamBold, 8, Color3.fromRGB(106, 190, 183))
makeLabel(content, "PageTitle", "Auto Navigation",
    UDim2.fromOffset(14, 29), UDim2.new(1, -28, 0, 25),
    Enum.Font.GothamBlack, 18, Color3.fromRGB(238, 244, 255))
makeLabel(content, "Description", "Automatic route following for accepted orders.",
    UDim2.fromOffset(14, 54), UDim2.new(1, -28, 0, 18),
    Enum.Font.Gotham, 9, Color3.fromRGB(151, 169, 190))

local hero = Instance.new("Frame")
hero.Name = "StatusCard"
hero.Position = UDim2.fromOffset(12, 82)
hero.Size = UDim2.new(1, -24, 0, 76)
hero.BackgroundColor3 = Color3.fromRGB(17, 43, 54)
hero.BorderSizePixel = 0
hero.Parent = content
round(hero, 10)
local heroGradient = Instance.new("UIGradient")
heroGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 67, 72)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 34, 53))
})
heroGradient.Parent = hero
makeLabel(hero, "StatusCaption", "NAVIGATION STATUS",
    UDim2.fromOffset(12, 9), UDim2.new(1, -24, 0, 13),
    Enum.Font.GothamBold, 8, Color3.fromRGB(129, 210, 196))
local status = makeLabel(hero, "Status", "STANDBY  /  MANUAL ORDER",
    UDim2.fromOffset(12, 28), UDim2.new(1, -24, 0, 23),
    Enum.Font.GothamBlack, 11, Color3.fromRGB(238, 244, 255))
status.TextWrapped = true
makeLabel(hero, "StatusHint", "Accept or reject every order yourself.",
    UDim2.fromOffset(12, 54), UDim2.new(1, -24, 0, 13),
    Enum.Font.Gotham, 8, Color3.fromRGB(166, 194, 201))

local toggle = Instance.new("TextButton")
toggle.Name = "AutoNavToggle"
toggle.Position = UDim2.fromOffset(12, 169)
toggle.Size = UDim2.new(1, -24, 0, 40)
toggle.BackgroundColor3 = Color3.fromRGB(13, 148, 136)
toggle.BorderSizePixel = 0
toggle.Text = "START AUTO NAV"
toggle.TextColor3 = Color3.fromRGB(245, 255, 253)
toggle.TextSize = 11
toggle.Font = Enum.Font.GothamBlack
toggle.Parent = content
round(toggle, 9)
addStroke(toggle, Color3.fromRGB(70, 205, 184), 1)

local speedCard = Instance.new("Frame")
speedCard.Name = "SpeedCard"
speedCard.Position = UDim2.fromOffset(12, 220)
speedCard.Size = UDim2.new(1, -24, 0, 72)
speedCard.BackgroundColor3 = Color3.fromRGB(14, 25, 40)
speedCard.BorderSizePixel = 0
speedCard.Parent = content
round(speedCard, 9)
addStroke(speedCard, Color3.fromRGB(42, 65, 88), 1)
makeLabel(speedCard, "SpeedCaption", "TARGET SPEED LIMIT",
    UDim2.fromOffset(12, 8), UDim2.fromOffset(145, 13),
    Enum.Font.GothamBold, 8, Color3.fromRGB(130, 153, 177))
local speedLabel = makeLabel(speedCard, "SpeedValue", tostring(maxSpeed),
    UDim2.fromOffset(12, 24), UDim2.fromOffset(100, 33),
    Enum.Font.GothamBlack, 24, Color3.fromRGB(104, 235, 205))
makeLabel(speedCard, "SpeedUnit", "STUDS / SEC  •  MAX 60",
    UDim2.fromOffset(13, 55), UDim2.fromOffset(145, 12),
    Enum.Font.GothamBold, 7, Color3.fromRGB(100, 125, 148))

local slower = Instance.new("TextButton")
slower.Name = "SpeedDown"
slower.Position = UDim2.new(1, -88, 0, 17)
slower.Size = UDim2.fromOffset(32, 38)
slower.BackgroundColor3 = Color3.fromRGB(31, 49, 66)
slower.BorderSizePixel = 0
slower.Text = "−"
slower.TextColor3 = Color3.fromRGB(238, 244, 255)
slower.TextSize = 19
slower.Font = Enum.Font.GothamBold
slower.Parent = speedCard
round(slower, 7)

local faster = Instance.new("TextButton")
faster.Name = "SpeedUp"
faster.Position = UDim2.new(1, -48, 0, 17)
faster.Size = UDim2.fromOffset(36, 38)
faster.BackgroundColor3 = Color3.fromRGB(13, 148, 136)
faster.BorderSizePixel = 0
faster.Text = "+"
faster.TextColor3 = Color3.fromRGB(245, 255, 253)
faster.TextSize = 19
faster.Font = Enum.Font.GothamBold
faster.Parent = speedCard
round(faster, 7)

makeLabel(content, "Footer", "ONYX SYSTEMS  •  INDEPENDENT MODULE",
    UDim2.fromOffset(14, 304), UDim2.new(1, -28, 0, 13),
    Enum.Font.GothamBold, 7, Color3.fromRGB(76, 112, 133))

-- Restore bubble follows Onyx's floating mini-button pattern.
local miniButton = Instance.new("TextButton")
miniButton.Name = "OnyxMiniButton"
miniButton.Size = UDim2.fromOffset(56, 56)
miniButton.Position = UDim2.new(0, 18, 0.55, 0)
miniButton.BackgroundColor3 = Color3.fromRGB(12, 24, 40)
miniButton.BorderSizePixel = 0
miniButton.Text = "ONYX"
miniButton.TextColor3 = Color3.fromRGB(226, 255, 250)
miniButton.TextSize = 10
miniButton.Font = Enum.Font.GothamBlack
miniButton.Visible = false
miniButton.ZIndex = 50
miniButton.Parent = screen
round(miniButton, 28)
addStroke(miniButton, Color3.fromRGB(13, 180, 157), 2)
local miniGradient = Instance.new("UIGradient")
miniGradient.Rotation = 35
miniGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(17, 67, 77)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12, 24, 40)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 148, 136))
})
miniGradient.Parent = miniButton

local function refreshSpeed()
    speedLabel.Text = tostring(maxSpeed)
end

toggle.Activated:Connect(function()
    enabled = not enabled
    if enabled then
        LocalPlayer:SetAttribute("AutoDrive", false)
        routeKey = nil
        progressIndex = 1
        lastRootPosition = nil
        lastSpeedSampleAt = nil
        measuredSpeed = 0
        toggle.Text = "STOP AUTO NAV"
        toggle.BackgroundColor3 = Color3.fromRGB(145, 45, 55)
        status.Text = "INITIALIZING  /  CHECKING ROUTE"
    else
        toggle.Text = "START AUTO NAV"
        toggle.BackgroundColor3 = Color3.fromRGB(13, 148, 136)
        setInputs(0, 0, false)
        status.Text = "STANDBY  /  MANUAL ORDER"
    end
end)

slower.Activated:Connect(function()
    maxSpeed = math.max(10, maxSpeed - 2)
    refreshSpeed()
end)
faster.Activated:Connect(function()
    maxSpeed = math.min(60, maxSpeed + 2)
    refreshSpeed()
end)

minimize.Activated:Connect(function()
    panel.Visible = false
    miniButton.Visible = true
end)
miniButton.Activated:Connect(function()
    miniButton.Visible = false
    panel.Visible = true
end)

-- Drag the dashboard by its title bar.
local dragging, dragInput, dragStart, startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

local function cleanup()
    if not alive then return end
    alive = false
    enabled = false
    if renderBound then
        RunService:UnbindFromRenderStep(BIND_NAME)
        renderBound = false
    end
    LocalPlayer:SetAttribute("AutoDrive", false)
    setInputs(0, 0, false)
    if screen and screen.Parent then screen:Destroy() end
end

close.Activated:Connect(cleanup)
RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Input.Value + 2, function()
    if not alive then return end
    if enabled then
        local ok, result = pcall(driveStep)
        if ok then
            lastStatus = result
            status.Text = "STATUS: " .. result
            status.TextColor3 = result:find("TERHALANG", 1, true)
                and Color3.fromRGB(245, 190, 100)
                or Color3.fromRGB(190, 225, 215)
        else
            stopDrive()
            status.Text = "ERROR: " .. tostring(result)
            status.TextColor3 = Color3.fromRGB(255, 125, 125)
        end
    else
        status.Text = "STANDBY  /  MANUAL ORDER"
        status.TextColor3 = Color3.fromRGB(205, 215, 225)
    end
end)
renderBound = true

refreshSpeed()
status.Text = "STATUS: SIAP - TERIMA ORDER SECARA MANUAL"
