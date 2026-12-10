-- ROJEK SIMULATOR | ONYX AUTO NAV
-- Standalone Onyx-styled UI. Does not require the main Onyx Hub.
-- Uses the game's accepted order and road waypoints; never accepts/rejects orders.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- Silent anti-AFK: react only to Roblox's idle event; no UI control.
local sharedEnv = type(getgenv) == "function" and getgenv() or _G
if type(sharedEnv.ONYX_ROJEK_CLEANUP) == "function" then
    pcall(sharedEnv.ONYX_ROJEK_CLEANUP)
end

local CONFIG = {
    KMH_PER_SPEED_UNIT = 1.9,
    BRAKE_FACTOR = 28,
    OBSTACLE_CLEARANCE = 7,
    MIN_TURN_SPEED = 11,
    MAX_TURN_SPEED = 34,
    HORIZON_PADDING = 13,
    EMERGENCY_TIME = 0.2,
    STOP_RADIUS = 3.5,
    LOOKAHEAD_BASE = 8,
    LOOKAHEAD_SPEED = 0.35,
    LOOKAHEAD_MIN = 8,
    LOOKAHEAD_MAX = 24,
    STEER_GAIN = 2.1,
    STEER_SMOOTHING = 12,
    PEDESTRIAN_REFRESH = 0.25,
    PATH_SAMPLE_STEP = 4,
    LANE_MIN_WIDTH = 14,
    LANE_MAX_OFFSET = 3.6,
    STALL_WAIT = 2,
    RECOVERY_SPEED = 10,
}
local KMH_PER_SPEED_UNIT = CONFIG.KMH_PER_SPEED_UNIT
local STOP_RADIUS = CONFIG.STOP_RADIUS
local BRAKE_FACTOR = CONFIG.BRAKE_FACTOR

local previousAntiAFK = sharedEnv.ONYX_ROJEK_ANTI_AFK
if previousAntiAFK then
    pcall(function() previousAntiAFK:Disconnect() end)
end
local antiAFKConnection
antiAFKConnection = LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)
sharedEnv.ONYX_ROJEK_ANTI_AFK = antiAFKConnection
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
local HudController = loadModule("HudController")
local VehicleInputController = loadModule("VehicleInputController")
local TrafficSim = loadModule("TrafficSim")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocationRegistry = require(ReplicatedStorage:WaitForChild("Rojek"):WaitForChild("Shared"):WaitForChild("LocationRegistry"))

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
local maxSpeed = 150 -- km/h shown on the vehicle dashboard
local boostedVehicle = nil
local smoothedSteer = 0
local lastSteerAt = nil
local originalVehicleAttributes = nil

local function restoreVehicleBoost()
    if boostedVehicle and boostedVehicle.Parent and originalVehicleAttributes then
        for name, value in pairs(originalVehicleAttributes) do
            pcall(function() boostedVehicle:SetAttribute(name, value) end)
        end
    end
    boostedVehicle = nil
    originalVehicleAttributes = nil
end

local function applyVehicleBoost(vehicle)
    if boostedVehicle ~= vehicle then
        restoreVehicleBoost()
        boostedVehicle = vehicle
        originalVehicleAttributes = {
            EffectiveSpeed = vehicle:GetAttribute("EffectiveSpeed"),
            EffectiveAcceleration = vehicle:GetAttribute("EffectiveAcceleration"),
            EffectiveHandling = vehicle:GetAttribute("EffectiveHandling")
        }
    end
    -- EffectiveSpeed is consumed directly by the game's vehicle controller.
    -- Keep the UI limit in the same native scale; the separate displacement
    -- limiter below enforces the displayed km/h cap.
    vehicle:SetAttribute("EffectiveSpeed", maxSpeed)
    -- The native bike acceleration (9.36 in the captured session) is too weak
    -- for the boosted speed target; raise acceleration while preserving handling.
    vehicle:SetAttribute("EffectiveAcceleration", 45)
end

local routeKey = nil
local progressIndex = 1
local lastRootPosition = nil
local lastSpeedSampleAt = nil
local measuredSpeed = 0
local lowProgressSince = nil
local reverseUntil = 0
local avoidUntil = 0
local avoidSide = 0
local renderBound = false
pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)

local driving = false
local reverseSteer = 0

local function setInputs(throttle, steer, brake)
    driving = true
    VehicleInputController.TouchThrottle = throttle
    VehicleInputController.TouchSteer = steer
    VehicleInputController.KeyBrake = brake
