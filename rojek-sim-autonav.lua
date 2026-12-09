-- ROJEK SIMULATOR - AUTO NAVIGATION | ONYX HUB INTEGRATION
-- Requires Onyx Hub to be running first.
-- Uses the game's initialized AutoDriveController; no order remotes are called.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local function getGuiParent()
    if type(gethui) == "function" then
        local ok, parent = pcall(gethui)
        if ok and parent then return parent end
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
local guiParent = getGuiParent()
local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
local roots = {guiParent, CoreGui, playerGui}

for attempt = 1, 100 do
    for _, root in ipairs(roots) do
        if root then
            local onyxGui = root:FindFirstChild("RaelsTricksV18")
            if onyxGui then
                onyxScroll = onyxGui:FindFirstChild("FeatureScroll", true)
                if onyxScroll and onyxScroll:IsA("ScrollingFrame") then
                    break
                end
            end
        end
    end
    if onyxScroll then break end
    task.wait(0.2)
end
assert(onyxScroll, "Onyx Hub belum aktif atau FeatureScroll tidak ditemukan. Jalankan Onyx Hub lebih dulu.")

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
local boostEnabled = true
local running = true
local lastDriveState = nil
local BOOST_MULTIPLIER = 1.35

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
local boostButton = makeControl("OnyxRojekAutomationBoost", "ACCEL ASSIST x1.35: ON", 903)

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

    boostButton.Text = boostEnabled
        and "ACCEL ASSIST x1.35: ON"
        or "ACCEL ASSIST: OFF"
    boostButton.BackgroundColor3 = boostEnabled
        and Color3.fromRGB(24, 65, 78)
        or Color3.fromRGB(22, 36, 54)
end

toggleButton.Activated:Connect(function()
    enabled = not enabled
    refresh()
end)

boostButton.Activated:Connect(function()
    boostEnabled = not boostEnabled
    refresh()
end)

-- Adds acceleration response after the game's own AutoDrive callback.
-- Braking and steering values are never overwritten.
RunService:BindToRenderStep("OnyxRojekAccelerationAssist", Enum.RenderPriority.Last.Value, function()
    if not running or not enabled or not boostEnabled then return end
    if LocalPlayer:GetAttribute("AutoDrive") ~= true then return end

    local inputController = nil
    -- The game controller owns these inputs; locate its live module table without
    -- reinitializing AutoDriveController or touching order state.
    local vehicleControllerModule = rojekClient:FindFirstChild("VehicleInputController")
    if vehicleControllerModule and vehicleControllerModule:IsA("ModuleScript") then
        local ok, result = pcall(require, vehicleControllerModule)
        if ok and type(result) == "table" then
            inputController = result
        end
    end

    if inputController and not inputController.KeyBrake then
        local throttle = tonumber(inputController.TouchThrottle)
        if throttle and throttle > 0 then
            inputController.TouchThrottle = math.clamp(throttle * BOOST_MULTIPLIER, 0, 1)
        end
    end
end)

local function cleanup()
    if not running then return end
    running = false
    enabled = false
    setDriveAttribute(false)
    pcall(function()
        RunService:UnbindFromRenderStep("OnyxRojekAccelerationAssist")
    end)
    for _, object in ipairs({
        titleButton, statusButton, toggleButton, boostButton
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
