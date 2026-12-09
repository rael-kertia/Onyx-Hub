ROJEK SIMULATOR TARGETED DIAGNOSTIC | v2.1.0
UTC=2026-12-09 17:19:01
PlaceId=132183479688792 | GameId=10773797495 | JobId=e1ab814c-a781-47e7-9a36-931ad7a8abf0
Player=Kertia911 | UserId=8861459559
READ ONLY: no remotes invoked, no input simulation, no value edits, no movement.
Character Health=100/100 | Sit=false | WalkSpeed=16
Character Position=(-10.42, 3.61, 6.34)

[TARGETED CLIENT MODULE SOURCE]
Source API: decompile
Matching modules=67 | maximum listed=45

### MODULE 1 | Players.Kertia911.PlayerScripts.RojekClient.AdminPanel
DecompiledLength=172088
Relevant source excerpts (line numbers refer to decompiled source):
0011 | local v_u_11 = v_u_1.LocalPlayer
0012 | local v_u_12 = Color3.fromRGB(239, 68, 68)
0013 | local v_u_13 = Color3.fromRGB(250, 204, 21)
0014 | local v_u_14 = {}
0015 | local v_u_15 = v2.Rojek:WaitForChild("Remotes"):WaitForChild("PlayerAction")
0016 | local function v_u_22(p16, p17) -- name: call
0017 | 	-- upvalues: (copy) v_u_15
0018 | 	local v_u_18 = p17 or {}
0019 | 	v_u_18.Op = p16
0020 | 	local function v19()
0021 | 		-- upvalues: (ref) v_u_15, (ref) v_u_18
0022 | 		return v_u_15:InvokeServer("Admin", v_u_18)
0023 | 	end
0024 | 	local v20, v21 = pcall(v19)
0025 | 	return (not v20 or type(v21) ~= "table") and {
0026 | 		["Success"] = false,
0027 | 		["Message"] = "Tidak ada jawaban dari server."
0033 | 	v_u_28.Name = "Input"
0034 | 	v_u_28.Size = p25
0035 | 	v_u_28.Position = p26
0036 | 	v_u_28.BackgroundColor3 = v_u_7.Ink
0037 | 	v_u_28.BorderSizePixel = 0
0038 | 	v_u_28.ClearTextOnFocus = false
0039 | 	v_u_28.Font = v_u_8.Medium
0040 | 	v_u_28.TextSize = 15
0041 | 	v_u_28.TextColor3 = v_u_7.Text
0042 | 	v_u_28.PlaceholderText = p24
0046 | 	v_u_28.ZIndex = 86
0047 | 	v_u_28.Parent = p23
0048 | 	v_u_6.Corner(v_u_28, 12)
0049 | 	local v_u_29 = Instance.new("UIStroke")
0050 | 	v_u_29.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
0051 | 	v_u_29.Color = v_u_7.Hairline
0052 | 	v_u_29.Transparency = 0.8
0053 | 	v_u_29.Parent = v_u_28
0054 | 	local v30 = Instance.new("UIPadding")
0055 | 	v30.PaddingLeft = UDim.new(0, 12)
0278 | 			else
0279 | 				v87 = v_u_7.InkRaised
0280 | 			end
0281 | 			v86.BackgroundColor3 = v87
0282 | 			v86.LayoutOrder = (v_u_66:GetAttribute("Rows") or 0) + 1
0283 | 			v_u_66:SetAttribute("Rows", v86.LayoutOrder)
0284 | 			v86.ZIndex = 84
0285 | 			v86.Parent = v_u_66
0286 | 			v_u_6.Corner(v86, 14)
0287 | 			v_u_6.Interact(v86, 1.02, 0.97)
0288 | 			local v88 = v_u_85.UserId == v_u_54
0374 | 			local v104 = Instance.new("Frame")
0375 | 			v104.Size = UDim2.new(1, 0, 0, 5)
0376 | 			v104.Position = UDim2.new(0, 0, 0.5, -2)
0377 | 			v104.BackgroundColor3 = v_u_7.TextMuted
0378 | 			v104.BorderSizePixel = 0
0379 | 			v104.Parent = v_u_103
0380 | 			local v_u_105 = Instance.new("Frame")
0381 | 			v_u_105.AnchorPoint = Vector2.new(0.5, 0.5)
0382 | 			v_u_105.Size = UDim2.fromOffset(18, 18)
0383 | 			v_u_105.BackgroundColor3 = v_u_13
0519 | 				["TextColor3"] = v_u_7.TextMuted
0520 | 			}
0521 | 			local v139 = string.format
0522 | 			local v140 = v97.Rank
0523 | 			v138.Text = v139("UserId %d  \226\128\162  %s Lv %d (%d XP)  \226\128\162  %d order  \226\128\162  \226\152\133 %.1f", v_u_98, tostring(v140), v97.Level, v97.TotalXP or 0, v97.Orders or 0, v97.Rating or 5)
0524 | 			v137(v136, v138)
0525 | 			v_u_9(v136, {
0526 | 				["Size"] = nil,
0527 | 				["Position"] = nil,
0528 | 				["TextSize"] = 14,
1476 | 				v_u_6.Corner(v381, 20)
1477 | 				local v382 = Instance.new("UIStroke")
1478 | 				v382.Color = v_u_7.Text
1479 | 				v382.Thickness = 3
1480 | 				v382.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
1481 | 				v382.Enabled = v_u_380[2] == v_u_56.Color
1482 | 				v382.Parent = v381
1483 | 				v_u_378[v_u_379] = v382
1484 | 				v381.Activated:Connect(function()
1485 | 					-- upvalues: (ref) v_u_56, (copy) v_u_380, (copy) v_u_357, (copy) v_u_378, (copy) v_u_379
1504 | 					end
1505 | 				end
1506 | 			end)
1507 | 			local v391 = v_u_5.Block(v_u_68, "Control", 146)
1508 | 			v_u_44(v391, "Kontrol karakter & order", 10)
1509 | 			local v399 = {
1510 | 				["Text"] = "Respawn",
1511 | 				["Size"] = nil,
1512 | 				["Position"] = nil,
1513 | 				["Quiet"] = true,
1565 | 					v405.TextColor3 = v406
1566 | 					v_u_61()
1567 | 				end)
1568 | 			end, not v97.Frozen and "Quiet" or nil)
1569 | 			v_u_40(v391, "Batalkan order", UDim2.new(0.5, -16, 0, 36), UDim2.new(0.5, 0, 0, 40), function()
1570 | 				-- upvalues: (copy) v_u_98, (ref) v_u_57, (ref) v_u_7, (ref) v_u_22, (ref) v_u_12, (ref) v_u_61
1571 | 				local v_u_407 = {
1572 | 					["UserId"] = v_u_98
1573 | 				}
1574 | 				v_u_57.Text = "Memproses..."
1575 | 				v_u_57.TextColor3 = v_u_7.TextMuted
1576 | 				local v_u_408 = "CancelOrder"
1577 | 				task.spawn(function()
1578 | 					-- upvalues: (ref) v_u_22, (copy) v_u_408, (copy) v_u_407, (ref) v_u_57, (ref) v_u_7, (ref) v_u_12, (ref) v_u_61
1579 | 					local v409 = v_u_22(v_u_408, v_u_407)
1580 | 					local v410 = v_u_57
1581 | 					local v411 = v409.Message or (v409.Success and "Berhasil." or "Gagal.")
1589 | 					end
1590 | 					v412.TextColor3 = v413
1591 | 					v_u_61()
1592 | 				end)
1593 | 			end, not v97.HasOrder and "Quiet" or nil)
1594 | 			local v_u_414 = v_u_32(v391, "Kecepatan jalan (16 normal)", UDim2.new(0.5, -20, 0, 38), UDim2.fromOffset(14, 92), true)
1595 | 			local v423 = {
1596 | 				["Text"] = "Set kecepatan",
1597 | 				["Size"] = nil,
1598 | 				["Position"] = nil,
1718 | 			local v451 = not v97.PlotOwned and "belum punya plot" or string.format("punya plot, tahap %d", v97.PlotStage or 0)
1719 | 			v_u_44(v450, string.format("Reset progres  (streak %d hari  \226\128\162  %s)", v97.LoginStreak or 0, v451), 10)
1720 | 			for v452, v_u_453 in ipairs({
1721 | 				{ "Login", "Login streak" },
1722 | 				{ "Streak", "Streak order" },
1723 | 				{ "Story", "Cerita pelanggan" },
1724 | 				{ "Feedback", "Batas feedback" }
1725 | 			}) do
1726 | 				local v461 = {
1727 | 					["Text"] = nil,
2297 | 		local v_u_631 = v_u_5.Grid(v_u_70, 4, 84, 4)
2298 | 		local function v636(p632, p633, p634) -- name: stat
2299 | 			-- upvalues: (ref) v_u_5, (copy) v_u_631, (ref) v_u_9, (ref) v_u_7, (ref) v_u_8
2300 | 			local v635 = v_u_5.Surface(v_u_631, p633, UDim2.new())
2301 | 			v635.LayoutOrder = p632
2302 | 			v_u_9(v635, {
2303 | 				["Size"] = nil,
2304 | 				["Position"] = nil,
2305 | 				["TextSize"] = 13,
2306 | 				["TextColor3"] = nil,
2349 | 		v_u_648.Parent = v647
2350 | 		local v649 = Instance.new("Frame")
2351 | 		v649.Position = UDim2.fromScale(0, 0.45)
2352 | 		v649.Size = UDim2.new(1, 0, 0, 5)
2353 | 		v649.BorderSizePixel = 0
2354 | 		v649.BackgroundColor3 = v_u_7.TextMuted
2355 | 		v649.Parent = v_u_648
2356 | 		local v_u_650 = Instance.new("Frame")
2357 | 		v_u_650.AnchorPoint = Vector2.new(0.5, 0.5)
2358 | 		v_u_650.Size = UDim2.fromOffset(18, 18)
2433 | 			-- upvalues: (copy) v_u_671, (copy) v_u_673
2434 | 			v_u_671:Disconnect()
2435 | 			v_u_673:Disconnect()
2436 | 		end)
2437 | 		local v674 = v_u_5.Block(v_u_70, "DeliveryPreview", 92)
2438 | 		v_u_44(v674, "Adegan thumbnail Rojek", 10)
2439 | 		local v675 = {
2440 | 			["Text"] = "Lihat adegan antar paket",
2441 | 			["Size"] = nil,
2442 | 			["Position"] = nil,
2449 | 			end
2450 | 		}
2451 | 		local v676 = v_u_5.Button(v674, v675)
2452 | 		v676.TextSize = 14
2453 | 		v676.Name = "PreviewDeliveryBtn"
2454 | 		local v677 = v_u_5.Block(v_u_70, "Announce", 96)
2455 | 		v_u_44(v677, "Pengumuman (server ini)", 10)
2456 | 		local v_u_678 = v_u_32(v677, "Tulis pengumuman...", UDim2.new(0.8, -24, 0, 40), UDim2.fromOffset(14, 42))
2457 | 		local v686 = {
2458 | 			["Text"] = "Kirim",
3858 | 	local v_u_1086 = Instance.new("ScreenGui")
3859 | 	v_u_1086.Name = "AdminCheatGui"
3860 | 	v_u_1086.ResetOnSpawn = false
3861 | 	v_u_1086.IgnoreGuiInset = false
3862 | 	v_u_1086.DisplayOrder = 60
3863 | 	v_u_1086.Enabled = false
3864 | 	v_u_1086.Parent = v_u_11:WaitForChild("PlayerGui")
3865 | 	local v1087 = Instance.new("TextButton")
3866 | 	v1087.Name = "Shade"
3867 | 	v1087.Size = UDim2.fromScale(1, 1)

### MODULE 2 | Players.Kertia911.PlayerScripts.RojekClient.AutoDriveController
DecompiledLength=13961
Relevant source excerpts (line numbers refer to decompiled source):
0005 | local v_u_5 = require(v2.Rojek.Shared.LocationRegistry)
0006 | local v_u_6 = require(v2.Rojek.Shared.RoadGraph)
0007 | local v_u_7 = { "RojekPedestrians", "RojekStreetLife" }
0008 | local v_u_8 = {
0009 | 	["ToPickup"] = true,
0010 | 	["AtPickup"] = true,
0011 | 	["PickupProcessing"] = true
0012 | }
0013 | local v_u_9 = {
0014 | 	["ToDropoff"] = true,
0015 | 	["AtDropoff"] = true
0016 | }
0091 | 			table.insert(v46, v66)
0092 | 		end
0093 | 		return v46
0094 | 	end
0095 | 	local function v_u_81(p68) -- name: wanderRoute
0096 | 		-- upvalues: (ref) v_u_5, (ref) v_u_6
0097 | 		local v69 = v_u_5.ByCategory.Residence
0098 | 		if not v69 or #v69 == 0 then
0099 | 			v69 = v_u_5.OrderedLocations
0100 | 		end
0101 | 		for _ = 1, 4 do
0102 | 			local v70 = v69[math.random(1, #v69)]
0103 | 			local v71
0104 | 			if v70 then
0119 | 			local v76 = p68.Z
0120 | 			if (v74 - Vector3.new(v75, 0, v76)).Magnitude <= 120 then
0121 | 				continue
0122 | 			end
0123 | 			local v77 = v_u_6.ComputeRoute
0124 | 			local v78, v79 = pcall(v77, p68, v71)
0125 | 			if not v78 or (not v79 or (not v79.Success or #v79.Waypoints < 3)) then
0126 | 				continue
0127 | 			end
0128 | 			local v80 = table.clone(v79.Waypoints)
0132 | 		return nil
0133 | 	end
0134 | 	local function v_u_98(p82) -- name: refreshPath
0135 | 		-- upvalues: (copy) p_u_30, (ref) v_u_8, (ref) v_u_9, (copy) p_u_29, (ref) v_u_34, (ref) v_u_33, (copy) v_u_67, (ref) v_u_35, (ref) v_u_36, (copy) v_u_81
0136 | 		local v83 = p_u_30.CurrentOrder
0137 | 		local v84 = p_u_30.JobState
0138 | 		local v85 = nil
0139 | 		if v83 and v_u_8[v84] then
0140 | 			v85 = v83.PickupPosition
0141 | 		elseif v83 and v_u_9[v84] then
0142 | 			v85 = v83.DropoffPosition
0143 | 		end
0144 | 		if v85 then
0145 | 			local v86 = p_u_29.ActiveWaypoints or {}
0146 | 			local v87 = v83.OrderId
0147 | 			local v88 = tostring(v87)
0148 | 			local v89 = #v86
0149 | 			local v90 = v86[1]
0150 | 			local v91 = v88 .. v84 .. v89 .. tostring(v90)
0151 | 			if v91 ~= v_u_34 then
0256 | 		local v122 = v_u_31.Character
0257 | 		table.insert(v121, v122)
0258 | 		local v123
0259 | 		if v120 then
0260 | 			v123 = v120:FindFirstChild("OrderProps")
0261 | 		else
0262 | 			v123 = v120
0263 | 		end
0264 | 		if v123 then
0265 | 			table.insert(v121, v123)
0266 | 		end
0267 | 		if v120 then
0268 | 			v120 = v120:FindFirstChild("Customers")
0269 | 		end
0270 | 		for _, v124 in ipairs(v120 and v120:GetChildren() or {}) do
0271 | 			if v124:GetAttribute("OwnerUserId") ~= v_u_31.UserId or not v124:GetAttribute("IsBoarded") then
0272 | 				continue
0273 | 			end
0309 | 			end
0310 | 		end
0311 | 		return v126
0312 | 	end
0313 | 	v_u_3:BindToRenderStep("RojekAutoDrive", Enum.RenderPriority.Input.Value + 1, function(p139)
0314 | 		-- upvalues: (copy) v_u_31, (ref) v_u_32, (copy) p_u_28, (ref) v_u_33, (ref) v_u_34, (ref) v_u_39, (ref) v_u_42, (copy) v_u_98, (copy) v_u_115, (ref) v_u_40, (ref) v_u_41, (copy) v_u_138, (ref) v_u_37, (ref) v_u_38, (ref) v_u_4, (copy) v_u_43, (ref) v_u_10, (ref) v_u_35
0315 | 		if v_u_31:GetAttribute("AutoDrive") == true then
0316 | 			v_u_32 = true
0317 | 			local v140 = v_u_31.Character
0318 | 			if v140 then
0319 | 				v140 = v_u_31.Character:FindFirstChildOfClass("Humanoid")
0320 | 			end
0461 | 							local v200 = v184 == (1 / 0) and -1 or v184
0462 | 							local v201 = v_u_35
0463 | 							local v202 = #v_u_33
0464 | 							local v203 = v158 ~= nil
0465 | 							v198:SetAttribute("AutoDriveDebug", v199("v=%.1f want=%.1f room=%.0f steer=%.2f seg=%d/%d stop=%s", v154, v178, v200, v167, v201, v202, (tostring(v203))))
0466 | 						end
0467 | 					end
0468 | 				end
0469 | 			else
0470 | 				p_u_28.TouchThrottle = 0

### MODULE 3 | Players.Kertia911.PlayerScripts.RojekClient.BonusPanel
DecompiledLength=16935
Relevant source excerpts (line numbers refer to decompiled source):
0196 | 			local v_u_49 = v_u_8.Grid(v_u_16, 1, 92, 1);
0197 | 			(function(p50, p51, p52, p53) -- name: tile
0198 | 				-- upvalues: (ref) v_u_8, (copy) v_u_49, (ref) v_u_12, (ref) v_u_10, (ref) v_u_11, (ref) v_u_14
0199 | 				local v54 = v_u_8.Surface(v_u_49, p51, UDim2.new())
0200 | 				v54.LayoutOrder = p50
0201 | 				v_u_12(v54, {
0202 | 					["Size"] = nil,
0203 | 					["Position"] = nil,
0204 | 					["TextSize"] = 15,
0205 | 					["TextColor3"] = nil,

### MODULE 4 | Players.Kertia911.PlayerScripts.RojekClient.CareerPanel
DecompiledLength=16888
Relevant source excerpts (line numbers refer to decompiled source):
0054 | 		v29.Size = UDim2.new(1, -60, 0, 6)
0055 | 		v29.Position = UDim2.fromOffset(30, 44)
0056 | 		v29.BackgroundColor3 = v_u_9.Hairline
0057 | 		v29.BackgroundTransparency = 0.82
0058 | 		v29.BorderSizePixel = 0
0059 | 		v29.ZIndex = 84
0060 | 		v29.Parent = v28
0061 | 		v_u_8.Corner(v29)
0062 | 		v_u_24.Fill = Instance.new("Frame")
0063 | 		v_u_24.Fill.Name = "Fill"
0064 | 		v_u_24.Fill.BackgroundColor3 = v_u_9.Accent
0065 | 		v_u_24.Fill.BorderSizePixel = 0
0066 | 		v_u_24.Fill.ZIndex = 85
0067 | 		v_u_24.Fill.Parent = v29
0068 | 		v_u_8.Corner(v_u_24.Fill)
0069 | 		v_u_24.Stops = {}
0070 | 		local v30 = v_u_6.RankLadder
0073 | 			local v34 = Instance.new("Frame")
0074 | 			v34.Size = UDim2.fromOffset(16, 16)
0075 | 			v34.Position = UDim2.new(v33, 0, 0.5, 0)
0076 | 			v34.AnchorPoint = Vector2.new(0.5, 0.5)
0077 | 			v34.BorderSizePixel = 0
0078 | 			v34.ZIndex = 86
0079 | 			v34.Parent = v29
0080 | 			v_u_8.Corner(v34)
0081 | 			local v35 = {
0082 | 				["Dot"] = v34,
0127 | 		local v41 = v_u_7.Grid(v_u_23, 2, 96, #v_u_3.Perks)
0128 | 		for v42, v_u_43 in ipairs(v_u_3.Perks) do
0129 | 			local v44 = v38[v_u_43.Id] == true
0130 | 			local v45 = v_u_7.Surface(v41, v_u_43.Id, UDim2.new())
0131 | 			v45.LayoutOrder = v42
0132 | 			if v44 then
0133 | 				v_u_8.Hairline(v45, 0).Color = v_u_9.Accent
0134 | 			end
0135 | 			v_u_11(v45, {
0136 | 				["Size"] = nil,
0192 | 			["Text"] = nil,
0193 | 			["Size"] = UDim2.new(0.5, 0, 0, 44),
0194 | 			["Position"] = UDim2.fromOffset(14, 8),
0195 | 			["Font"] = v_u_10.Display,
0196 | 			["Text"] = string.format("%d/%d", v51.Orders or 0, v_u_3.WeeklyOrders)
0197 | 		})
0198 | 		local v53 = v_u_11
0199 | 		local v54 = {
0200 | 			["Size"] = nil,
0201 | 			["Position"] = nil,
0217 | 		v54.TextColor3 = v55
0218 | 		v54.TextXAlignment = Enum.TextXAlignment.Right
0219 | 		v54.Text = v51.Paid and "Hadiah sudah diterima" or "Hadiah " .. v_u_12(v_u_3.WeeklyReward)
0220 | 		v53(v52, v54)
0221 | 		v_u_7.Bar(v52, UDim2.new(1, -28, 0, 10), UDim2.fromOffset(14, 58), (v51.Orders or 0) / v_u_3.WeeklyOrders)
0222 | 		v_u_11(v52, {
0223 | 			["Size"] = nil,
0224 | 			["Position"] = nil,
0225 | 			["TextSize"] = 15,
0226 | 			["TextColor3"] = nil,
0227 | 			["Text"] = "Order minggu ini",
0228 | 			["Size"] = UDim2.new(1, -28, 0, 20),
0229 | 			["Position"] = UDim2.fromOffset(14, 74),
0230 | 			["TextColor3"] = v_u_9.TextMuted
0231 | 		})
0232 | 	end
0233 | 	local function v_u_71(p57, p58, p59, p60, p61) -- name: boardColumn
0234 | 		-- upvalues: (ref) v_u_7, (ref) v_u_11, (ref) v_u_10, (ref) v_u_1, (ref) v_u_14, (ref) v_u_9
0235 | 		local v62 = v_u_7.Surface(p57, p59, UDim2.new())
0236 | 		v62.LayoutOrder = p58
0237 | 		v_u_11(v62, {
0238 | 			["Size"] = nil,
0239 | 			["Position"] = nil,
0240 | 			["Font"] = nil,
0241 | 			["TextSize"] = 18,
0317 | 	end
0318 | 	local function v_u_79(p72) -- name: renderBoard
0319 | 		-- upvalues: (ref) v_u_7, (ref) v_u_23, (copy) v_u_71, (ref) v_u_12
0320 | 		local v73 = p72.DriverBoard or {
0321 | 			["Orders"] = {},
0322 | 			["Rating"] = {}
0323 | 		}
0324 | 		local v74 = v_u_7.Grid(v_u_23, 2, 256, 2)
0325 | 		v_u_71(v74, 1, "Combo terbaik minggu ini", v73.Combo or {}, function(p75)
0326 | 			return "x" .. p75
0327 | 		end)
0328 | 		v_u_71(v74, 2, "Pendapatan hari ini", v73.Daily or {}, v_u_12)
0329 | 		local v76 = v_u_7.Grid(v_u_23, 2, 256, 2)
0330 | 		v_u_71(v76, 1, "Order terbanyak", v73.Orders, function(p77)
0331 | 			return p77 .. " order"
0332 | 		end)
0333 | 		v_u_71(v76, 2, "Rating tertinggi", v73.Rating, function(p78)
0334 | 			return string.format("%.2f \226\152\133", p78 / 100)
0335 | 		end)
0336 | 	end
0337 | 	local function v_u_86(p80, p81, p82, p83, p84) -- name: goalTile
0338 | 		-- upvalues: (ref) v_u_7, (ref) v_u_11, (ref) v_u_10, (ref) v_u_9
0339 | 		local v85 = v_u_7.Surface(p80, p82, UDim2.new())
0340 | 		v85.LayoutOrder = p81
0341 | 		v_u_11(v85, {
0342 | 			["Size"] = nil,
0343 | 			["Position"] = nil,
0344 | 			["Font"] = nil,
0345 | 			["TextSize"] = 18,
0403 | 			-- upvalues: (ref) p_u_22
0404 | 			p_u_22.Invoke("BuyRuko")
0405 | 		end
0406 | 		v93(v89, v94)
0407 | 		local v96 = v_u_5.GetVehicle(v_u_3.DreamMotorId)
0408 | 		local v97 = p87.OwnedMotorcycles[v_u_3.DreamMotorId] ~= nil
0409 | 		local v98 = v_u_86(v88, 2, "Motor impian: " .. v96.Name, v97 and "Sudah di garasimu" or v_u_12(v96.Price), v97 and 1 or p87.Balance / v96.Price)
0410 | 		v_u_7.MotorView(v98, UDim2.new(1, 0, 0, 132), UDim2.new(), v96.Id, nil)
0411 | 		v_u_11(v98, {
0412 | 			["Size"] = nil,
0421 | 			["TextColor3"] = v_u_9.TextMuted,
0422 | 			["Text"] = v97 and "" or "Beli di Garasi saat uangnya cukup"
0423 | 		})
0424 | 	end
0425 | 	local function v_u_116(p100) -- name: renderCustomers
0426 | 		-- upvalues: (ref) v_u_7, (ref) v_u_23, (ref) v_u_11, (ref) v_u_9, (ref) v_u_3, (ref) v_u_10, (ref) v_u_13
0427 | 		local v101 = {}
0428 | 		for v102, v103 in pairs(p100.Regulars or {}) do
0429 | 			table.insert(v101, {
0430 | 				["Name"] = v102,
0451 | 			local v108 = v_u_7.Grid(v_u_23, 3, 78, v107)
0452 | 			for v109 = 1, v107 do
0453 | 				local v110 = v101[v109]
0454 | 				local v111 = v_u_7.Surface(v108, v110.Name, UDim2.new())
0455 | 				v111.LayoutOrder = v109
0456 | 				local v112 = v110.Count >= v_u_3.RegularDeliveries
0457 | 				v_u_11(v111, {
0458 | 					["Size"] = nil,
0459 | 					["Position"] = nil,
0460 | 					["Font"] = nil,

### MODULE 5 | Players.Kertia911.PlayerScripts.RojekClient.CustomerChatController
DecompiledLength=3701
Relevant source excerpts (line numbers refer to decompiled source):
0001 | local v1 = game:GetService("ReplicatedStorage")
0002 | local v_u_2 = game:GetService("SoundService")
0003 | local v_u_3 = require(v1.Rojek.Shared.CustomerPersonaDefinitions)
0004 | local v_u_4 = {
0005 | 	["ActiveOrderId"] = nil,
0006 | 	["Unread"] = 0
0007 | }
0008 | local v_u_5 = nil
0009 | local v_u_6 = nil
0010 | local v_u_7 = nil
0014 | function v_u_4.OnChatUpdate(p11) -- name: OnChatUpdate
0015 | 	-- upvalues: (ref) v_u_5, (ref) v_u_8, (copy) v_u_4, (ref) v_u_7, (ref) v_u_6, (copy) v_u_3, (ref) v_u_9, (ref) v_u_10
0016 | 	if type(p11) == "table" then
0017 | 		local v12
0018 | 		if v_u_5.CurrentOrder == nil then
0019 | 			v12 = false
0020 | 		else
0021 | 			v12 = v_u_5.CurrentOrder.OrderId == p11.OrderId
0022 | 		end
0023 | 		if v12 and p11.Messages then
0024 | 			v_u_5.ChatMessages = p11.Messages
0025 | 			if v_u_5.UI.ChatModal.Visible then
0026 | 				v_u_5.RenderChatMessages()
0031 | 			if p11.IsTerminal then
0032 | 				v_u_4.Unread = 0
0033 | 				v_u_5.SetChatUnread(0)
0034 | 			else
0035 | 				local v14 = p11.OrderId
0036 | 				if v14 ~= v_u_4.ActiveOrderId then
0037 | 					v_u_4.ActiveOrderId = v14
0038 | 					v_u_8 = {}
0039 | 					v_u_4.Unread = 0
0040 | 					v_u_5.SetChatUnread(0)
0041 | 					v_u_7.ClearExcept(v14)
0042 | 				end
0043 | 			end
0044 | 			v_u_8[v13.MessageId] = true
0045 | 			if v13.Sender == "customer" then
0046 | 				if v12 then
0047 | 					local v15 = v_u_6.IsOpen
0048 | 					if v15 then
0049 | 						if v_u_6.ActiveApp == "Rojek" and v_u_5.UI.ChatModal ~= nil then
0050 | 							v15 = v_u_5.UI.ChatModal.Visible
0054 | 					end
0055 | 					if v15 then
0056 | 						v_u_4.Unread = 0
0057 | 						v_u_5.SetChatUnread(0)
0058 | 						if v_u_4.ActiveOrderId then
0059 | 							v_u_7.ClearOrder(v_u_4.ActiveOrderId)
0060 | 						end
0061 | 						return
0062 | 					end
0063 | 				end
0064 | 				if not p11.IsTerminal then
0086 | 	else
0087 | 		return
0088 | 	end
0089 | end
0090 | function v_u_4.OnOrderState(p19) -- name: OnOrderState
0091 | 	-- upvalues: (copy) v_u_4, (ref) v_u_8, (ref) v_u_5, (ref) v_u_7
0092 | 	if p19 then
0093 | 		if p19 ~= v_u_4.ActiveOrderId then
0094 | 			v_u_4.ActiveOrderId = p19
0095 | 			v_u_8 = {}
0096 | 			v_u_4.Unread = 0
0097 | 			v_u_5.SetChatUnread(0)
0098 | 			v_u_7.ClearExcept(p19)
0099 | 		end
0100 | 	else
0101 | 		v_u_4.ActiveOrderId = nil
0102 | 		v_u_4.Unread = 0
0103 | 		v_u_5.SetChatUnread(0)
0104 | 		return
0105 | 	end
0106 | end
0116 | 	end
0117 | 	if v20 then
0118 | 		v_u_4.Unread = 0
0119 | 		v_u_5.SetChatUnread(0)
0120 | 		if v_u_4.ActiveOrderId then
0121 | 			v_u_7.ClearOrder(v_u_4.ActiveOrderId)
0122 | 		end
0123 | 	end
0124 | end
0125 | function v_u_4.Init(p21) -- name: Init
0126 | 	-- upvalues: (ref) v_u_5, (ref) v_u_6, (ref) v_u_7, (ref) v_u_10, (copy) v_u_2, (copy) v_u_4
0127 | 	v_u_5 = p21.AppController
0128 | 	v_u_6 = p21.PhoneController
0129 | 	v_u_7 = p21.CustomerToastController
0130 | 	v_u_10 = Instance.new("Sound")
0131 | 	v_u_10.Name = "CustomerMessageSound"
0132 | 	v_u_10.SoundId = "rbxassetid://9113651661"
0133 | 	v_u_10.Volume = 0.5
0134 | 	v_u_10.Parent = v_u_2
0135 | 	function v_u_7.OnToastClicked(p22)
0136 | 		-- upvalues: (ref) v_u_5, (ref) v_u_6
0137 | 		if v_u_5.CurrentOrder and v_u_5.CurrentOrder.OrderId == p22 then
0138 | 			v_u_6.OpenApp("Rojek")
0139 | 			v_u_5.ShowPage("OrderAktif")
0140 | 			v_u_5.OpenChat()
0141 | 		end
0142 | 	end
0143 | 	v_u_5.OnChatOpened = v_u_4.OnChatVisibilityChanged
0144 | end

### MODULE 6 | Players.Kertia911.PlayerScripts.RojekClient.CustomerToastController
DecompiledLength=10019
Relevant source excerpts (line numbers refer to decompiled source):
0127 | end
0128 | local function v_u_72(p59) -- name: buildEntry
0129 | 	-- upvalues: (copy) v_u_3, (copy) v_u_9, (copy) v_u_4, (copy) v_u_5, (copy) v_u_14
0130 | 	local v60 = Instance.new("TextButton")
0131 | 	v60.Name = "CustomerToast"
0132 | 	v60.AutoButtonColor = false
0133 | 	v60.Text = ""
0134 | 	v60.AnchorPoint = Vector2.new(0, 1)
0135 | 	v60.BackgroundColor3 = v_u_3.Color.Ink
0136 | 	v60.BorderSizePixel = 0
0137 | 	v60.ClipsDescendants = true
0138 | 	v60.ZIndex = 151
0139 | 	v60.Parent = v_u_9.Stack
0140 | 	v_u_3.Corner(v60, v_u_3.Radius.Medium)
0141 | 	local v61 = v_u_3.Outline(v60)
0143 | 	v62.Name = "Accent"
0144 | 	v62.Size = UDim2.new(0, 3, 1, -14)
0145 | 	v62.Position = UDim2.new(0, 7, 0, 7)
0146 | 	v62.BackgroundColor3 = v_u_4.Accent
0147 | 	v62.BorderSizePixel = 0
0148 | 	v62.ZIndex = 152
0149 | 	v62.Parent = v60
0150 | 	v_u_3.Corner(v62)
0151 | 	local v63 = v_u_3.Label
0152 | 	local v64 = {
0153 | 		["Name"] = "CustomerName",
0154 | 		["Size"] = nil,
0155 | 		["Position"] = nil,
0156 | 		["Font"] = nil,
0157 | 		["TextSize"] = 14,
0158 | 		["TextColor3"] = nil,
0162 | 		["Position"] = UDim2.new(0, 18, 0, 8),
0163 | 		["Font"] = v_u_5.Bold,
0164 | 		["TextColor3"] = Color3.fromRGB(32, 214, 107)
0165 | 	}
0166 | 	local v65 = p59.CustomerName or "Pelanggan"
0167 | 	v64.Text = tostring(v65)
0168 | 	local v66 = v63(v60, v64)
0169 | 	local v67 = v_u_3.Label
0170 | 	local v68 = {
0171 | 		["Name"] = "MessageText",
0188 | 	local v71 = v_u_9.Stack.AbsoluteSize.X - 24 - 6
0189 | 	return {
0190 | 		["Alive"] = true,
0191 | 		["MessageId"] = nil,
0192 | 		["OrderId"] = nil,
0193 | 		["Card"] = nil,
0194 | 		["Stroke"] = nil,
0195 | 		["Accent"] = nil,
0196 | 		["Name"] = nil,
0197 | 		["Body"] = nil,
0198 | 		["Lines"] = nil,
0199 | 		["MessageId"] = p59.MessageId,
0200 | 		["OrderId"] = p59.OrderId,
0201 | 		["Card"] = v60,
0202 | 		["Stroke"] = v61,
0203 | 		["Accent"] = v62,
0204 | 		["Name"] = v66,
0205 | 		["Body"] = v70,
0223 | 	v_u_38(v_u_75, v_u_7, true)
0224 | 	v_u_75.Card.Activated:Connect(function()
0225 | 		-- upvalues: (copy) v_u_75, (ref) v_u_9, (ref) v_u_58
0226 | 		if v_u_75.Alive and v_u_9.OnToastClicked then
0227 | 			v_u_9.OnToastClicked(v_u_75.OrderId, v_u_75.MessageId)
0228 | 		end
0229 | 		v_u_58(v_u_75)
0230 | 	end)
0231 | 	task.delay(2.8, function()
0232 | 		-- upvalues: (copy) v_u_75, (ref) v_u_38, (ref) v_u_8
0238 | 		-- upvalues: (ref) v_u_58, (copy) v_u_75
0239 | 		v_u_58(v_u_75)
0240 | 	end)
0241 | end
0242 | function v_u_9.ClearOrder(p76) -- name: ClearOrder
0243 | 	-- upvalues: (copy) v_u_9, (copy) v_u_58
0244 | 	for v77 = #v_u_9.Entries, 1, -1 do
0245 | 		local v78 = v_u_9.Entries[v77]
0246 | 		if v78.OrderId ~= p76 then
0247 | 			continue
0248 | 		end
0249 | 		v_u_58(v78)
0250 | 	end
0251 | end
0252 | function v_u_9.ClearExcept(p79) -- name: ClearExcept
0253 | 	-- upvalues: (copy) v_u_9, (copy) v_u_58
0254 | 	for v80 = #v_u_9.Entries, 1, -1 do
0255 | 		local v81 = v_u_9.Entries[v80]
0256 | 		if v81.OrderId == p79 then
0257 | 			continue
0258 | 		end
0259 | 		v_u_58(v81)
0260 | 	end
0261 | end
0262 | function v_u_9.Init(p_u_82, p_u_83) -- name: Init
0263 | 	-- upvalues: (copy) v_u_9, (copy) v_u_2, (copy) v_u_3, (copy) v_u_55
0264 | 	v_u_9.ScreenGui = p_u_82
0265 | 	local v84 = p_u_82:FindFirstChild("CustomerToastContainer")
0266 | 	if v84 then
0267 | 		v84:Destroy()
0268 | 	end
0269 | 	v_u_9.Entries = {}
0270 | 	local v_u_85 = Instance.new("Frame")
0271 | 	v_u_85.Name = "CustomerToastContainer"
0272 | 	v_u_85.AnchorPoint = Vector2.new(0, 1)
0273 | 	v_u_85.BackgroundTransparency = 1
0274 | 	v_u_85.ZIndex = 150
0275 | 	v_u_85.Parent = p_u_82
0276 | 	v_u_9.Container = v_u_85
0277 | 	v_u_9.Stack = v_u_85
0278 | 	local v86 = p_u_82:FindFirstChild("CustomerToastAboveSlider")
0279 | 	if v86 then
0280 | 		v86:Destroy()
0281 | 	end
0282 | 	if v_u_2.TouchEnabled then
0283 | 		local v_u_87 = Instance.new("Frame")
0284 | 		v_u_87.Name = "CustomerToastAboveSlider"
0285 | 		v_u_87.AnchorPoint = Vector2.new(0, 1)
0286 | 		v_u_87.BackgroundTransparency = 1
0287 | 		v_u_87.ZIndex = 150
0288 | 		v_u_87.Parent = p_u_82
0289 | 		v_u_9.Stack = v_u_87

### MODULE 7 | Players.Kertia911.PlayerScripts.RojekClient.GangPanel
DecompiledLength=29894
Relevant source excerpts (line numbers refer to decompiled source):
0002 | local v_u_2 = game:GetService("ReplicatedStorage")
0003 | local v_u_3 = game:GetService("UserInputService")
0004 | local v_u_4 = require(v_u_2.Rojek.Shared.CurrencyFormatter)
0005 | local v_u_5 = require(v_u_2.Rojek.Shared.GangConfig)
0006 | local v_u_6 = require(v_u_2.Rojek.Shared.OrderStates)
0007 | local v_u_7 = require(script.Parent:WaitForChild("ProfilePanel"))
0008 | local v_u_8 = require(script.Parent:WaitForChild("PanelKit"))
0009 | local v_u_9 = require(script.Parent:WaitForChild("UITheme"))
0010 | local v_u_10 = require(v_u_2.Rojek.Shared.Lang)
0011 | local v_u_11 = v_u_9.Color
0033 | 		v27.Position = UDim2.new(0.5, 0, 0, 36)
0034 | 		v27.AnchorPoint = Vector2.new(0.5, 0)
0035 | 		v27.BackgroundColor3 = v_u_11.InkRaised
0036 | 		v27.Rotation = 45
0037 | 		v27.BorderSizePixel = 0
0038 | 		v27.ZIndex = 84
0039 | 		v27.Parent = v26
0040 | 		v_u_9.Corner(v27, 22)
0041 | 		local v28 = Instance.new("UIStroke")
0042 | 		v28.Color = v_u_11.Outline
0179 | 		local v39 = v_u_8.Grid(v_u_19, 3, 112, #v_u_5.Basecamps)
0180 | 		for v40, v_u_41 in ipairs(v_u_5.Basecamps) do
0181 | 			local v_u_42 = v_u_41.Id == p38.Basecamp
0182 | 			local v43 = v_u_8.Surface(v39, v_u_41.Id, UDim2.new())
0183 | 			v43.LayoutOrder = v40
0184 | 			if v_u_42 then
0185 | 				v_u_9.Hairline(v43, 0).Color = v_u_11.Accent
0186 | 			end
0187 | 			v_u_13(v43, {
0188 | 				["Size"] = nil,
0349 | 					["OnClick"] = function() -- name: OnClick
0350 | 						-- upvalues: (ref) v_u_2, (copy) v_u_67, (ref) p_u_18, (ref) v_u_7
0351 | 						task.spawn(function()
0352 | 							-- upvalues: (ref) v_u_2, (ref) v_u_67, (ref) p_u_18, (ref) v_u_7
0353 | 							local v_u_69 = v_u_2.Rojek.Remotes:WaitForChild("PlayerAction")
0354 | 							local function v70()
0355 | 								-- upvalues: (copy) v_u_69, (ref) v_u_67
0356 | 								return v_u_69:InvokeServer("GetDriverProfile", {
0357 | 									["UserId"] = v_u_67.UserId
0358 | 								})
0359 | 							end
0360 | 							local v71, v72 = pcall(v70)
0361 | 							if v71 and (type(v72) == "table" and (v72.Success and v72.DriverProfile)) then
0376 | 	end
0377 | 	local function v_u_86(p74) -- name: renderGoal
0378 | 		-- upvalues: (ref) v_u_5, (ref) v_u_4, (ref) v_u_8, (ref) v_u_19, (ref) v_u_13, (ref) v_u_12, (ref) v_u_11, (copy) p_u_18
0379 | 		local v75 = p74.Goal or v_u_5.WeeklyGoal
0380 | 		local v76 = p74.WeekOrders or 0
0381 | 		local v77 = p74.ClaimedCount or (p74.Claimed and 1 or 0)
0382 | 		local v78 = p74.Claimable or ((p74.Claimed or v75 > v76) and 0 or 1)
0383 | 		local v79 = v76 - ((p74.NextMilestone or (v77 + 1) * v75) - v75)
0384 | 		local v80 = math.clamp(v79, 0, v75)
0385 | 		local v81 = v_u_4.FormatRp(p74.Reward or v_u_5.WeeklyReward)
0392 | 			["Text"] = nil,
0393 | 			["Size"] = UDim2.new(1, -160, 0, 26),
0394 | 			["Position"] = UDim2.fromOffset(14, 12),
0395 | 			["Font"] = v_u_12.Bold,
0396 | 			["Text"] = string.format("Bonus Geng: Tiap %d order = %s", v75, v81)
0397 | 		})
0398 | 		local v83
0399 | 		if v78 > 0 then
0400 | 			v83 = string.format("%d order  \226\128\162  %dx bonus siap diklaim (%s)!", v76, v78, v_u_4.FormatRp(v78 * (p74.Reward or v_u_5.WeeklyReward)))
0401 | 		else
0402 | 			v83 = string.format("%d / %d order menuju bonus ke-%d  \226\128\162  hadiah %s", v80, v75, v77 + 1, v81)
0403 | 		end
0404 | 		v_u_13(v82, {
0405 | 			["Size"] = nil,
0406 | 			["Position"] = nil,
0407 | 			["TextSize"] = 14,
0440 | 		local v88 = v_u_8.Grid(v_u_19, 8, 44, #v_u_5.Colors)
0441 | 		for v89, v_u_90 in ipairs(v_u_5.Colors) do
0442 | 			local v91 = Instance.new("TextButton")
0443 | 			v91.Name = v_u_90.Id
0444 | 			v91.LayoutOrder = v89
0445 | 			v91.BackgroundColor3 = v_u_90.Color
0446 | 			v91.AutoButtonColor = false
0447 | 			v91.Text = ""
0448 | 			v91.ZIndex = 85
0449 | 			v91.Active = p_u_87.IsOwner
0479 | 		local v96 = v_u_8.Grid(v_u_19, 6, 58, #v94)
0480 | 		for v97, v_u_98 in ipairs(v94) do
0481 | 			local v99 = Instance.new("TextButton")
0482 | 			v99.Name = "Logo_" .. (v_u_98.Id == "" and "Inisial" or v_u_98.Id)
0483 | 			v99.LayoutOrder = v97
0484 | 			v99.BackgroundColor3 = v_u_5.GetColor(p_u_87.Color).Color
0485 | 			v99.AutoButtonColor = false
0486 | 			v99.Text = ""
0487 | 			v99.ZIndex = 85
0488 | 			v99.Active = p_u_87.IsOwner
0521 | 			if v_u_98.Id == (p_u_87.Logo or "") then
0522 | 				local v104 = Instance.new("UIStroke")
0523 | 				v104.Color = v_u_11.Text
0524 | 				v104.Thickness = 3
0525 | 				v104.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
0526 | 				v104.Parent = v99
0527 | 			end
0528 | 			if not p_u_87.IsOwner then
0529 | 				continue
0530 | 			end
0539 | 		local v105 = v_u_8.Grid(v_u_19, 8, 36, #v_u_5.Colors)
0540 | 		for v106, v_u_107 in ipairs(v_u_5.Colors) do
0541 | 			local v108 = Instance.new("TextButton")
0542 | 			v108.Name = "Tint_" .. v_u_107.Id
0543 | 			v108.LayoutOrder = v106
0544 | 			v108.BackgroundColor3 = v_u_107.Color
0545 | 			v108.AutoButtonColor = false
0546 | 			v108.Text = ""
0547 | 			v108.ZIndex = 85
0548 | 			v108.Active = p_u_87.IsOwner
0551 | 			if v_u_107.Id == p_u_87.LogoColor then
0552 | 				local v109 = Instance.new("UIStroke")
0553 | 				v109.Color = v_u_11.Text
0554 | 				v109.Thickness = 3
0555 | 				v109.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
0556 | 				v109.Parent = v108
0557 | 			end
0558 | 			if not p_u_87.IsOwner then
0559 | 				continue
0560 | 			end
0629 | 		local v116 = p114.Board or {}
0630 | 		if #v116 == 0 then
0631 | 			v_u_8.Row(v_u_19, {
0632 | 				["Title"] = "Papan masih kosong",
0633 | 				["Detail"] = "Selesaikan order bersama gengmu."
0634 | 			})
0635 | 		else
0636 | 			for v117, v118 in ipairs(v116) do
0637 | 				local v119 = v_u_8.Block(v_u_19, "Rank" .. v117, 58)
0638 | 				local v120
0687 | 					["Position"] = UDim2.new(1, -14, 0, 0),
0688 | 					["AnchorPoint"] = Vector2.new(1, 0),
0689 | 					["Font"] = v_u_12.Bold,
0690 | 					["TextXAlignment"] = Enum.TextXAlignment.Right,
0691 | 					["Text"] = v118.Orders .. " order"
0692 | 				})
0693 | 			end
0694 | 		end
0695 | 	end
0696 | 	local function v_u_144(p125, p126, p127) -- name: renderDrivers
0697 | 		-- upvalues: (ref) v_u_6, (ref) v_u_1, (ref) v_u_8, (ref) v_u_19, (copy) p_u_18
0698 | 		local v128 = v_u_6.JobState
0699 | 		local v129 = p125.JobState
0700 | 		local v130 = (v129 == v128.ToPickup or v129 == v128.PickupProcessing) and true or v129 == v128.AtPickup
0701 | 		local v131 = p126.Drivers or {}
0702 | 		local v132 = v_u_1.LocalPlayer
0703 | 		local v133
0704 | 		if v132 then
0705 | 			v133 = v132.Character
0814 | 			if v130 then
0815 | 				v_u_8.Row(v_u_19, {
0816 | 					["Title"] = nil,
0817 | 					["Detail"] = nil,
0818 | 					["Button"] = "Oper order",
0819 | 					["Enabled"] = nil,
0820 | 					["OnClick"] = nil,
0821 | 					["Title"] = v_u_137.Name,
0822 | 					["Detail"] = v_u_137.CanTakeOrder and "Sedang menunggu order" or "Sedang sibuk",
0823 | 					["Enabled"] = v_u_137.CanTakeOrder,
0824 | 					["OnClick"] = function() -- name: OnClick
0825 | 						-- upvalues: (ref) p_u_18, (copy) v_u_137
0826 | 						p_u_18.Invoke("TransferOrder", {
0827 | 							["UserId"] = v_u_137.UserId
0828 | 						})
0829 | 					end
0830 | 				})
0831 | 			end

### MODULE 8 | Players.Kertia911.PlayerScripts.RojekClient.GarageController
DecompiledLength=137324
Relevant source excerpts (line numbers refer to decompiled source):
0011 | local v_u_11 = require(script.Parent:WaitForChild("UITheme"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("PhoneIcons"))
0013 | local v_u_13 = require(script.Parent:WaitForChild("PaintPicker"))
0014 | local v_u_14 = require(script.Parent:WaitForChild("GarageScene"))
0015 | local v_u_15 = v_u_4.Rojek.Remotes:WaitForChild("PlayerAction")
0016 | local v_u_16 = v_u_11.Color
0017 | local v_u_17 = v_u_11.Font
0018 | local _ = v_u_11.Motion
0019 | local v_u_18 = UDim2.new(0, 0, -1, -8)
0020 | local v_u_19 = UDim2.new(0, 0, 0, 0)
0134 | 	v51.Parent = p44
0135 | 	v_u_11.Glass(v51, v50)
0136 | 	v_u_11.Interact(v51, 1.02, 0.97)
0137 | 	v51.Size = UDim2.new(0.25, -8, 1, 0)
0138 | 	v51.LayoutOrder = p46
0139 | 	v51.BackgroundTransparency = 0.08
0140 | 	local v52 = v51:FindFirstChild("Depth")
0141 | 	if v52 then
0142 | 		v52:Destroy()
0143 | 	end
0251 | 	v74.Parent = p72
0252 | 	v_u_11.Glass(v74, 16)
0253 | 	v_u_11.Interact(v74, 1.02, 0.97)
0254 | 	v74.Size = UDim2.new(0, p73.Width or 124, 0, 96)
0255 | 	v74.LayoutOrder = p73.Order
0256 | 	local v75 = v74:FindFirstChildOfClass("UIStroke")
0257 | 	if v75 and p73.Selected then
0258 | 		v75.Color = v_u_16.Accent
0259 | 		v75.Thickness = 2
0260 | 		v75.Transparency = 0
0282 | 				v79 = v_u_16.Hairline
0283 | 			end
0284 | 			v78.BackgroundColor3 = v79
0285 | 			v78.BackgroundTransparency = v77 <= p73.Pips and 0 or 0.82
0286 | 			v78.BorderSizePixel = 0
0287 | 			v78.ZIndex = 3
0288 | 			v78.Parent = v74
0289 | 			v_u_11.Corner(v78)
0290 | 		end
0291 | 	end
0460 | 	if v129 then
0461 | 		v129 = v_u_30.Profile
0462 | 	end
0463 | 	local v130 = v129 and v129.ActiveMotorcycleId or "starter_100"
0464 | 	local v131 = v_u_10.GetVehicle(v130)
0465 | 	local v132 = v_u_30
0466 | 	if v132 then
0467 | 		v132 = v_u_30.Profile
0468 | 	end
0469 | 	local v133 = v132 and v132.OwnedMotorcycles
0504 | 	local v147 = 0
0505 | 	for _ in pairs(v128.OwnedMotorcycles) do
0506 | 		v147 = v147 + 1
0507 | 	end
0508 | 	v_u_29.ChangeDetail.Text = string.format("%d dari %d motor dimiliki", v147, #v_u_10.OrderedIds)
0509 | 	local v148 = v_u_14.ShowMotor
0510 | 	if v133 then
0511 | 		v133 = v133.ActiveColor
0512 | 	end
0513 | 	v148(v130, v133)
0574 | 	for v_u_172 = 0, v_u_10.MaxUpgradeLevel do
0575 | 		local v173 = v_u_10.GetUpgradeCost(v_u_153, v_u_172)
0576 | 		local v174 = v_u_172 == v160 and "Terpasang" or (v_u_172 <= v162 and "Dimiliki" or v_u_8.FormatRp(v173))
0577 | 		v_u_84(v_u_29.Cards, {
0578 | 			["Order"] = v_u_172,
0579 | 			["Title"] = v_u_172 == 0 and "Standar" or "Level " .. v_u_172,
0580 | 			["Detail"] = v174,
0581 | 			["Done"] = v_u_172 == v160,
0582 | 			["Pips"] = v_u_172,
0583 | 			["Selected"] = v_u_172 == v_u_35.Level,
0608 | 		v178 = v177
0609 | 	end
0610 | 	if v_u_150.Id == "Engine" then
0611 | 		v_u_84(v_u_29.Cards, {
0612 | 			["Order"] = 100,
0613 | 			["Title"] = "Turbo Engine",
0614 | 			["Detail"] = nil,
0615 | 			["Done"] = nil,
0616 | 			["Selected"] = nil,
0617 | 			["OnClick"] = nil,
0656 | 						task.spawn(function()
0657 | 							-- upvalues: (ref) v_u_15, (copy) v_u_187, (copy) v_u_186, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
0658 | 							local function v188()
0659 | 								-- upvalues: (ref) v_u_15, (ref) v_u_187, (ref) v_u_186
0660 | 								return v_u_15:InvokeServer(v_u_187, v_u_186)
0661 | 							end
0662 | 							local v189, v190 = pcall(v188)
0663 | 							v_u_32 = false
0664 | 							if v189 and type(v190) == "table" then
0665 | 								if v190.State then
0723 | 						task.spawn(function()
0724 | 							-- upvalues: (ref) v_u_15, (copy) v_u_198, (copy) v_u_197, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
0725 | 							local function v199()
0726 | 								-- upvalues: (ref) v_u_15, (ref) v_u_198, (ref) v_u_197
0727 | 								return v_u_15:InvokeServer(v_u_198, v_u_197)
0728 | 							end
0729 | 							local v200, v201 = pcall(v199)
0730 | 							v_u_32 = false
0731 | 							if v200 and type(v201) == "table" then
0732 | 								if v201.State then
0790 | 					task.spawn(function()
0791 | 						-- upvalues: (ref) v_u_15, (copy) v_u_209, (copy) v_u_208, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
0792 | 						local function v210()
0793 | 							-- upvalues: (ref) v_u_15, (ref) v_u_209, (ref) v_u_208
0794 | 							return v_u_15:InvokeServer(v_u_209, v_u_208)
0795 | 						end
0796 | 						local v211, v212 = pcall(v210)
0797 | 						v_u_32 = false
0798 | 						if v211 and type(v212) == "table" then
0799 | 							if v212.State then
0881 | 					task.spawn(function()
0882 | 						-- upvalues: (ref) v_u_15, (copy) v_u_226, (copy) v_u_225, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
0883 | 						local function v227()
0884 | 							-- upvalues: (ref) v_u_15, (ref) v_u_226, (ref) v_u_225
0885 | 							return v_u_15:InvokeServer(v_u_226, v_u_225)
0886 | 						end
0887 | 						local v228, v229 = pcall(v227)
0888 | 						v_u_32 = false
0889 | 						if v228 and type(v229) == "table" then
0890 | 							if v229.State then
0950 | 					task.spawn(function()
0951 | 						-- upvalues: (ref) v_u_15, (copy) v_u_239, (copy) v_u_238, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
0952 | 						local function v240()
0953 | 							-- upvalues: (ref) v_u_15, (ref) v_u_239, (ref) v_u_238
0954 | 							return v_u_15:InvokeServer(v_u_239, v_u_238)
0955 | 						end
0956 | 						local v241, v242 = pcall(v240)
0957 | 						v_u_32 = false
0958 | 						if v241 and type(v242) == "table" then
0959 | 							if v242.State then
1024 | 	local v255 = v252 and v252.ActiveSeat or v_u_10.DefaultSeat
1025 | 	local v256 = v252 and (v252.OwnedSeats or {}) or {}
1026 | 	v_u_35.SeatId = v_u_35.SeatId or v255
1027 | 	v_u_71(v_u_29.Cards)
1028 | 	for v257, v_u_258 in ipairs(v_u_10.OrderedSeatIds) do
1029 | 		local v259 = v_u_10.SeatColors[v_u_258]
1030 | 		local v260 = v259.Price == 0 and true or v256[v_u_258] == true
1031 | 		local v261 = v255 == v_u_258
1032 | 		v_u_84(v_u_29.Cards, {
1033 | 			["Order"] = nil,
1034 | 			["Title"] = nil,
1035 | 			["Detail"] = nil,
1036 | 			["Done"] = nil,
1037 | 			["Swatch"] = nil,
1038 | 			["Width"] = 104,
1039 | 			["Selected"] = nil,
1040 | 			["OnClick"] = nil,
1041 | 			["Order"] = v257,
1042 | 			["Title"] = v259.Name,
1043 | 			["Detail"] = v261 and "Dipakai" or (v260 and "Dimiliki" or v_u_8.FormatRp(v259.Price)),
1044 | 			["Done"] = v261 or v260,
1045 | 			["Swatch"] = v259.Color,
1046 | 			["Selected"] = v_u_258 == v_u_35.SeatId,
1080 | 				task.spawn(function()
1081 | 					-- upvalues: (ref) v_u_15, (copy) v_u_265, (copy) v_u_264, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
1082 | 					local function v266()
1083 | 						-- upvalues: (ref) v_u_15, (ref) v_u_265, (ref) v_u_264
1084 | 						return v_u_15:InvokeServer(v_u_265, v_u_264)
1085 | 					end
1086 | 					local v267, v268 = pcall(v266)
1087 | 					v_u_32 = false
1088 | 					if v267 and type(v268) == "table" then
1089 | 						if v268.State then
1169 | 						task.spawn(function()
1170 | 							-- upvalues: (ref) v_u_15, (copy) v_u_297, (copy) v_u_296, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
1171 | 							local function v298()
1172 | 								-- upvalues: (ref) v_u_15, (ref) v_u_297, (ref) v_u_296
1173 | 								return v_u_15:InvokeServer(v_u_297, v_u_296)
1174 | 							end
1175 | 							local v299, v300 = pcall(v298)
1176 | 							v_u_32 = false
1177 | 							if v299 and type(v300) == "table" then
1178 | 								if v300.State then
1232 | 					task.spawn(function()
1233 | 						-- upvalues: (ref) v_u_15, (copy) v_u_307, (copy) v_u_306, (ref) v_u_32, (ref) v_u_34, (ref) v_u_29, (ref) v_u_27, (ref) v_u_26, (ref) v_u_36, (ref) v_u_30
1234 | 						local function v308()
1235 | 							-- upvalues: (ref) v_u_15, (ref) v_u_307, (ref) v_u_306
1236 | 							return v_u_15:InvokeServer(v_u_307, v_u_306)
1237 | 						end
1238 | 						local v309, v310 = pcall(v308)
... excerpts truncated at 180 lines.

### MODULE 9 | Players.Kertia911.PlayerScripts.RojekClient.GarageScene
DecompiledLength=35099
Relevant source excerpts (line numbers refer to decompiled source):
0166 | 		["Distance"] = 5.5,
0167 | 		["Yaw"] = -165,
0168 | 		["Pitch"] = 0.12
0169 | 	},
0170 | 	["BoxDelivery"] = {
0171 | 		["Focus"] = Vector3.new(0, 1.2, 2.6),
0172 | 		["Distance"] = 8,
0173 | 		["Yaw"] = -45,
0174 | 		["Pitch"] = 0.2
0175 | 	},

### MODULE 10 | Players.Kertia911.PlayerScripts.RojekClient.HolderPhoneView
DecompiledLength=12032
Relevant source excerpts (line numbers refer to decompiled source):
0082 | 	v25.Name = "Bg"
0083 | 	v25.Position = v22
0084 | 	v25.Size = v23
0085 | 	v25.BackgroundColor3 = v24
0086 | 	v25.BorderSizePixel = 0
0087 | 	v25.ZIndex = 1
0088 | 	v25.Parent = v20
0089 | 	local v26 = Instance.new("UIScale")
0090 | 	v26.Name = "HiResScale"
0091 | 	v26.Scale = 2
0097 | 	v30.Name = "MapViewport"
0098 | 	v30.Position = v27
0099 | 	v30.Size = v28
0100 | 	v30.BackgroundColor3 = v29
0101 | 	v30.BorderSizePixel = 0
0102 | 	v30.ZIndex = 2
0103 | 	v30.Parent = v25
0104 | 	v30.ClipsDescendants = true
0105 | 	local v31 = v_u_3.new(v30, 6000, {
0106 | 		["ZIndex"] = 3,
0107 | 		["Rotating"] = true,
0108 | 		["RoadMin"] = 5,
0109 | 		["RouteWidth"] = 8,
0110 | 		["PinSize"] = 16
0111 | 	})
0112 | 	local v32 = {}
0113 | 	local v33 = UDim2.fromOffset(0, 0)
0114 | 	local v34 = UDim2.new(1, 0, 0, 130)
0117 | 	v36.Name = "TopMask"
0118 | 	v36.Position = v33
0119 | 	v36.Size = v34
0120 | 	v36.BackgroundColor3 = v35
0121 | 	v36.BorderSizePixel = 0
0122 | 	v36.ZIndex = 16
0123 | 	v36.Parent = v25
0124 | 	table.insert(v32, v36)
0125 | 	local v37 = UDim2.fromOffset(0, 362)
0126 | 	local v38 = UDim2.new(1, 0, 1, -362)
0129 | 	v40.Name = "BottomMask"
0130 | 	v40.Position = v37
0131 | 	v40.Size = v38
0132 | 	v40.BackgroundColor3 = v39
0133 | 	v40.BorderSizePixel = 0
0134 | 	v40.ZIndex = 16
0135 | 	v40.Parent = v25
0136 | 	table.insert(v32, v40)
0137 | 	local v41 = UDim2.fromOffset(0, 130)
0138 | 	local v42 = UDim2.fromOffset(6, 232)
0141 | 	v44.Name = "LeftMask"
0142 | 	v44.Position = v41
0143 | 	v44.Size = v42
0144 | 	v44.BackgroundColor3 = v43
0145 | 	v44.BorderSizePixel = 0
0146 | 	v44.ZIndex = 16
0147 | 	v44.Parent = v25
0148 | 	table.insert(v32, v44)
0149 | 	local v45 = UDim2.fromOffset(194, 130)
0150 | 	local v46 = UDim2.fromOffset(6, 232)
0153 | 	v48.Name = "RightMask"
0154 | 	v48.Position = v45
0155 | 	v48.Size = v46
0156 | 	v48.BackgroundColor3 = v47
0157 | 	v48.BorderSizePixel = 0
0158 | 	v48.ZIndex = 16
0159 | 	v48.Parent = v25
0160 | 	table.insert(v32, v48)
0161 | 	local v49 = UDim2.fromOffset(6, 130)
0162 | 	local v50 = UDim2.fromOffset(188, 232)
0163 | 	local v51 = v21.Card
0164 | 	local v52 = Instance.new("Frame")
0165 | 	v52.Name = "MapBorder"
0166 | 	v52.Position = v49
0167 | 	v52.Size = v50
0168 | 	v52.BackgroundColor3 = v51
0169 | 	v52.BorderSizePixel = 0
0170 | 	v52.ZIndex = 17
0171 | 	v52.Parent = v25
0172 | 	v52.BackgroundTransparency = 1
0173 | 	v_u_1.Corner(v52, 12)
0174 | 	v_u_2.Stroke(v52, v21.Line, 2)
0179 | 	v56.Name = "DriverMarker"
0180 | 	v56.Position = v53
0181 | 	v56.Size = v54
0182 | 	v56.BackgroundColor3 = v55
0183 | 	v56.BorderSizePixel = 0
0184 | 	v56.ZIndex = 18
0185 | 	v56.Parent = v52
0186 | 	v56.AnchorPoint = Vector2.new(0.5, 0.5)
0187 | 	v_u_1.Corner(v56, 8)
0188 | 	local v57 = Instance.new("UIStroke")
0227 | 	v62.Name = "Header"
0228 | 	v62.Position = v59
0229 | 	v62.Size = v60
0230 | 	v62.BackgroundColor3 = v61
0231 | 	v62.BorderSizePixel = 0
0232 | 	v62.ZIndex = 17
0233 | 	v62.Parent = v25
0234 | 	local v63 = v_u_14(v62, "Clock", {
0235 | 		["Size"] = nil,
0236 | 		["Position"] = nil,
0252 | 	v67.Name = "Notch"
0253 | 	v67.Position = v64
0254 | 	v67.Size = v65
0255 | 	v67.BackgroundColor3 = v66
0256 | 	v67.BorderSizePixel = 0
0257 | 	v67.ZIndex = 20
0258 | 	v67.Parent = v62
0259 | 	v67.AnchorPoint = Vector2.new(0.5, 0)
0260 | 	v_u_1.Corner(v67)
0261 | 	for v68 = 1, 3 do
0268 | 		v74.Name = v70
0269 | 		v74.Position = v71
0270 | 		v74.Size = v72
0271 | 		v74.BackgroundColor3 = v73
0272 | 		v74.BorderSizePixel = 0
0273 | 		v74.ZIndex = 20
0274 | 		v74.Parent = v62
0275 | 	end
0276 | 	local v75 = UDim2.fromOffset(167, 7)
0277 | 	local v76 = UDim2.fromOffset(18, 9)
0280 | 	v78.Name = "Battery"
0281 | 	v78.Position = v75
0282 | 	v78.Size = v76
0283 | 	v78.BackgroundColor3 = v77
0284 | 	v78.BorderSizePixel = 0
0285 | 	v78.ZIndex = 20
0286 | 	v78.Parent = v62
0287 | 	v_u_1.Corner(v78, 3)
0288 | 	local v79 = v_u_14(v62, "Badge", {
0289 | 		["Size"] = nil,
0324 | 	v84.Name = "SheetTop"
0325 | 	v84.Position = v81
0326 | 	v84.Size = v82
0327 | 	v84.BackgroundColor3 = v83
0328 | 	v84.BorderSizePixel = 0
0329 | 	v84.ZIndex = 18
0330 | 	v84.Parent = v25
0331 | 	v_u_1.Corner(v84, 16)
0332 | 	local v85 = UDim2.fromOffset(6, 70)
0333 | 	local v86 = UDim2.fromOffset(188, 54)
0336 | 	v88.Name = "FareCard"
0337 | 	v88.Position = v85
0338 | 	v88.Size = v86
0339 | 	v88.BackgroundColor3 = v87
0340 | 	v88.BorderSizePixel = 0
0341 | 	v88.ZIndex = 19
0342 | 	v88.Parent = v25
0343 | 	v_u_1.Corner(v88, 12)
0344 | 	v_u_2.Stroke(v88, v21.Line, 1)
0345 | 	local v89 = Instance.new("UIPadding")
0348 | 	v89.PaddingLeft = UDim.new(0, 10)
0349 | 	v89.PaddingRight = UDim.new(0, 10)
0350 | 	v89.Parent = v88
0351 | 	local v90 = Instance.new("UIListLayout")
0352 | 	v90.SortOrder = Enum.SortOrder.LayoutOrder
0353 | 	v90.Padding = UDim.new(0, 1)
0354 | 	v90.VerticalAlignment = Enum.VerticalAlignment.Center
0355 | 	v90.Parent = v88
0356 | 	local v91 = v_u_14(v88, "Fare", {
0357 | 		["Size"] = nil,
0358 | 		["Font"] = nil,
0359 | 		["TextSize"] = 19,
0360 | 		["TextColor3"] = nil,
0361 | 		["Text"] = "",
0362 | 		["LayoutOrder"] = 1,
0363 | 		["ZIndex"] = 20,
0364 | 		["Size"] = UDim2.new(1, 0, 0, 20),
0365 | 		["Font"] = v_u_4.Display,
0366 | 		["TextColor3"] = v21.Green
0367 | 	})
0373 | 		["TextWrapped"] = true,
0374 | 		["TextTruncate"] = nil,
0375 | 		["TextColor3"] = nil,
0376 | 		["Text"] = "",
0377 | 		["LayoutOrder"] = 2,
0378 | 		["ZIndex"] = 20,
0379 | 		["Size"] = UDim2.new(1, 0, 0, 24),
0380 | 		["Font"] = v_u_4.Medium,
0381 | 		["TextYAlignment"] = Enum.TextYAlignment.Top,
0382 | 		["TextTruncate"] = Enum.TextTruncate.None,
... excerpts truncated at 180 lines.

### MODULE 11 | Players.Kertia911.PlayerScripts.RojekClient.HudController
DecompiledLength=57304
Relevant source excerpts (line numbers refer to decompiled source):
0001 | local v_u_1 = game:GetService("Players")
0002 | local v_u_2 = game:GetService("RunService")
0003 | local v_u_3 = game:GetService("UserInputService")
0004 | local v4 = game:GetService("ReplicatedStorage")
0005 | local v_u_5 = require(v4.Rojek.Shared.OrderStates)
0006 | local v_u_6 = require(v4.Rojek.Shared.CurrencyFormatter)
0007 | local v_u_7 = require(v4.Rojek.Shared.LocationRegistry)
0008 | local v_u_8 = require(v4.Rojek.Shared.ProgressionConfig)
0009 | local v_u_9 = require(v4.Rojek.Shared.GachaConfig)
0010 | local v_u_10 = require(script.Parent:WaitForChild("UITheme"))
0011 | local v_u_11 = require(script.Parent:WaitForChild("UIMap"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("VehicleServiceNavigation"))
0013 | local v_u_13 = require(script.Parent:WaitForChild("DeviceProfile"))
0014 | local v_u_14 = v_u_1.LocalPlayer
0015 | local v_u_15 = v_u_10.Color
0016 | local v_u_16 = v_u_10.Font
0017 | local v_u_17 = v_u_10.Motion
0021 | 	["OnOpenPanel"] = nil,
0022 | 	["UI"] = {},
0023 | 	["CurrentSnapshot"] = nil,
0024 | 	["ActiveWaypoints"] = {},
0025 | 	["RouteColor"] = v_u_15.Pickup,
0026 | 	["PickupPos"] = nil,
0027 | 	["DropoffPos"] = nil,
0028 | 	["TargetPos"] = nil,
0029 | 	["Map"] = nil,
0030 | 	["RoBoxActive"] = false
0031 | }
0121 | local function v_u_49(p44) -- name: computeInstruction
0122 | 	-- upvalues: (copy) v_u_5, (copy) v_u_7, (copy) v_u_8
0123 | 	if p44 then
0124 | 		local v45 = p44.JobState
0125 | 		local v46 = p44.CurrentOrder
0126 | 		if v46 and v45 == v_u_5.JobState.OfferPending then
0127 | 			return string.format("Penawaran %s masuk. Buka HP untuk menerima.", v46.ServiceType)
0128 | 		elseif v46 and v45 == v_u_5.JobState.ToPickup then
0129 | 			return string.format("Menuju titik jemput: %s.", v46.PickupDisplayName)
0130 | 		elseif v46 and v45 == v_u_5.JobState.PickupProcessing then
0131 | 			return string.format("Menunggu merchant menyiapkan pesanan di %s.", v46.PickupDisplayName)
0132 | 		elseif v46 and v45 == v_u_5.JobState.AtPickup then
0133 | 			if v46.ServiceType == "Rojek" then
0134 | 				return "Berhenti untuk menaikkan penumpang di " .. v46.PickupDisplayName .. "."
0135 | 			else
0136 | 				return "Berhenti untuk mengambil pesanan di " .. v46.PickupDisplayName .. "."
0137 | 			end
0138 | 		elseif v46 and v45 == v_u_5.JobState.ToDropoff then
0139 | 			if v46.ServiceType == "Rojek" then
0140 | 				return string.format("Antar penumpang ke %s.", v46.DropoffDisplayName)
0141 | 			elseif v46.ServiceType == "Rofood" then
0146 | 				return string.format("Antar paket ke %s.", v46.DropoffDisplayName)
0147 | 			end
0148 | 		else
0149 | 			if v46 and v45 == v_u_5.JobState.AtDropoff then
0150 | 				return v46.ServiceType == "Rojek" and "Penumpang sedang turun." or (v46.HandoverReady and "Selesaikan order di dekat pelanggan." or "Tunggu pelanggan keluar dari rumah.")
0151 | 			end
0152 | 			if not v46 then
0153 | 				if p44.WorldOrderBonus == "Lunch" then
0154 | 					return "Jam makan siang! Upah +30%."
0155 | 				end
0156 | 				if p44.WorldOrderBonus == "Rain" then
0157 | 					return "Hujan! Jalan licin, upah +25%."
0158 | 				end
0159 | 				if p44.WorldOrderBonus == "Night" then
0160 | 					return "Malam hari: order sepi, tip +25%."
0161 | 				end
0162 | 			end
0163 | 			local v47 = p44.FacilityTargetLocationId and v_u_7.GetById(p44.FacilityTargetLocationId)
0164 | 			if v47 then
0165 | 				return "Ikuti rute menuju " .. v47.DisplayName .. "."
0167 | 			local v48 = p44.Profile
0168 | 			if v48 then
0169 | 				local _ = v_u_8.TutorialSteps[v48.TutorialStep or 1]
0170 | 			end
0171 | 			return p44.Availability == v_u_5.Availability.Online and "Menunggu order masuk di sekitar lokasi." or "Buka HP untuk mulai narik."
0172 | 		end
0173 | 	else
0174 | 		return "Buka HP untuk mulai narik."
0175 | 	end
0176 | end
0177 | local function v_u_61(p50) -- name: computeClaimableReward
0178 | 	-- upvalues: (copy) v_u_8
0179 | 	local v51 = p50.DailyMissions or {}
0180 | 	local v52 = v51.OrdersToday
0181 | 	local v53 = tonumber(v52) or 0
0182 | 	local v54 = v51.ServicesToday or {}
0183 | 	local v55 = v51.Claimed or {}
0184 | 	local v56 = 0
0185 | 	for _, v57 in ipairs({
0195 | 	end
0196 | 	local v58 = 0
0197 | 	for _, v59 in ipairs(v_u_8.DailyMissions) do
0198 | 		local v60 = false
0199 | 		if v59.Id == "daily_3_orders" then
0200 | 			v60 = v53 >= 3
0201 | 		elseif v59.Id == "daily_8_orders" then
0202 | 			v60 = v53 >= 8
0203 | 		elseif v59.Id == "daily_all_services" then
0204 | 			v60 = v56 >= 4
0205 | 		end
0206 | 		if not v60 or v55[v59.Id] then
0328 | 	local v98 = v_u_15.Accent
0329 | 	local v99 = v_u_49(p90)
0330 | 	if p90.JobState == v_u_5.JobState.OfferPending then
0331 | 		v98 = v_u_15.Warn
0332 | 		v97 = "Order masuk"
0333 | 	elseif p90.FacilityTargetLocationId then
0334 | 		v97 = "Navigasi aktif"
0335 | 	elseif v96 > 0 then
0336 | 		v99 = "Klaim " .. v_u_6.FormatRp(v96) .. " di menu Misi."
0337 | 		v97 = "Hadiah misi siap"
0410 | 	end
0411 | end
0412 | function v_u_19.GetMapNavigation() -- name: GetMapNavigation
0413 | 	-- upvalues: (copy) v_u_19
0414 | 	return v_u_19.PickupPos, v_u_19.DropoffPos, v_u_19.TargetPos, v_u_19.ActiveWaypoints, v_u_19.RouteColor
0415 | end
0416 | function v_u_19.GetServiceNavigation() -- name: GetServiceNavigation
0417 | 	-- upvalues: (copy) v_u_19, (copy) v_u_12
0418 | 	local v114 = v_u_19.ServiceRoute
0419 | 	if v114 then
0420 | 		return v114.TargetPosition, v114.Kind, v114.Waypoints, v_u_12.GetColor(v114.Kind)
0421 | 	else
0422 | 		return nil, nil, nil, nil
0423 | 	end
0429 | 	local v117
0430 | 	if v116 == nil then
0431 | 		v117 = false
0432 | 	else
0433 | 		v117 = v_u_5.IsActiveOrder(v116.JobState)
0434 | 	end
0435 | 	v_u_89(v117 or v_u_19.RoBoxActive)
0436 | end
0437 | local function v_u_133() -- name: refreshMapOverlay
0438 | 	-- upvalues: (copy) v_u_19, (copy) v_u_15, (copy) v_u_5, (copy) v_u_7
0440 | 	local v119 = v_u_19.CurrentSnapshot
0441 | 	if v118 then
0442 | 		local v120
0443 | 		if v119 then
0444 | 			v120 = v119.CurrentOrder
0445 | 		else
0446 | 			v120 = v119
0447 | 		end
0448 | 		local v121
0449 | 		if v119 then
0453 | 		end
0454 | 		local v122 = nil
0455 | 		local v123 = nil
0456 | 		local v124 = nil
0457 | 		local v125 = v_u_15.Pickup
0458 | 		if v120 and v_u_5.IsActiveOrder(v121) then
0459 | 			local v126 = v_u_5.IsPickedUp(v121)
0460 | 			if v126 then
0461 | 				v122 = nil
0462 | 			else
0463 | 				v122 = v120.PickupPosition
0464 | 			end
0465 | 			v123 = v120.DropoffPosition
0466 | 			if v126 then
0467 | 				v124 = v120.DropoffPosition
0468 | 			else
0469 | 				v124 = v120.PickupPosition
0470 | 			end
0471 | 			if v126 then
0472 | 				v125 = v_u_15.Dropoff
0473 | 			else
0474 | 				v125 = v_u_15.Pickup
0475 | 			end
0476 | 		elseif v119 and v119.FacilityTargetLocationId then
0477 | 			local v127 = v_u_7.GetById(v119.FacilityTargetLocationId)
0478 | 			if v127 then
0479 | 				v123 = v127.InteractionPosition
0480 | 				v124 = v127.InteractionPosition
0481 | 				v125 = v_u_15.Accent
0482 | 			end
0483 | 		end
0484 | 		v_u_19.PickupPos = v122
0485 | 		v_u_19.DropoffPos = v123
0486 | 		v_u_19.TargetPos = v124
0487 | 		v_u_19.RouteColor = v125
0488 | 		v118:SetMarkers(v122, v123, nil)
... excerpts truncated at 180 lines.

### MODULE 12 | Players.Kertia911.PlayerScripts.RojekClient.IdleMotorCameraController
DecompiledLength=11958
Relevant source excerpts (line numbers refer to decompiled source):
0106 | 		local function v_u_24() -- name: getMotor
0107 | 			-- upvalues: (ref) v_u_4, (copy) v_u_8
0108 | 			local v23 = v_u_4:FindFirstChild("RojekRuntime")
0109 | 			if v23 then
0110 | 				v23 = v23:FindFirstChild("Vehicles")
0111 | 			end
0112 | 			if v23 then
0113 | 				v23 = v23:FindFirstChild("Motor_" .. v_u_8.UserId)
0114 | 			end
0115 | 			if v23 and (v23:IsA("Model") and (v23.PrimaryPart and v23:GetAttribute("OwnerUserId") == v_u_8.UserId)) then

### MODULE 13 | Players.Kertia911.PlayerScripts.RojekClient.MissionsPanel
DecompiledLength=9216
Relevant source excerpts (line numbers refer to decompiled source):
0026 | 		end
0027 | 		return v14
0028 | 	end
0029 | 	local v16 = p12.TargetCount
0030 | 	local v17 = p13.OrdersToday
0031 | 	local v18 = tonumber(v17) or 0
0032 | 	return math.min(v16, v18)
0033 | end
0034 | function v11.Init(p_u_20) -- name: Init
0035 | 	-- upvalues: (copy) v_u_3, (copy) v_u_4, (copy) v_u_8, (copy) v_u_7, (copy) v_u_6, (copy) v_u_9, (copy) v_u_5, (copy) v_u_10, (copy) v_u_2, (copy) v_u_19
0074 | 		v28.Parent = v27
0075 | 		local v29 = {}
0076 | 		for v30, v31 in ipairs(v_u_9) do
0077 | 			local v32 = v_u_8(v27, {
0078 | 				["LayoutOrder"] = nil,
0079 | 				["Size"] = nil,
0080 | 				["BackgroundTransparency"] = 0,
0081 | 				["Font"] = nil,
0082 | 				["TextSize"] = 13,
0083 | 				["TextXAlignment"] = nil,
0084 | 				["Text"] = nil,
0085 | 				["LayoutOrder"] = v30,
0086 | 				["Size"] = UDim2.new(0.25, -3, 1, 0),
0087 | 				["Font"] = v_u_7.Bold,
0088 | 				["TextXAlignment"] = Enum.TextXAlignment.Center,
0089 | 				["Text"] = v31
0090 | 			})
0103 | 		v41.Name = "Stop"
0104 | 		v41.Size = UDim2.fromOffset(18, 18)
0105 | 		v41.Position = UDim2.new((p35 - 0.5) / v37, 0, 0, 92)
0106 | 		v41.AnchorPoint = Vector2.new(0.5, 0.5)
0107 | 		v41.BorderSizePixel = 0
0108 | 		v41.ZIndex = 86
0109 | 		v41.Parent = p34
0110 | 		v_u_5.Corner(v41)
0111 | 		local v42 = Instance.new("UIStroke")
0112 | 		v42.Color = v_u_6.Ink
0143 | 			["Text"] = nil,
0144 | 			["Size"] = UDim2.new(1, -28, 0, 20),
0145 | 			["Position"] = UDim2.fromOffset(14, 86),
0146 | 			["TextColor3"] = v_u_6.TextMuted,
0147 | 			["Text"] = p_u_36.Type == "AllServices" and "1 order dari tiap layanan" or p_u_36.Description
0148 | 		})
0149 | 		if p_u_36.Type == "AllServices" then
0150 | 			v_u_43.Tags = v_u_33(v40)
0151 | 		else
0152 | 			v_u_43.Segments = v_u_4.Segments(v40, UDim2.new(1, -28, 0, 12), UDim2.fromOffset(14, 132), p_u_36.TargetCount)
0189 | 	local function v49(p45) -- name: build
0190 | 		-- upvalues: (copy) v_u_25, (ref) v_u_6, (ref) v_u_5, (ref) v_u_3, (copy) v_u_44
0191 | 		v_u_25(p45)
0192 | 		local v46 = Instance.new("Frame")
0193 | 		v46.Name = "Route"
0194 | 		v46.Size = UDim2.new(1, 0, 0, 4)
0195 | 		v46.Position = UDim2.fromOffset(0, 90)
0196 | 		v46.BackgroundColor3 = v_u_6.Hairline
0197 | 		v46.BackgroundTransparency = 0.82
0198 | 		v46.BorderSizePixel = 0
0199 | 		v46.ZIndex = 84
0200 | 		v46.Parent = p45
0201 | 		v_u_5.Corner(v46)
0202 | 		for v47, v48 in ipairs(v_u_3.DailyMissions) do
0203 | 			v_u_44(p45, v47, v48)

### MODULE 14 | Players.Kertia911.PlayerScripts.RojekClient.MotorArrivalController
DecompiledLength=137
No matching logic lines found in this module.

### MODULE 15 | Players.Kertia911.PlayerScripts.RojekClient.MotorFxController
DecompiledLength=8171
Relevant source excerpts (line numbers refer to decompiled source):
0153 | 		-- upvalues: (ref) v_u_3, (copy) v_u_35, (ref) v_u_7, (ref) v_u_20, (ref) v_u_33, (ref) v_u_41, (copy) v_u_36, (copy) v_u_37, (copy) v_u_39, (copy) v_u_38, (copy) p_u_34, (ref) v_u_4, (copy) v_u_40
0154 | 		if p42 > 0 then
0155 | 			local v43 = v_u_3:FindFirstChild("RojekRuntime")
0156 | 			if v43 then
0157 | 				v43 = v43:FindFirstChild("Vehicles")
0158 | 			end
0159 | 			local v44 = v_u_3.CurrentCamera.CFrame.Position
0160 | 			local v45 = os.clock()
0161 | 			local v46 = v45 * 2.6 % 1 < 0.5
0162 | 			local v47 = v_u_3:GetServerTimeNow() % 1

### MODULE 16 | Players.Kertia911.PlayerScripts.RojekClient.MotorGuide
DecompiledLength=12589
Relevant source excerpts (line numbers refer to decompiled source):
0030 | local function v_u_20() -- name: findOwnMotor
0031 | 	-- upvalues: (copy) v_u_3, (copy) v_u_5
0032 | 	local v18 = v_u_3:FindFirstChild("RojekRuntime")
0033 | 	if v18 then
0034 | 		v18 = v18:FindFirstChild("Vehicles")
0035 | 	end
0036 | 	if not v18 then
0037 | 		return nil
0038 | 	end
0039 | 	for _, v19 in ipairs(v18:GetChildren()) do

### MODULE 17 | Players.Kertia911.PlayerScripts.RojekClient.NavigationController
DecompiledLength=6058
Relevant source excerpts (line numbers refer to decompiled source):
0002 | game:GetService("Workspace")
0003 | game:GetService("RunService")
0004 | local v2 = game:GetService("ReplicatedStorage")
0005 | require(v2.Rojek.Shared.Config)
0006 | local v_u_3 = require(v2.Rojek.Shared.OrderStates)
0007 | require(v2.Rojek.Shared.LocationRegistry)
0008 | local v_u_4 = require(script.Parent:WaitForChild("UITheme"))
0009 | local v_u_5 = require(v2.Rojek.Shared.Lang)
0010 | local _ = v1.LocalPlayer
0011 | local v_u_6 = v_u_4.Color
0016 | local v_u_11 = {
0017 | 	["HudFrame"] = nil,
0018 | 	["StatusLabel"] = nil,
0019 | 	["HudShown"] = false,
0020 | 	["CurrentOrder"] = nil,
0021 | 	["CurrentJobState"] = v_u_3.JobState.None,
0022 | 	["ActiveWaypoints"] = {},
0023 | 	["IsPhoneOpen"] = false,
0024 | 	["FacilityTargetLocationId"] = nil,
0025 | 	["RoBoxState"] = nil
0027 | local function v_u_16(p12, p13) -- name: activityText
0028 | 	-- upvalues: (copy) v_u_3
0029 | 	local v14 = v_u_3.JobState
0030 | 	local v15 = p12.ServiceType == "Rojek"
0031 | 	return p13 == v14.ToPickup and (v15 and "Menuju penjemputan" or "Menuju pickup") or (p13 == v14.PickupProcessing and "Menunggu pesanan" or (p13 == v14.AtPickup and (v15 and "Penumpang naik" or (p12.ServiceType == "Rofood" and "Ambil makanan" or (p12.ServiceType == "Romart" and "Ambil belanjaan" or "Ambil paket"))) or (p13 == v14.ToDropoff and (v15 and "Mengantar penumpang" or "Menuju tujuan") or (p13 == v14.AtDropoff and (v15 and "Penumpang turun" or (p12.HandoverReady and (p12.ServiceType == "Rofood" and "Serahkan makanan" or (p12.ServiceType == "Romart" and "Serahkan belanjaan" or "Serahkan paket")) or "Menunggu pelanggan")) or ""))))
0032 | end
0033 | local function v_u_30() -- name: refreshStatusText
0034 | 	-- upvalues: (copy) v_u_11, (copy) v_u_3, (copy) v_u_6, (copy) v_u_5, (copy) v_u_16
0035 | 	local v17 = v_u_11.StatusLabel
0036 | 	if v17 then
0037 | 		local v18 = v_u_11.CurrentOrder
0038 | 		if v18 and v_u_3.IsActiveOrder(v_u_11.CurrentJobState) then
0039 | 			local v19 = string.format
0040 | 			local v20 = v_u_6.Accent:ToHex()
0041 | 			local v21 = v18.ServiceType
0042 | 			v17.Text = v19("<font color=\"#%s\"><b>%s</b></font>   %s", v20, tostring(v21), v_u_5.T((v_u_16(v18, v_u_11.CurrentJobState))))
0043 | 		else
0051 | 			if v23 then
0052 | 				local v24 = v23.Mode == "Lintas" and "Lintas" or "Ro Box"
0053 | 				local v25
0054 | 				if v22.ActionEnds == nil then
0055 | 					if v22.Phase == "ToPickup" then
0056 | 						local v26 = v_u_5.T("Ambil di")
0057 | 						local v27 = v23.FromName or ""
0058 | 						v25 = v26 .. " " .. tostring(v27)
0059 | 					else
0060 | 						local v28 = v_u_5.T("Antar ke")
0061 | 						local v29 = v23.ToName or ""
0062 | 						v25 = v28 .. " " .. tostring(v29)
0063 | 					end
0064 | 				else
0065 | 					v25 = v_u_5.T(v22.Phase == "ToPickup" and "Memuat barang" or "Membongkar barang")
0066 | 				end
0067 | 				v17.Text = string.format("<font color=\"#%s\"><b>%s</b></font>   %s", v_u_6.Accent:ToHex(), v24, v25)
0068 | 			end
0069 | 		end
0070 | 	else
0071 | 		return
0072 | 	end
0073 | end
0074 | function v_u_11.UpdateOrderState(p31, p32, p33) -- name: UpdateOrderState
0075 | 	-- upvalues: (copy) v_u_11, (copy) v_u_30
0076 | 	v_u_11.CurrentOrder = p31
0077 | 	v_u_11.CurrentJobState = p32
0078 | 	v_u_11.FacilityTargetLocationId = p33
0079 | 	v_u_30()
0080 | 	v_u_11.RefreshCompactHudVisibility()
0081 | end
0084 | 	v_u_11.RoBoxState = p34
0085 | 	v_u_30()
0086 | 	v_u_11.RefreshCompactHudVisibility()
0087 | end
0088 | function v_u_11.SetRoute(p35) -- name: SetRoute
0089 | 	-- upvalues: (copy) v_u_11
0090 | 	if p35 and p35.Waypoints then
0091 | 		v_u_11.ActiveWaypoints = p35.Waypoints
0092 | 	else
0093 | 		v_u_11.ActiveWaypoints = {}
0102 | 	-- upvalues: (copy) v_u_11, (copy) v_u_3, (copy) v_u_4, (copy) v_u_8, (copy) v_u_9, (copy) v_u_10
0103 | 	local v_u_37 = v_u_11.HudFrame
0104 | 	if v_u_37 then
0105 | 		local v38
0106 | 		if v_u_11.CurrentOrder == nil then
0107 | 			v38 = false
0108 | 		else
0109 | 			v38 = v_u_3.IsActiveOrder(v_u_11.CurrentJobState)
0110 | 		end
0111 | 		local v39
0112 | 		if v_u_11.RoBoxState == nil then
0113 | 			v39 = false
0114 | 		else
0165 | 	v45.Parent = v44
0166 | 	local v46 = Instance.new("UIListLayout")
0167 | 	v46.FillDirection = Enum.FillDirection.Horizontal
0168 | 	v46.VerticalAlignment = Enum.VerticalAlignment.Center
0169 | 	v46.SortOrder = Enum.SortOrder.LayoutOrder
0170 | 	v46.Padding = UDim.new(0, 14)
0171 | 	v46.Parent = v44
0172 | 	v_u_11.StatusLabel = v_u_4.Label(v44, {
0173 | 		["Name"] = "StatusLabel",
0174 | 		["Size"] = nil,
0184 | 		["AutomaticSize"] = Enum.AutomaticSize.X,
0185 | 		["Font"] = v_u_7.Bold,
0186 | 		["TextTruncate"] = Enum.TextTruncate.None
0187 | 	})
0188 | 	v_u_11.StatusLabel.LayoutOrder = 1
0189 | 	v_u_11.HudFrame = v44
0190 | end
0191 | return v_u_11

### MODULE 18 | Players.Kertia911.PlayerScripts.RojekClient.OfferPopupController
DecompiledLength=20968
Relevant source excerpts (line numbers refer to decompiled source):
0003 | local v_u_3 = game:GetService("RunService")
0004 | local v_u_4 = game:GetService("UserInputService")
0005 | local v_u_5 = game:GetService("Workspace")
0006 | local v_u_6 = require(v2.Rojek.Shared.Config)
0007 | local v_u_7 = require(v2.Rojek.Shared.OrderStates)
0008 | local v_u_8 = require(v2.Rojek.Shared.CurrencyFormatter)
0009 | local v_u_9 = require(script.Parent:WaitForChild("UITheme"))
0010 | require(script.Parent:WaitForChild("UIMap"))
0011 | local v_u_10 = require(script.Parent:WaitForChild("HudController"))
0012 | local v_u_11 = require(v2.Rojek.Shared.Lang)
0030 | 		v_u_25.Size = UDim2.new(1, 0, 0, v24 and 146 or 128)
0031 | 		v_u_25.AnchorPoint = Vector2.new(0, 1)
0032 | 		v_u_25.Position = v_u_15
0033 | 		v_u_25.BackgroundColor3 = v_u_9.Color.Ink
0034 | 		v_u_25.BorderSizePixel = 0
0035 | 		v_u_25.GroupTransparency = 1
0036 | 		v_u_25.Visible = false
0037 | 		v_u_25.ZIndex = 160
0038 | 		v_u_25.Parent = p21.Container
0039 | 		v_u_9.Corner(v_u_25, v_u_9.Radius.Medium)
0087 | 			["TextColor3"] = v_u_17,
0088 | 			["TextXAlignment"] = Enum.TextXAlignment.Right
0089 | 		})
0090 | 		local v_u_33 = v_u_9.Label(v_u_25, {
0091 | 			["Name"] = "Route",
0092 | 			["Size"] = nil,
0093 | 			["Position"] = nil,
0094 | 			["Font"] = nil,
0095 | 			["TextSize"] = 13,
0096 | 			["TextColor3"] = nil,
0148 | 		v36.Parent = v_u_25
0149 | 		v_u_9.Corner(v36, 11)
0150 | 		v36.Activated:Connect(function()
0151 | 			-- upvalues: (copy) v_u_22, (ref) v_u_7
0152 | 			if v_u_22.CurrentOrder and v_u_22.JobState == v_u_7.JobState.OfferPending then
0153 | 				v_u_22.InvokeAction("DeclineOffer", {
0154 | 					["OrderId"] = v_u_22.CurrentOrder.OrderId
0155 | 				})
0156 | 			end
0157 | 		end)
0158 | 		local v37 = Instance.new("Frame")
0159 | 		v37.Name = "TimerTrack"
0160 | 		v37.Size = UDim2.new(1, 0, 0, 5)
0161 | 		v37.Position = UDim2.new(0, 0, 1, -5)
0162 | 		v37.BackgroundColor3 = Color3.fromRGB(64, 64, 64)
0163 | 		v37.BorderSizePixel = 0
0164 | 		v37.ZIndex = 161
0165 | 		v37.Parent = v_u_25
0166 | 		local v_u_38 = Instance.new("Frame")
0167 | 		v_u_38.Name = "TimerFill"
0168 | 		v_u_38.BackgroundColor3 = v_u_9.Color.Accent
0169 | 		v_u_38.BorderSizePixel = 0
0170 | 		v_u_38.ZIndex = 162
0171 | 		v_u_38.Parent = v37
0172 | 		v35.Activated:Connect(function()
0173 | 			-- upvalues: (copy) v_u_22, (ref) v_u_7
0174 | 			if v_u_22.CurrentOrder and v_u_22.JobState == v_u_7.JobState.OfferPending then
0175 | 				v_u_22.InvokeAction("AcceptOffer", {
0176 | 					["OrderId"] = v_u_22.CurrentOrder.OrderId
0177 | 				})
0178 | 			end
0179 | 		end)
0180 | 		local v_u_39 = false
0181 | 		local v_u_40 = nil
0209 | 			end
0210 | 		end
0211 | 		local v_u_45 = v_u_1.LocalPlayer
0212 | 		local v_u_46 = {
0213 | 			[v_u_7.JobState.ToPickup] = "MENUJU JEMPUT",
0214 | 			[v_u_7.JobState.AtPickup] = "DI LOKASI JEMPUT",
0215 | 			[v_u_7.JobState.PickupProcessing] = "AMBIL PESANAN",
0216 | 			[v_u_7.JobState.ToDropoff] = "ANTAR TUJUAN",
0217 | 			[v_u_7.JobState.AtDropoff] = "SAMPAI TUJUAN"
0218 | 		}
0219 | 		local v47 = require(script.Parent.HolderPhoneView)
0220 | 		local v_u_48 = v47.Ensure
0225 | 		local function v_u_171(p53, p54, p55, p56) -- name: updateHolderPhone
0226 | 			-- upvalues: (ref) v_u_5, (copy) v_u_45, (copy) v_u_48, (ref) v_u_7, (copy) v_u_50, (copy) v_u_49, (ref) v_u_8, (ref) v_u_6, (ref) v_u_20, (copy) v_u_46, (copy) v_u_22, (copy) v_u_51, (copy) v_u_52, (ref) v_u_10
0227 | 			local v57 = v_u_5:FindFirstChild("RojekRuntime")
0228 | 			if v57 then
0229 | 				v57 = v57:FindFirstChild("Vehicles")
0230 | 			end
0231 | 			local v58 = v57 and v_u_45
0232 | 			if v58 then
0233 | 				local v59 = v_u_45.UserId
0234 | 				v58 = v57:FindFirstChild("Motor_" .. tostring(v59))
0274 | 						local v71
0275 | 						if p53 == nil then
0276 | 							v71 = false
0277 | 						else
0278 | 							v71 = v_u_7.IsActiveOrder(p54)
0279 | 						end
0280 | 						if v70 then
0281 | 							local v72 = p53.IsGolden == true
0282 | 							v62.Color = Color3.fromRGB(28, 36, 32)
0283 | 							if v65 then
0315 | 							end
0316 | 							v79.TextColor3 = v80
0317 | 							local v81 = v66.Dist
0318 | 							local v82 = string.format
0319 | 							local v83 = p53.DriverToPickupKm
0320 | 							local v84 = tonumber(v83) or 0.1
0321 | 							local v85 = p53.DeliveryDistanceKm
0322 | 							v81.Text = v82("Jemput %.1f km \226\128\162 Antar %.1f km", v84, tonumber(v85) or 0.1)
0323 | 							v66.TimerTrack.Visible = true
0324 | 							local v86 = v_u_6.OFFER_DURATION
0325 | 							local v87 = p55 / math.max(v86, 1)
0326 | 							local v88 = math.clamp(v87, 0, 1)
0377 | 							v66.Fare.Text = v_u_8.FormatRp(p53.LockedFare or 0)
0378 | 							v66.Fare.TextColor3 = v_u_49
0379 | 							local v110 = v66.Dist
0380 | 							local v111 = string.format
0381 | 							local v112 = p53.DeliveryDistanceKm
0382 | 							v110.Text = v111("Antar %.1f km", tonumber(v112) or 0.1)
0383 | 							v66.TimerTrack.Visible = false
0384 | 						else
0385 | 							if v61 and v61:IsA("Motor6D") then
0386 | 								local v113 = v61.Transform
0409 | 							v118.BackgroundColor3 = v119
0410 | 							v66.Badge.Text = "ROJEK DRIVER"
0411 | 							v66.Status.Text = v116 and "MODE KONVOI" or (v117 and "ONLINE \226\128\162 CARI ORDER" or "OFFLINE")
0412 | 							v66.Fare.Text = ""
0413 | 							v66.Dist.Text = v116 and "Konvoi aktif \226\128\162 Putus konvoi untuk narik" or (v117 and "GPS Aktif \226\128\162 Cari order..." or "Aktifkan mode ON di HP")
0414 | 							v66.TimerTrack.Visible = false
0415 | 						end
0416 | 						v66.Fare.Visible = v66.Fare.Text ~= ""
0417 | 						local v120 = os.date("!*t", os.time() + 25200)
0418 | 						v66.Clock.Text = string.format("%02d:%02d", v120.hour, v120.min)
0431 | 							v66.Rotation = v129 + v128 * (1 - math.exp(v130))
0432 | 							v_u_121:CenterOnRotated(v122, v66.Rotation)
0433 | 							local v131, v132
0434 | 							if v70 and p53 then
0435 | 								local v133 = p53.PickupPosition
0436 | 								local v134 = p53.DropoffPosition
0437 | 								v131 = p53.PickupPosition or p53.DropoffPosition
0438 | 								if p53.IsGolden then
0439 | 									v132 = Color3.fromRGB(250, 204, 21)
0440 | 								else
0441 | 									v132 = Color3.fromRGB(46, 213, 102)
0442 | 								end
0443 | 								v_u_121:SetMarkers(v133, v134)
0444 | 								v_u_121:SetRoute(v133 and v134 and { v133, v134 } or (v131 and { v131 } or {}), v132)
0445 | 							else
0446 | 								local v135, v136, v137
0447 | 								v135, v136, v131, v137, v132 = v_u_10.GetMapNavigation()
0448 | 								v_u_121:SetMarkers(v135, v136, nil)
0449 | 								v_u_121:SetRoute(v137, v132)
0450 | 								v_u_121:TrimRoute(v122)
0451 | 							end
0452 | 							local v138, v139, v140, v141 = v_u_10.GetServiceNavigation()
0453 | 							v_u_121:SetServiceMarker(v138, v139, v141)
0454 | 							v_u_121:SetServiceRoute(v140, v141 or Color3.fromRGB(225, 45, 57))
0455 | 							v_u_121:TrimServiceRoute(v122)
0456 | 							if not v66.ServiceRimArrow and v66.RimArrow then
0457 | 								local v142 = v66.RimArrow:Clone()
0458 | 								v142.Name = "ServiceRimArrow"
0459 | 								v142.ZIndex = v66.RimArrow.ZIndex + 1
0460 | 								v142.Visible = false
0524 | 			v_u_173 = v_u_173 + p174
0525 | 			if v_u_173 >= 0.05 then
0526 | 				local v175 = v_u_173
0527 | 				v_u_173 = 0
0528 | 				local v176 = v_u_22.CurrentOrder
0529 | 				local v177 = not v176 and 0 or (v176.ExpiresAt or 0) - v_u_5:GetServerTimeNow()
0530 | 				v_u_171(v176, v_u_22.JobState or v_u_7.JobState.None, v177, v175)
0531 | 			end
0532 | 		end)
0533 | 		v_u_3.Heartbeat:Connect(function()
0534 | 			-- upvalues: (copy) v_u_22, (ref) v_u_7, (ref) v_u_5, (copy) v_u_44, (copy) v_u_23, (ref) v_u_40, (copy) v_u_25, (ref) v_u_9, (copy) v_u_31, (ref) v_u_11, (ref) v_u_12, (copy) v_u_32, (ref) v_u_8, (copy) v_u_33, (copy) v_u_34, (copy) v_u_38, (ref) v_u_6, (ref) v_u_20
0535 | 			local v178 = v_u_22.CurrentOrder
0536 | 			local v179
0537 | 			if v178 == nil then
0538 | 				v179 = false
0539 | 			else
0540 | 				v179 = v_u_22.JobState == v_u_7.JobState.OfferPending
0548 | 				v182 = v179
0549 | 			end
0550 | 			v181(v182)
0551 | 			if v179 then
0552 | 				if v_u_40 ~= v178.OrderId then
... excerpts truncated at 180 lines.

### MODULE 19 | Players.Kertia911.PlayerScripts.RojekClient.OrderDuoController
DecompiledLength=22388
Relevant source excerpts (line numbers refer to decompiled source):
0012 | local v_u_11 = Color3.fromRGB(17, 103, 62)
0013 | local v_u_12 = Color3.fromRGB(185, 255, 205)
0014 | local v_u_13 = Color3.fromRGB(243, 255, 246)
0015 | local v_u_14 = {
0016 | 	["busy"] = "Selesaikan order yang sedang berjalan dulu.",
0017 | 	["no_motor"] = "Siapkan motor kalian dulu.",
0018 | 	["route"] = "Rute bareng belum tersedia. Coba lagi sebentar.",
0019 | 	["unavailable"] = "Teman ini sedang tidak tersedia.",
0020 | 	["expired"] = "Undangan sudah kedaluwarsa.",
0021 | 	["declined"] = "Undangan ditolak.",
0022 | 	["left"] = "Order Bareng berakhir. Kamu masih bisa menyelesaikan order sendiri.",
0023 | 	["share_failed"] = "Tautan belum bisa dibuat. Coba lagi sebentar.",
0024 | 	["failed"] = "Order Bareng sedang tidak tersedia.",
0025 | 	["full"] = "Grup sudah penuh.",
0026 | 	["leader_only"] = "Hanya ketua yang bisa mengundang atau memulai.",
0027 | 	["need_players"] = "Butuh minimal 2 driver untuk mulai."
0028 | }
0029 | local function v_u_20(p15, p16, p17) -- name: makeCard
0031 | 	local v18 = Instance.new("Frame")
0032 | 	v18.Name = p16
0033 | 	v18.Size = UDim2.new(1, -4, 0, p17)
0034 | 	v18.BackgroundColor3 = Color3.new(1, 1, 1)
0035 | 	v18.BorderSizePixel = 0
0036 | 	v18.ClipsDescendants = true
0037 | 	v18.ZIndex = 72
0038 | 	v18.Parent = p15
0039 | 	v_u_8.Corner(v18, 16)
0040 | 	local v19 = Instance.new("UIGradient")
0045 | end
0046 | local function v_u_65(p21, p22) -- name: makeHero
0047 | 	-- upvalues: (copy) v_u_20, (copy) v_u_12, (copy) v_u_8, (copy) v_u_13, (copy) v_u_7, (copy) v_u_10
0048 | 	local v23 = v_u_20(p21, "DuoHero", 114)
0049 | 	v23.LayoutOrder = -1
0050 | 	local v24 = p22.service
0051 | 	local v25 = type(v24) ~= "string" and "ROFOOD \194\183 ROMART \194\183 ROSEND" or string.upper(p22.service) .. "  /  ACAK"
0052 | 	local v26 = UDim2.fromOffset(12, 8)
0053 | 	local v27 = UDim2.new(1, -122, 0, 18)
0054 | 	local v28 = v_u_12
0126 | 		v44.Name = "ProgressTrack"
0127 | 		v44.Position = UDim2.fromOffset(16, 86)
0128 | 		v44.Size = UDim2.new(1, -85, 0, 3)
0129 | 		v44.BackgroundColor3 = Color3.fromRGB(89, 149, 109)
0130 | 		v44.BorderSizePixel = 0
0131 | 		v44.ZIndex = 73
0132 | 		v44.Parent = v23
0133 | 		v_u_8.Corner(v44)
0134 | 		local v45 = Instance.new("Frame")
0135 | 		v45.Name = "DriverSlots"
0187 | 		for v58 = 2, 5 do
0188 | 			local v59 = Instance.new("Frame")
0189 | 			v59.Name = "Tier" .. v58
0190 | 			v59.BackgroundColor3 = Color3.fromRGB(42, 117, 79)
0191 | 			v59.BorderSizePixel = 0
0192 | 			local v60 = v58 - 2
0193 | 			v59.Size = UDim2.new(0.25, -10, 0, 29)
0194 | 			v59.Position = UDim2.new(v60 * 0.25, 8 - v60 * 2, 0, 74)
0195 | 			v59.ZIndex = 74
0196 | 			v59.Parent = v23
0218 | 	end
0219 | end
0220 | function v9.Init(p_u_66, p67, p_u_68) -- name: Init
0221 | 	-- upvalues: (copy) v_u_2, (copy) v_u_1, (copy) v_u_7, (copy) v_u_11, (copy) v_u_10, (copy) v_u_20, (copy) v_u_13, (copy) v_u_8, (copy) v_u_12, (copy) v_u_65, (copy) v_u_5, (copy) v_u_6, (copy) v_u_3, (copy) v_u_14
0222 | 	local v_u_69 = v_u_2.Rojek:WaitForChild("OrderDuo", 20)
0223 | 	if v_u_69 and v_u_69:IsA("RemoteEvent") then
0224 | 		local v_u_70 = v_u_1.LocalPlayer
0225 | 		if v_u_70 then
0226 | 			v_u_70 = v_u_1.LocalPlayer.UserId
0227 | 		end
0233 | 		local v_u_76 = false
0234 | 		local v_u_77 = false
0235 | 		local v78 = (-1 / 0)
0236 | 		local v_u_79 = nil
0237 | 		local v80 = v_u_7.Page(p_u_66.ScreenArea, "OrderBareng")
0238 | 		p_u_66.RegisterApp("OrderBareng", {
0239 | 			["Name"] = "Order Bareng",
0240 | 			["Icon"] = "users",
0241 | 			["Tint"] = nil,
0242 | 			["IconColor"] = nil,
0243 | 			["TextColor"] = nil,
0244 | 			["Order"] = 15,
0245 | 			["Frame"] = nil,
0246 | 			["HiddenFromHome"] = true,
0247 | 			["OnOpen"] = nil,
0248 | 			["Tint"] = Color3.fromRGB(218, 249, 228),
0249 | 			["IconColor"] = v_u_11,
0251 | 			["Frame"] = v80,
0252 | 			["OnOpen"] = function() -- name: OnOpen
0253 | 				-- upvalues: (ref) v_u_77, (copy) p_u_66, (ref) v_u_79, (ref) v_u_76, (copy) v_u_69
0254 | 				v_u_77 = false
0255 | 				p_u_66.SetAppBadge("OrderBareng", 0)
0256 | 				v_u_79()
0257 | 				if v_u_76 then
0258 | 					v_u_69:FireServer("List")
0259 | 				end
0260 | 			end
0261 | 		})
0262 | 		v_u_7.Header(v80, "Order Bareng", p_u_66.ShowHome)
0263 | 		local v_u_81 = v_u_7.List(v80)
0264 | 		local v82 = v_u_20(p67.UI.DashboardPage, "OrderBarengCard", 66)
0265 | 		v82.Size = UDim2.new(1, 0, 0, 66)
0266 | 		v82.LayoutOrder = 2
0267 | 		local v_u_83 = v_u_76
0268 | 		local v_u_84 = v_u_77
0269 | 		local v_u_85 = v78
0270 | 		local v_u_86 = v_u_79
0271 | 		for _, v87 in p67.UI.DashboardPage:GetChildren() do
0272 | 			if not v87:IsA("GuiObject") or (v87 == v82 or v87.LayoutOrder < v82.LayoutOrder) then
0273 | 				continue
0274 | 			end
0275 | 			v87.LayoutOrder = v87.LayoutOrder + 1
0276 | 		end
0277 | 		v_u_7.IconTile(v82, "users", 34, Color3.fromRGB(56, 143, 93), v_u_13, 74).Position = UDim2.fromOffset(10, 16)
0278 | 		local v88 = UDim2.fromOffset(52, 10)
0279 | 		local v89 = UDim2.new(1, -128, 0, 23)
0280 | 		local v90 = v_u_13
0281 | 		v_u_8.Label(v82, {
0282 | 			["Name"] = "Title",
0283 | 			["Position"] = nil,
0284 | 			["Size"] = nil,
0285 | 			["Text"] = "Order Bareng",
0286 | 			["TextSize"] = 16,
0287 | 			["TextColor3"] = nil,
0288 | 			["Font"] = nil,
0289 | 			["ZIndex"] = 75,
0290 | 			["Position"] = v88,
0328 | 			["Font"] = v_u_8.Font.Bold
0329 | 		})
0330 | 		v_u_99.TextXAlignment = Enum.TextXAlignment.Right
0331 | 		local v100 = Instance.new("TextButton")
0332 | 		v100.Name = "OpenOrderBareng"
0333 | 		v100.BackgroundTransparency = 1
0334 | 		v100.Text = ""
0335 | 		v100.Size = UDim2.fromScale(1, 1)
0336 | 		v100.ZIndex = 76
0337 | 		v100.Parent = v82
0338 | 		v_u_8.Interact(v100, 1.01, 0.97)
0339 | 		v100.Activated:Connect(function()
0340 | 			-- upvalues: (copy) p_u_66
0341 | 			p_u_66.ShowApp("OrderBareng")
0342 | 		end)
0343 | 		local function v_u_101() -- name: refreshHook
0344 | 			-- upvalues: (copy) v_u_95, (ref) v_u_72, (ref) v_u_84, (ref) v_u_73, (copy) v_u_99
0345 | 			v_u_95.Text = v_u_72 and "Undangan baru!" or (v_u_84 and "Siap diajak bareng" or (v_u_73.state == "lobby" and "Grup sedang disiapkan" or "Ajak teman untuk antar"))
0346 | 			v_u_99.Text = (v_u_73.state ~= "lobby" or ((v_u_73.total or 0) < 2 or v_u_73.percent == nil)) and "+20\226\128\14750%" or string.format("+%d%%", v_u_73.percent)
0350 | 			v_u_83 = true
0351 | 			v_u_74 = nil
0352 | 			v_u_75 = nil
0353 | 			v_u_86()
0354 | 			v_u_69:FireServer("List")
0355 | 		end
0356 | 		local function v_u_106() -- name: addLobbyMembers
0357 | 			-- upvalues: (ref) v_u_73, (ref) v_u_7, (ref) v_u_81, (ref) v_u_85, (copy) v_u_69
0358 | 			for _, v103 in v_u_73.members or {} do
0359 | 				local v104 = v_u_7.Card(v_u_81, {
0366 | 				v104:SetAttribute("NoLang", true)
0367 | 				v104.Text = v103.displayName or (v103.name or "")
0368 | 			end
0369 | 			local v105 = {
0370 | 				["Text"] = "Keluar dari Order Bareng",
0371 | 				["Quiet"] = true,
0372 | 				["OnClick"] = nil,
0373 | 				["OnClick"] = function() -- name: OnClick
0374 | 					-- upvalues: (ref) v_u_85, (ref) v_u_69
0375 | 					if os.clock() - v_u_85 >= 0.4 then
0376 | 						v_u_85 = os.clock()
0377 | 						v_u_69:FireServer("Leave", nil)
0378 | 					end
0379 | 				end
0380 | 			}
0381 | 			v_u_7.Button(v_u_81, v105)
0382 | 		end
0414 | 				end
0415 | 			end
0416 | 			if v_u_72 then
0417 | 				local v_u_114 = v_u_72
0418 | 				v_u_7.Banner(v_u_81, "Undangan Order Bareng", "users", "green")
0419 | 				local v115 = v_u_7.Note(v_u_81, "")
0420 | 				v115:SetAttribute("NoLang", true)
0421 | 				v115.Text = v_u_114.displayName or (v_u_114.name or "")
0422 | 				local v117 = {
... excerpts truncated at 180 lines.

### MODULE 20 | Players.Kertia911.PlayerScripts.RojekClient.OrderStatusController
DecompiledLength=5723
Relevant source excerpts (line numbers refer to decompiled source):
0001 | local v1 = game:GetService("ReplicatedStorage")
0002 | local v_u_2 = game:GetService("RunService")
0003 | local v_u_3 = game:GetService("Workspace")
0004 | local v_u_4 = require(v1.Rojek.Shared.OrderStates)
0005 | local v_u_5 = require(script.Parent:WaitForChild("UITheme"))
0006 | local v_u_6 = require(script.Parent:WaitForChild("NavigationController"))
0007 | local v_u_7 = v_u_5.Color
0008 | local v_u_8 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
0009 | local v_u_9 = Color3.fromRGB(239, 68, 68)
0017 | 	["Init"] = function(p11, p_u_12) -- name: Init
0018 | 		-- upvalues: (copy) v_u_7, (copy) v_u_5, (copy) v_u_2, (copy) v_u_6, (copy) v_u_4, (copy) v_u_3, (copy) v_u_9, (copy) v_u_10, (copy) v_u_8
0019 | 		local v13 = p11:WaitForChild("CompactNavHud", 10)
0020 | 		local v_u_14 = Instance.new("Frame")
0021 | 		v_u_14.Name = "OrderStatusInline"
0022 | 		v_u_14.Size = UDim2.new(0, 0, 1, 0)
0023 | 		v_u_14.AutomaticSize = Enum.AutomaticSize.X
0024 | 		v_u_14.BackgroundTransparency = 1
0025 | 		v_u_14.LayoutOrder = 2
0026 | 		v_u_14.Visible = false
0027 | 		v_u_14.ZIndex = 44
0028 | 		v_u_14.Parent = v13 or p11
0029 | 		local v15 = Instance.new("UIListLayout")
0030 | 		v15.FillDirection = Enum.FillDirection.Horizontal
0031 | 		v15.VerticalAlignment = Enum.VerticalAlignment.Center
0032 | 		v15.SortOrder = Enum.SortOrder.LayoutOrder
0033 | 		v15.Padding = UDim.new(0, 10)
0034 | 		v15.Parent = v_u_14
0035 | 		local v16 = Instance.new("Frame")
0036 | 		v16.Name = "Divider"
0037 | 		v16.Size = UDim2.new(0, 1, 0, 18)
0038 | 		v16.BackgroundColor3 = v_u_7.Hairline
0039 | 		v16.BackgroundTransparency = 0.6
0040 | 		v16.BorderSizePixel = 0
0041 | 		v16.LayoutOrder = 0
0042 | 		v16.ZIndex = 45
0043 | 		v16.Parent = v_u_14
0044 | 		local function v20(p17, p18) -- name: label
0045 | 			-- upvalues: (ref) v_u_5, (copy) v_u_14
0046 | 			local v19 = v_u_5.Label(v_u_14, {
0057 | 				["AutomaticSize"] = Enum.AutomaticSize.X,
0058 | 				["Font"] = v_u_5.Font.Bold,
0059 | 				["TextTruncate"] = Enum.TextTruncate.None
0060 | 			})
0061 | 			v19.LayoutOrder = p18
0062 | 			return v19
0063 | 		end
0064 | 		local v_u_21 = v20("Timer", 1)
0065 | 		local v_u_22 = v20("Trait", 3)
0066 | 		v_u_22.TextColor3 = v_u_7.TextMuted
0068 | 		v_u_23.Name = "ConditionBar"
0069 | 		v_u_23.Size = UDim2.new(0, 46, 0, 6)
0070 | 		v_u_23.BackgroundColor3 = v_u_7.Hairline
0071 | 		v_u_23.BackgroundTransparency = 0.82
0072 | 		v_u_23.BorderSizePixel = 0
0073 | 		v_u_23.LayoutOrder = 2
0074 | 		v_u_23.ZIndex = 45
0075 | 		v_u_23.Parent = v_u_14
0076 | 		v_u_5.Corner(v_u_23)
0077 | 		local v_u_24 = Instance.new("Frame")
0078 | 		v_u_24.BackgroundColor3 = v_u_7.Accent
0079 | 		v_u_24.BorderSizePixel = 0
0080 | 		v_u_24.ZIndex = 46
0081 | 		v_u_24.Parent = v_u_23
0082 | 		v_u_5.Corner(v_u_24)
0083 | 		local v_u_25 = false
0084 | 		v_u_2.Heartbeat:Connect(function()
0085 | 			-- upvalues: (copy) p_u_12, (ref) v_u_6, (ref) v_u_4, (copy) v_u_21, (copy) v_u_23, (ref) v_u_3, (ref) v_u_9, (ref) v_u_7, (copy) v_u_24, (ref) v_u_10, (copy) v_u_22, (ref) v_u_25, (copy) v_u_14, (ref) v_u_8
0086 | 			local v26 = p_u_12.CurrentOrder
0087 | 			local v27 = v_u_6.RoBoxState
0088 | 			local v28
0089 | 			if v27 then
0090 | 				v28 = v27.Job
0091 | 			else

### MODULE 21 | Players.Kertia911.PlayerScripts.RojekClient.OrderWaitController
DecompiledLength=7458
Relevant source excerpts (line numbers refer to decompiled source):
0001 | local v_u_1 = game:GetService("ReplicatedStorage")
0002 | local v_u_2 = game:GetService("RunService")
0003 | local v_u_3 = game:GetService("Workspace")
0004 | local v_u_4 = game:GetService("Players")
0005 | local v_u_5 = require(v_u_1.Rojek.Shared.OrderStates)
0006 | local v_u_6 = require(script.Parent:WaitForChild("UITheme"))
0007 | local v_u_7 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
0008 | return {
0009 | 	["Init"] = function(p8, p_u_9) -- name: Init
0010 | 		-- upvalues: (copy) v_u_6, (copy) v_u_1, (copy) v_u_4, (copy) v_u_3, (copy) v_u_2, (copy) v_u_5, (copy) v_u_7
0011 | 		local v_u_10 = Instance.new("CanvasGroup")
0012 | 		v_u_10.Name = "OrderWaitPill"
0013 | 		v_u_10.Size = UDim2.new(0, 248, 0, 40)
0014 | 		v_u_10.Position = UDim2.new(0.5, 0, 0, 58)
0015 | 		v_u_10.AnchorPoint = Vector2.new(0.5, 0)
0016 | 		v_u_10.GroupTransparency = 1
0017 | 		v_u_10.Visible = false
0093 | 			["Position"] = UDim2.new(0, 44, 0, 0),
0094 | 			["Font"] = v_u_6.Font.Bold
0095 | 		})
0096 | 		local v_u_31 = Instance.new("TextButton")
0097 | 		v_u_31.Name = "FastOrderHint"
0098 | 		v_u_31.AutoButtonColor = false
0099 | 		v_u_31.Text = ""
0100 | 		v_u_31.Size = UDim2.new(0, 248, 0, 32)
0101 | 		v_u_31.Position = UDim2.new(0.5, 0, 0, 104)
0102 | 		v_u_31.AnchorPoint = Vector2.new(0.5, 0)
0113 | 			["Font"] = nil,
0114 | 			["TextSize"] = 13,
0115 | 			["TextColor3"] = nil,
0116 | 			["TextXAlignment"] = nil,
0117 | 			["Text"] = "Fast Order: tunggu resto 60% lebih cepat",
0118 | 			["ZIndex"] = 46,
0119 | 			["Size"] = UDim2.new(1, -20, 1, 0),
0120 | 			["Position"] = UDim2.fromOffset(10, 0),
0121 | 			["Font"] = v_u_6.Font.Bold,
0122 | 			["TextColor3"] = Color3.fromRGB(245, 196, 81),
0130 | 			if not v_u_34 then
0131 | 				v_u_34 = true
0132 | 				task.spawn(function()
0133 | 					-- upvalues: (ref) v_u_1, (ref) v_u_34
0134 | 					local v_u_35 = v_u_1.Rojek.Remotes:FindFirstChild("PlayerAction")
0135 | 					if v_u_35 then
0136 | 						pcall(function()
0137 | 							-- upvalues: (copy) v_u_35
0138 | 							v_u_35:InvokeServer("ShopBuy", {
0139 | 								["ItemId"] = "RadarKilat",
0140 | 								["Source"] = "WaitHint"
0141 | 							})
0142 | 						end)
0143 | 					end
0158 | 			local v39 = p36.PrepFinishesAt - v37
0159 | 			if v38 < 20 or v39 <= 0 then
0160 | 				return false
0161 | 			end
0162 | 			local v40 = p36.OrderId or p36
0163 | 			if v_u_32 == v40 then
0164 | 				return true
0165 | 			end
0166 | 			if v_u_33 >= 3 or (v37 - p36.PrepStartedAt < 4 or v39 < 10) then
0167 | 				return false
0172 | 		end
0173 | 		local v_u_42 = false
0174 | 		v_u_2.Heartbeat:Connect(function(p43)
0175 | 			-- upvalues: (copy) v_u_31, (copy) v_u_41, (copy) p_u_9, (ref) v_u_3, (copy) v_u_25, (copy) v_u_24, (copy) v_u_26, (ref) v_u_5, (copy) v_u_29, (copy) v_u_30, (copy) v_u_27, (copy) v_u_11, (ref) v_u_42, (copy) v_u_10, (ref) v_u_6, (ref) v_u_7
0176 | 			v_u_31.Visible = v_u_41(p_u_9.CurrentOrder)
0177 | 			local v44 = p_u_9.CurrentOrder
0178 | 			local v45
0179 | 			if v44 and (v44.PrepFinishesAt and v44.PrepStartedAt) then
0180 | 				local v46 = v_u_3:GetServerTimeNow()
0181 | 				if v44.PrepFinishesAt <= v46 then
0182 | 					v45 = nil
0203 | 					v51 = not v44.HandoverReady
0204 | 				end
0205 | 				if v51 then
0206 | 					v_u_29.Rotation = (v_u_29.Rotation + 300 * p43) % 360
0207 | 					v48 = "Menunggu customer keluar"
0208 | 				end
0209 | 			end
0210 | 			if v48 and v_u_30:GetAttribute("Source") ~= v48 then
0211 | 				v_u_30:SetAttribute("Source", v48)
0212 | 				v_u_30.Text = v48

### MODULE 22 | Players.Kertia911.PlayerScripts.RojekClient.PanelKit
DecompiledLength=10933
Relevant source excerpts (line numbers refer to decompiled source):
0008 | 		local v6 = Instance.new("ScrollingFrame")
0009 | 		v6.Name = "List"
0010 | 		v6.Size = UDim2.fromScale(1, 1)
0011 | 		v6.BackgroundTransparency = 1
0012 | 		v6.BorderSizePixel = 0
0013 | 		v6.ScrollBarThickness = 3
0014 | 		v6.ScrollBarImageColor3 = v_u_4.TextMuted
0015 | 		v6.CanvasSize = UDim2.new()
0016 | 		v6.AutomaticCanvasSize = Enum.AutomaticSize.Y
0017 | 		v6.ScrollingDirection = Enum.ScrollingDirection.Y
0018 | 		v6.ZIndex = 82
0019 | 		v6.Parent = p5
0020 | 		local v7 = Instance.new("UIListLayout")
0021 | 		v7.SortOrder = Enum.SortOrder.LayoutOrder
0022 | 		v7.Padding = UDim.new(0, 8)
0023 | 		v7.Parent = v6
0024 | 		local v8 = Instance.new("UIPadding")
0025 | 		v8.PaddingLeft = UDim.new(0, 3)
0026 | 		v8.PaddingRight = UDim.new(0, 3)
0055 | 		})
0056 | 		v13.TextYAlignment = Enum.TextYAlignment.Bottom
0057 | 		local v14 = (p11:GetAttribute("Rows") or 0) + 1
0058 | 		p11:SetAttribute("Rows", v14)
0059 | 		v13.LayoutOrder = v14
0060 | 	end,
0061 | 	["Row"] = function(p15, p16) -- name: Row
0062 | 		-- upvalues: (copy) v_u_4, (copy) v_u_3
0063 | 		local v17 = Instance.new("Frame")
0064 | 		v17.Name = "Row"
0065 | 		v17.Size = UDim2.new(1, -6, 0, p16.Progress and 74 or 60)
0066 | 		v17.BackgroundColor3 = v_u_4.Hairline
0067 | 		v17.BackgroundTransparency = 0.93
0068 | 		v17.BorderSizePixel = 0
0069 | 		local v18 = (p15:GetAttribute("Rows") or 0) + 1
0070 | 		p15:SetAttribute("Rows", v18)
0071 | 		v17.LayoutOrder = v18
0072 | 		v17.ZIndex = 83
0073 | 		v17.Parent = p15
0074 | 		v_u_3.Corner(v17, 16)
0075 | 		local v19 = p16.Button and -128 or -24
0076 | 		v_u_3.Label(v17, {
0106 | 			v20.Size = UDim2.new(1, v19, 0, 6)
0107 | 			v20.Position = UDim2.fromOffset(12, 56)
0108 | 			v20.BackgroundColor3 = v_u_4.Hairline
0109 | 			v20.BackgroundTransparency = 0.82
0110 | 			v20.BorderSizePixel = 0
0111 | 			v20.ZIndex = 84
0112 | 			v20.Parent = v17
0113 | 			v_u_3.Corner(v20)
0114 | 			local v21 = Instance.new("Frame")
0115 | 			v_u_3.FillBar(v21, p16.Progress)
0116 | 			v21.BackgroundColor3 = v_u_4.Accent
0117 | 			v21.BorderSizePixel = 0
0118 | 			v21.ZIndex = 85
0119 | 			v21.Parent = v20
0120 | 			v_u_3.Corner(v21)
0121 | 		end
0122 | 		if p16.Button then
0168 | 	v35.Name = p31
0169 | 	v35.Size = p32
0170 | 	v35.Position = p33 or UDim2.new()
0171 | 	v35.BackgroundColor3 = v_u_4.InkRaised
0172 | 	v35.BorderSizePixel = 0
0173 | 	v35.ZIndex = 83
0174 | 	v35.Parent = p30
0175 | 	v_u_3.Corner(v35, p34 or 14)
0176 | 	return v35
0177 | end
0226 | 	v47.Size = p44
0227 | 	v47.Position = p45
0228 | 	v47.BackgroundColor3 = v_u_4.Hairline
0229 | 	v47.BackgroundTransparency = 0.86
0230 | 	v47.BorderSizePixel = 0
0231 | 	v47.ZIndex = 85
0232 | 	v47.Parent = p43
0233 | 	v_u_3.Corner(v47)
0234 | 	local v48 = Instance.new("Frame")
0235 | 	v48.Name = "Fill"
0236 | 	v_u_3.FillBar(v48, p46)
0237 | 	v48.BackgroundColor3 = v_u_4.Accent
0238 | 	v48.BorderSizePixel = 0
0239 | 	v48.ZIndex = 86
0240 | 	v48.Parent = v47
0241 | 	v_u_3.Corner(v48)
0242 | 	return v47
0243 | end
0255 | 	v54.Parent = v53
0256 | 	local v_u_55 = {}
0257 | 	for v56 = 1, p52 do
0258 | 		local v57 = Instance.new("Frame")
0259 | 		v57.LayoutOrder = v56
0260 | 		v57.Size = UDim2.new(1 / p52, (p52 - 1) * -4 / p52, 1, 0)
0261 | 		v57.BorderSizePixel = 0
0262 | 		v57.ZIndex = 85
0263 | 		v57.Parent = v53
0264 | 		v_u_3.Corner(v57, 3)
0265 | 		v_u_55[v56] = v57
0266 | 	end
0289 | 	v67.Parent = p63
0290 | 	local v68 = Instance.new("UIListLayout")
0291 | 	v68.FillDirection = Enum.FillDirection.Horizontal
0292 | 	v68.Padding = UDim.new(0, 6)
0293 | 	v68.SortOrder = Enum.SortOrder.LayoutOrder
0294 | 	v68.Parent = v67
0295 | 	local v_u_69 = {}
0296 | 	local function v_u_75(p70) -- name: highlight
0297 | 		-- upvalues: (copy) v_u_69, (ref) v_u_4
0298 | 		for v71, v72 in ipairs(v_u_69) do
0314 | 	end
0315 | 	for v_u_76, v77 in ipairs(p65) do
0316 | 		local v78 = Instance.new("TextButton")
0317 | 		v78.Name = v77
0318 | 		v78.LayoutOrder = v_u_76
0319 | 		v78.AutomaticSize = Enum.AutomaticSize.X
0320 | 		v78.Size = UDim2.fromOffset(0, 36)
0321 | 		v78.AutoButtonColor = false
0322 | 		v78.Font = v_u_3.Font.Bold
0323 | 		v78.TextSize = 15
0348 | 	v88.Size = UDim2.new(1, -8, 0, v87 * p82 + (v87 - 1) * v85)
0349 | 	v88.BackgroundTransparency = 1
0350 | 	local v89 = (p80:GetAttribute("Rows") or 0) + 1
0351 | 	p80:SetAttribute("Rows", v89)
0352 | 	v88.LayoutOrder = v89
0353 | 	v88.Parent = p80
0354 | 	local v90 = Instance.new("UIGridLayout")
0355 | 	local v91 = UDim2.new
0356 | 	local v92 = 1 / p81
0357 | 	local v93 = v85 * (p81 - 1) / p81
0358 | 	v90.CellSize = v91(v92, -math.ceil(v93) - 1, 0, p82)
0359 | 	v90.CellPadding = UDim2.fromOffset(v85, v85)
0360 | 	v90.SortOrder = Enum.SortOrder.LayoutOrder
0361 | 	v90.Parent = v88
0362 | 	return v88
0363 | end
0364 | function v_u_26.Block(p94, p95, p96) -- name: Block
0365 | 	-- upvalues: (copy) v_u_26
0366 | 	local v97 = v_u_26.Surface(p94, p95, UDim2.new(1, -8, 0, p96))
0367 | 	local v98 = (p94:GetAttribute("Rows") or 0) + 1
0368 | 	p94:SetAttribute("Rows", v98)
0369 | 	v97.LayoutOrder = v98
0370 | 	return v97
0371 | end
0372 | function v_u_26.MotorView(p99, p100, p101, p102, p103) -- name: MotorView
0373 | 	-- upvalues: (copy) v_u_2, (copy) v_u_1, (copy) v_u_27
0374 | 	local v104 = Instance.new("ViewportFrame")

### MODULE 23 | Players.Kertia911.PlayerScripts.RojekClient.PanelsController
DecompiledLength=44853
Relevant source excerpts (line numbers refer to decompiled source):
0004 | local v_u_4 = game:GetService("RunService")
0005 | local v_u_5 = require(v3.Rojek.Shared.Config)
0006 | local v_u_6 = require(script.Parent:WaitForChild("LangController"))
0007 | local v_u_7 = nil
0008 | require(v3.Rojek.Shared.OrderStates)
0009 | require(v3.Rojek.Shared.CurrencyFormatter)
0010 | local v_u_8 = require(v3.Rojek.Shared.LocationRegistry)
0011 | require(v3.Rojek.Shared.MotorcycleCatalog)
0012 | require(v3.Rojek.Shared.ProgressionConfig)
0013 | local v_u_9 = require(script.Parent:WaitForChild("UITheme"))
0014 | local v_u_10 = require(script.Parent:WaitForChild("UIMap"))
0015 | local v_u_11 = v3:WaitForChild("Rojek"):WaitForChild("Remotes"):WaitForChild("PlayerAction")
0016 | local v_u_12 = v_u_2.LocalPlayer
0017 | local v_u_13 = {
0018 | 	["ScreenGui"] = nil,
0019 | 	["NotificationController"] = nil,
0020 | 	["NavigationController"] = nil,








