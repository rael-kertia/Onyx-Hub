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
    KMH_PER_SPEED_UNIT = 1.65,
    BRAKE_FACTOR = 28,
    OBSTACLE_CLEARANCE = 7,
    MIN_TURN_SPEED = 11,
    MAX_TURN_SPEED = 34,
    HORIZON_PADDING = 13,
    EMERGENCY_TIME = 0.2,
    STOP_RADIUS = 3.5,
    LOOKAHEAD_BASE = 9,
    LOOKAHEAD_SPEED = 0.45,
    LOOKAHEAD_MIN = 14,
    LOOKAHEAD_MAX = 28,
    STEER_GAIN = 1.6,
    STEER_SMOOTHING = 8,
    CAST_RADIUS = 1.0,
    CAST_LATERAL_LIMIT = 1.4,
    LOW_CAST_HEIGHT = 0.8,
    STALL_SPEED = 2,
    STALL_WAIT = 1.5,
    REVERSE_DURATION = 1.4,
    REVERSE_THROTTLE = -0.3,
    MAX_STUCK_ATTEMPTS = 3,
    PEDESTRIAN_REFRESH = 0.25,
    PATH_SAMPLE_STEP = 4,
    LANE_MIN_WIDTH = 14,
    LANE_MAX_OFFSET = 3.6,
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
local recoveryMode = nil
local recoveryUntil = 0
local stuckAttempts = 0
local stuckFinal = false
local laneOffsetsByPoint = {}
local laneOffsetAtVehicle = 0
local stuckPosition = nil
local recoveryStartedAt = 0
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
    local key = "ORDER:" .. tostring(order and order.OrderId) .. ":" .. tostring(target)
    if key ~= routeKey then
        routeKey = key
        progressIndex = 1
        stuckFinal = false
        recoveryMode = nil
        lowProgressSince = nil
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
    local function searchRange(first, last)
        for i = math.max(1, first), math.min(#points - 1, last) do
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

    searchRange(progressIndex - 1, progressIndex + 8)
    if bestDistance > 12 then
        bestDistance = math.huge
        bestIndex = 1
        bestPoint = points[1]
        searchRange(1, #points - 1)
    end
    progressIndex = bestIndex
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
    local key = "NAV:" .. tostring(targetPosition)
    if key ~= routeKey then
        routeKey = key
        progressIndex = 1
        stuckFinal = false
        recoveryMode = nil
        lowProgressSince = nil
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
    if #points < 2 then
        laneOffsetsByPoint = {}
        laneOffsetAtVehicle = 0
        return points
    end

    local sampled = {flat(points[1])}
    for i = 1, #points - 1 do
        local a, b = flat(points[i]), flat(points[i + 1])
        local delta = b - a
        local length = delta.Magnitude
        local steps = math.max(1, math.ceil(length / CONFIG.PATH_SAMPLE_STEP))
        for step = 1, steps do
            sampled[#sampled + 1] = a + delta * (step / steps)
        end
    end

    local shifted, offsets = {}, {}
    local firstWidth = roadWidthAt(sampled[1])
    local offset = firstWidth >= CONFIG.LANE_MIN_WIDTH
        and math.min(CONFIG.LANE_MAX_OFFSET, firstWidth / 4) or 0
    local remainingTotal = 0
    local remaining = {}
    for i = #sampled, 1, -1 do
        if i < #sampled then
            remainingTotal += (sampled[i + 1] - sampled[i]).Magnitude
        end
        remaining[i] = remainingTotal
    end

    for i, point in ipairs(sampled) do
        local before = sampled[math.max(1, i - 1)]
        local after = sampled[math.min(#sampled, i + 1)]
        local incoming = flat(point - before)
        local outgoing = flat(after - point)
        local direction = incoming + outgoing
        if direction.Magnitude < 0.1 then direction = outgoing end
        if direction.Magnitude < 0.1 then direction = incoming end

        local width = roadWidthAt(point)
        local distance = i > 1 and (point - sampled[i - 1]).Magnitude or 0
        local desiredOffset = offset
        if remaining[i] <= 15 then
            desiredOffset = 0
        elseif width >= CONFIG.LANE_MIN_WIDTH then
            desiredOffset = math.min(CONFIG.LANE_MAX_OFFSET, width / 4)
        elseif width > 0 then
            desiredOffset = 0
        end
        if width == 0 and remaining[i] > 15 then
            desiredOffset = offset
        end
        offset += math.clamp(desiredOffset - offset, -0.25 * distance, 0.25 * distance)
        if i == #sampled then offset = 0 end

        offsets[i] = offset
        if direction.Magnitude > 0.1 and i < #sampled then
            local side = Vector3.new(0, 1, 0):Cross(direction.Unit)
            shifted[i] = flat(point + side * offset)
        else
            shifted[i] = flat(point)
            offsets[i] = 0
        end
    end

    laneOffsetsByPoint = offsets
    laneOffsetAtVehicle = offsets[1] or 0
    return shifted
end
laneOf = applyLane

local function obstacleParams(vehicle)
    local ignore = {vehicle, LocalPlayer.Character, workspace.Terrain}
    local runtime = workspace:FindFirstChild("RojekRuntime")
    local vehicles = runtime and runtime:FindFirstChild("Vehicles")
    local props = runtime and runtime:FindFirstChild("OrderProps")
    if vehicles then table.insert(ignore, vehicles) end
    if props then table.insert(ignore, props) end

    -- Exclude riders whose Humanoid is seated in any motor under RojekRuntime.Vehicles.
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        local model = seat and seat:FindFirstAncestorOfClass("Model")
        if character and model and vehicles and model:IsDescendantOf(vehicles) then
            table.insert(ignore, character)
        end
    end

    -- Any boarded customer is ignored, regardless of owner.
    local customers = runtime and runtime:FindFirstChild("Customers")
    for _, customer in ipairs(customers and customers:GetDescendants() or {}) do
        if customer:GetAttribute("IsBoarded") == true then
            table.insert(ignore, customer)
        end
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore
    params.RespectCanCollide = true
    return params
end

local function isSolid(hit)
    return hit and hit.Instance:IsA("BasePart")
        and hit.Instance.CanCollide
        and hit.Normal.Y < 0.7
        and hit.Instance.Transparency < 0.95
end

local pedestrianParts, pedestrianRefreshAt, pedestrianLookup = {}, 0, {}
local function refreshPedestrianParts()
    local found, lookup, camera = {}, {}, workspace.CurrentCamera
    for _, name in ipairs({"RojekPedestrians", "RojekStreetLife"}) do
        local folder = camera and camera:FindFirstChild(name)
        for _, part in ipairs(folder and folder:GetDescendants() or {}) do
            if part:IsA("BasePart") and part.Transparency < 0.95
                and part.LocalTransparencyModifier < 0.95 then
                found[#found + 1] = part
                lookup[part] = true
            end
        end
    end
    pedestrianParts, pedestrianLookup, pedestrianRefreshAt = found, lookup, os.clock()
end

local function routePoint(points, index, projected, distance)
    return pointAlong(points, index, projected, distance)
end

local function detectObstacles(vehicle, root, points, index, projected, forward, horizon, params)
    local room, hitName, hitKind = math.huge, "—", "none"
    if os.clock() >= pedestrianRefreshAt + CONFIG.PEDESTRIAN_REFRESH then
        refreshPedestrianParts()
    end
    local function considerCast(hit, origin, direction, routeDistance)
        if not isSolid(hit) then return end
        local flatDirection = flat(direction)
        if flatDirection.Magnitude < 0.01 then return end
        local unit = flatDirection.Unit
        local lateralVector = flat(hit.Position - origin)
        local along = lateralVector:Dot(unit)
        local lateral = (lateralVector - unit * along).Magnitude
        if lateral > CONFIG.CAST_LATERAL_LIMIT then return end
        local distance = routeDistance + math.max(hit.Distance, 0)
        if distance > 0 and distance < room then
            room = distance
            hitName = hit.Instance.Name
            hitKind = pedestrianLookup[hit.Instance] and "pedestrian" or "solid"
        end
    end

    -- Keep Terrain in the ground-probe filter while excluding the vehicle and riders.
    local groundParams = RaycastParams.new()
    groundParams.FilterType = Enum.RaycastFilterType.Exclude
    local groundIgnore = {}
    for _, instance in ipairs(params.FilterDescendantsInstances) do
        if instance ~= workspace.Terrain then
            groundIgnore[#groundIgnore + 1] = instance
        end
    end
    groundParams.FilterDescendantsInstances = groundIgnore
    groundParams.RespectCanCollide = true

    local function groundHeight(point)
        local origin = Vector3.new(point.X, root.Position.Y + 20, point.Z)
        for _ = 1, 4 do
            local result = workspace:Raycast(origin, Vector3.new(0, -60, 0), groundParams)
            if not result then break end
            if result.Normal.Y > 0.5 then
                return result.Position.Y
            end
            origin = result.Position - Vector3.new(0, 0.05, 0)
        end
        return root.Position.Y - 2
    end

    -- Straight sensing is intentionally short; long-range casts follow the route only.
    local straightDistance = math.min(12, horizon)
    local rootGroundY = groundHeight(root.Position)
    local straightDirection = forward * straightDistance
    for _, sensorHeight in ipairs({0.8, 2.4}) do
        local origin = Vector3.new(root.Position.X,
            rootGroundY + sensorHeight + CONFIG.CAST_RADIUS, root.Position.Z)
        local hit = workspace:Spherecast(origin, CONFIG.CAST_RADIUS,
            straightDirection, params)
        considerCast(hit, origin, straightDirection, 0)
    end

    for distance = 0, horizon, CONFIG.PATH_SAMPLE_STEP do
        local from = routePoint(points, index, projected, distance)
        local to = routePoint(points, index, projected,
            math.min(distance + CONFIG.PATH_SAMPLE_STEP, horizon))
        local fromY, toY = groundHeight(from), groundHeight(to)
        local segment = Vector3.new(to.X - from.X, toY - fromY, to.Z - from.Z)
        if segment.Magnitude > 0.05 then
            for _, sensorHeight in ipairs({0.8, 2.4}) do
                local origin = Vector3.new(from.X,
                    fromY + sensorHeight + CONFIG.CAST_RADIUS, from.Z)
                local hit = workspace:Spherecast(origin, CONFIG.CAST_RADIUS, segment, params)
                considerCast(hit, origin, segment, distance)
            end
        end

        if distance > 0 then
            local trafficPoint = Vector3.new(from.X, root.Position.Y, from.Z)
            local ok, occupied = pcall(function()
                return TrafficSim.IsCarAt(trafficPoint)
            end)
            if ok and occupied == true and distance < room then
                room, hitName, hitKind = distance, "Kendaraan", "traffic"
            end
        end
    end

    for _, part in ipairs(pedestrianParts) do
        if part.Parent and part.Transparency < 0.95 and part.LocalTransparencyModifier < 0.95 then
            local bestDistance, bestLateral = math.huge, math.huge
            for distance = 0, horizon, CONFIG.PATH_SAMPLE_STEP do
                local pathPosition, pathDirection = routePoint(points, index, projected, distance)
                local delta = flat(part.Position - pathPosition)
                local projectedAlong = delta:Dot(pathDirection)
                local lateral = (delta - pathDirection * projectedAlong).Magnitude
                if projectedAlong >= -2 and lateral < bestLateral then
                    bestLateral = lateral
                    bestDistance = distance + math.max(projectedAlong, 0)
                end
            end
            if math.abs(part.Position.Y - root.Position.Y) < 9
                and bestLateral <= CONFIG.CAST_LATERAL_LIMIT + part.Size.X / 2
                and bestDistance > 0 and bestDistance < room then
                room, hitName, hitKind = bestDistance, part.Name, "pedestrian"
            end
        end
    end

    return room, hitName, hitKind
end
local function getTurnSpeed(points, index, projected, horizon)
    local limit, nextSharpTurn = math.huge, nil
    -- Compare consecutive 12-stud route chords so several small waypoint
    -- bends are accumulated into one stable turn estimate.
    for distance = 6, horizon, 12 do
        local p0 = routePoint(points, index, projected, distance - 6)
        local p1 = routePoint(points, index, projected, distance)
        local p2 = routePoint(points, index, projected, distance + 6)
        local first, second = flat(p1 - p0), flat(p2 - p1)
        if first.Magnitude > 0.1 and second.Magnitude > 0.1 then
            local angle = math.acos(math.clamp(first.Unit:Dot(second.Unit), -1, 1))
            if angle >= 0.25 then
                local k = math.clamp(angle / (math.pi / 2), 0, 1)
                local turnSpeed = math.max(CONFIG.MIN_TURN_SPEED,
                    CONFIG.MAX_TURN_SPEED * (1 - 0.7 * k))
                local distanceToTurn = distance
                local bound = math.sqrt(turnSpeed * turnSpeed
                    + CONFIG.BRAKE_FACTOR * distanceToTurn)
                limit = math.min(limit, bound)
                if angle >= 0.7 then
                    nextSharpTurn = nextSharpTurn or distanceToTurn
                end
            end
        end
    end
    return limit, nextSharpTurn
end

local function clearSphere(origin, direction, distance, params)
    local hit = workspace:Spherecast(origin, CONFIG.CAST_RADIUS, direction.Unit * distance, params)
    return not isSolid(hit)
end

local function logStuckParts(root, forward)
    local center = root.Position + forward * 4
    local overlap = OverlapParams.new()
    overlap.FilterType = Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances = {root.Parent, LocalPlayer.Character}
    for _, part in ipairs(workspace:GetPartBoundsInRadius(center, 4, overlap)) do
        if part:IsA("BasePart") then
            print(string.format("[ONYX AUTO NAV][NYANGKUT] %s | Pos=%s | CanCollide=%s | Size=%s",
                part:GetFullName(), tostring(part.Position), tostring(part.CanCollide), tostring(part.Size)))
        end
    end
end

local function followMapNavigation(vehicle, root, points, dt)
    local position = flat(root.Position)
    local index, projected = findProgress(points, position)
    local remaining = math.max(remainingDistance(points, index, projected),
        (points[#points] - position).Magnitude)
    local speed = math.abs(measuredSpeed)
    local limit = maxSpeed / CONFIG.KMH_PER_SPEED_UNIT
    local target = limit
    local brakeReason = "—"

    if remaining <= CONFIG.STOP_RADIUS then
        lowProgressSince = nil
        recoveryMode = nil
        stopDrive()
        return string.format("SAMPAI TUJUAN | %.2f / %.1f km/h",
            speed, speed * CONFIG.KMH_PER_SPEED_UNIT)
    end
    if stuckFinal then
        stopDrive()
        return "NYANGKUT"
    end

    local horizon = speed * speed / CONFIG.BRAKE_FACTOR + CONFIG.HORIZON_PADDING
    local forward = flat(root.CFrame.LookVector)
    forward = forward.Magnitude < 0.1 and Vector3.new(0, 0, 1) or forward.Unit
    local params = obstacleParams(vehicle)
    local room, objectName, obstacleKind = detectObstacles(vehicle, root, points, index,
        projected, forward, horizon, params)
    laneOffsetAtVehicle = laneOffsetsByPoint[index] or 0

    local obstacleLimit = room < math.huge and math.sqrt(CONFIG.BRAKE_FACTOR
        * math.max(room - 2.5, 0)) or math.huge
    local turnLimit, nextTurn = getTurnSpeed(points, index, projected, horizon)
    local destinationLimit = math.sqrt(CONFIG.BRAKE_FACTOR
        * math.max(remaining - CONFIG.STOP_RADIUS, 0))
    target = math.min(limit, obstacleLimit, turnLimit, destinationLimit)

    local lookAhead = math.clamp(9 + speed * 0.45, 14, 28)
    if nextTurn then lookAhead = math.max(10, math.min(lookAhead, nextTurn)) end
    local aim = routePoint(points, index, projected, lookAhead)
    local desired = flat(aim - position)
    desired = desired.Magnitude < 0.1 and forward or desired.Unit
    local angle = math.atan2(forward.X * desired.Z - forward.Z * desired.X,
        forward.X * desired.X + forward.Z * desired.Z)
    local steerTarget = math.clamp(angle * CONFIG.STEER_GAIN, -1, 1)
    if math.abs(steerTarget) <= 0.06 then steerTarget = 0 end

    local now = os.clock()
    local distanceFromStuck = stuckPosition and (flat(root.Position) - flat(stuckPosition)).Magnitude or 0
    if stuckPosition and distanceFromStuck > 8 then
        stuckAttempts = 0
    end
    local stopDist = speed * speed / CONFIG.BRAKE_FACTOR + 2 + speed * 0.1
    local emergency = speed > 3 and room <= stopDist
    local throttle = math.clamp(target / limit + (target - speed) / 20, 0, 1)
    local brake = false

    if recoveryMode == "reverse" then
        if now < recoveryUntil then
            throttle = CONFIG.REVERSE_THROTTLE
            steerTarget = -steerTarget
            brake = false
            brakeReason = "ANTI-NYANGKUT: MUNDUR"
        else
            recoveryMode = "forward"
            recoveryStartedAt = now
        end
    end

    if recoveryMode == "forward" then
        local escaped = stuckPosition and distanceFromStuck > 8
        local phaseExpired = now - recoveryStartedAt >= 1.5
        if escaped or phaseExpired then
            recoveryMode = nil
            lowProgressSince = now
            if escaped then
                stuckAttempts = 0
                stuckPosition = nil
            end
        else
            target = math.min(target, CONFIG.RECOVERY_SPEED)
            throttle = math.clamp(target / limit + (target - speed) / 20, 0, 1)
            brake = false
            brakeReason = "ANTI-NYANGKUT: MAJU"
            if obstacleKind == "pedestrian" or obstacleKind == "traffic" then
                throttle, brake = 0, true
                brakeReason = "MENUNGGU " .. objectName
            end
        end
    end
    if distanceFromStuck > 8 and recoveryMode ~= "reverse" then
        stuckPosition = nil
    end

    if recoveryMode == "reverse" then
        -- Reverse input remains active for the complete timed phase.
    elseif recoveryMode ~= "forward" then
        if speed < CONFIG.STALL_SPEED then
            if obstacleKind == "pedestrian" or obstacleKind == "traffic" then
                lowProgressSince = nil
                throttle, brake = 0, true
                brakeReason = "MENUNGGU " .. objectName
            else
                lowProgressSince = lowProgressSince or now
            end
        else
            lowProgressSince = nil
        end

        if lowProgressSince and now - lowProgressSince >= CONFIG.STALL_WAIT then
            logStuckParts(root, forward)
            if stuckAttempts >= CONFIG.MAX_STUCK_ATTEMPTS then
                stuckFinal = true
                throttle, brake = 0, true
                brakeReason = "NYANGKUT"
            else
                stuckAttempts += 1
                stuckPosition = flat(root.Position)
                local rearClear = clearSphere(root.Position + Vector3.new(0, CONFIG.LOW_CAST_HEIGHT, 0),
                    -forward, 5, params)
                if rearClear then
                    recoveryMode = "reverse"
                    recoveryUntil = now + CONFIG.REVERSE_DURATION
                    throttle = CONFIG.REVERSE_THROTTLE
                    steerTarget = -steerTarget
                    brake = false
                    brakeReason = string.format("ANTI-NYANGKUT %d/%d: MUNDUR", stuckAttempts, CONFIG.MAX_STUCK_ATTEMPTS)
                else
                    throttle, brake = 0, true
                    brakeReason = string.format("BELAKANG TERHALANG %d/%d", stuckAttempts, CONFIG.MAX_STUCK_ATTEMPTS)
                    lowProgressSince = now
                end
            end
        elseif emergency then
            throttle, brake = 0, true
            brakeReason = "DARURAT: " .. objectName
        elseif speed > target + 2 then
            throttle, brake = 0, true
            if obstacleLimit <= turnLimit and obstacleLimit <= destinationLimit then
                brakeReason = "HALANGAN: " .. objectName
            elseif turnLimit <= destinationLimit then
                brakeReason = "BELOKAN"
            else
                brakeReason = "TUJUAN"
            end
        end
    end

    -- Pedestrians and traffic are wait-only obstacles: never reverse or count them as stuck.
    if obstacleKind == "pedestrian" or obstacleKind == "traffic" then
        throttle, brake = 0, true
        lowProgressSince = nil
        if recoveryMode == "reverse" then recoveryMode = nil end
        brakeReason = "MENUNGGU " .. objectName
    end

    if stuckFinal then
        throttle, brake = 0, true
        brakeReason = "NYANGKUT"
    end

    local steer = smoothSteer(steerTarget, dt)
    setInputs(throttle, steer, brake)
    local roomText = room == math.huge and "∞" or string.format("%.1f", room)
    return string.format(
        "CurrentSpeed %.2f | %.1f km/h | halangan %s (%s)\nTarget %.1f | lookAhead %.1f | steerTarget %.2f | lajur %.2f\nRem: %s",
        speed, speed * CONFIG.KMH_PER_SPEED_UNIT, roomText, objectName,
        target, lookAhead, steerTarget, laneOffsetAtVehicle, brakeReason)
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
            laneOffsetsByPoint = {}
        laneOffsetAtVehicle = 0
            lowProgressSince = nil
            recoveryMode = nil
            stuckAttempts = 0
            stuckFinal = false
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
        recoveryMode = nil
        recoveryUntil = 0
        stuckAttempts = 0
        stuckFinal = false
        laneOffsetsByPoint = {}
        laneOffsetAtVehicle = 0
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
