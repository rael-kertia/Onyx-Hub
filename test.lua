-- ONYX | SANTA GIFT AUTO TELEPORT
-- INDO KOST CHRISTMAS EVENT
-- ON/OFF | MINIMIZE | FORCE STOP

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local env = getgenv()

if type(env.ONYX_SANTA_STOP) == "function" then
    pcall(env.ONYX_SANTA_STOP)
end

local running, stopped, busy = false, false, false
local connections = {}
local visited = setmetatable({}, {__mode = "k"})
local firstGift = true

local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections, c)
    return c
end

local function getRoot()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getSentuh(model)
    if not model or not model.Parent then return nil end
    local part = model:FindFirstChild("Sentuh", true)
    return part and part:IsA("BasePart") and part or nil
end

local function findNextGift(folder)
    if not folder then return nil end
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") and not visited[model] then
            local touch = getSentuh(model)
            if touch then return model, touch end
        end
    end
    return nil
end

-- GUI
local old = playerGui:FindFirstChild("OnyxSantaCollector")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "OnyxSantaCollector"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(225, 135)
frame.Position = UDim2.new(0.5, -112, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(17, 20, 29)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(40, 180, 150)
outline.Thickness = 1.2
outline.Parent = frame

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 35)
header.BackgroundColor3 = Color3.fromRGB(25, 31, 43)
header.BorderSizePixel = 0
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -85, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "ONYX  |  SANTA GIFT"
title.TextColor3 = Color3.fromRGB(220, 245, 240)
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(25, 25)
minimize.Position = UDim2.new(1, -58, 0, 5)
minimize.BackgroundColor3 = Color3.fromRGB(55, 70, 85)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 14
minimize.Parent = header
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 6)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(25, 25)
close.Position = UDim2.new(1, -29, 0, 5)
close.BackgroundColor3 = Color3.fromRGB(145, 45, 55)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBlack
close.TextSize = 12
close.Parent = header
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -20, 0, 32)
toggle.Position = UDim2.fromOffset(10, 48)
toggle.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
toggle.BorderSizePixel = 0
toggle.Text = "AUTO KADO: OFF"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 11
toggle.Parent = frame
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 35)
status.Position = UDim2.fromOffset(10, 88)
status.BackgroundTransparency = 1
status.Text = "Menunggu aktivasi"
status.TextColor3 = Color3.fromRGB(170, 185, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextWrapped = true
status.Parent = frame

local bubble = Instance.new("TextButton")
bubble.Name = "OnyxBubble"
bubble.Size = UDim2.fromOffset(48, 48)
bubble.Position = UDim2.new(1, -65, 0.5, -24)
bubble.BackgroundColor3 = Color3.fromRGB(17, 20, 29)
bubble.Text = "Onyx"
bubble.TextColor3 = Color3.fromRGB(75, 220, 180)
bubble.Font = Enum.Font.GothamBold
bubble.TextSize = 11
bubble.Visible = false
bubble.Parent = gui
Instance.new("UICorner", bubble).CornerRadius = UDim.new(1, 0)
local bubbleStroke = Instance.new("UIStroke")
bubbleStroke.Color = Color3.fromRGB(40, 180, 150)
bubbleStroke.Thickness = 1.5
bubbleStroke.Parent = bubble

local function setStatus(message)
    if status and status.Parent then status.Text = message end
end

local function setRunning(value)
    if stopped then return end
    running = value
    toggle.Text = value and "AUTO KADO: ON" or "AUTO KADO: OFF"
    toggle.BackgroundColor3 = value and Color3.fromRGB(5, 130, 95)
        or Color3.fromRGB(127, 29, 29)
    if value then
        setStatus("Mendeteksi hadiah Santa...")
        visited = setmetatable({}, {__mode = "k"})
        firstGift = true
    else
        visited = setmetatable({}, {__mode = "k"})
        firstGift = true
        setStatus("Auto Kado dihentikan")
    end
end

local function forceStop()
    if stopped then return end
    stopped, running = true, false
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(connections)
    if gui and gui.Parent then gui:Destroy() end
    if env.ONYX_SANTA_STOP == forceStop then env.ONYX_SANTA_STOP = nil end
end
env.ONYX_SANTA_STOP = forceStop

connect(close.Activated, forceStop)
connect(toggle.Activated, function() setRunning(not running) end)
connect(minimize.Activated, function()
    frame.Visible = false
    bubble.Visible = true
end)
connect(bubble.Activated, function()
    bubble.Visible = false
    frame.Visible = true
end)

-- Drag panel
local dragging, dragStart, startPosition = false, nil, nil
connect(header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPosition = true, input.Position, frame.Position
    end
end)
connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
connect(UIS.InputChanged, function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

-- Worker: dekati hadiah dengan berjalan menggunakan PathfindingService
local folder = Workspace:WaitForChild("KadoSanta", 15)

local function walkToGift(model, touch)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = getRoot()
    if not humanoid or not root or humanoid.Health <= 0 then
        return false
    end

    local path = PathfindingService:CreatePath({
        AgentRadius = 2,
        AgentHeight = 5,
        AgentCanJump = true,
        AgentCanClimb = true,
        WaypointSpacing = 4
    })

    local computed = pcall(function()
        path:ComputeAsync(root.Position, touch.Position)
    end)

    if not computed or path.Status ~= Enum.PathStatus.Success then
        setStatus("Jalur tidak ditemukan | Mencoba lagi...")
        return false
    end

    local waypoints = path:GetWaypoints()
    for _, waypoint in ipairs(waypoints) do
        if stopped or not running or not model.Parent or not touch.Parent then
            return false
        end

        character = player.Character
        humanoid = character and character:FindFirstChildOfClass("Humanoid")
        root = getRoot()
        if not humanoid or not root or humanoid.Health <= 0 then
            return false
        end

        if waypoint.Action == Enum.PathWaypointAction.Jump then
            humanoid.Jump = true
        end

        humanoid:MoveTo(waypoint.Position)
        local deadline = os.clock() + 5
        repeat
            task.wait(0.1)
            root = getRoot()
            if not root or not model.Parent then break end
        until (root.Position - waypoint.Position).Magnitude <= 3
            or os.clock() >= deadline
            or stopped or not running

        if not root or (root.Position - waypoint.Position).Magnitude > 5 then
            return false
        end
    end

    if stopped or not running or not model.Parent or not touch.Parent then
        return false
    end

    -- Langkah terakhir: bergerak mendekati part Sentuh secara normal.
    humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false end
    humanoid:MoveTo(touch.Position)
    local deadline = os.clock() + 3
    while running and not stopped and model.Parent and os.clock() < deadline do
        root = getRoot()
        if not root then break end
        if (root.Position - touch.Position).Magnitude <= 4 then
            task.wait(1)
            break
        end
        task.wait(0.1)
    end

    return not model.Parent
end

task.spawn(function()
    while not stopped do
        if running and not busy then
            if not folder or not folder.Parent then
                folder = Workspace:FindFirstChild("KadoSanta")
            end

            local model, touch = findNextGift(folder)
            if model and touch then
                busy = true
                local collected = false
                if firstGift then
                    -- Hadiah pertama tetap memakai teleport karena sudah terbukti berhasil.
                    setStatus("Teleport ke hadiah Santa pertama...")
                    local root = getRoot()
                    if root and model.Parent and touch.Parent then
                        root.CFrame = touch.CFrame * CFrame.new(0, 3, 0)
                        local deadline = os.clock() + 2.5
                        while running and not stopped and model.Parent and os.clock() < deadline do
                            task.wait(0.1)
                        end
                        collected = not model.Parent
                    end
                    -- Jangan beralih ke pathfinding sebelum hadiah pertama benar-benar terambil.
                    if collected then
                        firstGift = false
                    end
                else
                    setStatus("Berjalan menuju hadiah Santa...")
                    collected = walkToGift(model, touch)
                end

                if collected or not model.Parent then
                    visited[model] = true
                    setStatus("Hadiah diambil | Mencari berikutnya...")
                    task.wait(0.25)
                else
                    setStatus("Belum terambil | Mencoba lagi...")
                    task.wait(0.8)
                end
                busy = false
            else
                setStatus("Mencari hadiah Santa...")
                task.wait(0.25)
            end
        else
            task.wait(0.1)
        end
    end
end)

setStatus(folder and "Siap | Tekan AUTO KADO untuk mulai"
    or "Folder KadoSanta tidak ditemukan")
