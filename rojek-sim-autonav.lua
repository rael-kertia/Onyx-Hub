-- ROJEK SIMULATOR - AUTO NAVIGATION ONLY
-- Uses the game's initialized AutoDriveController.
-- Does not accept/reject orders and does not invoke remotes.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, parent = pcall(gethui)
        if ok and parent then
            return parent
        end
    end
    return CoreGui
end

local playerScripts = LocalPlayer:WaitForChild("PlayerScripts", 15)
assert(playerScripts, "PlayerScripts tidak ditemukan")

local rojekClient = playerScripts:WaitForChild("RojekClient", 15)
assert(rojekClient, "RojekClient tidak ditemukan")

local appModule = rojekClient:WaitForChild("AppController", 15)
assert(appModule and appModule:IsA("ModuleScript"), "AppController tidak ditemukan")

local requireOk, AppController = pcall(require, appModule)
assert(requireOk and type(AppController) == "table", "Gagal membaca AppController: " .. tostring(AppController))

local PICKUP_STATES = {
    ToPickup = true,
    AtPickup = true,
    PickupProcessing = true
}

local DROPOFF_STATES = {
    ToDropoff = true,
    AtDropoff = true
}

local GUI_NAME = "RojekAutoNavigation"
local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild(GUI_NAME)
if oldGui then
    oldGui:Destroy()
end

local enabled = false
local running = true
local lastDriveState = false

local function setDriveAttribute(value)
    value = value == true
    if lastDriveState ~= value or LocalPlayer:GetAttribute("AutoDrive") ~= value then
        LocalPlayer:SetAttribute("AutoDrive", value)
        lastDriveState = value
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.DisplayOrder = 9999
gui.Parent = guiParent

local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.Size = UDim2.fromOffset(230, 104)
frame.Position = UDim2.new(0.5, -115, 0.72, 0)
frame.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 9)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 24)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "ROJEK AUTO NAV"
title.TextColor3 = Color3.fromRGB(245, 245, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 22)
status.Position = UDim2.fromOffset(10, 30)
status.BackgroundTransparency = 1
status.Text = "OFF - navigasi nonaktif"
status.TextColor3 = Color3.fromRGB(190, 195, 205)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Name = "Toggle"
toggle.Size = UDim2.new(1, -54, 0, 34)
toggle.Position = UDim2.fromOffset(10, 60)
toggle.BackgroundColor3 = Color3.fromRGB(55, 105, 170)
toggle.Text = "AUTO NAV: OFF"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 12
toggle.Parent = frame
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 6)

local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.fromOffset(30, 34)
close.Position = UDim2.new(1, -40, 0, 60)
close.BackgroundColor3 = Color3.fromRGB(145, 55, 55)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 12
close.Parent = frame
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)

local function refresh()
    local order = AppController.CurrentOrder
    local state = AppController.JobState
    local target

    if type(order) == "table" and order.OrderId ~= nil then
        if PICKUP_STATES[state] then
            target = order.PickupPosition
        elseif DROPOFF_STATES[state] then
            target = order.DropoffPosition
        end
    end

    local hasValidActiveOrder = target ~= nil and typeof(target) == "Vector3"
    local drive = enabled and hasValidActiveOrder
    setDriveAttribute(drive)

    if not enabled then
        toggle.Text = "AUTO NAV: OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(55, 105, 170)
        status.Text = "OFF - navigasi nonaktif"
        status.TextColor3 = Color3.fromRGB(190, 195, 205)
    elseif drive then
        toggle.Text = "AUTO NAV: ON"
        toggle.BackgroundColor3 = Color3.fromRGB(35, 135, 85)
        status.Text = "Mengikuti order: " .. tostring(state)
        status.TextColor3 = Color3.fromRGB(125, 225, 165)
    else
        toggle.Text = "AUTO NAV: ON"
        toggle.BackgroundColor3 = Color3.fromRGB(35, 135, 85)
        status.Text = "Menunggu order aktif yang diterima"
        status.TextColor3 = Color3.fromRGB(235, 205, 120)
    end
end

toggle.Activated:Connect(function()
    enabled = not enabled
    refresh()
end)

local function cleanup()
    running = false
    enabled = false
    setDriveAttribute(false)
    if gui then
        gui:Destroy()
    end
end

close.Activated:Connect(cleanup)

-- Start safely disabled; native AutoDrive otherwise has a free-roam fallback
-- when CurrentOrder is absent.
setDriveAttribute(false)
refresh()

task.spawn(function()
    while running and gui.Parent do
        local ok, err = pcall(refresh)
        if not ok then
            setDriveAttribute(false)
            status.Text = "ERROR: " .. tostring(err)
            status.TextColor3 = Color3.fromRGB(255, 125, 125)
        end
        task.wait(0.2)
    end
    setDriveAttribute(false)
end)
