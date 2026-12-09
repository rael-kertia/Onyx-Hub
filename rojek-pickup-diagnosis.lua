-- Rojek Simulator: pickup interaction diagnosis
-- Read-only. Does not invoke remotes, fire prompts, or simulate input.
-- Run while an order is active, then walk to the green pickup point and perform
-- the normal in-game pickup interaction once. The report captures the prompt/UI events.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local VERSION = "1.0.0"
local startedAt = os.clock()
local events = {}
local seenPrompts = {}
local seenButtons = {}
local connections = {}
local MAX_EVENTS = 160

local function safeString(value)
    local ok, result = pcall(tostring, value)
    return ok and result or "<tostring-error>"
end

local function addEvent(kind, details)
    local elapsed = string.format("%.2f", os.clock() - startedAt)
    local line = "[" .. elapsed .. "s] " .. kind .. " | " .. details
    events[#events + 1] = line
    if #events > MAX_EVENTS then
        table.remove(events, 1)
    end
    print("[RojekPickupDiagnosis] " .. line)
end

local function fullName(instance)
    local ok, result = pcall(function()
        return instance:GetFullName()
    end)
    return ok and result or safeString(instance)
end

local function promptInfo(prompt)
    local parent = prompt.Parent
    local part = parent
    if parent and not parent:IsA("BasePart") then
        part = parent:FindFirstAncestorWhichIsA("BasePart")
    end

    local position = "n/a"
    if part then
        pcall(function()
            position = tostring(part.Position)
        end)
    end

    return table.concat({
        "path=" .. fullName(prompt),
        "action=" .. safeString(prompt.ActionText),
        "object=" .. safeString(prompt.ObjectText),
        "key=" .. safeString(prompt.KeyboardKeyCode),
        "hold=" .. safeString(prompt.HoldDuration),
        "enabled=" .. safeString(prompt.Enabled),
        "distance=" .. safeString(prompt.MaxActivationDistance),
        "position=" .. position,
    }, " ; ")
end

local function watchPrompt(prompt)
    if not prompt:IsA("ProximityPrompt") or seenPrompts[prompt] then
        return
    end
    seenPrompts[prompt] = true
    addEvent("PROMPT_FOUND", promptInfo(prompt))
end

local function buttonInfo(button)
    local text = ""
    pcall(function()
        text = button.Text
    end)
    return "path=" .. fullName(button) .. " ; name=" .. button.Name .. " ; text=" .. safeString(text)
end

local function watchButton(instance)
    if not instance:IsA("TextButton") or seenButtons[instance] then
        return
    end

    local lower = (instance.Name .. " " .. instance.Text):lower()
    if not (lower:find("pickup", 1, true)
        or lower:find("ambil", 1, true)
        or lower:find("primaryaction", 1, true)
        or lower:find("serahkan", 1, true)
        or lower:find("handover", 1, true)) then
        return
    end

    seenButtons[instance] = true
    addEvent("BUTTON_FOUND", buttonInfo(instance))
    local connection = instance.Activated:Connect(function()
        addEvent("BUTTON_ACTIVATED", buttonInfo(instance))
    end)
    connections[#connections + 1] = connection
end

local function scan(root)
    for _, instance in ipairs(root:GetDescendants()) do
        if instance:IsA("ProximityPrompt") then
            watchPrompt(instance)
        elseif instance:IsA("TextButton") then
            watchButton(instance)
        end
    end
end

local function playerState()
    local attributes = {}
    local ok, values = pcall(function()
        return LocalPlayer:GetAttributes()
    end)
    if ok then
        for key, value in pairs(values) do
            attributes[#attributes + 1] = key .. "=" .. safeString(value)
        end
        table.sort(attributes)
    end

    local seat = "nil"
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            seat = safeString(humanoid.SeatPart)
        end
    end

    return "AutoDrive=" .. safeString(LocalPlayer:GetAttribute("AutoDrive"))
        .. " ; SeatPart=" .. seat
        .. " ; Attributes={" .. table.concat(attributes, ", ") .. "}"
end

addEvent("START", "version=" .. VERSION .. " ; " .. playerState())

scan(Workspace)
local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if playerGui then
    scan(playerGui)
end

connections[#connections + 1] = Workspace.DescendantAdded:Connect(function(instance)
    if instance:IsA("ProximityPrompt") then
        watchPrompt(instance)
    elseif instance:IsA("TextButton") then
        watchButton(instance)
    end
end)

if playerGui then
    connections[#connections + 1] = playerGui.DescendantAdded:Connect(function(instance)
        if instance:IsA("TextButton") then
            watchButton(instance)
        end
    end)
end

connections[#connections + 1] = ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
    addEvent("PROMPT_SHOWN", promptInfo(prompt) .. " ; input=" .. safeString(inputType))
end)

connections[#connections + 1] = ProximityPromptService.PromptHidden:Connect(function(prompt)
    addEvent("PROMPT_HIDDEN", promptInfo(prompt))
end)

connections[#connections + 1] = ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
    addEvent("PROMPT_HOLD_BEGAN", promptInfo(prompt))
end)

connections[#connections + 1] = ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt)
    addEvent("PROMPT_HOLD_ENDED", promptInfo(prompt))
end)

connections[#connections + 1] = ProximityPromptService.PromptTriggered:Connect(function(prompt, inputType)
    addEvent("PROMPT_TRIGGERED", promptInfo(prompt) .. " ; input=" .. safeString(inputType))
end)

local function buildReport()
    local lines = {
        "ROJEK PICKUP DIAGNOSIS",
        "Version: " .. VERSION,
        "PlaceId: " .. safeString(game.PlaceId),
        "JobId: " .. safeString(game.JobId),
        "Player: " .. safeString(LocalPlayer.Name),
        "Duration: " .. string.format("%.2f", os.clock() - startedAt) .. "s",
        playerState(),
        "",
        "EVENTS (" .. #events .. ")",
    }
    for _, line in ipairs(events) do
        lines[#lines + 1] = line
    end
    return table.concat(lines, "\n")
end

local function exportReport()
    local report = buildReport()
    if type(setclipboard) == "function" then
        local ok = pcall(setclipboard, report)
        if ok then
            print("[RojekPickupDiagnosis] Report copied to clipboard.")
            return
        end
    end
    print(report)
    warn("[RojekPickupDiagnosis] Clipboard unavailable; copy the report from executor output.")
end

_G.RojekPickupDiagnosis = {
    Report = buildReport,
    Export = exportReport,
    Stop = function()
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        addEvent("STOP", "listeners disconnected")
    end,
}

print("[RojekPickupDiagnosis] Monitoring. Complete one normal pickup, then run:")
print("_G.RojekPickupDiagnosis.Export()")
print("To stop monitoring: _G.RojekPickupDiagnosis.Stop()")
