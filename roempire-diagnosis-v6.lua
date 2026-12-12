-- RoEmpire: Auto Upgrade - Read-only UI and connection diagnosis V6 (targeted node state)
-- Does not click controls, fire signals, invoke remotes, require modules, or mutate UI/game state.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer

local lines = {}
local chars = 0
local LIMIT = 42000

local function add(value)
    local line = tostring(value)
    if chars + #line + 1 > LIMIT then return end
    lines[#lines + 1] = line
    chars = chars + #line + 1
end

local function safe(fn)
    local ok, result = pcall(fn)
    if ok then return result end
    return nil
end

local function readProp(object, property)
    local value = safe(function() return object[property] end)
    if value == nil then return "n/a" end
    return tostring(value)
end

local function path(object)
    return safe(function() return object:GetFullName() end) or object.Name
end

local function textOf(object)
    if object and (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
        return tostring(safe(function() return object.Text end) or "")
    end
    return ""
end

local function findNamed(root, name)
    return root and root:FindFirstChild(name, true)
end

local function inspectSignal(owner, signalName)
    local signal = safe(function() return owner[signalName] end)
    if not signal then
        add("  " .. signalName .. ": unavailable")
        return
    end

    if type(getconnections) ~= "function" then
        add("  " .. signalName .. ": getconnections unavailable")
        return
    end

    local connections = safe(function() return getconnections(signal) end)
    if type(connections) ~= "table" then
        add("  " .. signalName .. ": inspection failed or unsupported")
        return
    end

    add("  " .. signalName .. ": connections=" .. tostring(#connections))
    for index, connection in ipairs(connections) do
        local enabled = readProp(connection, "Enabled")
        local fn = safe(function() return connection.Function end)
        local fnName, fnSource = "?", "?"
        if type(fn) == "function" and debug and type(debug.info) == "function" then
            fnName = safe(function() return debug.info(fn, "n") end) or "?"
            fnSource = safe(function() return debug.info(fn, "s") end) or "?"
        end
        add("    [" .. index .. "] Enabled=" .. enabled .. " FunctionType=" .. type(fn)
            .. " Name=" .. tostring(fnName) .. " Source=" .. tostring(fnSource))
    end
end

local function inspectButton(button, label)
    if not button then
        add(label .. ": NOT FOUND")
        return
    end
    add(label .. ": " .. path(button) .. " [" .. button.ClassName .. "]")
    add("  Visible=" .. readProp(button, "Visible")
        .. " Active=" .. readProp(button, "Active")
        .. " Interactable=" .. readProp(button, "Interactable")
        .. " Text=" .. textOf(button))
    inspectSignal(button, "Activated")
    inspectSignal(button, "MouseButton1Click")
end

add("=== ROEMPIRE UPGRADE UI DIAGNOSIS V6 ===")
add("UTC: " .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " GameId=" .. tostring(game.GameId) .. " Version=" .. tostring(game.PlaceVersion))
add("Player=" .. tostring(player and player.Name) .. " UserId=" .. tostring(player and player.UserId))
add("MODE=READ ONLY; no clicks, signal firing, remote calls, require(), or UI changes.")
add("")

local playerGui = player and safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
local screen = playerGui and findNamed(playerGui, "RoEmpireUpgrades")
local upgradeScreen = screen and findNamed(screen, "UpgradeScreen")
local detail = upgradeScreen and findNamed(upgradeScreen, "Detail")
local buy = detail and findNamed(detail, "Buy")
local tree = upgradeScreen and findNamed(upgradeScreen, "Tree")

add("=== SCREEN STATE ===")
add("RoEmpireUpgrades=" .. tostring(screen and path(screen) or "NOT FOUND"))
if screen then
    add("ScreenGui.Enabled=" .. readProp(screen, "Enabled"))
end
if upgradeScreen then
    add("UpgradeScreen.Visible=" .. readProp(upgradeScreen, "Visible"))
    add("UpgradeScreen.Active=" .. readProp(upgradeScreen, "Active"))
else
    add("UpgradeScreen=NOT FOUND")
end
if detail then
    add("Detail.Visible=" .. readProp(detail, "Visible") .. " Active=" .. readProp(detail, "Active"))
    for _, item in ipairs(detail:GetDescendants()) do
        if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
            add("DETAIL TEXT " .. path(item) .. " = " .. string.sub(textOf(item), 1, 180))
        end
    end
else
    add("Detail=NOT FOUND")
end
add("")

add("=== BUY BUTTON ===")
inspectButton(buy, "Detail.Buy")
add("")

add("=== UPGRADE TREE NODES ===")
if tree then
    local nodes = {}
    for _, child in ipairs(tree:GetChildren()) do
        if child:IsA("GuiObject") then
            nodes[#nodes + 1] = child
        end
    end
    table.sort(nodes, function(a, b) return a.Name < b.Name end)
    add("Tree=" .. path(tree) .. " NodeCount=" .. tostring(#nodes))
    for _, node in ipairs(nodes) do
        add("")
        add("NODE " .. node.Name .. " Visible=" .. readProp(node, "Visible") .. " Class=" .. node.ClassName)
        local hex = findNamed(node, "Hex")
        local level = findNamed(node, "Level")
        local title = findNamed(node, "Title")
        local price = findNamed(node, "Price")
        local lock = findNamed(node, "Lock")
        add("  Level=" .. (level and textOf(level) or "n/a")
            .. " Title=" .. (title and textOf(title) or "n/a")
            .. " Price=" .. (price and textOf(price) or "n/a"))
        if lock then
            add("  Lock.Visible=" .. readProp(lock, "Visible") .. " Lock.Text=" .. textOf(lock))
        else
            add("  Lock=not found")
        end
        inspectButton(hex, "  Hex")
    end
else
    add("Tree=NOT FOUND")
end

add("")

add("=== UPGRADE CALLBACK INTERNALS (READ ONLY) ===")
local inspected = {}
local function describeFunction(fn, label)
    if type(fn) ~= "function" then return end
    if inspected[fn] then return end
    inspected[fn] = true
    add(label .. " Function=" .. tostring(fn))
    if debug and type(debug.info) == "function" then
        add("  Source=" .. tostring(safe(function() return debug.info(fn, "s") end) or "?")
            .. " Name=" .. tostring(safe(function() return debug.info(fn, "n") end) or "?"))
    end
    local constants = safe(function()
        if type(debug.getconstants) == "function" then return debug.getconstants(fn) end
        if type(getconstants) == "function" then return getconstants(fn) end
    end)
    if type(constants) == "table" then
        local out, count = {}, 0
        for _, value in ipairs(constants) do
            if type(value) == "string" or type(value) == "number" or type(value) == "boolean" then
                out[#out + 1] = tostring(value)
                count = count + 1
                if count >= 45 then break end
            end
        end
        add("  Constants[" .. tostring(#out) .. "]=" .. table.concat(out, " | "))
    else
        add("  Constants=unavailable")
    end
    local upvalues = safe(function()
        if type(debug.getupvalues) == "function" then return debug.getupvalues(fn) end
        if type(getupvalues) == "function" then return getupvalues(fn) end
    end)
    if type(upvalues) == "table" then
        local count = 0
        for key, value in pairs(upvalues) do
            count = count + 1
            local valueType = typeof and typeof(value) or type(value)
            local summary = tostring(value)
            if type(value) == "string" then summary = string.sub(value, 1, 100) end
            if type(value) == "table" then
                local keys, n = {}, 0
                for k in pairs(value) do
                    n = n + 1
                    if n <= 12 then keys[#keys + 1] = tostring(k) end
                end
                summary = "table(keys=" .. table.concat(keys, ",") .. "; total=" .. tostring(n) .. ")"
            end
            add("  Upvalue[" .. tostring(key) .. "] type=" .. tostring(valueType) .. " value=" .. summary)
            if count >= 25 then break end
        end
        if count == 0 then add("  Upvalues=none") end
    else
        add("  Upvalues=unavailable")
    end
end

local function inspectControlCallback(control, label)
    if not control or type(getconnections) ~= "function" then return end
    local signal = safe(function() return control.Activated end)
    local connections = signal and safe(function() return getconnections(signal) end)
    if type(connections) == "table" then
        for i, connection in ipairs(connections) do
            describeFunction(safe(function() return connection.Function end), label .. ".Activated[" .. i .. "]")
        end
    end
end
inspectControlCallback(buy, "Detail.Buy")

-- Resolve the _buy constant from the Buy callback without invoking it.
-- Inspect only function constants; never call them.
add("=== BUY FUNCTION CONSTANT RESOLUTION (READ ONLY) ===")
local buyConnections = buy and type(getconnections) == "function"
    and safe(function() return getconnections(buy.Activated) end) or nil
local buyCallback
if type(buyConnections) == "table" then
    for _, connection in ipairs(buyConnections) do
        local candidate = safe(function() return connection.Function end)
        if type(candidate) == "function" then
            buyCallback = candidate
            break
        end
    end
end

local constantGetter
if debug and type(debug.getconstant) == "function" then
    constantGetter = function(fn, index) return debug.getconstant(fn, index) end
elseif type(getconstant) == "function" then
    constantGetter = function(fn, index) return getconstant(fn, index) end
end

add("debug.getconstant=" .. tostring(debug and type(debug.getconstant) == "function"))
add("getconstant=" .. tostring(type(getconstant) == "function"))
if type(buyCallback) == "function" and constantGetter then
    local foundFunction = 0
    for index = 1, 40 do
        local value = safe(function() return constantGetter(buyCallback, index) end)
        if value == nil then
            -- A nil constant may be a valid constant; continue checking remaining slots.
        elseif type(value) == "function" then
            foundFunction = foundFunction + 1
            describeFunction(value, "BuyConstantFunction[" .. index .. "]")
        elseif type(value) == "string" or type(value) == "number" or type(value) == "boolean" then
            add("BuyConstant[" .. index .. "] type=" .. type(value) .. " value=" .. tostring(value))
        elseif typeof and typeof(value) == "Instance" then
            add("BuyConstant[" .. index .. "] Instance=" .. tostring(safe(function() return value:GetFullName() end)))
        else
            local valueType = typeof and typeof(value) or type(value)
            if value ~= nil then
                add("BuyConstant[" .. index .. "] type=" .. tostring(valueType))
            end
        end
    end
    add("BuyConstantFunctionCount=" .. tostring(foundFunction))
elseif type(buyCallback) ~= "function" then
    add("Buy callback unavailable")
else
    add("Constant getter unavailable")
end


-- Inspect the shared closure state used by Buy and every upgrade node.
-- Values are summarized only; no functions are invoked and no tables are modified.
add("=== SHARED UPGRADE CALLBACK STATE (READ ONLY) ===")
local function getUpvalues(fn)
    return safe(function()
        if debug and type(debug.getupvalues) == "function" then return debug.getupvalues(fn) end
        if type(getupvalues) == "function" then return getupvalues(fn) end
    end)
end

local sharedState
do
    local connections = buy and type(getconnections) == "function"
        and safe(function() return getconnections(buy.Activated) end) or nil
    if type(connections) == "table" then
        for _, connection in ipairs(connections) do
            local callback = safe(function() return connection.Function end)
            if type(callback) == "function" then
                local upvalues = getUpvalues(callback)
                if type(upvalues) == "table" and type(upvalues[1]) == "table" then
                    sharedState = upvalues[1]
                    break
                end
            end
        end
    end
end

local function describeField(label, value)
    local valueType = typeof and typeof(value) or type(value)
    local summary = tostring(value)
    if typeof and typeof(value) == "Instance" then
        summary = tostring(safe(function() return value:GetFullName() end) or value.Name)
            .. " [" .. value.ClassName .. "]"
    elseif type(value) == "table" then
        local keys, count = {}, 0
        for key in pairs(value) do
            count = count + 1
            if #keys < 25 then keys[#keys + 1] = tostring(key) end
        end
        table.sort(keys)
        summary = "table keys={" .. table.concat(keys, ",") .. "} total=" .. tostring(count)
    elseif type(value) == "function" then
        summary = "function Name=" .. tostring(debug and safe(function() return debug.info(value, "n") end) or "?")
            .. " Source=" .. tostring(debug and safe(function() return debug.info(value, "s") end) or "?")
    elseif type(value) == "string" then
        summary = string.sub(value, 1, 140)
    end
    add(label .. " type=" .. tostring(valueType) .. " value=" .. summary)
end

if type(sharedState) == "table" then
    add("=== TARGETED NODE STATE (READ ONLY) ===")
    describeField("_gold", sharedState._gold)
    describeField("_picked", sharedState._picked)
    describeField("_sel", sharedState._sel)
    describeField("_seen", sharedState._seen)
    local records = sharedState._nodes
    if type(records) == "table" then
        local indices = {}
        for index in pairs(records) do
            if type(index) == "number" then indices[#indices + 1] = index end
        end
        table.sort(indices)
        add("NodeRecordCount=" .. tostring(#indices))
        for _, index in ipairs(indices) do
            local record = records[index]
            add("NODE_RECORD index=" .. tostring(index) .. " type=" .. type(record))
            if type(record) == "table" then
                for _, key in ipairs({"can", "state", "level", "price", "lock", "hex", "holder", "coin"}) do
                    if record[key] ~= nil then describeField("  [" .. index .. "]." .. key, record[key]) end
                end
            end
        end
    else
        add("_nodes table unavailable")
    end
    local ui = sharedState.ui
    if type(ui) == "table" then
        describeField("ui.upgrades", ui.upgrades)
        if type(ui.upgrades) == "table" then
            for key, value in pairs(ui.upgrades) do
                describeField("  ui.upgrades[" .. tostring(key) .. "]", value)
            end
        end
    end
else
    add("Shared state unavailable")
end

if tree then
    for _, node in ipairs(tree:GetChildren()) do
        inspectControlCallback(findNamed(node, "Hex"), "Node." .. node.Name .. ".Hex")
    end
end

add("=== LOADED UPGRADE MODULE REFERENCES (NO REQUIRE) ===")
local loadedModules = safe(function()
    if type(getloadedmodules) == "function" then return getloadedmodules() end
end)
if type(loadedModules) == "table" then
    local found = 0
    for _, module in ipairs(loadedModules) do
        local moduleName = tostring(safe(function() return module:GetFullName() end) or module.Name)
        if string.find(string.lower(moduleName), "upgrade", 1, true) then
            found = found + 1
            add("LoadedModule[" .. found .. "]=" .. moduleName .. " Class=" .. module.ClassName)
            if found >= 30 then break end
        end
    end
    add("UpgradeModuleCount=" .. tostring(found))
else
    add("getloadedmodules unavailable or failed")
end

add("=== GC FUNCTIONS FROM UPGRADE TREE (READ ONLY) ===")
if type(getgc) == "function" and debug and type(debug.info) == "function" then
    local objects = safe(function() return getgc(true) end)
    local found, seen = 0, {}
    if type(objects) == "table" then
        for _, object in ipairs(objects) do
            if type(object) == "function" then
                local source = safe(function() return debug.info(object, "s") end)
                if type(source) == "string" and string.find(source, "UpgradeTree", 1, true) then
                    if not seen[object] then
                        seen[object] = true
                        found = found + 1
                        describeFunction(object, "GCUpgradeFunction[" .. found .. "]")
                        if found >= 20 then break end
                    end
                end
            end
        end
    end
    add("UpgradeTreeGCFunctionCount=" .. tostring(found))
else
    add("getgc/debug.info unavailable")
end
add("")

add("=== EXECUTOR CAPABILITIES (AVAILABILITY ONLY) ===")
local capabilities = {
    "getconnections", "getgenv", "getgc", "getloadedmodules",
    "setclipboard", "toclipboard", "identifyexecutor", "gethui",
    "firesignal", "fireclickdetector", "hookfunction"
}
for _, name in ipairs(capabilities) do
    add(name .. "=" .. tostring(type(getfenv and getfenv()[name]) == "function" or type(_G[name]) == "function"))
end
add("debug.info=" .. tostring(debug and type(debug.info) == "function"))
add("")

add("=== REMOTE INVENTORY (NAMES ONLY; NOT CALLED) ===")
local remoteCount = 0
for _, object in ipairs(ReplicatedStorage:GetDescendants()) do
    if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then
        remoteCount = remoteCount + 1
        add(path(object) .. " [" .. object.ClassName .. "]")
    end
end
add("RemoteCount=" .. tostring(remoteCount))
add("")
add("=== END ===")

local report = table.concat(lines, "\n")
_G.__ROEMPIRE_AUTO_UPGRADE_DIAGNOSIS = report
local copied = false
if type(setclipboard) == "function" then
    copied = pcall(setclipboard, report)
end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire Diagnosis",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_AUTO_UPGRADE_DIAGNOSIS",
        Duration = 7
    })
end)
print(report)