end

local function releaseInputs()
    if driving then
        setInputs(0, 0, false)
        driving = false
    end
end

local function stopDrive()
    setInputs(0, 0, true)
end

local function smoothSteer(target, dt)
    local alpha = 1 - math.exp(-math.max(dt or 1 / 60, 0) * CONFIG.STEER_SMOOTHING)
    smoothedSteer += (target - smoothedSteer) * alpha
    return smoothedSteer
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

local laneOf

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
    points = laneOf(points)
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
    local last = progressIndex == 1 and #points - 1
        or math.min(#points - 1, progressIndex + 7)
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

local spawnRequestedAt = 0
local lastSeatAttempt = 0

local function findOwnedMotor()
    local runtime = workspace:FindFirstChild("RojekRuntime")
    local vehicles = runtime and runtime:FindFirstChild("Vehicles")
    local model = vehicles and vehicles:FindFirstChild("Motor_" .. tostring(LocalPlayer.UserId))
    if model and model:IsA("Model") and model.PrimaryPart then
        return model
    end
    return nil
end

local function normalizeWaypoints(source)
    if type(source) ~= "table" or #source < 2 then return nil end
    local clean = {}
    for _, point in ipairs(source) do
        if typeof(point) == "Vector3" then
            clean[#clean + 1] = flat(point)
        elseif typeof(point) == "CFrame" then
            clean[#clean + 1] = flat(point.Position)
        elseif type(point) == "table" and typeof(point.Position) == "Vector3" then
            clean[#clean + 1] = flat(point.Position)
        end
    end
    return #clean >= 2 and clean or nil
end

local function getNavigationRoute()
    -- HudController owns the real map/facility and service navigation state.
    -- NavigationController.ActiveWaypoints belongs to the compact order HUD and
    -- can remain populated independently of the user's selected map target.
    local mapTarget, mapWaypoints, serviceTarget, serviceWaypoints
    local okMap, _pickupPosition, _dropoffPosition, target, waypoints = pcall(function()
        return HudController.GetMapNavigation()
    end)
    if okMap then
        mapTarget = target
        mapWaypoints = waypoints
    end
    local okService, target, _serviceKind, waypoints = pcall(function()
        return HudController.GetServiceNavigation()
    end)
    if okService then
        serviceTarget = target
        serviceWaypoints = waypoints
    end

    local targetPosition = typeof(serviceTarget) == "Vector3" and serviceTarget or mapTarget
    local points = normalizeWaypoints(serviceWaypoints) or normalizeWaypoints(mapWaypoints)
    if typeof(targetPosition) ~= "Vector3" or not points then return nil end

    if (points[#points] - flat(targetPosition)).Magnitude > 5 then
        points[#points + 1] = flat(targetPosition)
    end
    points = laneOf(points)
    local keyParts = {tostring(targetPosition), tostring(#points)}
    for _, point in ipairs(points) do keyParts[#keyParts + 1] = tostring(point) end
    local key = table.concat(keyParts, "|")
    if key ~= routeKey then
        routeKey = key
        progressIndex = 1
    end
    return points
end

local function hasDrivingOrder(order, state)
    if not order then return false end
    return state == "ToPickup" or state == "AtPickup"
        or state == "PickupProcessing" or state == "ToDropoff"
        or state == "AtDropoff"
end

local function autoRideStep()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false, "MENUNGGU KARAKTER" end
    if humanoid.SeatPart then return true, "MOTOR TERDETEKSI" end

    local motor = findOwnedMotor()
    if not motor then
        local now = os.clock()
        if now - spawnRequestedAt >= 8 then
            spawnRequestedAt = now
            local ok, err = pcall(function()
                AppController.InvokeAction("SpawnMotor", {})
            end)
            if not ok then return false, "GAGAL SPAWN MOTOR: " .. tostring(err) end
        end
        return false, "MEMANGGIL MOTOR SENDIRI"
    end

    local driverSeat = motor:FindFirstChild("DriverSeat", true)
    if not driverSeat or not (driverSeat:IsA("VehicleSeat") or driverSeat:IsA("Seat")) then
        return false, "MENUNGGU DRIVER SEAT"
    end
    local now = os.clock()
    if now - lastSeatAttempt >= 1 then
        lastSeatAttempt = now
        pcall(function() driverSeat:Sit(humanoid) end)
    end
    return false, "OTOMATIS NAIK MOTOR"
end

local function remainingDistance(points, index, from)
    local total, current = 0, from
    for i = index + 1, #points do
        total += (points[i] - current).Magnitude
        current = points[i]
    end
    return total
end

local function roadWidthAt(position)
    local nearest, width = math.huge, 0
    for _, road in ipairs(LocationRegistry.Roads or {}) do
        local a, b = flat(road.A), flat(road.B)
        local delta = b - a
        local length2 = delta:Dot(delta)
        local t = length2 > 0 and math.clamp((position - a):Dot(delta) / length2, 0, 1) or 0
        local distance = (position - (a + delta * t)).Magnitude
        if distance < nearest then nearest, width = distance, road.Width or 0 end
    end
    return nearest >= 20 and 0 or width
end

local function applyLane(points)
    local shifted = {}
    for i, point in ipairs(points) do
        local previous, following = points[i - 1] or point, points[i + 1] or point
        local direction = flat(following - previous)
        local width = roadWidthAt(point)
        if direction.Magnitude > 0.1 and width >= CONFIG.LANE_MIN_WIDTH then
            point += Vector3.new(0, 1, 0):Cross(direction.Unit)
                * math.min(CONFIG.LANE_MAX_OFFSET, width / 4)
        end
        shifted[#shifted + 1] = flat(point)
    end
    return shifted
end
laneOf = applyLane

local function obstacleParams(vehicle)
    local ignore = {vehicle, LocalPlayer.Character, workspace.Terrain}
    local runtime = workspace:FindFirstChild("RojekRuntime")
    local props = runtime and runtime:FindFirstChild("OrderProps")
    if props then table.insert(ignore, props) end
    local customers = runtime and runtime:FindFirstChild("Customers")
    for _, customer in ipairs(customers and customers:GetChildren() or {}) do
        if customer:GetAttribute("OwnerUserId") == LocalPlayer.UserId
            and customer:GetAttribute("IsBoarded") then
            table.insert(ignore, customer)
        end
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore
    return params
end

local function isSolid(hit)
    return hit and hit.Normal.Y < 0.7 and hit.Instance.Transparency < 0.95
end

local pedestrianParts, pedestrianRefreshAt = {}, 0
local function refreshPedestrianParts()
    local found, camera = {}, workspace.CurrentCamera
    for _, name in ipairs({"RojekPedestrians", "RojekStreetLife"}) do
        local folder = camera and camera:FindFirstChild(name)
        for _, part in ipairs(folder and folder:GetDescendants() or {}) do
            if part:IsA("BasePart") and part.Transparency < 0.95
                and part.LocalTransparencyModifier < 0.95 then
                found[#found + 1] = part
            end
        end
    end
    pedestrianParts, pedestrianRefreshAt = found, os.clock()
end

local function routePoint(points, index, projected, distance)
    return pointAlong(points, index, projected, distance)
end

local function detectObstacles(vehicle, root, points, index, projected, forward, horizon, params)
    local room, hitName = math.huge, "—"
    local origin = root.Position + Vector3.new(0, 2.4, 0)
    local function consider(distance, name)
        if distance and distance > 0 and distance < room then
            room, hitName = distance, name or "Obstacle"
        end
    end

    local straightHit = workspace:Spherecast(origin, 1.7, forward * horizon, params)
    if isSolid(straightHit) then consider(straightHit.Distance, straightHit.Instance.Name) end

    for d = 0, horizon - 0.01, CONFIG.PATH_SAMPLE_STEP do
        local from = routePoint(points, index, projected, d)
        local to = routePoint(points, index, projected, math.min(d + CONFIG.PATH_SAMPLE_STEP, horizon))
        local segment = flat(to - from)
        if segment.Magnitude > 0.05 then
            local hit = workspace:Spherecast(from + Vector3.new(0, 2.4, 0), 1.7, segment, params)
            if isSolid(hit) then consider(d + hit.Distance, hit.Instance.Name) end
        end
    end

    if os.clock() >= pedestrianRefreshAt + CONFIG.PEDESTRIAN_REFRESH then
        refreshPedestrianParts()
    end
    for _, part in ipairs(pedestrianParts) do
        if part.Parent and part.Transparency < 0.95 and part.LocalTransparencyModifier < 0.95 then
            local offset = flat(part.Position - root.Position)
            local along = offset:Dot(forward)
            if math.abs(part.Position.Y - root.Position.Y) < 9 and along > 0 and along < room then
                local bestDistance, bestLateral = along, math.huge
                for d = 0, math.min(horizon, along + 4), CONFIG.PATH_SAMPLE_STEP do
                    local pathPosition, pathDirection = routePoint(points, index, projected, d)
                    local delta = flat(part.Position - pathPosition)
                    local projectedAlong = delta:Dot(pathDirection)
                    local lateral = (delta - pathDirection * projectedAlong).Magnitude
                    if projectedAlong >= -2 and lateral < bestLateral then
                        bestLateral, bestDistance = lateral, d + math.max(projectedAlong, 0)
                    end
                end
                if bestLateral < 2.2 + part.Size.X / 2 then consider(bestDistance, part.Name) end
            end
        end
    end

    if TrafficSim and type(TrafficSim.IsCarAt) == "function" then
        for d = CONFIG.PATH_SAMPLE_STEP, horizon, CONFIG.PATH_SAMPLE_STEP do
            local sample = routePoint(points, index, projected, d)
            local ok, occupied = pcall(TrafficSim.IsCarAt, sample)
            if ok and occupied then consider(d, "Mobil trafik"); break end
        end
    end
    return room, hitName
end

local function getTurnSpeed(points, index, projected, horizon)
    local limit, nextSharpTurn = math.huge, nil
    -- Compare consecutive 12-stud route chords so several small waypoint
    -- bends are accumulated into one stable turn estimate.
    for distance = 0, horizon - 24, 12 do
        local p0 = routePoint(points, index, projected, distance)
        local p1 = routePoint(points, index, projected, distance + 12)
        local p2 = routePoint(points, index, projected, distance + 24)
        local first, second = flat(p1 - p0), flat(p2 - p1)
        if first.Magnitude > 0.1 and second.Magnitude > 0.1 then
            local angle = math.acos(math.clamp(first.Unit:Dot(second.Unit), -1, 1))
            if angle >= 0.25 then
                local k = math.clamp(angle / (math.pi / 2), 0, 1)
                local turnSpeed = math.max(CONFIG.MIN_TURN_SPEED,
                    CONFIG.MAX_TURN_SPEED * (1 - 0.7 * k))
                local distanceToTurn = distance + 12
                local bound = math.sqrt(turnSpeed * turnSpeed
                    + CONFIG.BRAKE_FACTOR * distanceToTurn)
                limit = math.min(limit, bound)
                nextSharpTurn = nextSharpTurn or distanceToTurn
            end
        end
    end
    return limit, nextSharpTurn
end

local function clearSphere(origin, direction, distance, params)
    local hit = workspace:Spherecast(origin, 1.5, direction.Unit * distance, params)
    return not isSolid(hit)
end

local function followMapNavigation(vehicle, root, points, dt)
    local position = flat(root.Position)
    local index, projected = findProgress(points, position)
    local remaining = math.max(remainingDistance(points, index, projected),
        (points[#points] - position).Magnitude)
    local speed = math.abs(measuredSpeed)
    local target = maxSpeed / CONFIG.KMH_PER_SPEED_UNIT
    local brakeReason = "—"

    if remaining <= CONFIG.STOP_RADIUS then
        stopDrive()
        return string.format("SAMPAI TUJUAN | %.2f / %.1f km/h", speed,
            speed * CONFIG.KMH_PER_SPEED_UNIT)
    end

    local horizon = speed * speed / CONFIG.BRAKE_FACTOR + CONFIG.HORIZON_PADDING
    local forward = flat(root.CFrame.LookVector)
    forward = forward.Magnitude < 0.1 and Vector3.new(0, 0, 1) or forward.Unit
    local params = obstacleParams(vehicle)
    local room, objectName = detectObstacles(vehicle, root, points, index,
        projected, forward, horizon, params)

    local obstacleLimit = room < math.huge and math.sqrt(CONFIG.BRAKE_FACTOR
        * math.max(room - CONFIG.OBSTACLE_CLEARANCE, 0)) or math.huge
    local turnLimit, nextTurn = getTurnSpeed(points, index, projected, horizon)
    local destinationLimit = math.sqrt(CONFIG.BRAKE_FACTOR
        * math.max(remaining - CONFIG.STOP_RADIUS, 0))
    target = math.min(target, obstacleLimit, turnLimit, destinationLimit)

    local lookAhead = math.clamp(CONFIG.LOOKAHEAD_BASE + speed * CONFIG.LOOKAHEAD_SPEED,
        CONFIG.LOOKAHEAD_MIN, CONFIG.LOOKAHEAD_MAX)
    if nextTurn then lookAhead = math.min(lookAhead, math.max(2, nextTurn)) end
    local aim = routePoint(points, index, projected, lookAhead)
    local desired = flat(aim - position)
    desired = desired.Magnitude < 0.1 and forward or desired.Unit
    local angle = math.atan2(forward.X * desired.Z - forward.Z * desired.X,
        forward.X * desired.X + forward.Z * desired.Z)
    local steerTarget = math.clamp(angle * CONFIG.STEER_GAIN, -1, 1)

    local emergency = room <= speed * speed / CONFIG.BRAKE_FACTOR
        + CONFIG.OBSTACLE_CLEARANCE + speed * CONFIG.EMERGENCY_TIME
    local throttle, brake = 0, false
    if emergency then
        brake = true
        brakeReason = "DARURAT: " .. objectName
    elseif speed > target + 2 then
        brake = true
        if obstacleLimit <= turnLimit and obstacleLimit <= destinationLimit then
            brakeReason = "HALANGAN: " .. objectName
        elseif turnLimit <= destinationLimit then
            brakeReason = "BELOKAN"
        else
            brakeReason = "TUJUAN"
        end
    elseif speed < target then
        throttle = math.clamp((target - speed) / 8, 0.12, 1)
    end

    local now = os.clock()
    if speed < 0.75 and room < math.huge then
        lowProgressSince = lowProgressSince or now
    else
        lowProgressSince = nil
    end
    if lowProgressSince and now - lowProgressSince > CONFIG.STALL_WAIT then
        local right = Vector3.new(-forward.Z, 0, forward.X)
        local origin = root.Position + Vector3.new(0, 2.4, 0)
        local leftClear = clearSphere(origin, -right, 7, params)
        local rightClear = clearSphere(origin, right, 7, params)
        local rearClear = clearSphere(origin, -forward, 7, params)
        if leftClear or rightClear then
            local side = leftClear and (not rightClear or (now % 2 < 1)) and -1 or 1
            local recoveryDirection = (forward * 5 + right * side * 7).Unit
            local recoveryAngle = math.atan2(
                forward.X * recoveryDirection.Z - forward.Z * recoveryDirection.X,
                forward.X * recoveryDirection.X + forward.Z * recoveryDirection.Z)
            steerTarget = math.clamp(recoveryAngle * CONFIG.STEER_GAIN, -1, 1)
            throttle, brake = 0.18, false
            target = math.min(target, CONFIG.RECOVERY_SPEED)
            brakeReason = "GESER PELAN"
            lowProgressSince = now
        elseif rearClear then
            steerTarget = 0
            throttle, brake = -0.15, false
            target = math.min(target, CONFIG.RECOVERY_SPEED)
            brakeReason = "MUNDUR: BELAKANG KOSONG"
            lowProgressSince = now
        else
            throttle, brake = 0, true
            brakeReason = "MENUNGGU RUANG KOSONG"
        end
    end

    local steer = smoothSteer(steerTarget, dt)
    setInputs(throttle, steer, brake)
    local roomText = room == math.huge and "∞" or string.format("%.1f", room)
    return string.format("CurrentSpeed %.2f | %.1f km/h | halangan %s (%s)\nTarget %.1f studs/s | Rem: %s",
        speed, speed * CONFIG.KMH_PER_SPEED_UNIT, roomText, objectName, target, brakeReason)
end

local function driveStep(dt)
    if not enabled or not alive then return "NONAKTIF" end

    local order, state = AppController.CurrentOrder, AppController.JobState
    local orderActive = hasDrivingOrder(order, state)
    local target, label, kind
    if orderActive then target, label, kind = activeTarget(order, state) end

    if kind == "hold" then
        LocalPlayer:SetAttribute("AutoDrive", false)
        stopDrive()
        return "ORDER | " .. label
    end

    local route
    if orderActive then
        route = typeof(target) == "Vector3" and routeSnapshot(target, order) or nil
    else
        route = getNavigationRoute()
        if not route then
            LocalPlayer:SetAttribute("AutoDrive", false)
            releaseInputs()
            restoreVehicleBoost()
            routeKey = nil
            return "MENUNGGU ORDER / NAVIGASI"
        end
    end

    local seated, rideStatus = autoRideStep()
    if not seated then
        LocalPlayer:SetAttribute("AutoDrive", false)
        return rideStatus
    end
    local vehicle, root = getVehicle()
    if not vehicle then
        LocalPlayer:SetAttribute("AutoDrive", false)
        return "MENUNGGU KENDARAAN"
    end
    applyVehicleBoost(vehicle)

    local speed = vehicle:GetAttribute("CurrentSpeed")
    if type(speed) ~= "number" or speed ~= speed then
        stopDrive()
        return "CurrentSpeed TIDAK TERBACA"
    end
    measuredSpeed = math.abs(speed)

    if not route then
        driving = true
        LocalPlayer:SetAttribute("AutoDrive", true)
        return "ORDER | " .. label .. " (NATIVE)"
    end
    LocalPlayer:SetAttribute("AutoDrive", false)
    local result = followMapNavigation(vehicle, root, route, dt)
    return orderActive and ("ORDER | " .. result) or result
end

-- ONYX HUB compact core-style panel (same visual language as main.lua).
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

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(252, 226)
frame.Position = UDim2.new(1, -266, 0, 95)
frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screen
round(frame, 12)

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 43)
header.BackgroundColor3 = Color3.fromRGB(17, 94, 89)
header.BorderSizePixel = 0
header.Parent = frame
round(header, 12)

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -76, 0, 21)
title.Position = UDim2.fromOffset(12, 5)
title.BackgroundTransparency = 1
title.Text = "ONYX HUB"
title.TextColor3 = Color3.fromRGB(240, 253, 250)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -76, 0, 13)
subtitle.Position = UDim2.fromOffset(12, 24)
subtitle.BackgroundTransparency = 1
subtitle.Text = "ROJEK AUTO NAV"
subtitle.TextColor3 = Color3.fromRGB(153, 246, 228)
subtitle.TextSize = 8
subtitle.Font = Enum.Font.GothamBold
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local minimize = Instance.new("TextButton")
minimize.Name = "MinimizeButton"
minimize.Size = UDim2.fromOffset(27, 25)
minimize.Position = UDim2.new(1, -35, 0, 9)
minimize.BackgroundColor3 = Color3.fromRGB(15, 118, 110)
minimize.BorderSizePixel = 0
minimize.Text = "−"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 17
minimize.Font = Enum.Font.GothamBold
minimize.Parent = header
round(minimize, 7)

local miniButton = Instance.new("TextButton")
miniButton.Name = "OnyxMiniButton"
miniButton.Size = UDim2.fromOffset(48, 48)
miniButton.Position = UDim2.new(1, -62, 0, 95)
miniButton.BackgroundColor3 = Color3.fromRGB(13, 148, 136)
miniButton.BorderSizePixel = 0
miniButton.Text = "ONYX"
miniButton.TextColor3 = Color3.new(1, 1, 1)
miniButton.TextSize = 10
miniButton.Font = Enum.Font.GothamBlack
miniButton.Visible = false
miniButton.Active = true
miniButton.Parent = screen
round(miniButton, 24)

local function makeButton(name, text, x, y, width, color, height)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.fromOffset(width, height or 32)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.TextColor3 = Color3.fromRGB(248, 250, 252)
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.Text = text
    b.Parent = frame
    round(b, 7)
    return b
end

local toggle = makeButton("AutoNavToggle", "AUTO NAV: OFF", 12, 53, 228,
    Color3.fromRGB(127, 29, 29), 34)

local speedCaption = Instance.new("TextLabel")
speedCaption.Size = UDim2.fromOffset(110, 24)
speedCaption.Position = UDim2.fromOffset(12, 96)
speedCaption.BackgroundTransparency = 1
speedCaption.Text = "SPEED LIMIT"
speedCaption.TextColor3 = Color3.fromRGB(203, 213, 225)
speedCaption.TextSize = 9
speedCaption.Font = Enum.Font.GothamBold
speedCaption.TextXAlignment = Enum.TextXAlignment.Left
speedCaption.Parent = frame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.fromOffset(62, 27)
speedLabel.Position = UDim2.fromOffset(12, 117)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = tostring(maxSpeed)
speedLabel.TextColor3 = Color3.fromRGB(94, 234, 212)
speedLabel.TextSize = 20
speedLabel.Font = Enum.Font.GothamBlack
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = frame

local slower = makeButton("SpeedDown", "−", 166, 108, 32, Color3.fromRGB(51, 65, 85), 34)
local faster = makeButton("SpeedUp", "+", 204, 108, 36, Color3.fromRGB(15, 118, 110), 34)

local statusPanel = Instance.new("Frame")
statusPanel.Name = "StatusPanel"
statusPanel.Size = UDim2.new(1, -24, 0, 74)
statusPanel.Position = UDim2.fromOffset(12, 145)
statusPanel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
statusPanel.BorderSizePixel = 0
statusPanel.Parent = frame
round(statusPanel, 6)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -12, 1, -4)
status.Position = UDim2.fromOffset(6, 0)
status.BackgroundTransparency = 1
status.Text = "STATUS: READY"
status.TextColor3 = Color3.fromRGB(253, 230, 138)
status.TextSize = 8
status.TextWrapped = true
status.TextYAlignment = Enum.TextYAlignment.Top
status.Font = Enum.Font.GothamMedium
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Parent = statusPanel

local function refreshSpeed()
    speedLabel.Text = tostring(maxSpeed)
end

local function makeDraggable(object)
    local dragging = false
    local dragStart
    local startPosition
    object.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = object.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            object.Position = UDim2.new(startPosition.X.Scale,
                startPosition.X.Offset + delta.X, startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y)
        end
    end)
end

makeDraggable(frame)
makeDraggable(miniButton)

toggle.Activated:Connect(function()
    enabled = not enabled
    if enabled then
        LocalPlayer:SetAttribute("AutoDrive", false)
        routeKey = nil
        progressIndex = 1
        lastRootPosition = nil
        lastSpeedSampleAt = nil
        measuredSpeed = 0
        smoothedSteer = 0
        lastSteerAt = nil
        lowProgressSince = nil
        reverseUntil = 0
        avoidUntil = 0
        avoidSide = 0
        toggle.Text = "AUTO NAV: ON"
        toggle.BackgroundColor3 = Color3.fromRGB(5, 150, 105)
        status.Text = "STATUS: MENUNGGU NAVIGASI / ORDER"
    else
        toggle.Text = "AUTO NAV: OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
        LocalPlayer:SetAttribute("AutoDrive", false)
        setInputs(0, 0, false)
        restoreVehicleBoost()
        status.Text = "STATUS: MANUAL"
    end
end)

slower.Activated:Connect(function()
    maxSpeed = math.max(20, maxSpeed - 5)
    refreshSpeed()
end)

faster.Activated:Connect(function()
    maxSpeed = math.min(150, maxSpeed + 5)
    refreshSpeed()
end)

minimize.Activated:Connect(function()
    frame.Visible = false
    miniButton.Visible = true
end)

miniButton.Activated:Connect(function()
    miniButton.Visible = false
    frame.Visible = true
end)

local function cleanup()
    if not alive then return end
    alive = false
    enabled = false
    if renderBound then
        RunService:UnbindFromRenderStep(BIND_NAME)
        renderBound = false
    end
    restoreVehicleBoost()
    if antiAFKConnection then
        antiAFKConnection:Disconnect()
        if sharedEnv.ONYX_ROJEK_ANTI_AFK == antiAFKConnection then
            sharedEnv.ONYX_ROJEK_ANTI_AFK = nil
        end
    end
    LocalPlayer:SetAttribute("AutoDrive", false)
    setInputs(0, 0, false)
    if screen and screen.Parent then screen:Destroy() end
end

RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Input.Value + 2, function(dt)
    if not alive then return end
    if not enabled then
        status.Text = "STATUS: MANUAL"
        status.TextColor3 = Color3.fromRGB(205, 215, 225)
        return
    end
    local ok, result = pcall(driveStep, dt)
    if ok then
        status.Text = "STATUS: " .. result
        status.TextColor3 = Color3.fromRGB(190, 225, 215)
    else
        stopDrive()
        status.Text = "ERROR: " .. tostring(result)
        status.TextColor3 = Color3.fromRGB(255, 125, 125)
    end
end)
renderBound = true
sharedEnv.ONYX_ROJEK_CLEANUP = cleanup

refreshSpeed()
status.Text = "STATUS: MENUNGGU ORDER / NAVIGASI"
