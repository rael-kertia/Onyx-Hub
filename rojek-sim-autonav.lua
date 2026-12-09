-- ROJEK SIMULATOR - AUTO NAVIGATION | ONYX HUB INTEGRATION
-- Requires Onyx Hub to be running first.
-- Uses the game's initialized AutoDriveController; no order remotes are called.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer


local playerScripts = LocalPlayer:WaitForChild("PlayerScripts", 15)
assert(playerScripts, "PlayerScripts tidak ditemukan")
local rojekClient = playerScripts:WaitForChild("RojekClient", 15)
assert(rojekClient, "RojekClient tidak ditemukan")
local appModule = rojekClient:WaitForChild("AppController", 15)
assert(appModule and appModule:IsA("ModuleScript"), "AppController tidak ditemukan")

local requireOk, AppController = pcall(require, appModule)
assert(requireOk and type(AppController) == "table",
    "Gagal membaca AppController: " .. tostring(AppController))

local PICKUP_STATES = {
    ToPickup = true,
    AtPickup = true,
    PickupProcessing = true
}
local DROPOFF_STATES = {
    ToDropoff = true,
    AtDropoff = true
}

-- Find the actual Onyx Hub page container; do not create a second GUI.
local onyxScroll
local playerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
assert(playerGui, "PlayerGui tidak ditemukan")

for attempt = 1, 100 do
    local onyxGui = playerGui:FindFirstChild("RaelsTricksV18")
    if onyxGui then
        onyxScroll = onyxGui:FindFirstChild("FeatureScroll", true)
        if onyxScroll and onyxScroll:IsA("ScrollingFrame") then
            break
        end
    end
    task.wait(0.2)
end
assert(onyxScroll, "GUI Onyx Hub RaelsTricksV18 / FeatureScroll tidak ditemukan di PlayerGui.")

local function removeOldControls()
    for _, name in ipairs({
        "OnyxRojekAutomationTitle",
        "OnyxRojekAutomationStatus",
        "OnyxRojekAutomationToggle",
        "OnyxRojekAutomationBoost"
    }) do
        local old = onyxScroll:FindFirstChild(name)
        if old then old:Destroy() end
    end
end
removeOldControls()

local enabled = false
local running = true
local lastDriveState = nil

local function setDriveAttribute(value)
    value = value == true
    if lastDriveState ~= value or LocalPlayer:GetAttribute("AutoDrive") ~= value then
        LocalPlayer:SetAttribute("AutoDrive", value)
        lastDriveState = value
    end
end

local function makeControl(name, text, order)
    local button = Instance.new("TextButton")
    button.Name = name
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -24, 0, 40)
    button.BackgroundColor3 = Color3.fromRGB(22, 36, 54)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(225, 239, 250)
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.TextWrapped = true
    button.AutoButtonColor = true
    button.Parent = onyxScroll

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(44, 70, 91)
    stroke.Thickness = 1
    stroke.Parent = button
    return button
end

local titleButton = makeControl("OnyxRojekAutomationTitle", "ROJEK SIMULATOR  |  AUTO NAVIGATION", 900)
titleButton.Active = false
titleButton.AutoButtonColor = false
titleButton.BackgroundColor3 = Color3.fromRGB(17, 43, 54)
titleButton.TextColor3 = Color3.fromRGB(105, 235, 205)

local statusButton = makeControl("OnyxRojekAutomationStatus", "STATUS: OFF", 901)
statusButton.Active = false
statusButton.AutoButtonColor = false

local toggleButton = makeControl("OnyxRojekAutomationToggle", "AUTO NAV: OFF", 902)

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

    local validOrder = typeof(target) == "Vector3"
    local drive = enabled and validOrder
    setDriveAttribute(drive)

    if not enabled then
        toggleButton.Text = "AUTO NAV: OFF"
        toggleButton.BackgroundColor3 = Color3.fromRGB(22, 36, 54)
        statusButton.Text = "STATUS: OFF - navigasi nonaktif"
        statusButton.TextColor3 = Color3.fromRGB(190, 195, 205)
    elseif drive then
        toggleButton.Text = "AUTO NAV: ON"
        toggleButton.BackgroundColor3 = Color3.fromRGB(25, 105, 78)
        statusButton.Text = "STATUS: NAVIGASI " .. tostring(state)
        statusButton.TextColor3 = Color3.fromRGB(125, 225, 165)
    else
        toggleButton.Text = "AUTO NAV: ON"
        toggleButton.BackgroundColor3 = Color3.fromRGB(25, 105, 78)
        statusButton.Text = "STATUS: MENUNGGU ORDER DITERIMA"
        statusButton.TextColor3 = Color3.fromRGB(235, 205, 120)
    end

end

toggleButton.Activated:Connect(function()
    enabled = not enabled
    refresh()
end)


local function cleanup()
    if not running then return end
    running = false
    enabled = false
    setDriveAttribute(false)
    for _, object in ipairs({
        titleButton, statusButton, toggleButton
    }) do
        if object and object.Parent then object:Destroy() end
    end
end

-- Stop safely if the Onyx page is removed.
onyxScroll.AncestryChanged:Connect(function(_, parent)
    if not parent then cleanup() end
end)

setDriveAttribute(false)
refresh()

-- New controls are registered by Onyx Hub's FeatureScroll.ChildAdded hook.
-- Open the Automation page so the inserted controls are immediately visible.
task.defer(function()
    task.wait(0.15)
    local navButton = playerGui:FindFirstChild("RaelsTricksV18")
        and playerGui.RaelsTricksV18:FindFirstChild("Nav_Automation", true)
    if navButton and navButton:IsA("GuiButton") then
        navButton:Activate()
    end
end)

task.spawn(function()
    while running and onyxScroll.Parent do
        local ok, err = pcall(refresh)
        if not ok then
            setDriveAttribute(false)
            statusButton.Text = "ERROR: " .. tostring(err)
            statusButton.TextColor3 = Color3.fromRGB(255, 125, 125)
        end
        task.wait(0.2)
    end
    cleanup()
end)
