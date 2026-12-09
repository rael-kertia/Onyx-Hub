ROJEK SIMULATOR DEEP TARGETED DIAGNOSTIC | v4.0.0
UTC=2026-12-09 20:38:26
PlaceId=132183479688792 | GameId=10773797495 | JobId=1dfd6b30-4a60-4ffa-975a-b8e091c26ff3
Player=Kertia911 | UserId=8861459559
READ ONLY: no remotes invoked, no input simulation, no value edits, no movement.

[TARGETED MODULE SOURCE]
Source API: decompile available
ModuleScripts found=168
Target HudController = 1
Target PanelsController = 1
Target MotorArrivalController = 1
Target AutoDriveController = 1
Target HolderPhoneView = 1
Target OrderWaitController = 1
Target OfferPopupController = 1
Target CustomerChatController = 1
Target NavigationController = 1
Target OrderStatusController = 1
Target CustomerToastController = 1
Target OrderDuoController = 1

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AutoDriveController
SOURCE_MODE=FULL | DecompiledLength=13961
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = game:GetService("Players")
0002 | local v2 = game:GetService("ReplicatedStorage")
0003 | local v_u_3 = game:GetService("RunService")
0004 | local v_u_4 = game:GetService("Workspace")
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
0017 | local v_u_10 = {}
0018 | local function v_u_27(p11) -- name: roadWidthAt
0019 | 	-- upvalues: (copy) v_u_5
0020 | 	local v12 = (1 / 0)
0021 | 	local v13 = 0
0022 | 	for _, v14 in ipairs(v_u_5.Roads) do
0023 | 		local v15 = v14.A
0024 | 		local v16 = v15.X
0025 | 		local v17 = v15.Z
0026 | 		local v18 = Vector3.new(v16, 0, v17)
0027 | 		local v19 = v14.B
0028 | 		local v20 = v19.X
0029 | 		local v21 = v19.Z
0030 | 		local v22 = Vector3.new(v20, 0, v21) - v18
0031 | 		local v23 = v22:Dot(v22)
0032 | 		local v24
0033 | 		if v23 > 0 then
0034 | 			local v25 = (p11 - v18):Dot(v22) / v23
0035 | 			v24 = math.clamp(v25, 0, 1)
0036 | 		else
0037 | 			v24 = 0
0038 | 		end
0039 | 		local v26 = (p11 - (v18 + v22 * v24)).Magnitude
0040 | 		if v26 >= v12 then
0041 | 			continue
0042 | 		end
0043 | 		v13 = v14.Width or 0
0044 | 		v12 = v26
0045 | 	end
0046 | 	return v12 >= 20 and 0 or v13
0047 | end
0048 | function v_u_10.Init(p_u_28, p_u_29, p_u_30) -- name: Init
0049 | 	-- upvalues: (copy) v_u_1, (copy) v_u_27, (copy) v_u_5, (copy) v_u_6, (copy) v_u_8, (copy) v_u_9, (copy) v_u_4, (copy) v_u_7, (copy) v_u_10, (copy) v_u_3
0050 | 	local v_u_31 = v_u_1.LocalPlayer
0051 | 	local v_u_32 = false
0052 | 	local v_u_33 = {}
0053 | 	local v_u_34 = nil
0054 | 	local v_u_35 = 1
0055 | 	local v_u_36 = 0
0056 | 	local v_u_37 = 0
0057 | 	local v_u_38 = 0
0058 | 	local v_u_39 = nil
0059 | 	local v_u_40 = 0
0060 | 	local v_u_41 = 1
0061 | 	local v_u_42 = 0
0062 | 	local v_u_43 = RaycastParams.new()
0063 | 	v_u_43.FilterType = Enum.RaycastFilterType.Exclude
0064 | 	local function v_u_67(p44, p45) -- name: laneOf
0065 | 		-- upvalues: (ref) v_u_27
0066 | 		local v46 = {}
0067 | 		for v47, v60 in ipairs(p44) do
0068 | 			local v49 = p44[v47 - 1] or v60
0069 | 			local v50 = (p44[v47 + 1] or v60) - v49
0070 | 			local v51 = v50.X
0071 | 			local v52 = v50.Z
0072 | 			local v53 = Vector3.new(v51, 0, v52)
0073 | 			local v54 = v_u_27
0074 | 			local v55 = v60.X
0075 | 			local v56 = v60.Z
0076 | 			local v57 = v54((Vector3.new(v55, 0, v56)))
0077 | 			if v53.Magnitude > 0.1 and v57 >= 14 then
0078 | 				local v58 = (Vector3.new(0, 1, 0)):Cross(v53.Unit)
0079 | 				local v59 = v57 / 4
0080 | 				local v60 = v60 + v58 * math.min(3.6, v59)
0081 | 			end
0082 | 			local v61 = v60.X
0083 | 			local v62 = v60.Z
0084 | 			local v63 = Vector3.new(v61, 0, v62)
0085 | 			table.insert(v46, v63)
0086 | 		end
0087 | 		if p45 then
0088 | 			local v64 = p45.X
0089 | 			local v65 = p45.Z
0090 | 			local v66 = Vector3.new(v64, 0, v65)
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
0105 | 				v71 = v70.Id or v70.LocationId
0106 | 			else
0107 | 				v71 = v70
0108 | 			end
0109 | 			if v70 then
0110 | 				v70 = v70.InteractionPosition or v70.WorldPosition
0111 | 			end
0112 | 			if not (v71 and v70) then
0113 | 				continue
0114 | 			end
0115 | 			local v72 = v70.X
0116 | 			local v73 = v70.Z
0117 | 			local v74 = Vector3.new(v72, 0, v73)
0118 | 			local v75 = p68.X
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
0129 | 			table.remove(v80)
0130 | 			return v80
0131 | 		end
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
0152 | 				v_u_34 = v91
0153 | 				v_u_33 = v_u_67(v86, v85)
0154 | 				v_u_35 = 1
0155 | 			end
0156 | 			local v92 = v85.X
0157 | 			local v93 = v85.Z
0158 | 			return Vector3.new(v92, 0, v93)
0159 | 		end
0160 | 		local v94, v95, v96
0161 | 		if #v_u_33 < 2 or v_u_35 >= #v_u_33 - 1 then
0162 | 			v94 = true
0163 | 			if v94 and v_u_36 <= os.clock() then
0164 | 				v_u_36 = os.clock() + 2
0165 | 				v95 = v_u_81(p82)
0166 | 				if v95 then
0167 | 					v96 = os.clock
0168 | 					v_u_34 = "wander" .. tostring(v96())
0169 | 					v_u_33 = v_u_67(v95, nil)
0170 | 					v_u_35 = 1
0171 | 				end
0172 | 			end
0173 | 			return nil
0174 | 		else
0175 | 			if v_u_34 then
0176 | 				local v97 = v_u_34
0177 | 				if string.sub(v97, 1, 6) ~= "wander" then
0178 | 					v94 = true
0179 | 					if v94 and v_u_36 <= os.clock() then
0180 | 						v_u_36 = os.clock() + 2
0181 | 						v95 = v_u_81(p82)
0182 | 						if v95 then
0183 | 							v96 = os.clock
0184 | 							v_u_34 = "wander" .. tostring(v96())
0185 | 							v_u_33 = v_u_67(v95, nil)
0186 | 							v_u_35 = 1
0187 | 						end
0188 | 					end
0189 | 					return nil
0190 | 				end
0191 | 				v94 = (v_u_33[#v_u_33] - p82).Magnitude < 25
0192 | 			else
0193 | 				v94 = (v_u_33[#v_u_33] - p82).Magnitude < 25
0194 | 			end
0195 | 			if v94 and v_u_36 <= os.clock() then
0196 | 				v_u_36 = os.clock() + 2
0197 | 				v95 = v_u_81(p82)
0198 | 				if v95 then
0199 | 					v96 = os.clock
0200 | 					v_u_34 = "wander" .. tostring(v96())
0201 | 					v_u_33 = v_u_67(v95, nil)
0202 | 					v_u_35 = 1
0203 | 				end
0204 | 			end
0205 | 			return nil
0206 | 		end
0207 | 	end
0208 | 	local function v_u_115(p99, p100) -- name: pointAhead
0209 | 		-- upvalues: (ref) v_u_35, (ref) v_u_33
0210 | 		while v_u_35 < #v_u_33 - 1 do
0211 | 			local v101 = v_u_33[v_u_35]
0212 | 			local v102 = v_u_33[v_u_35 + 1] - v101
0213 | 			if (v102.Magnitude <= 0 and 1 or (p99 - v101):Dot(v102) / v102:Dot(v102)) < 1 then
0214 | 				break
0215 | 			end
0216 | 			v_u_35 = v_u_35 + 1
0217 | 		end
0218 | 		local v103 = v_u_33[v_u_35]
0219 | 		local v104 = v_u_33
0220 | 		local v105 = v_u_35 + 1
0221 | 		local v106 = #v_u_33
0222 | 		local v107 = v104[math.min(v105, v106)] - v103
0223 | 		local v108
0224 | 		if v107.Magnitude > 0 then
0225 | 			local v109 = (p99 - v103):Dot(v107) / v107:Dot(v107)
0226 | 			v108 = math.clamp(v109, 0, 1)
0227 | 		else
0228 | 			v108 = 1
0229 | 		end
0230 | 		local v110 = v103 + v107 * v108
0231 | 		local v111 = v_u_35
0232 | 		while true do
0233 | 			local v112 = v_u_33[v111 + 1]
0234 | 			if not v112 then
0235 | 				break
0236 | 			end
0237 | 			local v113 = (v112 - v110).Magnitude
0238 | 			if p100 <= v113 then
0239 | 				local v114 = (v112 - v110).Unit
0240 | 				return v110 + v114 * p100, v114
0241 | 			end
0242 | 			p100 = p100 - v113
0243 | 			v111 = v111 + 1
0244 | 			v110 = v112
0245 | 		end
0246 | 		if v107.Magnitude > 0 then
0247 | 			return v110, v107.Unit
0248 | 		else
0249 | 			return v110, Vector3.new(0, 0, 1)
0250 | 		end
0251 | 	end
0252 | 	local function v_u_138(p116, p117, p118, p119) -- name: roomAhead
0253 | 		-- upvalues: (ref) v_u_4, (copy) v_u_31, (copy) v_u_43, (ref) v_u_7, (ref) v_u_10
0254 | 		local v120 = v_u_4:FindFirstChild("RojekRuntime")
0255 | 		local v121 = { p116, v_u_4.Terrain }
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
0274 | 			table.insert(v121, v124)
0275 | 		end
0276 | 		v_u_43.FilterDescendantsInstances = v121
0277 | 		local v125 = v_u_4:Spherecast(p117 + Vector3.new(0, 2.4, 0) + p118 * 1.5, 1.7, p118 * p119, v_u_43)
0278 | 		local v126 = (not v125 or (v125.Normal.Y >= 0.7 or v125.Instance.Transparency >= 0.95)) and (1 / 0) or v125.Distance
0279 | 		for _, v127 in ipairs(v_u_7) do
0280 | 			local v128 = v_u_4.CurrentCamera:FindFirstChild(v127)
0281 | 			for _, v129 in ipairs(v128 and v128:GetDescendants() or {}) do
0282 | 				if not v129:IsA("BasePart") or (v129.Transparency >= 0.95 or v129.LocalTransparencyModifier >= 0.95) then
0283 | 					continue
0284 | 				end
0285 | 				local v130 = v129.Position - p117
0286 | 				local v131 = v130.Y
0287 | 				if math.abs(v131) >= 9 then
0288 | 					continue
0289 | 				end
0290 | 				local v132 = v130.X
0291 | 				local v133 = v130.Z
0292 | 				local v134 = Vector3.new(v132, 0, v133)
0293 | 				local v135 = v134:Dot(p118)
0294 | 				if v135 <= 0 or (v135 >= math.min(v126, p119) or (v134 - p118 * v135).Magnitude >= 2.2 + v129.Size.X / 2) then
0295 | 					continue
0296 | 				end
0297 | 				v126 = v135
0298 | 			end
0299 | 		end
0300 | 		local v136 = v_u_10.TrafficSim
0301 | 		if v136 and v136.IsCarAt then
0302 | 			for v137 = 4, math.min(p119, 40), 4 do
0303 | 				if v126 > v137 then
0304 | 					if not v136.IsCarAt(p117 + p118 * v137) then
0305 | 						continue
0306 | 					end
0307 | 					return v137
0308 | 				end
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
0321 | 			if v140 then
0322 | 				v140 = v140.SeatPart
0323 | 			end
0324 | 			if v140 then
0325 | 				v140 = v140.Parent
0326 | 			end
0327 | 			if not (v140 and (v140:IsA("Model") and (v140.PrimaryPart and v140:GetAttribute("EffectiveSpeed")))) then
0328 | 				v140 = nil
0329 | 			end
0330 | 			if v140 then
0331 | 				local v141 = v140.PrimaryPart
0332 | 				local v142 = v141.Position
0333 | 				local v143 = v142.X
0334 | 				local v144 = v142.Z
0335 | 				local v145 = Vector3.new(v143, 0, v144)
0336 | 				local v146 = v141.CFrame.LookVector
0337 | 				local v147 = v146.X
0338 | 				local v148 = v146.Z
0339 | 				local v149 = Vector3.new(v147, 0, v148)
0340 | 				local v150 = v149.Magnitude <= 0.01 and Vector3.new(0, 0, 1) or v149.Unit
0341 | 				if v_u_39 and p139 > 0 then
0342 | 					local v151 = v_u_42
0343 | 					local v152 = (v145 - v_u_39):Dot(v150) / p139 - v_u_42
0344 | 					local v153 = -8 * p139
0345 | 					v_u_42 = v151 + v152 * (1 - math.exp(v153))
0346 | 				end
0347 | 				v_u_39 = v145
0348 | 				local v154 = v_u_42
0349 | 				local v155 = v140:GetAttribute("EffectiveSpeed") or 40
0350 | 				local v156 = math.max(v155, 10)
0351 | 				local v157 = math.min(v156, 34)
0352 | 				local v158 = v_u_98(v145)
0353 | 				if #v_u_33 < 2 then
0354 | 					p_u_28.TouchThrottle = 0
0355 | 					p_u_28.TouchSteer = 0
0356 | 					p_u_28.KeyBrake = true
0357 | 					return
0358 | 				else
0359 | 					local v159, v160 = v_u_115(v145, math.max(v154, 0) * 0.45 + 9)
0360 | 					if os.clock() < v_u_40 then
0361 | 						v159 = v159 + (Vector3.new(0, 1, 0)):Cross(v160) * 2.6 * v_u_41
0362 | 					end
0363 | 					local v161 = v159 - v145
0364 | 					local v162
0365 | 					if v161.Magnitude > 0.5 then
0366 | 						local v163 = v161.Unit
0367 | 						local v164 = v150.X * v163.Z - v150.Z * v163.X
0368 | 						local v165 = v150.X * v163.X + v150.Z * v163.Z
0369 | 						v162 = math.atan2(v164, v165)
0370 | 					else
0371 | 						v162 = 0
0372 | 					end
0373 | 					local v166 = v162 * 2.1
0374 | 					local v167 = math.clamp(v166, -1, 1)
0375 | 					local _, v168 = v_u_115(v145, 2)
0376 | 					local _, v169 = v_u_115(v145, 26)
0377 | 					local v170 = v168.X * v169.Z - v168.Z * v169.X
0378 | 					local v171 = v168.X * v169.X + v168.Z * v169.Z
0379 | 					local v172 = math.atan2(v170, v171)
0380 | 					local v173 = math.abs(v172) / 1.5707963267948966
0381 | 					local v174 = v157 * (1 - math.clamp(v173, 0, 1) * 0.7)
0382 | 					local v175 = math.min(11, v157)
0383 | 					local v176 = math.max(v174, v175)
0384 | 					local v177 = math.abs(v162) - 0.35
0385 | 					local v178 = v176 * (1 - math.clamp(v177, 0, 1) * 0.5)
0386 | 					local v179 = (v_u_33[#v_u_33] - v145).Magnitude
0387 | 					if v158 then
0388 | 						local v180 = (v158 - v145).Magnitude
0389 | 						if v180 <= 3.5 then
0390 | 							v178 = 0
0391 | 						else
0392 | 							local v181 = 28 * (v180 - 3.5)
0393 | 							local v182 = math.sqrt(v181) + 1
0394 | 							v178 = math.min(v178, v182)
0395 | 						end
0396 | 					elseif v179 < 30 then
0397 | 						v178 = math.min(v178, 14)
0398 | 					end
0399 | 					local v183 = v154 * v154 / 28 + 7 + 6
0400 | 					local v184 = v_u_138(v140, v141.Position, v150, v183)
0401 | 					if v184 < (1 / 0) then
0402 | 						local v185 = v184 - 7
0403 | 						local v186 = math.max(v185, 0) * 28
0404 | 						local v187 = math.sqrt(v186)
0405 | 						local v188 = math.max(0, v187)
0406 | 						v178 = math.min(v178, v188)
0407 | 					end
0408 | 					local v189 = os.clock()
0409 | 					local v190
0410 | 					if v178 > 4 or v184 < 8 then
0411 | 						local v191
0412 | 						if v158 then
0413 | 							v191 = (v158 - v145).Magnitude <= 5.5
0414 | 						else
0415 | 							v191 = v158
0416 | 						end
0417 | 						v190 = not v191
0418 | 					else
0419 | 						v190 = false
0420 | 					end
0421 | 					if v190 and (math.abs(v154) < 1 and not v140:GetAttribute("MotorLocked")) then
0422 | 						v_u_37 = v_u_37 + p139
0423 | 					else
0424 | 						local v192 = v_u_37 - p139 * 2
0425 | 						v_u_37 = math.max(0, v192)
0426 | 					end
0427 | 					if v_u_37 > 2 then
0428 | 						v_u_37 = 0
0429 | 						v_u_38 = v189 + 1.4
0430 | 						v_u_41 = -v_u_41
0431 | 						v_u_40 = v_u_38 + 3
0432 | 					end
0433 | 					if v189 < v_u_38 then
0434 | 						local v193 = v_u_4:Spherecast(v141.Position + Vector3.new(0, 2.4, 0), 1.7, -v150 * 5, v_u_43)
0435 | 						if v193 and v193.Normal.Y < 0.7 then
0436 | 							v_u_38 = v189
0437 | 						end
0438 | 					end
0439 | 					if v189 < v_u_38 then
0440 | 						local v194 = v154 < -4
0441 | 						p_u_28.TouchThrottle = v194 and 0 or -0.3
0442 | 						p_u_28.TouchSteer = -v167
0443 | 						p_u_28.KeyBrake = v194
0444 | 					else
0445 | 						local v195 = false
0446 | 						local v196
0447 | 						if v178 <= 0.5 or v178 + 3 < v154 then
0448 | 							v196 = 0
0449 | 							v195 = true
0450 | 						else
0451 | 							local v197 = v178 / v156
0452 | 							v196 = math.clamp(v197, 0.08, 1)
0453 | 						end
0454 | 						p_u_28.TouchThrottle = v196
0455 | 						p_u_28.TouchSteer = math.abs(v167) <= 0.06 and 0 or v167
0456 | 						p_u_28.KeyBrake = v195
0457 | 						if v189 - (v_u_10.ShownAt or 0) > 0.25 then
0458 | 							v_u_10.ShownAt = v189
0459 | 							local v198 = v_u_31
0460 | 							local v199 = string.format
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
0471 | 				p_u_28.TouchSteer = 0
0472 | 				p_u_28.KeyBrake = false
0473 | 				return
0474 | 			end
0475 | 		else
0476 | 			if v_u_32 then
0477 | 				v_u_32 = false
0478 | 				p_u_28.TouchThrottle = 0
0479 | 				p_u_28.TouchSteer = 0
0480 | 				p_u_28.KeyBrake = false
0481 | 				v_u_33 = {}
0482 | 				v_u_34 = nil
0483 | 				v_u_39 = nil
0484 | 			end
0485 | 			return
0486 | 		end
0487 | 	end)
0488 | end
0489 | return v_u_10
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.CustomerChatController
SOURCE_MODE=FULL | DecompiledLength=3701
----- BEGIN FULL SOURCE -----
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
0011 | local v_u_8 = {}
0012 | local v_u_9 = (-1 / 0)
0013 | local v_u_10 = nil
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
0027 | 			end
0028 | 		end
0029 | 		local v13 = p11.NewMessage
0030 | 		if type(v13) == "table" and not v_u_8[v13.MessageId] then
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
0051 | 						else
0052 | 							v15 = false
0053 | 						end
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
0065 | 					local v16 = v_u_4.Unread + 1
0066 | 					v_u_4.Unread = v16
0067 | 					v_u_5.SetChatUnread(v16)
0068 | 				end
0069 | 				v_u_7.Show(v13)
0070 | 				local v17 = v_u_5.Profile
0071 | 				if v17 then
0072 | 					v17 = v_u_5.Profile.Settings
0073 | 				end
0074 | 				local v18 = v_u_3.Rules.NotificationSoundGap
0075 | 				if not v17 or v17.UISoundEnabled ~= false then
0076 | 					if os.clock() - v_u_9 < v18 then
0077 | 						return
0078 | 					end
0079 | 					v_u_9 = os.clock()
0080 | 					v_u_10:Play()
0081 | 				end
0082 | 			end
0083 | 		else
0084 | 			return
0085 | 		end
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
0107 | function v_u_4.OnChatVisibilityChanged() -- name: OnChatVisibilityChanged
0108 | 	-- upvalues: (ref) v_u_6, (ref) v_u_5, (copy) v_u_4, (ref) v_u_7
0109 | 	local v20 = v_u_6.IsOpen
0110 | 	if v20 then
0111 | 		if v_u_6.ActiveApp == "Rojek" and v_u_5.UI.ChatModal ~= nil then
0112 | 			v20 = v_u_5.UI.ChatModal.Visible
0113 | 		else
0114 | 			v20 = false
0115 | 		end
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
0145 | return v_u_4
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.CustomerToastController
SOURCE_MODE=FULL | DecompiledLength=10019
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = game:GetService("TextService")
0002 | local v_u_2 = game:GetService("UserInputService")
0003 | local v_u_3 = require(script.Parent:WaitForChild("UITheme"))
0004 | local v_u_4 = v_u_3.Color
0005 | local v_u_5 = v_u_3.Font
0006 | local v_u_6 = v_u_2.TouchEnabled and 1 or 2
0007 | local v_u_7 = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
0008 | local v_u_8 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
0009 | local v_u_9 = {
0010 | 	["Entries"] = {},
0011 | 	["Container"] = nil,
0012 | 	["Stack"] = nil,
0013 | 	["OnToastClicked"] = nil
0014 | }
0015 | local function v_u_14(p10, p11) -- name: textLines
0016 | 	-- upvalues: (copy) v_u_1, (copy) v_u_5
0017 | 	local v12 = v_u_1:GetTextSize(p10, 15, v_u_5.Medium, Vector2.new(p11, 10000)).Y / v_u_1:GetTextSize("A", 15, v_u_5.Medium, Vector2.new(p11, 100)).Y - 0.01
0018 | 	local v13 = math.ceil(v12)
0019 | 	return math.max(1, v13)
0020 | end
0021 | local function v_u_38(p15, p16, p17) -- name: setVisibility
0022 | 	-- upvalues: (copy) v_u_3
0023 | 	local v18 = p15.Card
0024 | 	local v19 = {
0025 | 		["BackgroundTransparency"] = p17 and 0.04 or 1
0026 | 	}
0027 | 	if p16 then
0028 | 		v_u_3.Tween(v18, p16, v19)
0029 | 	else
0030 | 		for v20, v21 in pairs(v19) do
0031 | 			v18[v20] = v21
0032 | 		end
0033 | 	end
0034 | 	local v22 = p15.Stroke
0035 | 	local v23 = {
0036 | 		["Transparency"] = p17 and 0.62 or 1
0037 | 	}
0038 | 	if p16 then
0039 | 		v_u_3.Tween(v22, p16, v23)
0040 | 	else
0041 | 		for v24, v25 in pairs(v23) do
0042 | 			v22[v24] = v25
0043 | 		end
0044 | 	end
0045 | 	local v26 = p15.Accent
0046 | 	local v27 = {
0047 | 		["BackgroundTransparency"] = p17 and 0 or 1
0048 | 	}
0049 | 	if p16 then
0050 | 		v_u_3.Tween(v26, p16, v27)
0051 | 	else
0052 | 		for v28, v29 in pairs(v27) do
0053 | 			v26[v28] = v29
0054 | 		end
0055 | 	end
0056 | 	local v30 = p15.Name
0057 | 	local v31 = {
0058 | 		["TextTransparency"] = p17 and 0 or 1
0059 | 	}
0060 | 	if p16 then
0061 | 		v_u_3.Tween(v30, p16, v31)
0062 | 	else
0063 | 		for v32, v33 in pairs(v31) do
0064 | 			v30[v32] = v33
0065 | 		end
0066 | 	end
0067 | 	local v34 = p15.Body
0068 | 	local v35 = {
0069 | 		["TextTransparency"] = p17 and 0 or 1
0070 | 	}
0071 | 	if p16 then
0072 | 		v_u_3.Tween(v34, p16, v35)
0073 | 	else
0074 | 		for v36, v37 in pairs(v35) do
0075 | 			v34[v36] = v37
0076 | 		end
0077 | 	end
0078 | end
0079 | local function v_u_55(p39) -- name: layout
0080 | 	-- upvalues: (copy) v_u_9, (copy) v_u_3, (copy) v_u_7
0081 | 	local v40 = v_u_9.Stack.AbsolutePosition.Y - v_u_9.ScreenGui.AbsolutePosition.Y - 8
0082 | 	local v41 = math.max(0, v40)
0083 | 	local v42 = v_u_9.Entries
0084 | 	local v43 = 3
0085 | 	while v43 > 1 do
0086 | 		local v44 = (#v42 - 1) * 7
0087 | 		for _, v45 in ipairs(v42) do
0088 | 			local v46 = v45.Lines
0089 | 			v44 = v44 + (math.min(v46, v43) * 18 + 33)
0090 | 		end
0091 | 		if v44 <= v41 then
0092 | 			break
0093 | 		end
0094 | 		v43 = v43 - 1
0095 | 	end
0096 | 	local v47 = 0
0097 | 	for _, v48 in ipairs(v42) do
0098 | 		local v49 = v48.Lines
0099 | 		local v50 = math.min(v49, v43) * 18 + 33
0100 | 		local v51 = v48.Body
0101 | 		local v52 = UDim2.new
0102 | 		local v53 = v48.Lines
0103 | 		v51.Size = v52(1, -30, 0, math.min(v53, v43) * 18)
0104 | 		v48.Card.Size = UDim2.new(1, 0, 0, v50)
0105 | 		local v54 = UDim2.new(0, 0, 1, -v47)
0106 | 		if p39 then
0107 | 			v_u_3.Tween(v48.Card, v_u_7, {
0108 | 				["Position"] = v54
0109 | 			})
0110 | 		else
0111 | 			v48.Card.Position = v54
0112 | 		end
0113 | 		v47 = v47 + (v50 + 7)
0114 | 	end
0115 | end
0116 | local function v_u_58(p56) -- name: removeEntry
0117 | 	-- upvalues: (copy) v_u_9, (copy) v_u_55
0118 | 	if p56.Alive then
0119 | 		p56.Alive = false
0120 | 		local v57 = table.find(v_u_9.Entries, p56)
0121 | 		if v57 then
0122 | 			table.remove(v_u_9.Entries, v57)
0123 | 		end
0124 | 		p56.Card:Destroy()
0125 | 		v_u_55(true)
0126 | 	end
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
0142 | 	local v62 = Instance.new("Frame")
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
0159 | 		["Text"] = nil,
0160 | 		["ZIndex"] = 152,
0161 | 		["Size"] = UDim2.new(1, -30, 0, 17),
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
0172 | 		["Position"] = nil,
0173 | 		["Font"] = nil,
0174 | 		["TextSize"] = 15,
0175 | 		["TextColor3"] = nil,
0176 | 		["TextWrapped"] = true,
0177 | 		["TextYAlignment"] = nil,
0178 | 		["Text"] = nil,
0179 | 		["ZIndex"] = 152,
0180 | 		["Position"] = UDim2.new(0, 18, 0, 25),
0181 | 		["Font"] = v_u_5.Medium,
0182 | 		["TextColor3"] = Color3.fromRGB(245, 247, 250),
0183 | 		["TextYAlignment"] = Enum.TextYAlignment.Top
0184 | 	}
0185 | 	local v69 = p59.Text
0186 | 	v68.Text = tostring(v69)
0187 | 	local v70 = v67(v60, v68)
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
0206 | 		["Lines"] = v_u_14(v70.Text, v71)
0207 | 	}
0208 | end
0209 | function v_u_9.Show(p73) -- name: Show
0210 | 	-- upvalues: (copy) v_u_9, (copy) v_u_6, (copy) v_u_58, (copy) v_u_72, (copy) v_u_38, (copy) v_u_55, (copy) v_u_3, (copy) v_u_7, (copy) v_u_8
0211 | 	local v74 = v_u_9.Entries
0212 | 	while v_u_6 <= #v74 do
0213 | 		v_u_58(v74[#v74])
0214 | 	end
0215 | 	local v_u_75 = v_u_72(p73)
0216 | 	table.insert(v74, 1, v_u_75)
0217 | 	v_u_38(v_u_75, nil, false)
0218 | 	v_u_55(true)
0219 | 	v_u_75.Card.Position = UDim2.new(0, 0, 1, 10)
0220 | 	v_u_3.Tween(v_u_75.Card, v_u_7, {
0221 | 		["Position"] = UDim2.new(0, 0, 1, 0)
0222 | 	})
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
0233 | 		if v_u_75.Alive then
0234 | 			v_u_38(v_u_75, v_u_8, false)
0235 | 		end
0236 | 	end)
0237 | 	task.delay(3, function()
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
0290 | 		local v_u_88 = nil
0291 | 		local v_u_89 = nil
0292 | 		local function v_u_91(p90) -- name: bindSlider
0293 | 			-- upvalues: (ref) v_u_88, (ref) v_u_89
0294 | 			if v_u_88 ~= p90 then
0295 | 				v_u_88 = p90
0296 | 				p90:GetPropertyChangedSignal("AbsolutePosition"):Connect(v_u_89)
0297 | 				p90:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_89)
0298 | 				p90:GetPropertyChangedSignal("Visible"):Connect(v_u_89)
0299 | 			end
0300 | 		end
0301 | 		v_u_89 = function()
0302 | 			-- upvalues: (ref) v_u_88, (copy) p_u_82, (copy) v_u_91, (copy) v_u_87, (ref) v_u_3
0303 | 			if not (v_u_88 and v_u_88.Parent) then
0304 | 				local v92 = p_u_82:FindFirstChild("SteeringArea", true)
0305 | 				if v92 and v92:IsA("GuiObject") then
0306 | 					v_u_91(v92)
0307 | 				end
0308 | 			end
0309 | 			local v93 = p_u_82.AbsoluteSize
0310 | 			if v_u_88 and (v_u_88.AbsoluteSize.X >= 80 and v_u_88.AbsolutePosition.Y > 80) then
0311 | 				local v94 = p_u_82.AbsolutePosition
0312 | 				local v95 = v_u_88.AbsolutePosition - v94
0313 | 				v_u_87.Size = UDim2.new(0, v_u_88.AbsoluteSize.X, 0, 1)
0314 | 				v_u_87.Position = UDim2.new(0, v95.X, 0, v95.Y - 11)
0315 | 			else
0316 | 				local v96 = v_u_3.ScreenScale(v93)
0317 | 				local v97 = 300 * v96
0318 | 				local v98 = math.round(v97)
0319 | 				local v99 = math.max(220, v98)
0320 | 				local v100 = 36 * v96
0321 | 				local v101 = math.round(v100)
0322 | 				local v102 = v93.Y
0323 | 				local v103 = 188 * v96
0324 | 				local v104 = v102 - math.round(v103)
0325 | 				v_u_87.Size = UDim2.new(0, v99, 0, 1)
0326 | 				v_u_87.Position = UDim2.new(0, v101, 0, v104)
0327 | 			end
0328 | 		end
0329 | 		p_u_82:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_89)
0330 | 		p_u_82.DescendantAdded:Connect(function(p105)
0331 | 			-- upvalues: (copy) v_u_91, (ref) v_u_89
0332 | 			if p105.Name == "SteeringArea" and p105:IsA("GuiObject") then
0333 | 				v_u_91(p105)
0334 | 				v_u_89()
0335 | 			end
0336 | 		end)
0337 | 		v_u_89()
0338 | 	end
0339 | 	local function v_u_114() -- name: followPhone
0340 | 		-- upvalues: (copy) p_u_82, (copy) p_u_83, (copy) v_u_85
0341 | 		local v106 = p_u_82.AbsolutePosition
0342 | 		local v107 = p_u_83.AbsolutePosition - v106
0343 | 		local v108 = p_u_83.AbsoluteSize.X
0344 | 		local v109 = math.max(220, v108)
0345 | 		local v110 = v107.X
0346 | 		local v111 = p_u_82.AbsoluteSize.X - v109 - 8
0347 | 		local v112 = math.max(8, v111)
0348 | 		local v113 = math.clamp(v110, 8, v112)
0349 | 		v_u_85.Size = UDim2.new(0, v109, 0, 1)
0350 | 		v_u_85.Position = UDim2.new(0, v113, 0, v107.Y - 11)
0351 | 	end
0352 | 	p_u_83:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
0353 | 		-- upvalues: (copy) v_u_114, (ref) v_u_55
0354 | 		v_u_114()
0355 | 		v_u_55(false)
0356 | 	end)
0357 | 	p_u_83:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_114)
0358 | 	p_u_82:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_114)
0359 | 	v_u_114()
0360 | end
0361 | return v_u_9
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.HolderPhoneView
SOURCE_MODE=FULL | DecompiledLength=12032
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = require(script.Parent.UITheme)
0002 | local v_u_2 = require(script.Parent.PhoneKit)
0003 | local v_u_3 = require(script.Parent.UIMap)
0004 | local v_u_4 = v_u_1.Font
0005 | local v5 = v_u_2.Light
0006 | local v_u_6 = {}
0007 | local v_u_7 = setmetatable({}, {
0008 | 	["__mode"] = "k"
0009 | })
0010 | v_u_6.Colors = {
0011 | 	["Header"] = v5.Green,
0012 | 	["Sheet"] = v5.Bg,
0013 | 	["Card"] = v5.Card,
0014 | 	["Line"] = v5.Line,
0015 | 	["Text"] = v5.Text,
0016 | 	["Muted"] = v5.Muted,
0017 | 	["Green"] = v5.Green
0018 | }
0019 | local function v_u_14(p8, p9, p10) -- name: text
0020 | 	local v11 = Instance.new("TextLabel")
0021 | 	v11.Name = p9
0022 | 	v11.BackgroundTransparency = 1
0023 | 	v11.TextXAlignment = Enum.TextXAlignment.Left
0024 | 	v11.TextTruncate = Enum.TextTruncate.AtEnd
0025 | 	for v12, v13 in pairs(p10) do
0026 | 		v11[v12] = v13
0027 | 	end
0028 | 	v11.Parent = p8
0029 | 	return v11
0030 | end
0031 | function v_u_6.Ensure(p15) -- name: Ensure
0032 | 	-- upvalues: (copy) v_u_7, (copy) v_u_6, (copy) v_u_3, (copy) v_u_1, (copy) v_u_2, (copy) v_u_14, (copy) v_u_4
0033 | 	local v16 = p15:FindFirstChild("HP_LayarSurface")
0034 | 	if not (v16 and v16:IsA("BasePart")) then
0035 | 		v16 = Instance.new("Part")
0036 | 		v16.Name = "HP_LayarSurface"
0037 | 		v16.Size = Vector3.new(0.336, 0.652, 0.012)
0038 | 		v16.CFrame = p15.CFrame * CFrame.Angles(0.3839724354387525, 0, 0) * CFrame.new(0, 0, -0.002)
0039 | 		v16.Transparency = 1
0040 | 		v16.Anchored = p15.Anchored
0041 | 		v16.CanCollide = false
0042 | 		v16.CanTouch = false
0043 | 		v16.CanQuery = false
0044 | 		v16.Massless = true
0045 | 		v16.CastShadow = false
0046 | 		v16.Parent = p15
0047 | 		if not p15.Anchored then
0048 | 			local v17 = Instance.new("WeldConstraint")
0049 | 			v17.Name = "SurfaceWeld"
0050 | 			v17.Part0 = p15
0051 | 			v17.Part1 = v16
0052 | 			v17.Parent = v16
0053 | 		end
0054 | 	end
0055 | 	local v18 = v_u_7[p15]
0056 | 	local v19 = p15:FindFirstChild("HolderPhoneGui")
0057 | 	if v18 and (v19 and (v19.Parent == p15 and v18.Gui == v19)) then
0058 | 		if v19.Adornee ~= v16 then
0059 | 			v19.Adornee = v16
0060 | 		end
0061 | 		return v19, v18
0062 | 	end
0063 | 	if v19 then
0064 | 		v19:Destroy()
0065 | 	end
0066 | 	local v20 = Instance.new("SurfaceGui")
0067 | 	v20.Name = "HolderPhoneGui"
0068 | 	v20.Face = Enum.NormalId.Front
0069 | 	v20.LightInfluence = 0
0070 | 	v20.Brightness = 1.6
0071 | 	v20.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
0072 | 	v20.CanvasSize = Vector2.new(400, 776)
0073 | 	v20.ClipsDescendants = true
0074 | 	v20.ResetOnSpawn = false
0075 | 	v20.Adornee = v16
0076 | 	v20.Parent = p15
0077 | 	local v21 = v_u_6.Colors
0078 | 	local v22 = UDim2.new()
0079 | 	local v23 = UDim2.fromOffset(200, 388)
0080 | 	local v24 = v21.Sheet
0081 | 	local v25 = Instance.new("Frame")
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
0092 | 	v26.Parent = v25
0093 | 	local v27 = UDim2.fromOffset(6, 130)
0094 | 	local v28 = UDim2.fromOffset(188, 232)
0095 | 	local v29 = Color3.fromRGB(24, 24, 26)
0096 | 	local v30 = Instance.new("Frame")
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
0115 | 	local v35 = v21.Sheet
0116 | 	local v36 = Instance.new("Frame")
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
0127 | 	local v39 = v21.Sheet
0128 | 	local v40 = Instance.new("Frame")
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
0139 | 	local v43 = v21.Sheet
0140 | 	local v44 = Instance.new("Frame")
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
0151 | 	local v47 = v21.Sheet
0152 | 	local v48 = Instance.new("Frame")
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
0175 | 	local v53 = UDim2.fromScale(0.5, 0.5)
0176 | 	local v54 = UDim2.fromOffset(16, 16)
0177 | 	local v55 = Color3.fromRGB(46, 213, 102)
0178 | 	local v56 = Instance.new("Frame")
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
0189 | 	v57.Color = Color3.new(1, 1, 1)
0190 | 	v57.Thickness = 1.5
0191 | 	v57.Parent = v56
0192 | 	v_u_14(v56, "Arrow", {
0193 | 		["Size"] = nil,
0194 | 		["Font"] = nil,
0195 | 		["TextSize"] = 10,
0196 | 		["TextColor3"] = nil,
0197 | 		["TextXAlignment"] = nil,
0198 | 		["Text"] = "\226\150\178",
0199 | 		["ZIndex"] = 19,
0200 | 		["Size"] = UDim2.fromScale(1, 1),
0201 | 		["Font"] = v_u_4.Display,
0202 | 		["TextColor3"] = Color3.fromRGB(16, 24, 20),
0203 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0204 | 	})
0205 | 	local v58 = v_u_14(v52, "RimArrow", {
0206 | 		["Size"] = nil,
0207 | 		["Position"] = nil,
0208 | 		["AnchorPoint"] = nil,
0209 | 		["Font"] = nil,
0210 | 		["TextSize"] = 14,
0211 | 		["TextColor3"] = nil,
0212 | 		["TextXAlignment"] = nil,
0213 | 		["Text"] = "\226\150\178",
0214 | 		["Visible"] = false,
0215 | 		["ZIndex"] = 18,
0216 | 		["Size"] = UDim2.fromOffset(16, 16),
0217 | 		["Position"] = UDim2.fromScale(0.5, 0.5),
0218 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5),
0219 | 		["Font"] = v_u_4.Display,
0220 | 		["TextColor3"] = Color3.fromRGB(46, 213, 102),
0221 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0222 | 	})
0223 | 	local v59 = UDim2.new()
0224 | 	local v60 = UDim2.fromOffset(200, 80)
0225 | 	local v61 = v21.Header
0226 | 	local v62 = Instance.new("Frame")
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
0237 | 		["Font"] = nil,
0238 | 		["TextSize"] = 12,
0239 | 		["TextColor3"] = nil,
0240 | 		["Text"] = "--:--",
0241 | 		["ZIndex"] = 20,
0242 | 		["Size"] = UDim2.fromOffset(50, 20),
0243 | 		["Position"] = UDim2.fromOffset(16, 3),
0244 | 		["Font"] = v_u_4.Bold,
0245 | 		["TextColor3"] = Color3.new(1, 1, 1)
0246 | 	})
0247 | 	v63:SetAttribute("NoLang", true)
0248 | 	local v64 = UDim2.new(0.5, 0, 0, 6)
0249 | 	local v65 = UDim2.fromOffset(52, 13)
0250 | 	local v66 = Color3.fromRGB(10, 10, 12)
0251 | 	local v67 = Instance.new("Frame")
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
0262 | 		local v69 = v68 * 2 + 3
0263 | 		local v70 = "Signal" .. v68
0264 | 		local v71 = UDim2.fromOffset((v68 - 1) * 4 + 150, 15 - v69)
0265 | 		local v72 = UDim2.fromOffset(3, v69)
0266 | 		local v73 = Color3.new(1, 1, 1)
0267 | 		local v74 = Instance.new("Frame")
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
0278 | 	local v77 = Color3.new(1, 1, 1)
0279 | 	local v78 = Instance.new("Frame")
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
0290 | 		["Position"] = nil,
0291 | 		["Font"] = nil,
0292 | 		["TextSize"] = 16,
0293 | 		["TextColor3"] = nil,
0294 | 		["Text"] = "ROJEK DRIVER",
0295 | 		["ZIndex"] = 20,
0296 | 		["Size"] = UDim2.new(1, -28, 0, 20),
0297 | 		["Position"] = UDim2.fromOffset(14, 20),
0298 | 		["Font"] = v_u_4.Display,
0299 | 		["TextColor3"] = Color3.new(1, 1, 1)
0300 | 	})
0301 | 	local v80 = v_u_14(v62, "Status", {
0302 | 		["Size"] = nil,
0303 | 		["Position"] = nil,
0304 | 		["BackgroundTransparency"] = 0.8,
0305 | 		["BackgroundColor3"] = nil,
0306 | 		["Font"] = nil,
0307 | 		["TextSize"] = 11,
0308 | 		["TextColor3"] = nil,
0309 | 		["TextXAlignment"] = nil,
0310 | 		["Text"] = "OFFLINE",
0311 | 		["ZIndex"] = 20,
0312 | 		["Size"] = UDim2.new(1, -28, 0, 18),
0313 | 		["Position"] = UDim2.fromOffset(14, 42),
0314 | 		["BackgroundColor3"] = Color3.new(1, 1, 1),
0315 | 		["Font"] = v_u_4.Bold,
0316 | 		["TextColor3"] = Color3.new(1, 1, 1),
0317 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0318 | 	})
0319 | 	v_u_1.Corner(v80, 9)
0320 | 	local v81 = UDim2.fromOffset(0, 64)
0321 | 	local v82 = UDim2.fromOffset(200, 30)
0322 | 	local v83 = v21.Sheet
0323 | 	local v84 = Instance.new("Frame")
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
0334 | 	local v87 = v21.Card
0335 | 	local v88 = Instance.new("Frame")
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
0346 | 	v89.PaddingTop = UDim.new(0, 5)
0347 | 	v89.PaddingBottom = UDim.new(0, 5)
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
0368 | 	local v92 = v_u_14(v88, "Dist", {
0369 | 		["Size"] = nil,
0370 | 		["Font"] = nil,
0371 | 		["TextSize"] = 11,
0372 | 		["TextYAlignment"] = nil,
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
0383 | 		["TextColor3"] = v21.Muted
0384 | 	})
0385 | 	local v93 = UDim2.fromOffset(14, 369)
0386 | 	local v94 = UDim2.new(1, -28, 0, 6)
0387 | 	local v95 = v21.Line
0388 | 	local v96 = Instance.new("Frame")
0389 | 	v96.Name = "TimerTrack"
0390 | 	v96.Position = v93
0391 | 	v96.Size = v94
0392 | 	v96.BackgroundColor3 = v95
0393 | 	v96.BorderSizePixel = 0
0394 | 	v96.ZIndex = 20
0395 | 	v96.Parent = v25
0396 | 	v_u_1.Corner(v96, 3)
0397 | 	local v97 = UDim2.new()
0398 | 	local v98 = UDim2.fromScale(1, 1)
0399 | 	local v99 = v21.Green
0400 | 	local v100 = Instance.new("Frame")
0401 | 	v100.Name = "TimerFill"
0402 | 	v100.Position = v97
0403 | 	v100.Size = v98
0404 | 	v100.BackgroundColor3 = v99
0405 | 	v100.BorderSizePixel = 0
0406 | 	v100.ZIndex = 21
0407 | 	v100.Parent = v96
0408 | 	v_u_1.Corner(v100, 3)
0409 | 	local v101 = UDim2.new(0.5, 0, 1, -8)
0410 | 	local v102 = UDim2.fromOffset(64, 4)
0411 | 	local v103 = Color3.fromRGB(40, 44, 50)
0412 | 	local v104 = Instance.new("Frame")
0413 | 	v104.Name = "HomeBar"
0414 | 	v104.Position = v101
0415 | 	v104.Size = v102
0416 | 	v104.BackgroundColor3 = v103
0417 | 	v104.BorderSizePixel = 0
0418 | 	v104.ZIndex = 20
0419 | 	v104.Parent = v25
0420 | 	v104.AnchorPoint = Vector2.new(0.5, 0)
0421 | 	v_u_1.Corner(v104)
0422 | 	local v105 = {
0423 | 		["Gui"] = nil,
0424 | 		["Bg"] = nil,
0425 | 		["Header"] = nil,
0426 | 		["Clock"] = nil,
0427 | 		["Badge"] = nil,
0428 | 		["Status"] = nil,
0429 | 		["FareCard"] = nil,
0430 | 		["Fare"] = nil,
0431 | 		["Dist"] = nil,
0432 | 		["TimerTrack"] = nil,
0433 | 		["TimerFill"] = nil,
0434 | 		["Masks"] = nil,
0435 | 		["Map"] = nil,
0436 | 		["MapViewport"] = nil,
0437 | 		["RimArrow"] = nil,
0438 | 		["RimHalf"] = nil,
0439 | 		["Rotation"] = nil,
0440 | 		["LastAt"] = nil,
0441 | 		["Gui"] = v20,
0442 | 		["Bg"] = v25,
0443 | 		["Header"] = v62,
0444 | 		["Clock"] = v63,
0445 | 		["Badge"] = v79,
0446 | 		["Status"] = v80,
0447 | 		["FareCard"] = v88,
0448 | 		["Fare"] = v91,
0449 | 		["Dist"] = v92,
0450 | 		["TimerTrack"] = v96,
0451 | 		["TimerFill"] = v100,
0452 | 		["Masks"] = v32,
0453 | 		["Map"] = v31,
0454 | 		["MapViewport"] = v30,
0455 | 		["RimArrow"] = v58,
0456 | 		["RimHalf"] = Vector2.new(82, 104),
0457 | 		["LastAt"] = os.clock()
0458 | 	}
0459 | 	v_u_7[p15] = v105
0460 | 	return v20, v105
0461 | end
0462 | return v_u_6
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.HudController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=57304
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
0018 | local v_u_18 = UDim2.new(0, 14, 0, 10)
0019 | local v_u_19 = {
0020 | 	["ScreenGui"] = nil,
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
0032 | local v_u_20 = UDim2.new(0, 460, 0, 54)
0033 | local v_u_21 = UDim2.new(0, 230, 0, 34)
0034 | local v_u_22 = UDim2.new(0.5, 0, 0, game:GetService("UserInputService").TouchEnabled and -14 or 10)
...
0117 | 	else
0118 | 		return
0119 | 	end
0120 | end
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
0142 | 				return string.format("Antar makanan ke %s.", v46.DropoffDisplayName)
0143 | 			elseif v46.ServiceType == "Romart" then
0144 | 				return string.format("Antar belanjaan ke %s.", v46.DropoffDisplayName)
0145 | 			else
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
...
0164 | 			if v47 then
0165 | 				return "Ikuti rute menuju " .. v47.DisplayName .. "."
0166 | 			end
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
...
0294 | 	-- upvalues: (copy) v_u_19, (ref) v_u_27, (copy) v_u_10, (copy) v_u_17, (copy) v_u_22
0295 | 	local v_u_87 = v_u_19.UI
0296 | 	if v_u_87.Objective and v_u_27 ~= p86 then
0297 | 		v_u_27 = p86
0298 | 		if p86 then
0299 | 			v_u_10.Tween(v_u_87.Objective, v_u_17.Exit, {
0300 | 				["Position"] = UDim2.new(0.5, 0, 0, -70)
0301 | 			}).Completed:Connect(function()
0302 | 				-- upvalues: (ref) v_u_27, (copy) v_u_87
0303 | 				if v_u_27 then
0304 | 					v_u_87.Objective.Visible = false
0305 | 				end
0306 | 			end)
0307 | 		else
0308 | 			v_u_87.Objective.Visible = true
...
0318 | local function v_u_106(p90, p91) -- name: updateObjective
0319 | 	-- upvalues: (copy) v_u_19, (copy) v_u_8, (copy) v_u_5, (copy) v_u_61, (copy) v_u_15, (copy) v_u_49, (copy) v_u_6, (copy) v_u_10, (copy) v_u_17, (copy) v_u_71, (copy) v_u_1, (copy) v_u_9, (copy) v_u_43
0320 | 	local v92 = v_u_19.UI
0321 | 	local v93 = p91.TutorialStep
0322 | 	local v94 = tonumber(v93) or 1
0323 | 	local _ = #v_u_8.TutorialSteps
0324 | 	local _ = v_u_8.TutorialSteps[v94]
0325 | 	local v95 = p90.Availability == v_u_5.Availability.Offline
0326 | 	local v96 = v_u_61(p91)
0327 | 	local v97 = "Siap narik"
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
...
0344 | 	v92.TargetCountLabel.Text = ""
0345 | 	v_u_10.Tween(v92.TargetProgressFill, v_u_17.Slow, {
0346 | 		["Size"] = UDim2.new(0, 0, 1, 0)
0347 | 	})
0348 | 	local v100 = v96 > 0
0349 | 	local v101 = v_u_71(p91)
0350 | 	v92.MissionBadge.Visible = v100 or v101
0351 | 	v_u_1.LocalPlayer:SetAttribute("TabDot_Missions", v100)
0352 | 	v_u_1.LocalPlayer:SetAttribute("TabDot_Bonus", v101)
0353 | 	if v92.GarageBadge then
0354 | 		local v102 = v92.GarageBadge
0355 | 		local v103 = v_u_9.IsFreeSpinReady
0356 | 		local v104 = p91.Gacha
0357 | 		local v105 = p91.Passes
0358 | 		if v105 then
0359 | 			v105 = p91.Passes.VIP == true
...
0383 | 	v_u_10.Tween(v_u_109, v_u_17.Slow, {
0384 | 		["Position"] = UDim2.new(0, 72, 0, 56)
0385 | 	})
0386 | 	task.delay(1.1, function()
0387 | 		-- upvalues: (ref) v_u_10, (copy) v_u_109, (ref) v_u_17
0388 | 		v_u_10.Tween(v_u_109, v_u_17.Smooth, {
0389 | 			["TextTransparency"] = 1
0390 | 		}).Completed:Wait()
0391 | 		v_u_109:Destroy()
0392 | 	end)
0393 | end
0394 | local function v_u_113(p111) -- name: updateBalance
0395 | 	-- upvalues: (copy) v_u_19, (ref) v_u_25, (copy) v_u_6, (copy) v_u_110, (copy) v_u_10, (copy) v_u_17
0396 | 	local v112 = v_u_19.UI
0397 | 	if v_u_25 == nil then
...
0407 | 		v_u_10.Tween(v112.BalanceValue, v_u_17.Slow, {
0408 | 			["Value"] = p111
0409 | 		})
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
...
0426 | 	-- upvalues: (copy) v_u_19, (copy) v_u_5, (copy) v_u_89
0427 | 	v_u_19.RoBoxActive = p115 == true
0428 | 	local v116 = v_u_19.CurrentSnapshot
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
0439 | 	local v118 = v_u_19.Map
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
0450 | 			v121 = v119.JobState
0451 | 		else
0452 | 			v121 = v119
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
0489 | 		v118:SetRoute(v_u_19.ActiveWaypoints, v125)
0490 | 		local v128, v129, v130, v131 = v_u_19.GetServiceNavigation()
0491 | 		v118:SetServiceMarker(v128, v129, v131)
0492 | 		v118:SetServiceRoute(v130, v131 or v_u_15.Dropoff)
0493 | 		local v132 = v_u_19.UI
0494 | 		if v124 == nil then
0495 | 			v132.MinimapRimArrow.Visible = false
0496 | 		else
0497 | 			v132.MinimapRimArrow.TextColor3 = v125
0498 | 		end
0499 | 		if v132.MinimapServiceRimArrow then
...
0534 | 		local v151 = v_u_17.Slow
0535 | 		local v152 = {}
0536 | 		local v153 = UDim2.new
0537 | 		local v154 = v145 / v148
0538 | 		v152.Size = v153(math.clamp(v154, 0, 1), 0, 1, 0)
0539 | 		v149(v150, v151, v152)
0540 | 		v_u_106(p134, v135)
0541 | 		v_u_89(v_u_5.IsActiveOrder(p134.JobState) or v_u_19.RoBoxActive)
0542 | 		local v155 = v135.Settings or {}
0543 | 		v136.MinimapContainer.Visible = v155.ShowMinimap ~= false
0544 | 		if p134.ActiveRoute and p134.ActiveRoute.Waypoints then
0545 | 			v_u_19.ActiveWaypoints = p134.ActiveRoute.Waypoints
0546 | 		elseif not (p134.CurrentOrder or p134.FacilityTargetLocationId) then
0547 | 			v_u_19.ActiveWaypoints = {}
0548 | 		end
0549 | 		v_u_133()
0550 | 	end
0551 | end
0552 | function v_u_19.SetRoute(p156) -- name: SetRoute
0553 | 	-- upvalues: (copy) v_u_19, (copy) v_u_133
...
0857 | 	if type(p235) ~= "table" then
0858 | 		return nil
0859 | 	end
0860 | 	local v236 = p235.Balance
0861 | 	local v237 = tonumber(v236) or 0
0862 | 	local v238 = p235.OwnedMotorcycles or {}
0863 | 	for _, v239 in ipairs(v_u_234.OrderedIds) do
0864 | 		local v240 = v_u_234.Vehicles[v239]
0865 | 		local v241
0866 | 		if v240 then
0867 | 			local v242 = v240.Price
0868 | 			v241 = tonumber(v242) or 0
0869 | 		else
0870 | 			v241 = 0
0871 | 		end
...
0972 | 		["Size"] = UDim2.fromOffset(26, 20),
0973 | 		["BackgroundColor3"] = v_u_15.Accent,
0974 | 		["Font"] = v_u_16.Display,
0975 | 		["TextColor3"] = v_u_15.OnAccent,
0976 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0977 | 	})
0978 | 	v_u_10.Corner(v267, 6)
0979 | 	v267:SetAttribute("NoLang", true)
0980 | 	v_u_10.Label(v_u_263, {
0981 | 		["Name"] = "Text",
0982 | 		["LayoutOrder"] = 2,
0983 | 		["Size"] = nil,
0984 | 		["AutomaticSize"] = nil,
0985 | 		["Font"] = nil,
0986 | 		["TextSize"] = 14,
...
1118 | 		-- upvalues: (ref) v_u_19, (ref) v_u_14, (copy) v_u_263, (copy) v_u_268, (ref) v_u_260, (copy) v_u_269, (ref) v_u_275, (copy) v_u_270, (copy) v_u_271, (ref) v_u_277, (ref) v_u_10, (copy) v_u_273, (ref) v_u_17, (ref) v_u_62, (ref) v_u_6, (copy) v_u_274, (ref) v_u_15
1119 | 		local v278 = v_u_19.CurrentSnapshot
1120 | 		if v278 then
1121 | 			v278 = v278.Profile
1122 | 		end
1123 | 		local v279 = v_u_19.RoBoxActive
1124 | 		local v280 = v_u_14
1125 | 		local v281 = (tonumber(v280:GetAttribute("Boost2xEndsAt")) or 0) - workspace:GetServerTimeNow()
1126 | 		local v282 = v_u_263
1127 | 		local v283
1128 | 		if v281 > 0 then
1129 | 			v283 = not v279
1130 | 		else
1131 | 			v283 = false
1132 | 		end
...
1301 | 			if v325 then
1302 | 				v_u_326.Size = UDim2.new(0, 18, 0, 18)
1303 | 				v_u_326.Position = UDim2.new(1, 4, 0, -4)
1304 | 				v_u_326.Font = v_u_16.Bold
1305 | 				v_u_326.TextSize = 13
1306 | 				v_u_326.TextColor3 = Color3.new(1, 1, 1)
1307 | 				v_u_326.Text = "!"
1308 | 				v_u_326:SetAttribute("NoLang", true)
1309 | 			else
1310 | 				v_u_326.Size = UDim2.new(0, 11, 0, 11)
1311 | 				v_u_326.Position = UDim2.new(1, -3, 0, 3)
1312 | 			end
1313 | 			v_u_326.AnchorPoint = Vector2.new(1, 0)
1314 | 			v_u_326.BackgroundColor3 = v_u_15.Danger
1315 | 			v_u_326.Visible = false
...
1352 | 					v335 = v333
1353 | 				end
1354 | 				local v336 = v333 and v333.Passes
1355 | 				if v336 then
1356 | 					v336 = v333.Passes.VIP == true
1357 | 				end
1358 | 				v_u_326.Visible = v334(v335, v336)
1359 | 				workspace:GetAttributeChangedSignal("MysteryBoxEnabled"):Connect(v332)
1360 | 				if v_u_2:IsRunning() then
1361 | 					task.spawn(function()
1362 | 						-- upvalues: (copy) v_u_326, (ref) v_u_19, (ref) v_u_9
1363 | 						while v_u_326.Parent do
1364 | 							local v337 = v_u_19.CurrentSnapshot
1365 | 							if v337 then
1366 | 								v337 = v337.Profile
...
1518 | 		["Text"] = "",
1519 | 		["ZIndex"] = 25,
1520 | 		["Size"] = UDim2.new(1, -46, 0, 15),
1521 | 		["Position"] = UDim2.fromOffset(42, 23),
1522 | 		["Font"] = v_u_16.Bold,
1523 | 		["TextColor3"] = v_u_15.Ink
1524 | 	})
1525 | 	v_u_353:SetAttribute("NoLang", true)
1526 | 	v313.StarterButton = v_u_351
1527 | 	local function v_u_361() -- name: refreshStarterButton
1528 | 		-- upvalues: (ref) v_u_19, (copy) v_u_351, (copy) v_u_353
1529 | 		local v354 = v_u_19.CurrentSnapshot
1530 | 		local v355 = v354 and v354.Profile
1531 | 		if v355 then
1532 | 			v355 = v354.Profile.Shop
...
1864 | 		["TextTruncate"] = nil,
1865 | 		["Text"] = "\226\150\178",
1866 | 		["Visible"] = false,
1867 | 		["ZIndex"] = 27,
1868 | 		["Size"] = UDim2.new(0, 16, 0, 16),
1869 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5),
1870 | 		["Font"] = v_u_16.Display,
1871 | 		["TextColor3"] = v_u_15.Pickup,
1872 | 		["TextStrokeColor3"] = v_u_15.Ink,
1873 | 		["TextXAlignment"] = Enum.TextXAlignment.Center,
1874 | 		["TextTruncate"] = Enum.TextTruncate.None
1875 | 	})
1876 | 	v_u_371.MinimapServiceRimArrow = v_u_371.MinimapRimArrow:Clone()
1877 | 	v_u_371.MinimapServiceRimArrow.Name = "ServiceRimArrow"
1878 | 	v_u_371.MinimapServiceRimArrow.ZIndex = 28
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.MotorArrivalController
SOURCE_MODE=FULL | DecompiledLength=137
----- BEGIN FULL SOURCE -----
0001 | game:GetService("Players")
0002 | game:GetService("RunService")
0003 | game:GetService("Workspace")
0004 | return {
0005 | 	["Init"] = function() -- name: Init end
0006 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.NavigationController
SOURCE_MODE=FULL | DecompiledLength=6058
----- BEGIN FULL SOURCE -----
0001 | local v1 = game:GetService("Players")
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
0012 | local v_u_7 = v_u_4.Font
0013 | local v_u_8 = v_u_4.Motion
0014 | local v_u_9 = UDim2.new(0.5, 0, 0, 10)
0015 | local v_u_10 = UDim2.new(0.5, 0, 0, -96)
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
0026 | }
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
0044 | 			local v22 = v_u_11.RoBoxState
0045 | 			local v23
0046 | 			if v22 then
0047 | 				v23 = v22.Job
0048 | 			else
0049 | 				v23 = v22
0050 | 			end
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
0082 | function v_u_11.SetRoBoxState(p34) -- name: SetRoBoxState
0083 | 	-- upvalues: (copy) v_u_11, (copy) v_u_30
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
0094 | 	end
0095 | end
0096 | function v_u_11.SetPhoneOpen(p36) -- name: SetPhoneOpen
0097 | 	-- upvalues: (copy) v_u_11
0098 | 	v_u_11.IsPhoneOpen = p36
0099 | 	v_u_11.RefreshCompactHudVisibility()
0100 | end
0101 | function v_u_11.RefreshCompactHudVisibility() -- name: RefreshCompactHudVisibility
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
0115 | 			v39 = v_u_11.RoBoxState.Job ~= nil
0116 | 		end
0117 | 		if v38 or v39 then
0118 | 			v39 = not v_u_11.IsPhoneOpen
0119 | 		end
0120 | 		if v39 == v_u_11.HudShown then
0121 | 			return
0122 | 		else
0123 | 			v_u_11.HudShown = v39
0124 | 			if v39 then
0125 | 				v_u_37.Visible = true
0126 | 				local v40 = {
0127 | 					["Position"] = v_u_9
0128 | 				}
0129 | 				v_u_4.Tween(v_u_37, v_u_8.Smooth, v40)
0130 | 			else
0131 | 				local v41 = {
0132 | 					["Position"] = v_u_10
0133 | 				}
0134 | 				v_u_4.Tween(v_u_37, v_u_8.Exit, v41).Completed:Connect(function()
0135 | 					-- upvalues: (ref) v_u_11, (copy) v_u_37
0136 | 					if not v_u_11.HudShown then
0137 | 						v_u_37.Visible = false
0138 | 					end
0139 | 				end)
0140 | 			end
0141 | 		end
0142 | 	else
0143 | 		return
0144 | 	end
0145 | end
0146 | function v_u_11.Init(p42) -- name: Init
0147 | 	-- upvalues: (copy) v_u_10, (copy) v_u_4, (copy) v_u_11, (copy) v_u_7
0148 | 	local v43 = p42:FindFirstChild("CompactNavHud")
0149 | 	if v43 then
0150 | 		v43:Destroy()
0151 | 	end
0152 | 	local v44 = Instance.new("Frame")
0153 | 	v44.Name = "CompactNavHud"
0154 | 	v44.Size = UDim2.new(0, 0, 0, 40)
0155 | 	v44.AutomaticSize = Enum.AutomaticSize.X
0156 | 	v44.Position = v_u_10
0157 | 	v44.AnchorPoint = Vector2.new(0.5, 0)
0158 | 	v44.Visible = false
0159 | 	v44.ZIndex = 40
0160 | 	v44.Parent = p42
0161 | 	v_u_4.Glass(v44, 20)
0162 | 	local v45 = Instance.new("UIPadding")
0163 | 	v45.PaddingLeft = UDim.new(0, 20)
0164 | 	v45.PaddingRight = UDim.new(0, 20)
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
0175 | 		["AutomaticSize"] = nil,
0176 | 		["Font"] = nil,
0177 | 		["TextSize"] = 15,
0178 | 		["TextTruncate"] = nil,
0179 | 		["TextWrapped"] = false,
0180 | 		["RichText"] = true,
0181 | 		["Text"] = "",
0182 | 		["ZIndex"] = 41,
0183 | 		["Size"] = UDim2.new(0, 0, 1, 0),
0184 | 		["AutomaticSize"] = Enum.AutomaticSize.X,
0185 | 		["Font"] = v_u_7.Bold,
0186 | 		["TextTruncate"] = Enum.TextTruncate.None
0187 | 	})
0188 | 	v_u_11.StatusLabel.LayoutOrder = 1
0189 | 	v_u_11.HudFrame = v44
0190 | end
0191 | return v_u_11
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OfferPopupController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=20968
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0117 | 		})
0118 | 		if v24 then
0119 | 			v_u_33.TextWrapped = true
0120 | 			v_u_33.Size = UDim2.new(1, -28, 0, 35)
0121 | 			v_u_34.Position = UDim2.new(0, 14, 0, 66)
0122 | 		end
0123 | 		local v35 = Instance.new("TextButton")
0124 | 		v35.Name = "AcceptOffer"
0125 | 		v35.Size = UDim2.new(1, -124, 0, 42)
0126 | 		v35.Position = UDim2.new(0, 14, 1, -52)
0127 | 		v35.BackgroundColor3 = v_u_9.Color.Accent
0128 | 		v35.AutoButtonColor = true
0129 | 		v35.Font = v_u_13.Bold
0130 | 		v35.TextSize = 15
0131 | 		v35.TextColor3 = v_u_9.Color.OnAccent
0132 | 		v35.Text = "TERIMA"
0133 | 		v35.ZIndex = 162
0134 | 		v35.Parent = v_u_25
0135 | 		v_u_9.Corner(v35, 11)
0136 | 		local v36 = Instance.new("TextButton")
0137 | 		v36.Name = "DeclineOffer"
0138 | 		v36.Size = UDim2.new(0, 88, 0, 42)
0139 | 		v36.Position = UDim2.new(1, -14, 1, -52)
0140 | 		v36.AnchorPoint = Vector2.new(1, 0)
0141 | 		v36.BackgroundColor3 = Color3.fromRGB(46, 46, 46)
0142 | 		v36.AutoButtonColor = true
0143 | 		v36.Font = v_u_13.Bold
0144 | 		v36.TextSize = 15
0145 | 		v36.TextColor3 = Color3.new(1, 1, 1)
0146 | 		v36.Text = "TOLAK"
0147 | 		v36.ZIndex = 162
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
...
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
0182 | 		local function v_u_44(p41) -- name: setShown
0183 | 			-- upvalues: (ref) v_u_39, (copy) v_u_25, (ref) v_u_9, (ref) v_u_16, (ref) v_u_14, (ref) v_u_15
...
0195 | 					v_u_9.Tween(v_u_25, v_u_16, v42)
0196 | 				else
0197 | 					local v43 = {
0198 | 						["Position"] = nil,
0199 | 						["GroupTransparency"] = 1,
0200 | 						["Position"] = v_u_15
0201 | 					}
0202 | 					v_u_9.Tween(v_u_25, v_u_16, v43).Completed:Connect(function()
0203 | 						-- upvalues: (ref) v_u_39, (ref) v_u_25
0204 | 						if not v_u_39 then
0205 | 							v_u_25.Visible = false
0206 | 						end
0207 | 					end)
0208 | 				end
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
0221 | 		local v_u_49 = v47.Colors.Header
0222 | 		local v_u_50 = Color3.fromRGB(202, 138, 4)
0223 | 		local v_u_51 = Color3.fromRGB(37, 99, 235)
0224 | 		local v_u_52 = Color3.fromRGB(104, 112, 124)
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
0235 | 			end
0236 | 			local v60
...
0265 | 						local v68 = p56 or v67 - (v66.LastAt or v67)
0266 | 						local v69 = math.clamp(v68, 0.001, 0.12)
0267 | 						v66.LastAt = v67
0268 | 						local v70
0269 | 						if p53 == nil then
0270 | 							v70 = false
0271 | 						else
0272 | 							v70 = p54 == v_u_7.JobState.OfferPending
0273 | 						end
0274 | 						local v71
0275 | 						if p53 == nil then
0276 | 							v71 = false
0277 | 						else
0278 | 							v71 = v_u_7.IsActiveOrder(p54)
0279 | 						end
...
0312 | 								v80 = Color3.fromRGB(161, 98, 7)
0313 | 							else
0314 | 								v80 = v_u_49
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
...
0391 | 							v62.Color = Color3.fromRGB(18, 22, 26)
0392 | 							if v65 then
0393 | 								v65.Enabled = true
0394 | 								v65.Brightness = 0.25
0395 | 								v65.Range = 2.5
0396 | 								v65.Color = Color3.fromRGB(70, 190, 130)
0397 | 							end
0398 | 							local v116 = v_u_45:GetAttribute("ConvoyPartnerId") ~= nil
0399 | 							local v117 = v_u_22.Availability == v_u_7.Availability.Online
0400 | 							local v118 = v66.Header
0401 | 							local v119
0402 | 							if v116 then
0403 | 								v119 = v_u_51
0404 | 							elseif v117 then
0405 | 								v119 = v_u_49
0406 | 							else
...
0428 | 							local v128 = (v127 - v66.Rotation + 180) % 360 - 180
0429 | 							local v129 = v66.Rotation
0430 | 							local v130 = math.min(v69, 0.1) * -7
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
...
0521 | 		local v_u_173 = 0
0522 | 		v_u_3:BindToRenderStep("RojekHolderPhoneMap", Enum.RenderPriority.Camera.Value, function(p174)
0523 | 			-- upvalues: (ref) v_u_173, (copy) v_u_22, (ref) v_u_5, (copy) v_u_171, (ref) v_u_7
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
0541 | 			end
0542 | 			local v180 = not v178 and 0 or (v178.ExpiresAt or 0) - v_u_5:GetServerTimeNow()
0543 | 			local v181 = v_u_44
0544 | 			local v182
0545 | 			if v179 then
0546 | 				v182 = not v_u_23.IsOpen
0547 | 			else
...
0558 | 					else
0559 | 						v184 = v_u_9.Color.Ink
0560 | 					end
0561 | 					v183.BackgroundColor3 = v184
0562 | 					v_u_31.Text = (not v178.IsGolden and "" or v_u_11.T("ORDER EMAS") .. "  ") .. string.upper(v178.ServiceType) .. (v178.IsPremium and "  PREMIUM" or "") .. (not v178.TraitLabel and "" or "  \226\128\162  " .. v_u_11.T(v178.TraitLabel)) .. (not v178.RaceRival and "" or "  \226\128\162  " .. v_u_11.T("BALAPAN") .. " vs " .. v178.RaceRival) .. (not v178.GroupPartner and "" or "  \226\128\162  " .. v_u_11.T("BARENG") .. " " .. v178.GroupPartner)
0563 | 					local v185 = v_u_12.PayBonusPercent(v178.ServiceType)
0564 | 					v_u_32.Text = (v185 <= 0 and "" or string.format("<font color=\"#20D66B\" size=\"13\">+%d%%</font>  ", v185)) .. v_u_8.FormatRp(v178.LockedFare)
0565 | 					v_u_33.Text = string.format("%s  \226\134\146  %s", v178.PickupDisplayName, v178.DropoffDisplayName)
0566 | 					local v186 = v_u_34
0567 | 					local v187 = string.format
0568 | 					local v188 = v178.DriverToPickupKm
0569 | 					local v189 = tonumber(v188) or 0.1
0570 | 					local v190 = v178.DeliveryDistanceKm
0571 | 					v186.Text = v187("Ke pickup %.1f km  \226\128\162  Antar %.1f km", v189, tonumber(v190) or 0.1)
0572 | 				end
0573 | 				local v191 = v_u_38
0574 | 				local v192 = UDim2.new
0575 | 				local v193 = v180 / v_u_6.OFFER_DURATION
0576 | 				v191.Size = v192(math.clamp(v193, 0, 1), 0, 1, 0)
0577 | 				local v194
0578 | 				if v180 < 5 then
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderDuoController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=22388
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
...
0347 | 		end
0348 | 		local function v_u_102() -- name: openRoster
0349 | 			-- upvalues: (ref) v_u_83, (ref) v_u_74, (ref) v_u_75, (ref) v_u_86, (copy) v_u_69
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
0360 | 					["Title"] = "",
0361 | 					["Detail"] = nil,
0362 | 					["Icon"] = nil,
0363 | 					["Detail"] = v103.userId == v_u_73.leaderId and "Ketua grup" or "Driver",
0364 | 					["Icon"] = v103.userId == v_u_73.leaderId and "trophy" or "scooter"
0365 | 				}).Body.CardTitle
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
0383 | 		v_u_79 = function()
0384 | 			-- upvalues: (copy) v_u_101, (ref) v_u_7, (ref) v_u_81, (ref) v_u_73, (copy) v_u_70, (ref) v_u_72, (ref) v_u_65, (ref) v_u_74, (ref) v_u_75, (ref) v_u_85, (copy) v_u_69, (copy) p_u_66, (ref) v_u_5, (ref) v_u_83, (copy) v_u_106, (ref) v_u_71, (ref) v_u_79, (copy) v_u_102
...
0405 | 				v112 = v107 == "ended" and {} or v_u_73
0406 | 			end
0407 | 			v_u_65(v_u_81, v112)
0408 | 			if v_u_74 then
0409 | 				v_u_7.Banner(v_u_81, v_u_74, "info")
0410 | 				if v_u_75 then
0411 | 					local v113 = v_u_7.Note(v_u_81, "")
0412 | 					v113:SetAttribute("NoLang", true)
0413 | 					v113.Text = v_u_75
0414 | 				end
0415 | 			end
0416 | 			if v_u_72 then
0417 | 				local v_u_114 = v_u_72
0418 | 				v_u_7.Banner(v_u_81, "Undangan Order Bareng", "users", "green")
0419 | 				local v115 = v_u_7.Note(v_u_81, "")
0420 | 				v115:SetAttribute("NoLang", true)
0421 | 				v115.Text = v_u_114.displayName or (v_u_114.name or "")
0422 | 				local v117 = {
0423 | 					["Text"] = "Terima undangan",
0424 | 					["OnClick"] = nil,
0425 | 					["OnClick"] = function() -- name: OnClick
0426 | 						-- upvalues: (copy) v_u_114, (ref) v_u_85, (ref) v_u_69
0427 | 						local v116 = v_u_114.userId
0428 | 						if os.clock() - v_u_85 >= 0.4 then
0429 | 							v_u_85 = os.clock()
0430 | 							v_u_69:FireServer("Accept", v116)
0431 | 						end
0432 | 					end
0433 | 				}
0434 | 				v_u_7.Button(v_u_81, v117)
0435 | 				local v119 = {
0436 | 					["Text"] = "Tolak undangan",
0437 | 					["Quiet"] = true,
0438 | 					["OnClick"] = nil,
0439 | 					["OnClick"] = function() -- name: OnClick
0440 | 						-- upvalues: (copy) v_u_114, (ref) v_u_85, (ref) v_u_69
0441 | 						local v118 = v_u_114.userId
0442 | 						if os.clock() - v_u_85 >= 0.4 then
0443 | 							v_u_85 = os.clock()
0444 | 							v_u_69:FireServer("Decline", v118)
0445 | 						end
0446 | 					end
0447 | 				}
0448 | 				v_u_7.Button(v_u_81, v119)
0449 | 				return
0450 | 			elseif v107 == "waiting" or (v107 == "ready" or v107 == "active") then
0451 | 				local v120 = v107 == "waiting" and "Menunggu teman menerima undangan." or (v107 == "ready" and "Buka app Rojek dan terima order kalian." or "Bonus cair setelah semua pengantaran selesai.")
...
0465 | 					["Text"] = "Keluar dari Order Bareng",
0466 | 					["Quiet"] = true,
0467 | 					["OnClick"] = nil,
0468 | 					["OnClick"] = function() -- name: OnClick
0469 | 						-- upvalues: (ref) v_u_85, (ref) v_u_69
0470 | 						if os.clock() - v_u_85 >= 0.4 then
0471 | 							v_u_85 = os.clock()
0472 | 							v_u_69:FireServer("Leave", nil)
0473 | 						end
0474 | 					end
0475 | 				}
0476 | 				v_u_7.Button(v_u_81, v122)
0477 | 				return
0478 | 			else
0479 | 				if v107 == "completed" then
0480 | 					v_u_7.Card(v_u_81, {
0481 | 						["Title"] = "Order Bareng selesai!",
0482 | 						["Right"] = nil,
0483 | 						["Icon"] = "check",
0484 | 						["Highlight"] = true,
0485 | 						["Right"] = "+" .. v_u_5.FormatRp(v_u_73.bonus or 0)
0486 | 					})
...
0488 | 						local v123 = {
0489 | 							["Text"] = "Ajak grup main lagi",
0490 | 							["OnClick"] = nil,
0491 | 							["OnClick"] = function() -- name: OnClick
0492 | 								-- upvalues: (ref) v_u_85, (ref) v_u_69
0493 | 								if os.clock() - v_u_85 >= 0.4 then
0494 | 									v_u_85 = os.clock()
0495 | 									v_u_69:FireServer("Replay", nil)
0496 | 								end
0497 | 							end
0498 | 						}
0499 | 						v_u_7.Button(v_u_81, v123)
0500 | 					end
0501 | 				end
0502 | 				if v108 and not v_u_83 then
...
0509 | 							["Enabled"] = nil,
0510 | 							["OnClick"] = nil,
0511 | 							["Enabled"] = v124 >= 2,
0512 | 							["OnClick"] = function() -- name: OnClick
0513 | 								-- upvalues: (ref) v_u_85, (ref) v_u_69
0514 | 								if os.clock() - v_u_85 >= 0.4 then
0515 | 									v_u_85 = os.clock()
0516 | 									v_u_69:FireServer("Start", nil)
0517 | 								end
0518 | 							end
0519 | 						})
0520 | 					end
0521 | 					if (v_u_73.pending or 0) > 0 then
0522 | 						v_u_7.Note(v_u_81, string.format("%d undangan menunggu jawaban", v_u_73.pending))
0523 | 					end
...
0542 | 								["Chevron"] = true,
0543 | 								["OnClick"] = nil,
0544 | 								["OnClick"] = function() -- name: OnClick
0545 | 									-- upvalues: (copy) v_u_127, (ref) v_u_85, (ref) v_u_69
0546 | 									local v128 = v_u_127.userId
0547 | 									if os.clock() - v_u_85 >= 0.4 then
0548 | 										v_u_85 = os.clock()
0549 | 										v_u_69:FireServer("Invite", v128)
0550 | 									end
0551 | 								end
0552 | 							}
0553 | 							local v130 = v_u_7.Card(v_u_81, v129).Body.CardTitle
0554 | 							v130:SetAttribute("NoLang", true)
0555 | 							v130.Text = (v_u_127.displayName or v_u_127.name) .. "  @" .. v_u_127.name
0556 | 						end
0557 | 						if v126 == 0 then
0558 | 							v_u_7.Note(v_u_81, v108 and "Tidak ada teman lain yang bisa diundang." or "Belum ada teman di server ini.")
0559 | 						end
0560 | 					else
0561 | 						v_u_7.Note(v_u_81, "Memuat teman\226\128\166")
...
0568 | 							-- upvalues: (ref) v_u_83, (ref) v_u_79
0569 | 							v_u_83 = false
0570 | 							v_u_79()
0571 | 						end
0572 | 					}
0573 | 					v_u_7.Button(v_u_81, v131)
0574 | 				else
0575 | 					if not v108 and v107 ~= "completed" then
0576 | 						v_u_7.Note(v_u_81, "Ajak sampai 4 teman. Bonus bertambah 10% per driver dan cair kalau semua order selesai.")
0577 | 					end
0578 | 					local v132 = {
0579 | 						["Title"] = "Ajak teman di server",
0580 | 						["Detail"] = "Kirim undangan lewat HP.",
0581 | 						["Icon"] = "users",
0582 | 						["Chevron"] = true,
...
0591 | 						["Icon"] = "send",
0592 | 						["Chevron"] = true,
0593 | 						["OnClick"] = nil,
0594 | 						["OnClick"] = function() -- name: OnClick
0595 | 							-- upvalues: (ref) v_u_85, (ref) v_u_69
0596 | 							if os.clock() - v_u_85 >= 0.4 then
0597 | 								v_u_85 = os.clock()
0598 | 								v_u_69:FireServer("Roblox", nil)
0599 | 							end
0600 | 						end
0601 | 					}
0602 | 					v_u_7.Card(v_u_81, v133)
0603 | 					local v134 = {
0604 | 						["Title"] = "Bagikan tautan",
0605 | 						["Detail"] = "Kirim link lewat aplikasi lain.",
0606 | 						["Icon"] = "arrow-right",
0607 | 						["Chevron"] = true,
0608 | 						["OnClick"] = nil,
0609 | 						["OnClick"] = function() -- name: OnClick
0610 | 							-- upvalues: (ref) v_u_85, (ref) v_u_69
0611 | 							if os.clock() - v_u_85 >= 0.4 then
0612 | 								v_u_85 = os.clock()
0613 | 								v_u_69:FireServer("Share", nil)
0614 | 							end
0615 | 						end
0616 | 					}
0617 | 					v_u_7.Card(v_u_81, v134)
0618 | 					if v108 then
0619 | 						v_u_106()
0620 | 					end
0621 | 				end
0622 | 			end
0623 | 		end
0624 | 		local function v_u_135() -- name: refreshRoster
0625 | 			-- upvalues: (ref) v_u_83, (copy) p_u_66, (copy) v_u_69
0626 | 			if v_u_83 and (p_u_66.ActiveApp == "OrderBareng" and p_u_66.IsOpen) then
0627 | 				v_u_69:FireServer("List")
0628 | 			end
0629 | 		end
0630 | 		v_u_1.PlayerAdded:Connect(v_u_135)
0631 | 		v_u_1.PlayerRemoving:Connect(function()
0632 | 			-- upvalues: (copy) v_u_135
0633 | 			task.defer(v_u_135)
0634 | 		end)
0635 | 		v_u_69.OnClientEvent:Connect(function(p136, p_u_137)
0636 | 			-- upvalues: (ref) v_u_71, (ref) v_u_72, (ref) v_u_74, (ref) v_u_75, (copy) p_u_66, (copy) p_u_68, (ref) v_u_6, (ref) v_u_3, (ref) v_u_1, (ref) v_u_84, (ref) v_u_14, (ref) v_u_73, (ref) v_u_83, (copy) v_u_70, (ref) v_u_79, (copy) v_u_101
0637 | 			if type(p_u_137) == "table" then
0638 | 				if p136 == "List" then
0639 | 					v_u_71 = p_u_137
0640 | 				elseif p136 == "Invite" then
0641 | 					v_u_72 = p_u_137
0642 | 					v_u_74 = nil
...
0714 | 					v_u_101()
0715 | 				end
0716 | 			else
0717 | 				return
0718 | 			end
0719 | 		end)
0720 | 		v_u_79()
0721 | 		v_u_69:FireServer("Sync")
0722 | 	else
0723 | 		warn("[Order Bareng] RemoteEvent unavailable")
0724 | 	end
0725 | end
0726 | return v9
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderStatusController
SOURCE_MODE=FULL | DecompiledLength=5723
----- BEGIN FULL SOURCE -----
0001 | local v1 = game:GetService("ReplicatedStorage")
0002 | local v_u_2 = game:GetService("RunService")
0003 | local v_u_3 = game:GetService("Workspace")
0004 | local v_u_4 = require(v1.Rojek.Shared.OrderStates)
0005 | local v_u_5 = require(script.Parent:WaitForChild("UITheme"))
0006 | local v_u_6 = require(script.Parent:WaitForChild("NavigationController"))
0007 | local v_u_7 = v_u_5.Color
0008 | local v_u_8 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
0009 | local v_u_9 = Color3.fromRGB(239, 68, 68)
0010 | local v_u_10 = {
0011 | 	["Mabuk"] = true,
0012 | 	["Ujian"] = true,
0013 | 	["Ngobrol"] = true,
0014 | 	["Nenek"] = true
0015 | }
0016 | return {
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
0047 | 				["Name"] = nil,
0048 | 				["Size"] = nil,
0049 | 				["AutomaticSize"] = nil,
0050 | 				["Font"] = nil,
0051 | 				["TextSize"] = 14,
0052 | 				["TextTruncate"] = nil,
0053 | 				["Text"] = "",
0054 | 				["ZIndex"] = 45,
0055 | 				["Name"] = p17,
0056 | 				["Size"] = UDim2.new(0, 0, 1, 0),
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
0067 | 		local v_u_23 = Instance.new("Frame")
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
0092 | 				v28 = v27
0093 | 			end
0094 | 			local v29
0095 | 			if v26 == nil or v26.DeadlineAt == nil then
0096 | 				v29 = false
0097 | 			else
0098 | 				v29 = p_u_12.JobState == v_u_4.JobState.ToDropoff
0099 | 			end
0100 | 			local v30 = not v29
0101 | 			if v30 then
0102 | 				v30 = v28 ~= nil
0103 | 			end
0104 | 			local v31 = v29 or v30
0105 | 			if v29 then
0106 | 				v_u_21.Visible = true
0107 | 				v_u_23.Visible = true
0108 | 				local v32 = v26.DeadlineAt - v_u_3:GetServerTimeNow()
0109 | 				local v33 = math.abs(v32)
0110 | 				local v34 = math.ceil(v33)
0111 | 				v_u_21.Text = string.format("%s%d:%02d", v32 < 0 and "-" or "", v34 // 60, v34 % 60)
0112 | 				local v35 = v_u_21
0113 | 				local v36
0114 | 				if v32 < 15 then
0115 | 					v36 = v_u_9
0116 | 				else
0117 | 					v36 = v_u_7.Text
0118 | 				end
0119 | 				v35.TextColor3 = v36
0120 | 				local v37 = v26.Condition or 100
0121 | 				v_u_24.Size = UDim2.new(v37 / 100, 0, 1, 0)
0122 | 				local v38 = v_u_24
0123 | 				local v39
0124 | 				if v37 < 60 then
0125 | 					v39 = v_u_9
0126 | 				else
0127 | 					v39 = v_u_7.Accent
0128 | 				end
0129 | 				v38.BackgroundColor3 = v39
0130 | 				v_u_22.Text = v26.TraitLabel or ""
0131 | 				v_u_22.Visible = v26.TraitLabel ~= nil
0132 | 			elseif v30 then
0133 | 				local v40 = v_u_3:GetServerTimeNow()
0134 | 				if v27.ActionEnds == nil then
0135 | 					if v27.Phase == "ToDropoff" and (v27.StartedAt and v28.Limit) then
0136 | 						local v41 = v28.Limit - (v40 - v27.StartedAt)
0137 | 						local v42 = math.abs(v41)
0138 | 						local v43 = math.ceil(v42)
0139 | 						v_u_21.Visible = true
0140 | 						v_u_21.Text = string.format("%s%d:%02d", v41 < 0 and "-" or "", v43 // 60, v43 % 60)
0141 | 						local v44 = v_u_21
0142 | 						local v45
0143 | 						if v41 < 15 then
0144 | 							v45 = v_u_9
0145 | 						else
0146 | 							v45 = v_u_7.Text
0147 | 						end
0148 | 						v44.TextColor3 = v45
0149 | 					else
0150 | 						v_u_21.Visible = false
0151 | 					end
0152 | 				else
0153 | 					v_u_21.Visible = true
0154 | 					local v46 = v_u_21
0155 | 					local v47 = string.format
0156 | 					local v48 = v27.ActionEnds - v40
0157 | 					v46.Text = v47("Proses %.0f dtk", (math.max(0, v48)))
0158 | 					v_u_21.TextColor3 = v_u_7.Accent
0159 | 				end
0160 | 				if v27.Phase == "ToDropoff" then
0161 | 					local v49 = v27.Condition or 100
0162 | 					v_u_23.Visible = true
0163 | 					local v50 = v_u_24
0164 | 					local v51 = UDim2.new
0165 | 					local v52 = v49 / 100
0166 | 					v50.Size = v51(math.clamp(v52, 0, 1), 0, 1, 0)
0167 | 					local v53 = v_u_24
0168 | 					local v54
0169 | 					if v49 < 60 then
0170 | 						v54 = v_u_9
0171 | 					else
0172 | 						v54 = v_u_7.Accent
0173 | 					end
0174 | 					v53.BackgroundColor3 = v54
0175 | 				else
0176 | 					v_u_23.Visible = false
0177 | 				end
0178 | 				local v55 = v_u_22
0179 | 				local v56 = string.format
0180 | 				local v57 = v28.CargoName or ""
0181 | 				local v58 = tostring(v57)
0182 | 				local v59 = v28.Kg
0183 | 				v55.Text = v56("%s, %d kg", v58, tonumber(v59) or 0)
0184 | 				v_u_22.Visible = true
0185 | 			end
0186 | 			if v31 ~= v_u_25 then
0187 | 				v_u_25 = v31
0188 | 				v_u_14.Visible = v31
0189 | 			end
0190 | 		end)
0191 | 	end
0192 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderWaitController
SOURCE_MODE=FULL | DecompiledLength=7458
----- BEGIN FULL SOURCE -----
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
0018 | 		v_u_10.ZIndex = 45
0019 | 		v_u_10.Parent = p8
0020 | 		v_u_6.Glass(v_u_10, 20)
0021 | 		local v_u_11 = Instance.new("Frame")
0022 | 		v_u_11.Name = "ProgressRing"
0023 | 		v_u_11.Size = UDim2.new(0, 24, 0, 24)
0024 | 		v_u_11.Position = UDim2.new(0, 13, 0.5, 0)
0025 | 		v_u_11.AnchorPoint = Vector2.new(0, 0.5)
0026 | 		v_u_11.BackgroundTransparency = 1
0027 | 		v_u_11.ZIndex = 46
0028 | 		v_u_11.Parent = v_u_10
0029 | 		local function v_u_18(p12, p13, p14, p15) -- name: makeRing
0030 | 			-- upvalues: (ref) v_u_6
0031 | 			local v16 = Instance.new("Frame")
0032 | 			v16.Size = UDim2.new(0, 18, 0, 18)
0033 | 			v16.Position = UDim2.new(0, p13, 0, 3)
0034 | 			v16.BackgroundTransparency = 1
0035 | 			v16.ZIndex = 47
0036 | 			v16.Parent = p12
0037 | 			v_u_6.Corner(v16)
0038 | 			local v17 = Instance.new("UIStroke")
0039 | 			v17.Thickness = 3
0040 | 			v17.Color = p14
0041 | 			v17.Transparency = p15
0042 | 			v17.Parent = v16
0043 | 			return v17
0044 | 		end
0045 | 		v_u_18(v_u_11, 3, Color3.new(1, 1, 1), 0.82)
0046 | 		local function v23(p19) -- name: makeHalf
0047 | 			-- upvalues: (copy) v_u_11, (copy) v_u_18, (ref) v_u_6
0048 | 			local v20 = Instance.new("Frame")
0049 | 			v20.Size = UDim2.new(0, 12, 0, 24)
0050 | 			v20.Position = UDim2.new(0, p19 and 12 or 0, 0, 0)
0051 | 			v20.BackgroundTransparency = 1
0052 | 			v20.ClipsDescendants = true
0053 | 			v20.ZIndex = 47
0054 | 			v20.Parent = v_u_11
0055 | 			local v21 = v_u_18(v20, p19 and -9 or 3, v_u_6.Color.Accent, 0)
0056 | 			local v22 = Instance.new("UIGradient")
0057 | 			v22.Transparency = NumberSequence.new({
0058 | 				NumberSequenceKeypoint.new(0, 1),
0059 | 				NumberSequenceKeypoint.new(0.499, 1),
0060 | 				NumberSequenceKeypoint.new(0.5, 0),
0061 | 				NumberSequenceKeypoint.new(1, 0)
0062 | 			})
0063 | 			v22.Parent = v21
0064 | 			return v20, v22
0065 | 		end
0066 | 		local _, v_u_24 = v23(true)
0067 | 		local v_u_25, v_u_26 = v23(false)
0068 | 		local v_u_27 = Instance.new("Frame")
0069 | 		v_u_27.Name = "Spinner"
0070 | 		v_u_27.Size = UDim2.new(0, 18, 0, 18)
0071 | 		v_u_27.Position = UDim2.new(0, 16, 0.5, 0)
0072 | 		v_u_27.AnchorPoint = Vector2.new(0, 0.5)
0073 | 		v_u_27.BackgroundTransparency = 1
0074 | 		v_u_27.ZIndex = 46
0075 | 		v_u_27.Parent = v_u_10
0076 | 		v_u_6.Corner(v_u_27)
0077 | 		local v28 = Instance.new("UIStroke")
0078 | 		v28.Thickness = 3
0079 | 		v28.Color = v_u_6.Color.Accent
0080 | 		v28.Parent = v_u_27
0081 | 		local v_u_29 = Instance.new("UIGradient")
0082 | 		v_u_29.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.15), NumberSequenceKeypoint.new(1, 1) })
0083 | 		v_u_29.Parent = v28
0084 | 		local v_u_30 = v_u_6.Label(v_u_10, {
0085 | 			["Name"] = "WaitLabel",
0086 | 			["Size"] = nil,
0087 | 			["Position"] = nil,
0088 | 			["Font"] = nil,
0089 | 			["TextSize"] = 15,
0090 | 			["Text"] = "",
0091 | 			["ZIndex"] = 46,
0092 | 			["Size"] = UDim2.new(1, -56, 1, 0),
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
0103 | 		v_u_31.Visible = false
0104 | 		v_u_31.ZIndex = 45
0105 | 		v_u_31.Parent = p8
0106 | 		v_u_6.Glass(v_u_31, 16);
0107 | 		(v_u_31:FindFirstChildOfClass("UIStroke") or v_u_6.Outline(v_u_31, 0.4)).Color = Color3.fromRGB(245, 196, 81)
0108 | 		v_u_6.Interact(v_u_31, 1.03, 0.96)
0109 | 		v_u_6.Label(v_u_31, {
0110 | 			["Name"] = "HintLabel",
0111 | 			["Size"] = nil,
0112 | 			["Position"] = nil,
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
0123 | 			["TextXAlignment"] = Enum.TextXAlignment.Center
0124 | 		})
0125 | 		local v_u_32 = nil
0126 | 		local v_u_33 = 0
0127 | 		local v_u_34 = false
0128 | 		v_u_31.Activated:Connect(function()
0129 | 			-- upvalues: (ref) v_u_34, (ref) v_u_1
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
0144 | 					v_u_34 = false
0145 | 				end)
0146 | 			end
0147 | 		end)
0148 | 		local function v_u_41(p36) -- name: hintWanted
0149 | 			-- upvalues: (ref) v_u_4, (ref) v_u_3, (ref) v_u_32, (ref) v_u_33
0150 | 			if not (p36 and (p36.PrepFinishesAt and p36.PrepStartedAt)) then
0151 | 				return false
0152 | 			end
0153 | 			if v_u_4.LocalPlayer:GetAttribute("RadarKilat") == true then
0154 | 				return false
0155 | 			end
0156 | 			local v37 = v_u_3:GetServerTimeNow()
0157 | 			local v38 = p36.PrepFinishesAt - p36.PrepStartedAt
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
0168 | 			end
0169 | 			v_u_32 = v40
0170 | 			v_u_33 = v_u_33 + 1
0171 | 			return true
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
0183 | 				else
0184 | 					local v47 = (v46 - v44.PrepStartedAt) / (v44.PrepFinishesAt - v44.PrepStartedAt)
0185 | 					v45 = math.clamp(v47, 0, 1)
0186 | 				end
0187 | 			else
0188 | 				v45 = nil
0189 | 			end
0190 | 			local v48 = nil
0191 | 			if v45 then
0192 | 				local v49 = v45 * 360
0193 | 				v_u_25.Visible = v49 > 180
0194 | 				v_u_24.Rotation = v49 > 180 and 0 or v49 + 180
0195 | 				v_u_26.Rotation = v49 + 180
0196 | 				v48 = "Menunggu pesanan siap"
0197 | 			else
0198 | 				local v50 = p_u_9.JobState
0199 | 				local v51
0200 | 				if v44 == nil or (v50 ~= v_u_5.JobState.AtDropoff or v44.ServiceType == "Rojek") then
0201 | 					v51 = false
0202 | 				else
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
0213 | 			end
0214 | 			v_u_27.Visible = v45 == nil
0215 | 			v_u_11.Visible = v45 ~= nil
0216 | 			local v52 = v48 ~= nil
0217 | 			if v52 ~= v_u_42 then
0218 | 				v_u_42 = v52
0219 | 				if v52 then
0220 | 					v_u_10.Visible = true
0221 | 				end
0222 | 				v_u_6.Tween(v_u_10, v_u_7, {
0223 | 					["GroupTransparency"] = v52 and 0 or 1
0224 | 				}).Completed:Connect(function()
0225 | 					-- upvalues: (ref) v_u_42, (ref) v_u_10
0226 | 					if not v_u_42 then
0227 | 						v_u_10.Visible = false
0228 | 					end
0229 | 				end)
0230 | 			end
0231 | 		end)
0232 | 	end
0233 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.PanelsController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=44853
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
0021 | 	["HudController"] = nil,
0022 | 	["OnStateReceived"] = nil,
0023 | 	["ActivePanelId"] = nil,
0024 | 	["CurrentSnapshot"] = nil,
0025 | 	["SelectedPreviewColorId"] = "Hijau",
0026 | 	["PendingConfirmMotorId"] = nil,
0027 | 	["ActionBusy"] = false,
0028 | 	["UI"] = {}
0029 | }
0030 | local function v_u_21(p_u_14, p_u_15) -- name: invokeServerAction
0031 | 	-- upvalues: (copy) v_u_13, (copy) v_u_11
0032 | 	if not v_u_13.ActionBusy then
0033 | 		v_u_13.ActionBusy = true
0034 | 		task.spawn(function()
0035 | 			-- upvalues: (ref) v_u_11, (copy) p_u_14, (copy) p_u_15, (ref) v_u_13
0036 | 			local function v16()
0037 | 				-- upvalues: (ref) v_u_11, (ref) p_u_14, (ref) p_u_15
0038 | 				return v_u_11:InvokeServer(p_u_14, p_u_15 or {})
0039 | 			end
0040 | 			local v17, v18 = pcall(v16)
0041 | 			v_u_13.ActionBusy = false
0042 | 			if v17 and type(v18) == "table" then
0043 | 				if v18.State and v_u_13.OnStateReceived then
0044 | 					v_u_13.OnStateReceived(v18.State)
0045 | 				end
...
0054 | end
0055 | function v_u_13.Report(p_u_22, p_u_23) -- name: Report
0056 | 	-- upvalues: (copy) v_u_11
0057 | 	task.spawn(function()
0058 | 		-- upvalues: (ref) v_u_11, (copy) p_u_22, (copy) p_u_23
0059 | 		local function v24()
0060 | 			-- upvalues: (ref) v_u_11, (ref) p_u_22, (ref) p_u_23
0061 | 			v_u_11:InvokeServer("Analytics", {
0062 | 				["Event"] = p_u_22,
0063 | 				["Info"] = p_u_23
0064 | 			})
0065 | 		end
0066 | 		pcall(v24)
0067 | 	end)
0068 | end
...
0072 | 	local v26 = v_u_13.HudController
0073 | 	if v25 and v26 then
0074 | 		local v27, v28, _, v29, v30 = v26.GetMapNavigation()
0075 | 		v25:SetMarkers(v27, v28, nil)
0076 | 		v25:SetRoute(v29, v30)
0077 | 		local v31, v32, v33, v34 = v26.GetServiceNavigation()
0078 | 		v25:SetServiceMarker(v31, v32, v34)
0079 | 		v25:SetServiceRoute(v33, v34 or v_u_9.Color.Dropoff)
0080 | 		local v35 = game:GetService("Players").LocalPlayer.Character
0081 | 		if v35 then
0082 | 			local v36 = v35:GetPivot().Position
0083 | 			v25:TrimRoute(v36)
0084 | 			v25:TrimServiceRoute(v36)
0085 | 		end
0086 | 	end
...
0229 | 					v_u_13.MapView.Focus()
0230 | 				end
0231 | 				v_u_37()
0232 | 			end
0233 | 			v_u_13.RefreshActivePanel()
0234 | 			if not v63 then
0235 | 				for _, v_u_77 in ipairs(v60:GetDescendants()) do
0236 | 					if not v_u_77:IsA("UIListLayout") or (v_u_77.FillDirection ~= Enum.FillDirection.Vertical or (not v_u_77.Parent:IsA("ScrollingFrame") or v_u_77:GetAttribute("Settling"))) then
0237 | 						continue
0238 | 					end
0239 | 					local v_u_78 = v_u_77.Padding
0240 | 					v_u_77:SetAttribute("Settling", true)
0241 | 					v_u_77.Padding = UDim.new(v_u_78.Scale, v_u_78.Offset + 16)
0242 | 					v_u_9.Tween(v_u_77, v_u_9.Motion.Smooth, {
0243 | 						["Padding"] = v_u_78
0244 | 					}).Completed:Once(function()
0245 | 						-- upvalues: (copy) v_u_77, (copy) v_u_78
0246 | 						v_u_77.Padding = v_u_78
0247 | 						v_u_77:SetAttribute("Settling", nil)
0248 | 					end)
0249 | 				end
0250 | 				for _, v79 in ipairs(v60:GetDescendants()) do
0251 | 					if v79.Name ~= "Fill" or (not v79:IsA("Frame") or (v79.Parent.Name ~= "Bar" or v79.Size.X.Scale <= 0)) then
0252 | 						continue
0253 | 					end
0254 | 					local v80 = v79.Size
...
0331 | 			v_u_93.Position = UDim2.new(1, 20, 0, -6)
0332 | 			v_u_93.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
0333 | 			v_u_93.Font = v_u_9.Font.Bold
0334 | 			v_u_93.TextSize = 12
0335 | 			v_u_93.TextColor3 = Color3.new(1, 1, 1)
0336 | 			v_u_93.Text = "!"
0337 | 			v_u_93.ZIndex = 86
0338 | 			v_u_93:SetAttribute("NoLang", true)
0339 | 			v_u_93.Parent = v89
0340 | 			v_u_9.Corner(v_u_93, 8)
0341 | 			local v_u_94 = "TabDot_" .. v_u_87.Id
0342 | 			local function v95() -- name: refreshDot
0343 | 				-- upvalues: (copy) v_u_93, (ref) v_u_2, (copy) v_u_94
0344 | 				v_u_93.Visible = v_u_2.LocalPlayer:GetAttribute(v_u_94) == true
0345 | 			end
0346 | 			v_u_93.Visible = v_u_2.LocalPlayer:GetAttribute(v_u_94) == true
0347 | 			v_u_2.LocalPlayer:GetAttributeChangedSignal(v_u_94):Connect(v95)
0348 | 		end
0349 | 	end
0350 | end
0351 | function v_u_13.ApplySnapshot(p96) -- name: ApplySnapshot
0352 | 	-- upvalues: (copy) v_u_13, (copy) v_u_37
0353 | 	if type(p96) == "table" then
0354 | 		v_u_13.CurrentSnapshot = p96
...
0646 | 				if not v_u_13.ActionBusy then
0647 | 					v_u_13.ActionBusy = true
0648 | 					local v_u_164 = "NavigateFacility"
0649 | 					task.spawn(function()
0650 | 						-- upvalues: (ref) v_u_11, (copy) v_u_164, (copy) v_u_163, (ref) v_u_13
0651 | 						local function v165()
0652 | 							-- upvalues: (ref) v_u_11, (ref) v_u_164, (ref) v_u_163
0653 | 							return v_u_11:InvokeServer(v_u_164, v_u_163 or {})
0654 | 						end
0655 | 						local v166, v167 = pcall(v165)
0656 | 						v_u_13.ActionBusy = false
0657 | 						if v166 and type(v167) == "table" then
0658 | 							if v167.State and v_u_13.OnStateReceived then
0659 | 								v_u_13.OnStateReceived(v167.State)
0660 | 							end
...
1057 | 				if not v_u_13.ActionBusy then
1058 | 					v_u_13.ActionBusy = true
1059 | 					local v_u_261 = "NavigateFacility"
1060 | 					task.spawn(function()
1061 | 						-- upvalues: (ref) v_u_11, (copy) v_u_261, (copy) v_u_260, (ref) v_u_13
1062 | 						local function v262()
1063 | 							-- upvalues: (ref) v_u_11, (ref) v_u_261, (ref) v_u_260
1064 | 							return v_u_11:InvokeServer(v_u_261, v_u_260 or {})
1065 | 						end
1066 | 						local v263, v264 = pcall(v262)
1067 | 						v_u_13.ActionBusy = false
1068 | 						if v263 and type(v264) == "table" then
1069 | 							if v264.State and v_u_13.OnStateReceived then
1070 | 								v_u_13.OnStateReceived(v264.State)
1071 | 							end
...
1104 | 		if not v_u_13.ActionBusy then
1105 | 			v_u_13.ActionBusy = true
1106 | 			local v_u_270 = "NavigateFacility"
1107 | 			task.spawn(function()
1108 | 				-- upvalues: (ref) v_u_11, (copy) v_u_270, (copy) v_u_269, (ref) v_u_13
1109 | 				local function v271()
1110 | 					-- upvalues: (ref) v_u_11, (ref) v_u_270, (ref) v_u_269
1111 | 					return v_u_11:InvokeServer(v_u_270, v_u_269 or {})
1112 | 				end
1113 | 				local v272, v273 = pcall(v271)
1114 | 				v_u_13.ActionBusy = false
1115 | 				if v272 and type(v273) == "table" then
1116 | 					if v273.State and v_u_13.OnStateReceived then
1117 | 						v_u_13.OnStateReceived(v273.State)
1118 | 					end
...
1229 | 			["Key"] = "LowGraphics",
1230 | 			["Label"] = "Kualitas Grafis",
1231 | 			["Default"] = false,
1232 | 			["OnText"] = "LOW",
1233 | 			["OffText"] = "HIGH"
1234 | 		},
1235 | 		{
1236 | 			["Key"] = "MotorSteerSlider",
1237 | 			["Label"] = "Setir Motor (HP)",
1238 | 			["Default"] = false,
1239 | 			["OnText"] = "SLIDER",
1240 | 			["OffText"] = "TOMBOL \226\128\185 \226\128\186"
1241 | 		}
1242 | 	}
1243 | 	local v309 = {}
...
1314 | 				if not v_u_13.ActionBusy then
1315 | 					v_u_13.ActionBusy = true
1316 | 					local v_u_326 = "UpdateSettings"
1317 | 					task.spawn(function()
1318 | 						-- upvalues: (ref) v_u_11, (copy) v_u_326, (copy) v_u_325, (ref) v_u_13
1319 | 						local function v327()
1320 | 							-- upvalues: (ref) v_u_11, (ref) v_u_326, (ref) v_u_325
1321 | 							return v_u_11:InvokeServer(v_u_326, v_u_325 or {})
1322 | 						end
1323 | 						local v328, v329 = pcall(v327)
1324 | 						v_u_13.ActionBusy = false
1325 | 						if v328 and type(v329) == "table" then
1326 | 							if v329.State and v_u_13.OnStateReceived then
1327 | 								v_u_13.OnStateReceived(v329.State)
1328 | 							end
...
1410 | 		if not v_u_13.ActionBusy then
1411 | 			v_u_13.ActionBusy = true
1412 | 			local v_u_344 = "UpdateSettings"
1413 | 			task.spawn(function()
1414 | 				-- upvalues: (ref) v_u_11, (copy) v_u_344, (copy) v_u_343, (ref) v_u_13
1415 | 				local function v345()
1416 | 					-- upvalues: (ref) v_u_11, (ref) v_u_344, (ref) v_u_343
1417 | 					return v_u_11:InvokeServer(v_u_344, v_u_343 or {})
1418 | 				end
1419 | 				local v346, v347 = pcall(v345)
1420 | 				v_u_13.ActionBusy = false
1421 | 				if v346 and type(v347) == "table" then
1422 | 					if v347.State and v_u_13.OnStateReceived then
1423 | 						v_u_13.OnStateReceived(v347.State)
1424 | 					end
----- END RELEVANT SOURCE EXCERPTS -----

[OTHER MODULES WITH ORDER/DRIVE CALL SITES]

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AdminPanel
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=172088
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0008 | local v_u_8 = v_u_6.Font
0009 | local v_u_9 = v_u_5.Text
0010 | local v_u_10 = v4.FormatRp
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
0028 | 	} or v21
0029 | end
...
0275 | 			local v87
0276 | 			if v_u_85.UserId == v_u_54 then
0277 | 				v87 = v_u_7.Accent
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
0289 | 			local v89 = Instance.new("ImageLabel")
0290 | 			v89.Size = UDim2.fromOffset(40, 40)
...
0545 | 				["TextColor3"] = v_u_7.TextMuted
0546 | 			}
0547 | 			local v143 = string.format
0548 | 			local v144 = v97.Motors or 1
0549 | 			local v145 = v97.ActiveMotor
0550 | 			local v146 = tostring(v145)
0551 | 			local v147 = v97.Damage or 0
0552 | 			local v148 = v97.Availability
0553 | 			local v149 = tostring(v148)
0554 | 			local v150 = v97.JobState
0555 | 			v142.Text = v143("%d motor (aktif %s, rusak %d/10)  \226\128\162  %s  \226\128\162  %s%s", v144, v146, v147, v149, tostring(v150), v97.Temporary and "  \226\128\162  sesi sementara (tidak disimpan)" or "")
0556 | 			v141(v136, v142)
0557 | 			local v151 = v_u_5.Block(v_u_68, "Money", 140)
0558 | 			v_u_44(v151, "Uang", 10)
0559 | 			local v_u_152 = v_u_32(v151, "Jumlah, mis. 100000", UDim2.new(0.4, -14, 0, 38), UDim2.fromOffset(14, 40), true)
0560 | 			local v161 = {
0561 | 				["Text"] = "+ Beri",
...
3446 | 	local function v_u_1078() -- name: renderCodes
3447 | 		-- upvalues: (ref) v_u_5, (copy) v_u_70, (ref) v_u_44, (ref) v_u_32, (ref) v_u_980, (ref) v_u_9, (ref) v_u_8, (ref) v_u_7, (ref) v_u_10, (copy) v_u_57, (ref) v_u_22, (ref) v_u_12, (ref) v_u_979, (ref) v_u_52, (ref) v_u_55, (copy) v_u_981, (ref) v_u_46, (ref) v_u_40
3448 | 		v_u_5.Clear(v_u_70)
3449 | 		local v986 = v_u_5.Block(v_u_70, "CreateCode", 146)
3450 | 		v_u_44(v986, "Buat kode baru (berlaku di semua server, tiap pemain 1x pakai)", 10)
3451 | 		local v_u_987 = v_u_32(v986, "Kode, mis. ROJEK2026", UDim2.new(0.3, -18, 0, 38), UDim2.fromOffset(14, 42))
3452 | 		v_u_987.Name = "CodeInput"
3453 | 		v_u_987:SetAttribute("NoLang", true)
3454 | 		local v_u_988 = v_u_32(v986, "Hadiah (Rp)", UDim2.new(0.25, -8, 0, 38), UDim2.new(0.3, 2, 0, 42), true)
3455 | 		v_u_988.Name = "RewardInput"
3456 | 		local v_u_989 = v_u_32(v986, "Hari (kosong = selamanya)", UDim2.new(0.25, -8, 0, 38), UDim2.new(0.55, 2, 0, 42), true)
3457 | 		v_u_989.Name = "DaysInput"
3458 | 		local v_u_990 = v_u_32(v986, "Kuota (kosong = \226\136\158)", UDim2.new(0.2, -16, 0, 38), UDim2.new(0.8, 2, 0, 42), true)
3459 | 		v_u_990.Name = "MaxUsesInput"
3460 | 		local v991 = v_u_980.Code
...
3475 | 			["Text"] = "",
3476 | 			["Size"] = UDim2.new(0.65, -14, 0, 38),
3477 | 			["Position"] = UDim2.fromOffset(14, 94),
3478 | 			["Font"] = v_u_8.Medium,
3479 | 			["TextColor3"] = v_u_7.TextMuted
3480 | 		})
3481 | 		v_u_995.TextWrapped = true
3482 | 		v_u_995:SetAttribute("NoLang", true)
3483 | 		local function v_u_1002() -- name: updatePreview
3484 | 			-- upvalues: (copy) v_u_988, (copy) v_u_989, (copy) v_u_990, (copy) v_u_987, (copy) v_u_995, (ref) v_u_10
3485 | 			local v996 = v_u_988.Text
3486 | 			local v997 = tonumber(v996)
3487 | 			local v998 = v_u_989.Text
3488 | 			local v999 = tonumber(v998)
3489 | 			local v1000 = v_u_990.Text
...
3609 | 						["TextSize"] = 18,
3610 | 						["Text"] = nil,
3611 | 						["Size"] = UDim2.new(0.6, -14, 0, 24),
3612 | 						["Position"] = UDim2.fromOffset(14, 8),
3613 | 						["Font"] = v_u_8.Bold,
3614 | 						["Text"] = v_u_1030.Code
3615 | 					})
3616 | 					v1032:SetAttribute("NoLang", true)
3617 | 					v1032.Text = v_u_1030.Code
3618 | 					local v1033 = v_u_981[v_u_1030.Status] or v_u_981.inactive
3619 | 					local v1034 = v_u_9(v1031, {
3620 | 						["Name"] = "Status",
3621 | 						["Size"] = nil,
3622 | 						["Position"] = nil,
3623 | 						["Font"] = nil,
...
3627 | 						["Size"] = UDim2.new(0.4, -14, 0, 24),
3628 | 						["Position"] = UDim2.new(0.6, 0, 0, 8),
3629 | 						["Font"] = v_u_8.Bold,
3630 | 						["TextColor3"] = v1033[2],
3631 | 						["Text"] = (v_u_1030.Status == "active" and "\226\156\147 VALID  \226\128\162  " or "\195\151 TIDAK VALID  \226\128\162  ") .. v1033[1]
3632 | 					})
3633 | 					v1034.TextXAlignment = Enum.TextXAlignment.Right
3634 | 					v1034:SetAttribute("NoLang", true)
3635 | 					v1034.Text = (v_u_1030.Status == "active" and "\226\156\147 VALID  \226\128\162  " or "\195\151 TIDAK VALID  \226\128\162  ") .. v1033[1]
3636 | 					local v1035
3637 | 					if v_u_1030.ExpiresAt then
3638 | 						if v1028 < v_u_1030.ExpiresAt then
3639 | 							local v1036 = "s/d "
3640 | 							local v1037 = v_u_1030.ExpiresAt
3641 | 							local v1038 = not v1037 and "" or os.date("%d/%m %H:%M", v1037)
...
3677 | 					local v1050 = string.format
3678 | 					local v1051 = v_u_10(v_u_1030.Reward)
3679 | 					local v1052 = v_u_1030.Uses
3680 | 					local v1053 = not v_u_1030.MaxUses and "" or " / " .. v_u_1030.MaxUses
3681 | 					local v1054 = v_u_1030.CreatedBy
3682 | 					v1049.Text = v1050("Hadiah %s  \226\128\162  dipakai %d%s pemain  \226\128\162  %s  \226\128\162  dibuat %s, %s", v1051, v1052, v1053, v1035, tostring(v1054), v_u_46(v_u_1030.CreatedAt))
3683 | 					local v1055 = v1048(v1031, v1049)
3684 | 					v1055:SetAttribute("NoLang", true)
3685 | 					v1055.Text = v1055.Text .. ""
3686 | 					v_u_40(v1031, v_u_1030.Active and "Nonaktifkan" or "Aktifkan", UDim2.fromOffset(130, 32), UDim2.fromOffset(14, 60), function()
3687 | 						-- upvalues: (copy) v_u_1030, (ref) v_u_57, (ref) v_u_7, (ref) v_u_22, (ref) v_u_12, (ref) v_u_979, (ref) v_u_980, (ref) v_u_52, (ref) v_u_55, (ref) v_u_70
3688 | 						local v_u_1056 = {
3689 | 							["Code"] = v_u_1030.Code,
3690 | 							["Active"] = not v_u_1030.Active
3691 | 						}
...
3846 | 		-- upvalues: (copy) v_u_49, (copy) v_u_61
3847 | 		if v_u_49.Visible then
3848 | 			task.spawn(v_u_61)
3849 | 		end
3850 | 	end)
3851 | 	local function v1085() -- name: open
3852 | 		-- upvalues: (ref) v_u_11, (copy) p_u_47
3853 | 		if v_u_11:GetAttribute("RojekAdmin") then
3854 | 			p_u_47.OpenPanel("Admin")
3855 | 		end
3856 | 	end
3857 | 	v_u_14.Open = v1085
3858 | 	local v_u_1086 = Instance.new("ScreenGui")
3859 | 	v_u_1086.Name = "AdminCheatGui"
3860 | 	v_u_1086.ResetOnSpawn = false
...
3883 | 	v_u_1089.Parent = v_u_1088
3884 | 	local v_u_1090 = false
3885 | 	local v_u_1091 = nil
3886 | 	local v_u_1092 = nil
3887 | 	local v_u_1093 = nil
3888 | 	local function v_u_1098() -- name: fitWindow
3889 | 		-- upvalues: (copy) v_u_1086, (ref) v_u_6, (copy) v_u_1089, (copy) v_u_1088, (ref) v_u_1090, (ref) v_u_1092, (ref) v_u_1093
3890 | 		local v1094 = v_u_1086:GetAttribute("TestSize") or v_u_1086.AbsoluteSize
3891 | 		if v1094.X > 0 then
3892 | 			local v1095 = v_u_6.ScreenScale(v1094)
3893 | 			local v1096 = math.max(v1095, 0.75)
3894 | 			v_u_1089.Scale = v1096
3895 | 			v_u_1088.Size = UDim2.fromScale(0.96 / v1096, 0.92 / v1096)
3896 | 			local v1097 = v_u_1090
3897 | 			v_u_1090 = v1094.X * 0.96 / v1096 < 1250
...
3900 | 			end
3901 | 			if v1097 ~= v_u_1090 and (v_u_1093 and v_u_1086.Enabled) then
3902 | 				v_u_1093()
3903 | 			end
3904 | 		end
3905 | 	end
3906 | 	v_u_1086:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_1098)
3907 | 	v_u_1086:GetAttributeChangedSignal("TestSize"):Connect(v_u_1098)
3908 | 	v_u_9(v_u_1088, {
3909 | 		["Name"] = "Title",
3910 | 		["Size"] = nil,
3911 | 		["Position"] = nil,
3912 | 		["Font"] = nil,
3913 | 		["TextSize"] = 20,
3914 | 		["Text"] = "PEMAIN MENCURIGAKAN (CHEAT)",
...
3935 | 		["Text"] = "",
3936 | 		["Size"] = UDim2.new(1, -200, 0, 26),
3937 | 		["Position"] = UDim2.new(0, 14, 1, -6),
3938 | 		["AnchorPoint"] = Vector2.new(0, 1),
3939 | 		["Font"] = v_u_8.Medium,
3940 | 		["TextColor3"] = v_u_7.TextMuted
3941 | 	})
3942 | 	v_u_1101:SetAttribute("NoLang", true)
3943 | 	local v_u_1102 = v_u_9(v_u_1088, {
3944 | 		["Name"] = "Summary",
3945 | 		["Size"] = nil,
3946 | 		["Position"] = nil,
3947 | 		["Font"] = nil,
3948 | 		["TextSize"] = 14,
3949 | 		["TextColor3"] = nil,
3950 | 		["Text"] = "",
3951 | 		["Size"] = UDim2.new(0.45, -14, 0, 36),
3952 | 		["Position"] = UDim2.fromOffset(20, 56),
3953 | 		["Font"] = v_u_8.Medium,
3954 | 		["TextColor3"] = v_u_7.TextMuted
3955 | 	})
3956 | 	v_u_1102:SetAttribute("NoLang", true)
3957 | 	v_u_1102.TextWrapped = true
3958 | 	local v_u_1103 = nil
3959 | 	local function v_u_1110() -- name: loadCheats
3960 | 		-- upvalues: (copy) v_u_1101, (ref) v_u_7, (ref) v_u_22, (ref) v_u_1103, (copy) v_u_1100, (ref) v_u_1093
3961 | 		v_u_1101.Text = "Memuat..."
3962 | 		v_u_1101.TextColor3 = v_u_7.TextMuted
3963 | 		local v1104 = v_u_22("CheatList")
...
4238 | 		["Quiet"] = true,
4239 | 		["OnClick"] = nil,
4240 | 		["Size"] = UDim2.fromOffset(110, 34),
4241 | 		["Position"] = UDim2.new(1, -60, 0, 9),
4242 | 		["OnClick"] = function()
4243 | 			-- upvalues: (copy) v_u_1086, (ref) v_u_11, (copy) p_u_47
4244 | 			v_u_1086.Enabled = false
4245 | 			if v_u_11:GetAttribute("RojekAdmin") then
4246 | 				p_u_47.OpenPanel("Admin")
4247 | 			end
4248 | 		end
4249 | 	}
4250 | 	local v1169 = v_u_5.Button(v_u_1088, v1168)
4251 | 	v1169.TextSize = 14
4252 | 	v1169.AnchorPoint = Vector2.new(1, 0)
...
4261 | 		["Position"] = UDim2.new(1, -14, 0, 9),
4262 | 		["OnClick"] = v1167
4263 | 	}
4264 | 	local v1171 = v_u_5.Button(v_u_1088, v1170)
4265 | 	v1171.TextSize = 14
4266 | 	v1171.AnchorPoint = Vector2.new(1, 0)
4267 | 	v1171.Name = "CloseCheats"
4268 | 	v1171:SetAttribute("NoLang", true)
4269 | 	v1087.Activated:Connect(v1167)
4270 | 	local function v_u_1180(p1172) -- name: kindsText
4271 | 		-- upvalues: (ref) v_u_1111
4272 | 		local v1173 = v_u_1111 and v_u_1111.KindNames or {}
4273 | 		local v1174 = {}
4274 | 		for v1175, v1176 in pairs(p1172 or {}) do
4275 | 			local v1177 = string.format
...
4417 | 						v1220 = v_u_13
4418 | 					end
4419 | 					v1219.TextColor3 = v1220
4420 | 					local v1221 = v_u_1207.Count
4421 | 					v1219.Text = tostring(v1221) .. "\195\151"
4422 | 					local v1222 = v1217(v1218, v1219)
4423 | 					v1222.TextXAlignment = Enum.TextXAlignment.Center
4424 | 					v1222:SetAttribute("NoLang", true)
4425 | 					local v1223 = v_u_9
4426 | 					local v1224 = {
4427 | 						["Name"] = "PlayerName",
4428 | 						["Size"] = nil,
4429 | 						["Position"] = nil,
4430 | 						["Font"] = nil,
4431 | 						["TextSize"] = 17,
...
4443 | 					local v1230
4444 | 					if v_u_1207.Disabled then
4445 | 						v1230 = v_u_12
4446 | 					else
4447 | 						v1230 = v_u_7.Text
4448 | 					end
4449 | 					v1229.TextColor3 = v1230
4450 | 					v1229:SetAttribute("NoLang", true)
4451 | 					v1229.TextTruncate = Enum.TextTruncate.AtEnd
4452 | 					local v1231 = v_u_9
4453 | 					local v1232 = {
4454 | 						["Name"] = "Info",
4455 | 						["Size"] = nil,
4456 | 						["Position"] = nil,
4457 | 						["Font"] = nil,
...
4464 | 						["TextColor3"] = v_u_7.TextMuted
4465 | 					}
4466 | 					local v1233 = string.format
4467 | 					local v1234 = v_u_1207.UserId
4468 | 					local v1235 = v_u_1207.Last
4469 | 					v1232.Text = v1233("UserId %d  \226\128\162  terakhir %s  \226\128\162  %s", v1234, not v1235 and "" or os.date("%d/%m %H:%M", v1235), v_u_1180(v_u_1207.Kinds))
4470 | 					local v1236 = v1231(v1216, v1232)
4471 | 					v1236:SetAttribute("NoLang", true)
4472 | 					v1236.TextTruncate = Enum.TextTruncate.AtEnd
4473 | 					local v1237 = v_u_9
4474 | 					local v1238 = v1216
4475 | 					local v1239 = {
4476 | 						["Name"] = "Last",
4477 | 						["Size"] = nil,
4478 | 						["Position"] = nil,
...
4495 | 						local v1244 = v1205[v_u_1207.LastKind] or (v_u_1207.LastKind or "?")
4496 | 						local v1245 = tostring(v1244)
4497 | 						local v1246 = v_u_1207.LastDetail or ""
4498 | 						v1240 = v1243("Terakhir: %s  \226\128\148  %s", v1245, (tostring(v1246)))
4499 | 					end
4500 | 					v1239.Text = v1240
4501 | 					local v1247 = v1237(v1238, v1239)
4502 | 					v1247:SetAttribute("NoLang", true)
4503 | 					v1247.TextTruncate = Enum.TextTruncate.AtEnd
4504 | 					if type(v1208) == "table" then
4505 | 						local v1248 = v1208.Recent
4506 | 						if type(v1248) == "table" then
4507 | 							for v1249, v1250 in ipairs(v1208.Recent) do
4508 | 								local v1251 = v_u_9
4509 | 								local v1252 = {
...
4524 | 								local v1254 = v1250.At
4525 | 								local v1255 = not v1254 and "" or os.date("%d/%m %H:%M", v1254)
4526 | 								local v1256 = v1205[v1250.Kind] or v1250.Kind
4527 | 								local v1257 = tostring(v1256)
4528 | 								local v1258 = v1250.Detail or ""
4529 | 								v1252.Text = v1253("%s  \226\128\162  %s  \226\128\162  %s", v1255, v1257, (tostring(v1258)))
4530 | 								local v1259 = v1251(v1216, v1252)
4531 | 								v1259:SetAttribute("NoLang", true)
4532 | 								v1259.TextTruncate = Enum.TextTruncate.AtEnd
4533 | 							end
4534 | 							local v1260 = #v1208.Recent * 20 + 82 + 4
4535 | 							for v1261, v_u_1262 in ipairs(v1209) do
4536 | 								local v1263 = v1260 + (v1261 - 1) * 34
4537 | 								local v1264 = {
4538 | 									["Text"] = "Putar",
...
4570 | 								local v1270 = not v1269 and "" or os.date("%d/%m %H:%M", v1269)
4571 | 								local v1271 = v_u_1262.Seconds or 0
4572 | 								local v1272 = v_u_1262.Number or "?"
4573 | 								local v1273 = tostring(v1272)
4574 | 								local v1274 = v1205[v_u_1262.Kind] or v_u_1262.Kind
4575 | 								v1267.Text = v1268("Rekaman %s  \226\128\162  %d dtk  \226\128\162  deteksi ke-%s: %s", v1270, v1271, v1273, (tostring(v1274)))
4576 | 								local v1275 = v1266(v1216, v1267)
4577 | 								v1275:SetAttribute("NoLang", true)
4578 | 								v1275.TextTruncate = Enum.TextTruncate.AtEnd
4579 | 							end
4580 | 						end
4581 | 					end
4582 | 					local v_u_1276 = v_u_1207.UserId
4583 | 					local v1277 = v1208 and "Tutup" or "Riwayat"
4584 | 					local v1278 = UDim2.fromOffset(100, 36)
...
4678 | 							end
4679 | 						}
4680 | 						local v1293 = v_u_5.Button(v1216, v1292)
4681 | 						v1293.TextSize = 14
4682 | 						v1293.Name = "PlayRecording"
4683 | 						v1293.BackgroundColor3 = v_u_13
4684 | 						v1293.TextColor3 = Color3.new(0, 0, 0)
4685 | 						v1293:SetAttribute("NoLang", true)
4686 | 					end
4687 | 					local v_u_1294 = 0
4688 | 					local v_u_1295 = nil
4689 | 					local v1296 = v_u_40
4690 | 					local v1297 = "Wipe data"
4691 | 					local v1298 = UDim2.fromOffset(110, 36)
4692 | 					local v1299
...
5090 | 				v1389 = v_u_12
5091 | 			end
5092 | 			v1388.TextColor3 = v1389
5093 | 		end)
5094 | 	end
5095 | 	local function v1390() -- name: openCheats
5096 | 		-- upvalues: (ref) v_u_11, (copy) p_u_47, (copy) v_u_1086, (copy) v_u_1098, (ref) v_u_1093, (copy) v_u_1110
5097 | 		if v_u_11:GetAttribute("RojekAdmin") then
5098 | 			p_u_47.CloseAllPanels()
5099 | 			v_u_1086.Enabled = true
5100 | 			v_u_1098()
5101 | 			v_u_1093()
5102 | 			task.spawn(v_u_1110)
5103 | 		end
5104 | 	end
...
5125 | 		["ZIndex"] = 41,
5126 | 		["Position"] = UDim2.fromScale(0.5, 0.5),
5127 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5)
5128 | 	})
5129 | 	v_u_1392.Activated:Connect(v1085)
5130 | 	local function v1393() -- name: showButton
5131 | 		-- upvalues: (copy) v_u_1392, (ref) v_u_11
5132 | 		v_u_1392.Visible = v_u_11:GetAttribute("RojekAdmin") == true
5133 | 	end
5134 | 	v_u_11:GetAttributeChangedSignal("RojekAdmin"):Connect(v1393)
5135 | 	v_u_1392.Visible = v_u_11:GetAttribute("RojekAdmin") == true
5136 | 	v_u_3.InputBegan:Connect(function(p1394, p1395)
5137 | 		-- upvalues: (copy) p_u_47, (ref) v_u_11
5138 | 		if not p1395 and p1394.KeyCode == Enum.KeyCode.F4 then
5139 | 			if p_u_47.ActivePanelId == "Admin" then
5140 | 				p_u_47.CloseAllPanels()
5141 | 				return
5142 | 			end
5143 | 			if v_u_11:GetAttribute("RojekAdmin") then
5144 | 				p_u_47.OpenPanel("Admin")
5145 | 			end
5146 | 		end
5147 | 	end)
5148 | end
5149 | return v_u_14
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AppController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=85967
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0007 | local v_u_7 = require(v3.Rojek.Shared.ServiceDefinitions)
0008 | local v_u_8 = require(v3.Rojek.Shared.CurrencyFormatter)
0009 | local v_u_9 = require(v3.Rojek.Shared.CustomerDialogueData)
0010 | local v_u_10 = require(script.Parent:WaitForChild("PhoneKit"))
0011 | local v_u_11 = require(script.Parent:WaitForChild("PhoneIcons"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("UITheme"))
0013 | local v_u_13 = game:GetService("TextService")
0014 | local v_u_14 = v3.Rojek.Remotes:WaitForChild("PlayerAction")
0015 | local v_u_15 = v_u_1.LocalPlayer
0016 | local v_u_377 = {
0017 | 	["Container"] = nil,
0018 | 	["PhoneController"] = nil,
0019 | 	["MapController"] = nil,
0020 | 	["NavigationController"] = nil,
0021 | 	["NotificationController"] = nil,
0022 | 	["HudController"] = nil,
0023 | 	["PanelsController"] = nil,
0024 | 	["CurrentStateVersion"] = 0,
0025 | 	["ServerTimeOffset"] = 0,
0026 | 	["Availability"] = v_u_5.Availability.Offline,
0027 | 	["JobState"] = v_u_5.JobState.None,
0028 | 	["Profile"] = nil,
0029 | 	["CurrentOrder"] = nil,
0030 | 	["ChatMessages"] = {},
0031 | 	["CancelPenaltyPreview"] = 0,
0032 | 	["ShownCompletionOrderId"] = nil,
0033 | 	["SelectedCancelReason"] = v_u_5.CancelReasons[1],
0034 | 	["UI"] = {},
0035 | 	["HEADER_H"] = 92,
0036 | 	["PAGE_TOP"] = 84,
...
0077 | 			local v24 = v_u_377.UI.QuickChatButtons
0078 | 			if v24 then
0079 | 				v24 = v_u_377.UI.QuickChatButtons[v23.Id]
0080 | 			end
0081 | 			if not v24 then
0082 | 				continue
0083 | 			end
0084 | 			local v25 = table.find(v23.States, v_u_377.JobState) ~= nil
0085 | 			v24.LayoutOrder = (v25 and 0 or 100) + table.find(v_u_9.QuickChats, v23)
0086 | 			v24.Visible = v25
0087 | 			v24.Interactable = v25
0088 | 			v24.Active = v25
0089 | 			v24.AutoButtonColor = v25
0090 | 			local v26
0091 | 			if v25 then
...
0140 | 		if v_u_377.OnPageChanged then
0141 | 			v_u_377.OnPageChanged(p30)
0142 | 		end
0143 | 	end,
0144 | 	["SelectWorkTab"] = function(p37) -- name: SelectWorkTab
0145 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5
0146 | 		v_u_377.WorkTab = p37
0147 | 		if not v_u_5.IsActiveOrder(v_u_377.JobState) then
0148 | 			v_u_377.ShowPage("Dashboard")
0149 | 		end
0150 | 	end,
0151 | 	["InvokeAction"] = function(p_u_38, p_u_39) -- name: InvokeAction
0152 | 		-- upvalues: (copy) v_u_14, (copy) v_u_377
0153 | 		task.spawn(function()
0154 | 			-- upvalues: (ref) v_u_14, (copy) p_u_38, (copy) p_u_39, (ref) v_u_377
0155 | 			local function v40()
0156 | 				-- upvalues: (ref) v_u_14, (ref) p_u_38, (ref) p_u_39
0157 | 				return v_u_14:InvokeServer(p_u_38, p_u_39)
0158 | 			end
0159 | 			local v41, v42 = pcall(v40)
0160 | 			if v41 and type(v42) == "table" then
0161 | 				if v42.State then
0162 | 					v_u_377.ApplyServerState(v42.State)
0163 | 				end
0164 | 				if v42.Message and (not v42.Success and v_u_377.NotificationController) then
...
0547 | 			["ZIndex"] = 73,
0548 | 			["Position"] = UDim2.fromScale(0.5, 0.5),
0549 | 			["AnchorPoint"] = Vector2.new(0.5, 0.5)
0550 | 		})
0551 | 		v44.RadarCoreBtn = v109
0552 | 		v109.Activated:Connect(function()
0553 | 			-- upvalues: (ref) v_u_5, (ref) v_u_377, (ref) v_u_1
0554 | 			if v_u_5.IsActiveOrder(v_u_377.JobState) then
0555 | 				return
0556 | 			elseif v_u_1.LocalPlayer:GetAttribute("RoBoxBusy") == true and v_u_377.Availability ~= v_u_5.Availability.Online then
0557 | 				return
0558 | 			elseif v_u_1.LocalPlayer:GetAttribute("ConvoyPartnerId") == nil or v_u_377.Availability == v_u_5.Availability.Online then
0559 | 				local v112 = v_u_377.Availability ~= v_u_5.Availability.Online
0560 | 				v_u_377.InvokeAction("SetOnline", {
0561 | 					["Online"] = v112
0562 | 				})
0563 | 			else
0564 | 				v_u_377.InvokeAction("SetOnline", {
0565 | 					["Online"] = true
0566 | 				})
0567 | 			end
0568 | 		end)
0569 | 		v44.RadarTitleLabel = v_u_72(v93, {
0570 | 			["Name"] = "RadarTitle",
0571 | 			["Size"] = nil,
...
0691 | 			v_u_113.BackgroundColor3 = v_u_114
0692 | 		end)
0693 | 		local v_u_121 = false
0694 | 		v_u_113.Activated:Connect(function()
0695 | 			-- upvalues: (ref) v_u_121, (ref) v_u_377
0696 | 			if not v_u_121 then
0697 | 				v_u_121 = true
0698 | 				v_u_377.InvokeAction("SpawnMotor", {})
0699 | 				v_u_121 = false
0700 | 			end
0701 | 		end)
0702 | 		v44.SpawnMotorCard = v_u_113
0703 | 		local v122 = Instance.new("Frame")
0704 | 		v122.Name = "ServicesHeader"
0705 | 		v122.Size = UDim2.new(1, 0, 0, 24)
...
0734 | 				local v125 = v_u_377.Profile and v_u_377.Profile.ActiveServices
0735 | 				if v125 then
0736 | 					v125 = v_u_377.Profile.ActiveServices[v124]
0737 | 				end
0738 | 				if v125 then
0739 | 					continue
0740 | 				end
0741 | 				v_u_377.InvokeAction("ToggleService", {
0742 | 					["ServiceType"] = nil,
0743 | 					["Enabled"] = true,
0744 | 					["ServiceType"] = v124
0745 | 				})
0746 | 			end
0747 | 		end)
0748 | 		local v126 = Instance.new("Frame")
...
0877 | 			}
0878 | 			v132.Activated:Connect(function()
0879 | 				-- upvalues: (ref) v_u_377, (copy) v_u_130
0880 | 				local v146 = {
0881 | 					["ServiceType"] = v_u_130,
0882 | 					["Enabled"] = not (not (v_u_377.Profile and v_u_377.Profile.ActiveServices) and true or v_u_377.Profile.ActiveServices[v_u_130] == true)
0883 | 				}
0884 | 				v_u_377.InvokeAction("ToggleService", v146)
0885 | 			end)
0886 | 		end
0887 | 		local v147 = Instance.new("Frame")
0888 | 		v147.Name = "OrderAktifPage"
0889 | 		v147.Size = UDim2.new(1, 0, 1, -v_u_377.PAGE_TOP)
0890 | 		v147.Position = UDim2.new(0, 0, 0, v_u_377.PAGE_TOP)
0891 | 		v147.BackgroundColor3 = v_u_4.COLORS.Background
...
1001 | 		v162.Name = "ActiveServiceLabel"
1002 | 		v162.Size = UDim2.new(0.62, 0, 1, 0)
1003 | 		v162.BackgroundTransparency = 1
1004 | 		v162.Font = Enum.Font.GothamBlack
1005 | 		v162.TextColor3 = v_u_4.COLORS.TextDark
1006 | 		v162.TextSize = 14
1007 | 		v162.TextXAlignment = Enum.TextXAlignment.Left
1008 | 		v162.Text = "ROJEK \226\128\162 Menuju Pickup"
1009 | 		v162.ZIndex = 70
1010 | 		v162.Parent = v161
1011 | 		v44.ActiveServiceLabel = v162
1012 | 		local v163 = Instance.new("TextLabel")
1013 | 		v163.Name = "ActivePriceBadge"
1014 | 		v163.Size = UDim2.new(0.36, 0, 0, 24)
1015 | 		v163.Position = UDim2.new(0.64, 0, 0, 1)
...
1038 | 		local v168 = Instance.new("UIStroke")
1039 | 		v168.Color = v167
1040 | 		v168.Thickness = 1
1041 | 		v168.Parent = v165
1042 | 		local v169 = Instance.new("Frame")
1043 | 		v169.Size = UDim2.new(0, 10, 0, 10)
1044 | 		v169.Position = UDim2.new(0, 10, 0, 14)
1045 | 		v169.BackgroundColor3 = v_u_4.COLORS.PickupBlue
1046 | 		v169.ZIndex = 71
1047 | 		v169.Parent = v165
1048 | 		local v170 = Instance.new("UICorner")
1049 | 		v170.CornerRadius = UDim.new(0, 5)
1050 | 		v170.Parent = v169
1051 | 		local v171 = Instance.new("TextLabel")
1052 | 		v171.Name = "PickupTitle"
1053 | 		v171.Size = UDim2.new(1, -30, 0, 14)
1054 | 		v171.Position = UDim2.new(0, 26, 0, 4)
1055 | 		v171.BackgroundTransparency = 1
1056 | 		v171.Font = Enum.Font.GothamBold
1057 | 		v171.TextColor3 = v_u_4.COLORS.PickupBlue
1058 | 		v171.TextSize = 10
1059 | 		v171.TextXAlignment = Enum.TextXAlignment.Left
1060 | 		v171.Text = "PICKUP"
1061 | 		v171.ZIndex = 71
1062 | 		v171.Parent = v165
1063 | 		v44.ActivePickupTitle = v171
1064 | 		local v172 = Instance.new("TextLabel")
1065 | 		v172.Name = "PickupAddress"
1066 | 		v172.Size = UDim2.new(1, -30, 0, 18)
1067 | 		v172.Position = UDim2.new(0, 26, 0, 17)
1068 | 		v172.BackgroundTransparency = 1
1069 | 		v172.Font = Enum.Font.GothamBold
1070 | 		v172.TextColor3 = v_u_4.COLORS.TextDark
1071 | 		v172.TextSize = 12
1072 | 		v172.TextXAlignment = Enum.TextXAlignment.Left
1073 | 		v172.TextTruncate = Enum.TextTruncate.AtEnd
1074 | 		v172.Text = "-"
1075 | 		v172.ZIndex = 71
1076 | 		v172.Parent = v165
1077 | 		v44.ActivePickupAddress = v172
1078 | 		local v173 = Instance.new("Frame")
1079 | 		v173.Size = UDim2.new(0, 10, 0, 10)
1080 | 		v173.Position = UDim2.new(0, 10, 0, 50)
1081 | 		v173.BackgroundColor3 = v_u_4.COLORS.DropoffOrange
1082 | 		v173.ZIndex = 71
1083 | 		v173.Parent = v165
1084 | 		local v174 = Instance.new("UICorner")
1085 | 		v174.CornerRadius = UDim.new(0, 5)
1086 | 		v174.Parent = v173
1087 | 		local v175 = Instance.new("TextLabel")
1088 | 		v175.Name = "DropoffTitle"
1089 | 		v175.Size = UDim2.new(1, -30, 0, 14)
1090 | 		v175.Position = UDim2.new(0, 26, 0, 40)
1091 | 		v175.BackgroundTransparency = 1
1092 | 		v175.Font = Enum.Font.GothamBold
1093 | 		v175.TextColor3 = v_u_4.COLORS.DropoffOrange
1094 | 		v175.TextSize = 10
1095 | 		v175.TextXAlignment = Enum.TextXAlignment.Left
1096 | 		v175.Text = "TUJUAN"
1097 | 		v175.ZIndex = 71
1098 | 		v175.Parent = v165
1099 | 		v44.ActiveDropoffTitle = v175
1100 | 		local v176 = Instance.new("TextLabel")
1101 | 		v176.Name = "DropoffAddress"
1102 | 		v176.Size = UDim2.new(1, -30, 0, 18)
1103 | 		v176.Position = UDim2.new(0, 26, 0, 53)
1104 | 		v176.BackgroundTransparency = 1
1105 | 		v176.Font = Enum.Font.GothamBold
1106 | 		v176.TextColor3 = v_u_4.COLORS.TextDark
1107 | 		v176.TextSize = 12
1108 | 		v176.TextXAlignment = Enum.TextXAlignment.Left
1109 | 		v176.TextTruncate = Enum.TextTruncate.AtEnd
1110 | 		v176.Text = "-"
1111 | 		v176.ZIndex = 71
1112 | 		v176.Parent = v165
1113 | 		v44.ActiveDropoffAddress = v176
1114 | 		local v177 = Instance.new("Frame")
1115 | 		v177.Name = "ItemsBox"
1116 | 		v177.Size = UDim2.new(1, -4, 0, 82)
1117 | 		v177.Position = UDim2.new(0, 2, 0, 114)
1118 | 		v177.BackgroundColor3 = v_u_4.COLORS.CardWhite
1119 | 		v177.ZIndex = 70
1120 | 		v177.Parent = v160
...
1149 | 		v182.BackgroundTransparency = 1
1150 | 		v182.ZIndex = 71
1151 | 		v182.Parent = v157
1152 | 		local v_u_183 = Instance.new("TextButton")
1153 | 		v_u_183.Name = "PrimaryActionBtn"
1154 | 		v_u_183.Size = UDim2.new(1, 0, 0, 42)
1155 | 		v_u_183.Position = UDim2.new(0, 0, 0, 0)
1156 | 		v_u_183.BackgroundColor3 = v_u_4.COLORS.PickupBlue
1157 | 		v_u_183.Font = Enum.Font.GothamBlack
1158 | 		v_u_183.TextColor3 = Color3.fromRGB(255, 255, 255)
1159 | 		v_u_183.TextSize = 13
1160 | 		v_u_183.Text = "SAYA SUDAH SAMPAI"
1161 | 		v_u_183.ZIndex = 72
1162 | 		v_u_183.Parent = v182
1163 | 		local v184 = Instance.new("UICorner")
1164 | 		v184.CornerRadius = UDim.new(0, 16)
1165 | 		v184.Parent = v_u_183
1166 | 		v44.PrimaryActionBtn = v_u_183
1167 | 		v_u_183.Activated:Connect(function()
1168 | 			-- upvalues: (ref) v_u_377, (copy) v_u_183
1169 | 			local v185 = v_u_377.CurrentOrder
1170 | 			if v185 and v_u_183.Interactable then
1171 | 				v_u_377.InvokeAction("DeliveryHandover", {
1172 | 					["OrderId"] = v185.OrderId
1173 | 				})
1174 | 			end
1175 | 		end)
1176 | 		local v186 = Instance.new("TextButton")
1177 | 		v186.Name = "CancelOrderBtn"
1178 | 		v186.Size = UDim2.new(1, 0, 0, 26)
...
1310 | 		v44.IncServiceTag = v203
1311 | 		local v205 = Instance.new("TextLabel")
1312 | 		v205.Name = "CountdownLabel"
1313 | 		v205.Size = UDim2.new(0, 70, 0, 24)
1314 | 		v205.Position = UDim2.new(0, 110, 0, 28)
1315 | 		v205.BackgroundTransparency = 1
1316 | 		v205.Font = Enum.Font.GothamBlack
1317 | 		v205.TextColor3 = v_u_4.COLORS.DropoffOrange
1318 | 		v205.TextSize = 12
1319 | 		v205.TextXAlignment = Enum.TextXAlignment.Left
1320 | 		v205.Text = "15 dtk"
1321 | 		v205.ZIndex = 82
1322 | 		v205.Parent = v197
1323 | 		v44.IncCountdownLabel = v205
1324 | 		local v206 = Instance.new("TextLabel")
...
1353 | 		v208.Size = UDim2.new(1, -28, 0, 20)
1354 | 		v208.Position = UDim2.new(0, 14, 0, 80)
1355 | 		v208.BackgroundTransparency = 1
1356 | 		v208.Font = Enum.Font.GothamBold
1357 | 		v208.TextColor3 = v_u_4.COLORS.TextMuted
1358 | 		v208.TextSize = 11
1359 | 		v208.TextXAlignment = Enum.TextXAlignment.Left
1360 | 		v208.Text = "Ke Pickup: 0.3 km  \226\128\162  Jarak Antar: 1.2 km"
1361 | 		v208.ZIndex = 82
1362 | 		v208.Parent = v197
1363 | 		v44.IncDistancesLabel = v208
1364 | 		local v209 = Instance.new("Frame")
1365 | 		v209.Size = UDim2.new(1, -28, 0, 118)
1366 | 		v209.Position = UDim2.new(0, 14, 0, 104)
1367 | 		v209.BackgroundColor3 = v_u_4.COLORS.Background
...
1380 | 		v213.Position = UDim2.new(0, 10, 0, 6)
1381 | 		v213.BackgroundTransparency = 1
1382 | 		v213.Font = Enum.Font.GothamBold
1383 | 		v213.TextColor3 = v_u_4.COLORS.TextDark
1384 | 		v213.TextSize = 12
1385 | 		v213.TextXAlignment = Enum.TextXAlignment.Left
1386 | 		v213.TextWrapped = true
1387 | 		v213.Text = "PICKUP:\n-"
1388 | 		v213.ZIndex = 83
1389 | 		v213.Parent = v209
1390 | 		v44.IncPickupLabel = v213
1391 | 		local v214 = Instance.new("TextLabel")
1392 | 		v214.Size = UDim2.new(1, -20, 0, 48)
1393 | 		v214.Position = UDim2.new(0, 10, 0, 62)
1394 | 		v214.BackgroundTransparency = 1
1395 | 		v214.Font = Enum.Font.GothamBold
1396 | 		v214.TextColor3 = v_u_4.COLORS.TextDark
1397 | 		v214.TextSize = 12
1398 | 		v214.TextXAlignment = Enum.TextXAlignment.Left
1399 | 		v214.TextWrapped = true
1400 | 		v214.Text = "TUJUAN:\n-"
1401 | 		v214.ZIndex = 83
1402 | 		v214.Parent = v209
1403 | 		v44.IncDropoffLabel = v214
1404 | 		local v215 = Instance.new("TextLabel")
1405 | 		v215.Name = "ItemsSummary"
1406 | 		v215.Size = UDim2.new(1, -28, 0, 64)
1407 | 		v215.Position = UDim2.new(0, 14, 0, 230)
1408 | 		v215.BackgroundTransparency = 1
1409 | 		v215.Font = Enum.Font.GothamMedium
1410 | 		v215.TextColor3 = v_u_4.COLORS.TextMuted
...
1413 | 		v215.TextYAlignment = Enum.TextYAlignment.Top
1414 | 		v215.TextWrapped = true
1415 | 		v215.Text = ""
1416 | 		v215.ZIndex = 82
1417 | 		v215.Parent = v197
1418 | 		v44.IncItemsLabel = v215
1419 | 		local v216 = Instance.new("TextButton")
1420 | 		v216.Name = "AcceptOfferBtn"
1421 | 		v216.Size = UDim2.new(0.57, -19, 0, 46)
1422 | 		v216.Position = UDim2.new(0, 14, 1, -60)
1423 | 		v216.BackgroundColor3 = v_u_4.COLORS.PrimaryGreen
1424 | 		v216.Font = Enum.Font.GothamBlack
1425 | 		v216.TextColor3 = Color3.fromRGB(255, 255, 255)
1426 | 		v216.TextSize = 15
1427 | 		v216.Text = "TERIMA"
1428 | 		v216.ZIndex = 83
1429 | 		v216.Parent = v197
1430 | 		local v217 = Instance.new("UICorner")
1431 | 		v217.CornerRadius = UDim.new(0, 16)
1432 | 		v217.Parent = v216
1433 | 		local v218 = v216:Clone()
1434 | 		v218.Name = "DeclineOfferBtn"
1435 | 		v218.Size = UDim2.new(0.43, -17, 0, 46)
1436 | 		v218.Position = UDim2.new(0.57, 3, 1, -60)
1437 | 		v218.BackgroundColor3 = Color3.fromRGB(229, 234, 240)
1438 | 		v218.TextColor3 = Color3.fromRGB(35, 46, 62)
1439 | 		v218.Text = "TOLAK"
1440 | 		v218.Parent = v197
1441 | 		v218.Activated:Connect(function()
1442 | 			-- upvalues: (ref) v_u_377
1443 | 			if v_u_377.CurrentOrder then
1444 | 				v_u_377.InvokeAction("DeclineOffer", {
1445 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId
1446 | 				})
1447 | 			end
1448 | 		end)
1449 | 		v216.Activated:Connect(function()
1450 | 			-- upvalues: (ref) v_u_377
1451 | 			if v_u_377.CurrentOrder then
1452 | 				v_u_377.InvokeAction("AcceptOffer", {
1453 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId
1454 | 				})
1455 | 			end
1456 | 		end)
1457 | 		local v219 = Instance.new("Frame")
1458 | 		v219.Name = "ChatPelangganModal"
1459 | 		v219.Size = UDim2.new(1, 0, 1, 0)
1460 | 		v219.BackgroundColor3 = v_u_4.COLORS.CardWhite
...
1558 | 			local v233 = Instance.new("UIStroke")
1559 | 			v233.Color = v232
1560 | 			v233.Thickness = 1
1561 | 			v233.Parent = v_u_230
1562 | 			v44.QuickChatButtons[v_u_229.Id] = v_u_230
1563 | 			v_u_230.Activated:Connect(function()
1564 | 				-- upvalues: (ref) v_u_377, (copy) v_u_230, (copy) v_u_229
1565 | 				if v_u_377.CurrentOrder and v_u_230.Active then
1566 | 					v_u_377.InvokeAction("SendChat", {
1567 | 						["OrderId"] = v_u_377.CurrentOrder.OrderId,
1568 | 						["QuickChatId"] = v_u_229.Id
1569 | 					})
1570 | 				end
1571 | 			end)
1572 | 		end
1573 | 		local v234 = Instance.new("Frame")
1574 | 		v234.Name = "KonfirmasiPembatalanModal"
...
1622 | 		v242.Position = UDim2.new(0, 8, 0, 4)
1623 | 		v242.BackgroundTransparency = 1
1624 | 		v242.Font = Enum.Font.GothamBold
1625 | 		v242.TextColor3 = v_u_4.COLORS.CancelRed
1626 | 		v242.TextSize = 11
1627 | 		v242.TextWrapped = true
1628 | 		v242.TextXAlignment = Enum.TextXAlignment.Left
1629 | 		v242.Text = "Belum pickup: Pembatalan gratis (Potongan Rp0)."
1630 | 		v242.ZIndex = 88
1631 | 		v242.Parent = v238
1632 | 		v44.CancelPenaltyText = v242
1633 | 		v44.CancelReasonButtons = {}
1634 | 		for v243, v_u_244 in ipairs(v_u_5.CancelReasons) do
1635 | 			local v245 = Instance.new("TextButton")
1636 | 			v245.Name = "Reason_" .. tostring(v243)
...
1693 | 		v252.Parent = v251
1694 | 		v249.Activated:Connect(function()
1695 | 			-- upvalues: (ref) v_u_377
1696 | 			v_u_377.OpenModal(nil)
1697 | 		end)
1698 | 		v251.Activated:Connect(function()
1699 | 			-- upvalues: (ref) v_u_377
1700 | 			if v_u_377.CurrentOrder then
1701 | 				v_u_377.InvokeAction("CancelOrder", {
1702 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId,
1703 | 					["Reason"] = v_u_377.SelectedCancelReason
1704 | 				})
1705 | 			end
1706 | 			v_u_377.OpenModal(nil)
1707 | 		end)
1708 | 		local v253 = Instance.new("Frame")
1709 | 		v253.Name = "HasilOrderModal"
...
1818 | 			v_u_377.OpenModal(nil)
1819 | 			v_u_377.ShowPage("Dashboard")
1820 | 		end)
1821 | 	end,
1822 | 	["UpdateCancelModalUI"] = function() -- name: UpdateCancelModalUI
1823 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_4, (copy) v_u_8
1824 | 		local v268 = v_u_377.UI
1825 | 		if v_u_5.IsPickedUp(v_u_377.JobState) then
1826 | 			local v269 = v_u_377.CancelPenaltyPreview or 0
1827 | 			v268.CancelPenaltyBox.BackgroundColor3 = v_u_4.COLORS.LightRed
1828 | 			v268.CancelPenaltyText.TextColor3 = v_u_4.COLORS.CancelRed
1829 | 			v268.CancelPenaltyText.Text = string.format("PERINGATAN: Sudah pickup! Membatalkan order sekarang memotong saldo sebesar %s.", v_u_8.FormatRp(v269))
1830 | 		else
1831 | 			v268.CancelPenaltyBox.BackgroundColor3 = v_u_4.COLORS.SoftGreen
1832 | 			v268.CancelPenaltyText.TextColor3 = v_u_4.COLORS.DarkGreen
1833 | 			v268.CancelPenaltyText.Text = "Belum pickup: Pembatalan order ini gratis (Potongan Rp0)."
1834 | 		end
1835 | 		for _, v270 in ipairs(v268.CancelReasonButtons or {}) do
1836 | 			local v271 = v270.Reason == v_u_377.SelectedCancelReason
1837 | 			local v272 = v270.Button
1838 | 			local v273
1839 | 			if v271 then
1840 | 				v273 = v_u_4.COLORS.CancelRed
...
2037 | 					v325.BackgroundTransparency = 1
2038 | 					v325.Font = Enum.Font.GothamMedium
2039 | 					v325.TextColor3 = v_u_4.COLORS.TextDark
2040 | 					v325.TextSize = 11
2041 | 					v325.TextXAlignment = Enum.TextXAlignment.Left
2042 | 					v325.TextWrapped = true
2043 | 					local v326 = string.format
2044 | 					local v327 = v310.PickupDisplayName or "-"
2045 | 					local v328 = tostring(v327)
2046 | 					local v329 = v310.DropoffDisplayName or "-"
2047 | 					local v330 = tostring(v329)
2048 | 					local v331 = v310.CustomerName or "-"
2049 | 					v325.Text = v326("%s \226\134\146 %s (%s)", v328, v330, (tostring(v331)))
2050 | 					v325.ZIndex = 69
2051 | 					v325.Parent = v311
2052 | 				end
2053 | 			end
2054 | 		else
2055 | 			return
2056 | 		end
2057 | 	end,
2058 | 	["RefreshActionButtonRealtime"] = function() -- name: RefreshActionButtonRealtime
2059 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_15, (copy) v_u_4
2060 | 		local v332 = v_u_377.UI
2061 | 		local v333 = v_u_377.CurrentOrder
2062 | 		local v334 = v_u_377.JobState
2063 | 		if v333 and (v_u_5.IsActiveOrder(v334) and v332.PrimaryActionBtn) then
2064 | 			local v335 = v_u_15
2065 | 			if v335 then
2066 | 				v335 = v_u_15.Character
2067 | 			end
2068 | 			local v336
2069 | 			if v335 then
...
2089 | 				v338 = v337.Position
2090 | 			else
2091 | 				v338 = not v336 and Vector3.new(0, 0, 0) or v336.Position
2092 | 			end
2093 | 			local v339 = v_u_5.IsPickedUp(v334)
2094 | 			local v340
2095 | 			if v339 then
2096 | 				v340 = v333.HandoverPosition or v333.DropoffPosition
2097 | 			else
2098 | 				v340 = v333.PickupPosition
2099 | 			end
2100 | 			local v341 = v338.X
2101 | 			local v342 = v338.Z
2102 | 			local v343 = Vector3.new(v341, 0, v342)
2103 | 			local v344 = v340.X
2104 | 			local v345 = v340.Z
2105 | 			local v346 = (v343 - Vector3.new(v344, 0, v345)).Magnitude
...
2111 | 					v339 = not v333.DeliveryBusy
2112 | 				else
2113 | 					v339 = v347
2114 | 				end
2115 | 			end
2116 | 			v332.PrimaryActionBtn.Interactable = v339
2117 | 			v332.PrimaryActionBtn.AutoButtonColor = v339
2118 | 			if v334 == v_u_5.JobState.ToPickup then
2119 | 				local v348 = v332.PrimaryActionBtn
2120 | 				local v349
2121 | 				if v347 then
2122 | 					v349 = v_u_4.COLORS.PickupBlue
2123 | 				else
2124 | 					v349 = Color3.fromRGB(100, 116, 139)
2125 | 				end
2126 | 				v348.BackgroundColor3 = v349
2127 | 				local v350 = v332.PrimaryActionBtn
2128 | 				local v351
2129 | 				if v347 then
2130 | 					v351 = v333.ServiceType == "Rojek" and "BERHENTI DI DEPAN PENUMPANG" or "BERHENTI DI LOKASI PICKUP"
2131 | 				else
2132 | 					v351 = string.format("MENUJU PICKUP (%.0f m)", v346)
2133 | 				end
2134 | 				v350.Text = v351
2135 | 				return
2136 | 			elseif v334 == v_u_5.JobState.PickupProcessing then
2137 | 				local v352
2138 | 				if v333.PrepFinishesAt then
2139 | 					local v353 = v333.PrepFinishesAt - workspace:GetServerTimeNow()
2140 | 					local v354 = math.ceil(v353)
2141 | 					v352 = math.max(0, v354)
2142 | 				else
2143 | 					v352 = 0
2144 | 				end
2145 | 				v332.PrimaryActionBtn.BackgroundColor3 = Color3.fromRGB(217, 119, 6)
2146 | 				v332.PrimaryActionBtn.Text = string.format("MENYIAPKAN PESANAN... (%ds)", v352)
2147 | 				return
2148 | 			elseif v334 == v_u_5.JobState.AtPickup then
2149 | 				v332.PrimaryActionBtn.BackgroundColor3 = v_u_4.COLORS.DropoffOrange
2150 | 				if v333.ServiceType == "Rojek" then
2151 | 					if v333.ServiceType == "Rojek" then
2152 | 						v332.PrimaryActionBtn.Text = "PENUMPANG SEDANG NAIK..."
2153 | 						return
2154 | 					elseif v333.ServiceType == "Rofood" then
2155 | 						v332.PrimaryActionBtn.Text = "AMBIL MAKANAN"
2156 | 						return
...
2173 | 						v357 = false
2174 | 					else
2175 | 						v357 = v356.SeatPart ~= nil
2176 | 					end
2177 | 					v355.Text = v357 and "TURUN DARI MOTOR DULU" or "JALAN KE TITIK HIJAU"
2178 | 					return
2179 | 				end
2180 | 			elseif v334 == v_u_5.JobState.ToDropoff then
2181 | 				local v358 = v332.PrimaryActionBtn
2182 | 				local v359
2183 | 				if v347 then
2184 | 					v359 = v_u_4.COLORS.PrimaryGreen
2185 | 				else
2186 | 					v359 = Color3.fromRGB(100, 116, 139)
2187 | 				end
2188 | 				v358.BackgroundColor3 = v359
2189 | 				v332.PrimaryActionBtn.Text = v339 and "SERAHKAN PESANAN" or (v347 and "BERHENTI DI DEPAN TUJUAN" or string.format("MENUJU TUJUAN (%.0f m)", v346))
2190 | 			elseif v334 == v_u_5.JobState.AtDropoff then
2191 | 				v332.PrimaryActionBtn.BackgroundColor3 = v_u_4.COLORS.PrimaryGreen
2192 | 				if v333.ServiceType ~= "Rojek" and v333.DeliveryBusy then
2193 | 					v332.PrimaryActionBtn.BackgroundColor3 = Color3.fromRGB(100, 116, 139)
2194 | 					v332.PrimaryActionBtn.Text = "MENUNGGU PELANGGAN KELUAR..."
2195 | 					return
2196 | 				end
2197 | 				if v333.ServiceType == "Rojek" then
...
2212 | 			return
2213 | 		end
2214 | 	end,
2215 | 	["RefreshRadar"] = function() -- name: RefreshRadar
2216 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_1, (copy) v_u_10, (copy) v_u_4
2217 | 		local v360 = v_u_377.UI
2218 | 		if v360.RadarCoreBtn and v360.RadarStatusLabel then
2219 | 			local v361 = v_u_377.Availability == v_u_5.Availability.Online
2220 | 			local v362 = v_u_5.IsActiveOrder(v_u_377.JobState)
2221 | 			local v363
2222 | 			if v_u_1.LocalPlayer:GetAttribute("RoBoxBusy") == true then
2223 | 				v363 = not v361
2224 | 				if v363 then
2225 | 					v363 = not v362
2226 | 				end
2227 | 			else
2228 | 				v363 = false
2229 | 			end
2230 | 			local v364
2231 | 			if v_u_1.LocalPlayer:GetAttribute("ConvoyPartnerId") == nil then
2232 | 				v364 = false
2233 | 			else
2234 | 				v364 = not v361
2235 | 				if v364 then
2236 | 					v364 = not v362
2237 | 				end
2238 | 			end
2239 | 			local v365 = v363 or v364
2240 | 			local v366 = v_u_10.Light
2241 | 			local v367, v368
2242 | 			if v_u_377.JobState == v_u_5.JobState.OfferPending then
2243 | 				v367 = "Ada Order Masuk!"
2244 | 				v368 = "Cek penawaran dan terima sebelum habis waktu"
2245 | 			elseif v362 then
2246 | 				v367 = "Sedang Antar Order"
2247 | 				v368 = "Selesaikan order yang sedang jalan"
2248 | 			elseif v361 then
2249 | 				v367 = "Sedang Narik"
...
2296 | 					end
2297 | 					v375.Color = v376
2298 | 				end
2299 | 			end
2300 | 		end
2301 | 	end
2302 | }
2303 | v_u_1.LocalPlayer:GetAttributeChangedSignal("RoBoxBusy"):Connect(function()
2304 | 	-- upvalues: (copy) v_u_377
2305 | 	v_u_377.RefreshRadar()
2306 | end)
2307 | v_u_1.LocalPlayer:GetAttributeChangedSignal("ConvoyPartnerId"):Connect(function()
2308 | 	-- upvalues: (copy) v_u_377
2309 | 	v_u_377.RefreshRadar()
2310 | end)
2311 | function v_u_377.ApplyServerState(p378) -- name: ApplyServerState
2312 | 	-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_8, (copy) v_u_10, (copy) v_u_4
2313 | 	if type(p378) == "table" then
2314 | 		if p378.Version and p378.Version < v_u_377.CurrentStateVersion then
2315 | 			return
2316 | 		else
2317 | 			local v379 = v_u_377.JobState
2318 | 			local v380 = v_u_377.CurrentOrder
2319 | 			if v380 then
2320 | 				v380 = v_u_377.CurrentOrder.OrderId
2321 | 			end
2322 | 			local v381 = v_u_377.Profile
2323 | 			local v382
2324 | 			if v381 then
2325 | 				v382 = v381.Balance
2326 | 			else
2327 | 				v382 = v381
2328 | 			end
2329 | 			if v381 then
2330 | 				v381 = v381.Level
2331 | 			end
2332 | 			v_u_377.CurrentStateVersion = p378.Version or v_u_377.CurrentStateVersion
2333 | 			v_u_377.Availability = p378.Availability or v_u_5.Availability.Offline
2334 | 			v_u_377.JobState = p378.JobState or v_u_5.JobState.None
2335 | 			v_u_377.Profile = p378.Profile or v_u_377.Profile
2336 | 			v_u_377.CurrentOrder = p378.CurrentOrder
2337 | 			v_u_377.ChatMessages = p378.ChatMessages or {}
2338 | 			v_u_377.RefreshQuickChats()
2339 | 			if v_u_377.OnStateChanged and v_u_377.Profile then
2340 | 				v_u_377.OnStateChanged({
2341 | 					["JobState"] = v379,
2342 | 					["Balance"] = v382,
2343 | 					["Level"] = v381
2344 | 				}, {
2345 | 					["JobState"] = v_u_377.JobState,
2346 | 					["Balance"] = v_u_377.Profile.Balance,
2347 | 					["Level"] = v_u_377.Profile.Level
2348 | 				})
2349 | 			end
2350 | 			if v_u_377.OnOrderState then
2351 | 				local v383 = v_u_377.OnOrderState
2352 | 				local v384
2353 | 				if v_u_5.IsActiveOrder(v_u_377.JobState) and v_u_377.CurrentOrder then
2354 | 					v384 = v_u_377.CurrentOrder.OrderId
2355 | 				else
2356 | 					v384 = nil
2357 | 				end
2358 | 				v383(v384)
2359 | 			end
2360 | 			v_u_377.CancelPenaltyPreview = p378.CancelPenaltyPreview or 0
2361 | 			local v385 = v_u_377.UI
...
2436 | 						v406 = v394.Green
2437 | 					else
2438 | 						v406 = v394.Muted
2439 | 					end
2440 | 					v405.ImageColor3 = v406
2441 | 				end
2442 | 			end
2443 | 			local _ = v_u_377.Availability == v_u_5.Availability.Online
2444 | 			local v407 = v_u_5.IsActiveOrder(v_u_377.JobState)
2445 | 			v_u_377.RefreshRadar()
2446 | 			if v_u_377.PhoneController then
2447 | 				v_u_377.PhoneController.SetBadgeVisible(v_u_377.JobState == v_u_5.JobState.OfferPending and true or v407)
2448 | 				v_u_377.PhoneController.SetAttention(v_u_377.JobState == v_u_5.JobState.OfferPending)
2449 | 			end
2450 | 			if v_u_377.JobState == v_u_5.JobState.OfferPending and v_u_377.CurrentOrder then
2451 | 				local v408 = v_u_377.CurrentOrder
2452 | 				v385.IncServiceTag.Text = string.upper(v408.ServiceType)
2453 | 				v385.IncPriceLabel.Text = v_u_8.FormatRp(v408.LockedFare)
2454 | 				local v409 = v385.IncCustomerLabel
2455 | 				local v410 = v408.CustomerName
2456 | 				v409.Text = "Pelanggan: " .. tostring(v410) .. (not v408.TraitLabel and "" or "  \226\128\162  " .. v408.TraitLabel) .. (v408.IsPremium and "  \226\128\162  Premium" or "") .. (not v408.RaceRival and "" or "  \226\128\162  BALAPAN vs " .. v408.RaceRival) .. ((v408.DeliveredBefore or 0) <= 0 and "" or "  \226\128\162  " .. v408.DeliveredBefore .. "x antar")
2457 | 				local v411 = v385.IncDistancesLabel
2458 | 				local v412 = string.format
2459 | 				local v413 = v408.DriverToPickupKm
2460 | 				local v414 = tonumber(v413) or 0.1
2461 | 				local v415 = v408.DeliveryDistanceKm
2462 | 				v411.Text = v412("Jarak ke Pickup: %.1f km  \226\128\162  Jarak Antar: %.1f km", v414, tonumber(v415) or 0.1)
2463 | 				local v416 = v385.IncPickupLabel
2464 | 				local v417 = v408.PickupDisplayName
2465 | 				v416.Text = "PICKUP: " .. tostring(v417)
2466 | 				local v418 = v385.IncDropoffLabel
2467 | 				local v419 = v408.DropoffDisplayName
2468 | 				v418.Text = "TUJUAN: " .. tostring(v419)
2469 | 				if v408.Items and #v408.Items > 0 then
2470 | 					local v420 = {}
2471 | 					for _, v421 in ipairs(v408.Items) do
2472 | 						local v422 = v421.Formatted
2473 | 						local v423 = "\226\128\162 " .. tostring(v422)
2474 | 						table.insert(v420, v423)
...
2476 | 					v385.IncItemsLabel.Text = "Rincian Barang:\n" .. table.concat(v420, "\n")
2477 | 				else
2478 | 					v385.IncItemsLabel.Text = "Layanan antar jemput penumpang."
2479 | 				end
2480 | 				v_u_377.ShowPage("Dashboard")
2481 | 				v_u_377.OpenModal("PenawaranOrder")
2482 | 				return
2483 | 			elseif v407 and v_u_377.CurrentOrder then
2484 | 				local v424 = v_u_377.CurrentOrder
2485 | 				local v425 = v380 ~= v424.OrderId and true or not v_u_5.IsActiveOrder(v379)
2486 | 				local v426 = v385.ActiveCustInitial
2487 | 				local v427 = string.upper
2488 | 				local v428 = v424.CustomerName or "P"
2489 | 				v426.Text = v427((string.sub(v428, 1, 1)))
2490 | 				if v424.ServiceType == "Rosend" and (v424.SenderName and v424.RecipientName) then
2491 | 					v385.ActiveCustName.Text = string.format("%s \226\134\146 %s", v424.SenderName, v424.RecipientName)
...
2493 | 					local v429 = v385.ActiveCustName
2494 | 					local v430 = v424.CustomerName
2495 | 					v429.Text = "Pelanggan: " .. tostring(v430)
2496 | 				end
2497 | 				local v431 = v385.ChatCustTitle
2498 | 				local v432 = v424.CustomerName
2499 | 				v431.Text = tostring(v432)
2500 | 				local v433 = v_u_5.IsPickedUp(v_u_377.JobState) and "Pengantaran" or "Menuju Pickup"
2501 | 				v385.ActiveServiceLabel.Text = string.format("%s \226\128\162 %s", v424.ServiceType, v433)
2502 | 				v385.ActivePriceLabel.Text = v_u_8.FormatRp(v424.LockedFare)
2503 | 				local v434 = v_u_5.IsPickedUp(v_u_377.JobState)
2504 | 				v385.ActivePickupTitle.Text = v434 and "PICKUP (SELESAI \226\156\147)" or "TITIK PICKUP"
2505 | 				local v435 = v385.ActivePickupTitle
2506 | 				local v436
2507 | 				if v434 then
2508 | 					v436 = v_u_4.COLORS.PrimaryGreen
2509 | 				else
2510 | 					v436 = v_u_4.COLORS.PickupBlue
2511 | 				end
2512 | 				v435.TextColor3 = v436
2513 | 				local v437 = v385.ActivePickupAddress
2514 | 				local v438 = v424.PickupDisplayName
2515 | 				v437.Text = tostring(v438)
2516 | 				local v439 = v385.ActiveDropoffAddress
2517 | 				local v440 = v424.DropoffDisplayName
2518 | 				v439.Text = tostring(v440)
2519 | 				if v424.Items and #v424.Items > 0 then
2520 | 					v385.ActiveItemsBox.Visible = true
2521 | 					local v441 = { "Rincian Pesanan / Barang:" }
2522 | 					for _, v442 in ipairs(v424.Items) do
2523 | 						local v443 = v442.Formatted
2524 | 						local v444 = "\226\156\147 " .. tostring(v443)
2525 | 						table.insert(v441, v444)
2526 | 					end
2527 | 					v385.ActiveItemsText.Text = table.concat(v441, "\n")
2528 | 				else
2529 | 					v385.ActiveItemsBox.Visible = false
2530 | 				end
2531 | 				v_u_377.ShowPage("OrderAktif")
2532 | 				if v379 == v_u_5.JobState.OfferPending then
2533 | 					v_u_377.OpenModal(nil)
2534 | 				end
2535 | 				if v_u_377.MapController then
2536 | 					v_u_377.MapController.UpdateOrderAndState(v424, v_u_377.JobState, v425)
2537 | 					if p378.ActiveRoute then
2538 | 						v_u_377.MapController.SetRoute(p378.ActiveRoute)
2539 | 					end
2540 | 				end
2541 | 				if v_u_377.NavigationController then
2542 | 					v_u_377.NavigationController.UpdateOrderState(v424, v_u_377.JobState)
2543 | 					if p378.ActiveRoute then
2544 | 						v_u_377.NavigationController.SetRoute(p378.ActiveRoute)
2545 | 					end
2546 | 				end
2547 | 				v_u_377.RefreshActionButtonRealtime()
2548 | 				return
2549 | 			else
2550 | 				if v_u_377.MapController then
2551 | 					v_u_377.MapController.UpdateOrderAndState(nil, v_u_5.JobState.None, false)
2552 | 				end
2553 | 				if v_u_377.NavigationController then
2554 | 					v_u_377.NavigationController.UpdateOrderState(nil, v_u_5.JobState.None, p378.FacilityTargetLocationId)
2555 | 					if p378.ActiveRoute then
2556 | 						v_u_377.NavigationController.SetRoute(p378.ActiveRoute)
2557 | 					end
2558 | 				end
2559 | 				local v445 = p378.LastCompletionResult
2560 | 				if v445 and (v445.OrderId and v445.OrderId ~= v_u_377.ShownCompletionOrderId) then
2561 | 					v_u_377.ShownCompletionOrderId = v445.OrderId
...
2601 | 	v_u_377.HudController = p459.HudController
2602 | 	v_u_377.PanelsController = p459.PanelsController
2603 | 	v_u_377.BuildUI(v_u_377.Container)
2604 | 	local v_u_460 = 0
2605 | 	v_u_2.RenderStepped:Connect(function(p461)
2606 | 		-- upvalues: (ref) v_u_377, (ref) v_u_5, (ref) v_u_460, (ref) v_u_4
2607 | 		local v462
2608 | 		if v_u_377.Availability == v_u_5.Availability.Online then
2609 | 			v462 = v_u_377.JobState == v_u_5.JobState.None
2610 | 		else
2611 | 			v462 = false
2612 | 		end
2613 | 		if v_u_377.UI.RadarWaves then
2614 | 			if v462 then
2615 | 				v_u_460 = (v_u_460 + p461 * 0.55) % 1
2616 | 				for v463, v464 in ipairs(v_u_377.UI.RadarWaves) do
...
2622 | 				end
2623 | 			else
2624 | 				for _, v467 in ipairs(v_u_377.UI.RadarWaves) do
2625 | 					v467.Frame.Visible = false
2626 | 				end
2627 | 			end
2628 | 		end
2629 | 		if v_u_377.JobState == v_u_5.JobState.OfferPending and v_u_377.CurrentOrder then
2630 | 			local v468 = (v_u_377.CurrentOrder.ExpiresAt or 0) - workspace:GetServerTimeNow()
2631 | 			local v469 = math.max(0, v468)
2632 | 			local v470 = v469 / v_u_4.OFFER_DURATION
2633 | 			local v471 = math.clamp(v470, 0, 1)
2634 | 			if v_u_377.UI.OfferTimerBar then
2635 | 				v_u_377.UI.OfferTimerBar.Size = UDim2.new(v471, 0, 1, 0)
2636 | 			end
2637 | 			if v_u_377.UI.IncCountdownLabel then
2638 | 				v_u_377.UI.IncCountdownLabel.Text = string.format("%d dtk", (math.ceil(v469)))
2639 | 			end
2640 | 		end
2641 | 		if v_u_5.IsActiveOrder(v_u_377.JobState) then
2642 | 			v_u_377.RefreshActionButtonRealtime()
2643 | 		end
2644 | 	end)
2645 | end
2646 | return v_u_377
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.BusinessController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=99077
----- BEGIN RELEVANT SOURCE EXCERPTS -----
0001 | local v_u_1 = game:GetService("Players")
0002 | local v_u_2 = game:GetService("ReplicatedStorage")
0003 | local v_u_3 = game:GetService("RunService")
0004 | local v_u_4 = game:GetService("TweenService")
0005 | local v_u_5 = game:GetService("ProximityPromptService")
0006 | local v_u_6 = game:GetService("Workspace")
0007 | local v_u_7 = require(v_u_2.Rojek.Shared.BusinessConfig)
0008 | local v8 = require(v_u_2.Rojek.Shared.CurrencyFormatter)
0009 | local v_u_9 = require(v_u_2.Rojek.Shared.RebelModelBuilder)
0010 | local v_u_10 = require(script.Parent:WaitForChild("UITheme"))
0011 | local v_u_11 = require(script.Parent:WaitForChild("PanelKit"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("NotificationController"))
...
0039 | 		return
0040 | 	else
0041 | 		v_u_25 = true
0042 | 		local v31
0043 | 		if v_u_17 then
0044 | 			local function v32()
0045 | 				-- upvalues: (ref) v_u_17, (copy) p_u_29, (copy) p_u_30
0046 | 				return v_u_17:InvokeServer(p_u_29, p_u_30)
0047 | 			end
0048 | 			local v33
0049 | 			v33, v31 = pcall(v32)
0050 | 			if not v33 or type(v31) ~= "table" then
0051 | 				v31 = nil
0052 | 			end
0053 | 		else
...
0683 | 					if v173 % 5 == 0 and not (v_u_25 or v_u_55) then
0684 | 						local v174
0685 | 						if v_u_17 then
0686 | 							local v_u_175 = "Snapshot"
0687 | 							local v_u_176 = nil
0688 | 							local function v177()
0689 | 								-- upvalues: (ref) v_u_17, (copy) v_u_175, (copy) v_u_176
0690 | 								return v_u_17:InvokeServer(v_u_175, v_u_176)
0691 | 							end
0692 | 							local v178
0693 | 							v178, v174 = pcall(v177)
0694 | 							if not v178 or type(v174) ~= "table" then
0695 | 								v174 = nil
0696 | 							end
0697 | 						else
...
0754 | 		if v195:IsA("BasePart") then
0755 | 			v195.Anchored = true
0756 | 			v195.CanCollide = false
0757 | 			v195.CanQuery = false
0758 | 			v195.CanTouch = false
0759 | 			v195.CastShadow = false
0760 | 			v195.Massless = true
0761 | 			v195:SetAttribute("BaseT", v195.Transparency)
0762 | 		elseif v195:IsA("Decal") then
0763 | 			v195:SetAttribute("BaseT", v195.Transparency)
0764 | 		else
0765 | 			if not (v195:IsA("LuaSourceContainer") or (v195:IsA("ProximityPrompt") or (v195:IsA("Sound") or v195:IsA("BillboardGui")))) then
0766 | 				continue
0767 | 			end
0768 | 			v195:Destroy()
0769 | 		end
0770 | 	end
0771 | end
0772 | local function v_u_204(p197, p198, p199) -- name: fade
...
0778 | 			v202.CanCollide = p198
0779 | 		end
0780 | 		for _, v203 in ipairs(v201:GetDescendants()) do
0781 | 			if not (v203:IsA("BasePart") or v203:IsA("Decal")) or v203.Name == "HumanoidRootPart" then
0782 | 				continue
0783 | 			end
0784 | 			v_u_4:Create(v203, v200, {
0785 | 				["Transparency"] = not p198 and 1 or (v203:GetAttribute("BaseT") or 0)
0786 | 			}):Play()
0787 | 		end
0788 | 	end
0789 | end
0790 | local function v_u_210(p205, p206) -- name: setVisible
0791 | 	for _, v207 in ipairs(p205) do
0792 | 		local v208 = v207:FindFirstChild("Collider")
0793 | 		if v208 and v208:IsA("BasePart") then
0794 | 			v208.CanCollide = p206
0795 | 		end
0796 | 		for _, v209 in ipairs(v207:GetDescendants()) do
0797 | 			if not (v209:IsA("BasePart") or v209:IsA("Decal")) or v209.Name == "HumanoidRootPart" then
0798 | 				continue
0799 | 			end
0800 | 			v209.Transparency = p206 and (v209:GetAttribute("BaseT") or 0) or 1
0801 | 		end
0802 | 	end
0803 | end
0804 | local v_u_211 = {
0805 | 	["Left Arm"] = {
0806 | 		["Name"] = "Left Arm",
0807 | 		["Pivot"] = nil,
...
0840 | 	v222.Size = p217
0841 | 	v222.CFrame = p218
0842 | 	v222.Color = p219
0843 | 	v222.Material = p220 or Enum.Material.SmoothPlastic
0844 | 	v222.TopSurface = Enum.SurfaceType.Smooth
0845 | 	v222.BottomSurface = Enum.SurfaceType.Smooth
0846 | 	if p221 then
0847 | 		v222:SetAttribute("Follow", p221)
0848 | 	end
0849 | 	v222.Parent = p215
0850 | 	return v222
0851 | end
0852 | local function v_u_235(p224) -- name: dressWorker
0853 | 	-- upvalues: (copy) v_u_223
0854 | 	local v225 = p224:FindFirstChild("Torso")
...
0912 | 		v251.Size = v249
0913 | 		v251.CFrame = v250
0914 | 		v251.Color = v239
0915 | 		v251.Material = Enum.Material.SmoothPlastic
0916 | 		v251.TopSurface = Enum.SurfaceType.Smooth
0917 | 		v251.BottomSurface = Enum.SurfaceType.Smooth
0918 | 		v251.Parent = p237
0919 | 		v251:SetAttribute("Accent", true)
0920 | 		local v252 = v242.Z + 0.16
0921 | 		local v253 = Vector3.new(1.1, 0.2, v252)
0922 | 		local v254 = v241 * CFrame.new(0, v242.Y / 2 - 0.06, 0)
0923 | 		local v255 = Instance.new("Part")
0924 | 		v255.Name = "JacketCollar"
0925 | 		v255.Size = v253
0926 | 		v255.CFrame = v254
0927 | 		v255.Color = v239
0928 | 		v255.Material = Enum.Material.SmoothPlastic
0929 | 		v255.TopSurface = Enum.SurfaceType.Smooth
0930 | 		v255.BottomSurface = Enum.SurfaceType.Smooth
0931 | 		v255.Parent = p237
0932 | 		v255:SetAttribute("Accent", true)
0933 | 		local v256 = v242.X + 0.14
0934 | 		local v257 = v242.Z + 0.14
0935 | 		local v258 = Vector3.new(v256, 0.14, v257)
0936 | 		local v259 = v241 * CFrame.new(0, -v242.Y / 2 + 0.1, 0)
0937 | 		local v260 = Instance.new("Part")
0938 | 		v260.Name = "JacketHem"
0939 | 		v260.Size = v258
0940 | 		v260.CFrame = v259
0941 | 		v260.Color = v239
0942 | 		v260.Material = Enum.Material.SmoothPlastic
0943 | 		v260.TopSurface = Enum.SurfaceType.Smooth
0944 | 		v260.BottomSurface = Enum.SurfaceType.Smooth
0945 | 		v260.Parent = p237
0946 | 		v260:SetAttribute("Accent", true)
0947 | 	end
0948 | 	for _, v261 in ipairs({ "Left Arm", "Right Arm" }) do
0949 | 		local v262 = p237:FindFirstChild(v261)
0950 | 		if not v262 then
0951 | 			continue
0952 | 		end
0953 | 		local v263 = v262.CFrame
...
0956 | 		local v266 = v264.X + 0.08
0957 | 		local v267 = v264.Y - 0.3
0958 | 		local v268 = v264.Z + 0.08
0959 | 		v265(p237, "Sleeve", Vector3.new(v266, v267, v268), v263 * CFrame.new(0, 0.15, 0), v_u_236, Enum.Material.Fabric, v261)
0960 | 		local v269 = v_u_223
0961 | 		local v270 = v264.X + 0.12
0962 | 		local v271 = v264.Z + 0.12
0963 | 		v269(p237, "Cuff", Vector3.new(v270, 0.18, v271), v263 * CFrame.new(0, -v264.Y / 2 + 0.36, 0), v239, nil, v261):SetAttribute("Accent", true)
0964 | 		local v272 = v_u_223
0965 | 		local v273 = v264.X + 0.12
0966 | 		local v274 = v264.Z + 0.12
0967 | 		v272(p237, "Shoulder", Vector3.new(v273, 0.16, v274), v263 * CFrame.new(0, v264.Y / 2 - 0.25, 0), v239, nil, v261):SetAttribute("Accent", true)
0968 | 	end
0969 | 	local v275 = p237:FindFirstChild("Head")
0970 | 	if v275 then
0971 | 		local v276 = v275.CFrame
0972 | 		local v277 = v276 * CFrame.new(0, 0.2, 0.03)
0973 | 		local v278 = Instance.new("Part")
0974 | 		v278.Name = "Helmet"
0975 | 		v278.Size = Vector3.new(1.5, 1.35, 1.5)
0976 | 		v278.CFrame = v277
0977 | 		v278.Color = v239





ROJEK SIMULATOR DEEP TARGETED DIAGNOSTIC | v4.0.0
UTC=2026-12-09 20:35:52
PlaceId=132183479688792 | GameId=10773797495 | JobId=1dfd6b30-4a60-4ffa-975a-b8e091c26ff3
Player=Kertia911 | UserId=8861459559
READ ONLY: no remotes invoked, no input simulation, no value edits, no movement.

[TARGETED MODULE SOURCE]
Source API: decompile available
ModuleScripts found=168
Target HudController = 1
Target PanelsController = 1
Target MotorArrivalController = 1
Target AutoDriveController = 1
Target HolderPhoneView = 1
Target OrderWaitController = 1
Target OfferPopupController = 1
Target CustomerChatController = 1
Target NavigationController = 1
Target OrderStatusController = 1
Target CustomerToastController = 1
Target OrderDuoController = 1

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AutoDriveController
SOURCE_MODE=FULL | DecompiledLength=13961
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = game:GetService("Players")
0002 | local v2 = game:GetService("ReplicatedStorage")
0003 | local v_u_3 = game:GetService("RunService")
0004 | local v_u_4 = game:GetService("Workspace")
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
0017 | local v_u_10 = {}
0018 | local function v_u_27(p11) -- name: roadWidthAt
0019 | 	-- upvalues: (copy) v_u_5
0020 | 	local v12 = (1 / 0)
0021 | 	local v13 = 0
0022 | 	for _, v14 in ipairs(v_u_5.Roads) do
0023 | 		local v15 = v14.A
0024 | 		local v16 = v15.X
0025 | 		local v17 = v15.Z
0026 | 		local v18 = Vector3.new(v16, 0, v17)
0027 | 		local v19 = v14.B
0028 | 		local v20 = v19.X
0029 | 		local v21 = v19.Z
0030 | 		local v22 = Vector3.new(v20, 0, v21) - v18
0031 | 		local v23 = v22:Dot(v22)
0032 | 		local v24
0033 | 		if v23 > 0 then
0034 | 			local v25 = (p11 - v18):Dot(v22) / v23
0035 | 			v24 = math.clamp(v25, 0, 1)
0036 | 		else
0037 | 			v24 = 0
0038 | 		end
0039 | 		local v26 = (p11 - (v18 + v22 * v24)).Magnitude
0040 | 		if v26 >= v12 then
0041 | 			continue
0042 | 		end
0043 | 		v13 = v14.Width or 0
0044 | 		v12 = v26
0045 | 	end
0046 | 	return v12 >= 20 and 0 or v13
0047 | end
0048 | function v_u_10.Init(p_u_28, p_u_29, p_u_30) -- name: Init
0049 | 	-- upvalues: (copy) v_u_1, (copy) v_u_27, (copy) v_u_5, (copy) v_u_6, (copy) v_u_8, (copy) v_u_9, (copy) v_u_4, (copy) v_u_7, (copy) v_u_10, (copy) v_u_3
0050 | 	local v_u_31 = v_u_1.LocalPlayer
0051 | 	local v_u_32 = false
0052 | 	local v_u_33 = {}
0053 | 	local v_u_34 = nil
0054 | 	local v_u_35 = 1
0055 | 	local v_u_36 = 0
0056 | 	local v_u_37 = 0
0057 | 	local v_u_38 = 0
0058 | 	local v_u_39 = nil
0059 | 	local v_u_40 = 0
0060 | 	local v_u_41 = 1
0061 | 	local v_u_42 = 0
0062 | 	local v_u_43 = RaycastParams.new()
0063 | 	v_u_43.FilterType = Enum.RaycastFilterType.Exclude
0064 | 	local function v_u_67(p44, p45) -- name: laneOf
0065 | 		-- upvalues: (ref) v_u_27
0066 | 		local v46 = {}
0067 | 		for v47, v60 in ipairs(p44) do
0068 | 			local v49 = p44[v47 - 1] or v60
0069 | 			local v50 = (p44[v47 + 1] or v60) - v49
0070 | 			local v51 = v50.X
0071 | 			local v52 = v50.Z
0072 | 			local v53 = Vector3.new(v51, 0, v52)
0073 | 			local v54 = v_u_27
0074 | 			local v55 = v60.X
0075 | 			local v56 = v60.Z
0076 | 			local v57 = v54((Vector3.new(v55, 0, v56)))
0077 | 			if v53.Magnitude > 0.1 and v57 >= 14 then
0078 | 				local v58 = (Vector3.new(0, 1, 0)):Cross(v53.Unit)
0079 | 				local v59 = v57 / 4
0080 | 				local v60 = v60 + v58 * math.min(3.6, v59)
0081 | 			end
0082 | 			local v61 = v60.X
0083 | 			local v62 = v60.Z
0084 | 			local v63 = Vector3.new(v61, 0, v62)
0085 | 			table.insert(v46, v63)
0086 | 		end
0087 | 		if p45 then
0088 | 			local v64 = p45.X
0089 | 			local v65 = p45.Z
0090 | 			local v66 = Vector3.new(v64, 0, v65)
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
0105 | 				v71 = v70.Id or v70.LocationId
0106 | 			else
0107 | 				v71 = v70
0108 | 			end
0109 | 			if v70 then
0110 | 				v70 = v70.InteractionPosition or v70.WorldPosition
0111 | 			end
0112 | 			if not (v71 and v70) then
0113 | 				continue
0114 | 			end
0115 | 			local v72 = v70.X
0116 | 			local v73 = v70.Z
0117 | 			local v74 = Vector3.new(v72, 0, v73)
0118 | 			local v75 = p68.X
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
0129 | 			table.remove(v80)
0130 | 			return v80
0131 | 		end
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
0152 | 				v_u_34 = v91
0153 | 				v_u_33 = v_u_67(v86, v85)
0154 | 				v_u_35 = 1
0155 | 			end
0156 | 			local v92 = v85.X
0157 | 			local v93 = v85.Z
0158 | 			return Vector3.new(v92, 0, v93)
0159 | 		end
0160 | 		local v94, v95, v96
0161 | 		if #v_u_33 < 2 or v_u_35 >= #v_u_33 - 1 then
0162 | 			v94 = true
0163 | 			if v94 and v_u_36 <= os.clock() then
0164 | 				v_u_36 = os.clock() + 2
0165 | 				v95 = v_u_81(p82)
0166 | 				if v95 then
0167 | 					v96 = os.clock
0168 | 					v_u_34 = "wander" .. tostring(v96())
0169 | 					v_u_33 = v_u_67(v95, nil)
0170 | 					v_u_35 = 1
0171 | 				end
0172 | 			end
0173 | 			return nil
0174 | 		else
0175 | 			if v_u_34 then
0176 | 				local v97 = v_u_34
0177 | 				if string.sub(v97, 1, 6) ~= "wander" then
0178 | 					v94 = true
0179 | 					if v94 and v_u_36 <= os.clock() then
0180 | 						v_u_36 = os.clock() + 2
0181 | 						v95 = v_u_81(p82)
0182 | 						if v95 then
0183 | 							v96 = os.clock
0184 | 							v_u_34 = "wander" .. tostring(v96())
0185 | 							v_u_33 = v_u_67(v95, nil)
0186 | 							v_u_35 = 1
0187 | 						end
0188 | 					end
0189 | 					return nil
0190 | 				end
0191 | 				v94 = (v_u_33[#v_u_33] - p82).Magnitude < 25
0192 | 			else
0193 | 				v94 = (v_u_33[#v_u_33] - p82).Magnitude < 25
0194 | 			end
0195 | 			if v94 and v_u_36 <= os.clock() then
0196 | 				v_u_36 = os.clock() + 2
0197 | 				v95 = v_u_81(p82)
0198 | 				if v95 then
0199 | 					v96 = os.clock
0200 | 					v_u_34 = "wander" .. tostring(v96())
0201 | 					v_u_33 = v_u_67(v95, nil)
0202 | 					v_u_35 = 1
0203 | 				end
0204 | 			end
0205 | 			return nil
0206 | 		end
0207 | 	end
0208 | 	local function v_u_115(p99, p100) -- name: pointAhead
0209 | 		-- upvalues: (ref) v_u_35, (ref) v_u_33
0210 | 		while v_u_35 < #v_u_33 - 1 do
0211 | 			local v101 = v_u_33[v_u_35]
0212 | 			local v102 = v_u_33[v_u_35 + 1] - v101
0213 | 			if (v102.Magnitude <= 0 and 1 or (p99 - v101):Dot(v102) / v102:Dot(v102)) < 1 then
0214 | 				break
0215 | 			end
0216 | 			v_u_35 = v_u_35 + 1
0217 | 		end
0218 | 		local v103 = v_u_33[v_u_35]
0219 | 		local v104 = v_u_33
0220 | 		local v105 = v_u_35 + 1
0221 | 		local v106 = #v_u_33
0222 | 		local v107 = v104[math.min(v105, v106)] - v103
0223 | 		local v108
0224 | 		if v107.Magnitude > 0 then
0225 | 			local v109 = (p99 - v103):Dot(v107) / v107:Dot(v107)
0226 | 			v108 = math.clamp(v109, 0, 1)
0227 | 		else
0228 | 			v108 = 1
0229 | 		end
0230 | 		local v110 = v103 + v107 * v108
0231 | 		local v111 = v_u_35
0232 | 		while true do
0233 | 			local v112 = v_u_33[v111 + 1]
0234 | 			if not v112 then
0235 | 				break
0236 | 			end
0237 | 			local v113 = (v112 - v110).Magnitude
0238 | 			if p100 <= v113 then
0239 | 				local v114 = (v112 - v110).Unit
0240 | 				return v110 + v114 * p100, v114
0241 | 			end
0242 | 			p100 = p100 - v113
0243 | 			v111 = v111 + 1
0244 | 			v110 = v112
0245 | 		end
0246 | 		if v107.Magnitude > 0 then
0247 | 			return v110, v107.Unit
0248 | 		else
0249 | 			return v110, Vector3.new(0, 0, 1)
0250 | 		end
0251 | 	end
0252 | 	local function v_u_138(p116, p117, p118, p119) -- name: roomAhead
0253 | 		-- upvalues: (ref) v_u_4, (copy) v_u_31, (copy) v_u_43, (ref) v_u_7, (ref) v_u_10
0254 | 		local v120 = v_u_4:FindFirstChild("RojekRuntime")
0255 | 		local v121 = { p116, v_u_4.Terrain }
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
0274 | 			table.insert(v121, v124)
0275 | 		end
0276 | 		v_u_43.FilterDescendantsInstances = v121
0277 | 		local v125 = v_u_4:Spherecast(p117 + Vector3.new(0, 2.4, 0) + p118 * 1.5, 1.7, p118 * p119, v_u_43)
0278 | 		local v126 = (not v125 or (v125.Normal.Y >= 0.7 or v125.Instance.Transparency >= 0.95)) and (1 / 0) or v125.Distance
0279 | 		for _, v127 in ipairs(v_u_7) do
0280 | 			local v128 = v_u_4.CurrentCamera:FindFirstChild(v127)
0281 | 			for _, v129 in ipairs(v128 and v128:GetDescendants() or {}) do
0282 | 				if not v129:IsA("BasePart") or (v129.Transparency >= 0.95 or v129.LocalTransparencyModifier >= 0.95) then
0283 | 					continue
0284 | 				end
0285 | 				local v130 = v129.Position - p117
0286 | 				local v131 = v130.Y
0287 | 				if math.abs(v131) >= 9 then
0288 | 					continue
0289 | 				end
0290 | 				local v132 = v130.X
0291 | 				local v133 = v130.Z
0292 | 				local v134 = Vector3.new(v132, 0, v133)
0293 | 				local v135 = v134:Dot(p118)
0294 | 				if v135 <= 0 or (v135 >= math.min(v126, p119) or (v134 - p118 * v135).Magnitude >= 2.2 + v129.Size.X / 2) then
0295 | 					continue
0296 | 				end
0297 | 				v126 = v135
0298 | 			end
0299 | 		end
0300 | 		local v136 = v_u_10.TrafficSim
0301 | 		if v136 and v136.IsCarAt then
0302 | 			for v137 = 4, math.min(p119, 40), 4 do
0303 | 				if v126 > v137 then
0304 | 					if not v136.IsCarAt(p117 + p118 * v137) then
0305 | 						continue
0306 | 					end
0307 | 					return v137
0308 | 				end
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
0321 | 			if v140 then
0322 | 				v140 = v140.SeatPart
0323 | 			end
0324 | 			if v140 then
0325 | 				v140 = v140.Parent
0326 | 			end
0327 | 			if not (v140 and (v140:IsA("Model") and (v140.PrimaryPart and v140:GetAttribute("EffectiveSpeed")))) then
0328 | 				v140 = nil
0329 | 			end
0330 | 			if v140 then
0331 | 				local v141 = v140.PrimaryPart
0332 | 				local v142 = v141.Position
0333 | 				local v143 = v142.X
0334 | 				local v144 = v142.Z
0335 | 				local v145 = Vector3.new(v143, 0, v144)
0336 | 				local v146 = v141.CFrame.LookVector
0337 | 				local v147 = v146.X
0338 | 				local v148 = v146.Z
0339 | 				local v149 = Vector3.new(v147, 0, v148)
0340 | 				local v150 = v149.Magnitude <= 0.01 and Vector3.new(0, 0, 1) or v149.Unit
0341 | 				if v_u_39 and p139 > 0 then
0342 | 					local v151 = v_u_42
0343 | 					local v152 = (v145 - v_u_39):Dot(v150) / p139 - v_u_42
0344 | 					local v153 = -8 * p139
0345 | 					v_u_42 = v151 + v152 * (1 - math.exp(v153))
0346 | 				end
0347 | 				v_u_39 = v145
0348 | 				local v154 = v_u_42
0349 | 				local v155 = v140:GetAttribute("EffectiveSpeed") or 40
0350 | 				local v156 = math.max(v155, 10)
0351 | 				local v157 = math.min(v156, 34)
0352 | 				local v158 = v_u_98(v145)
0353 | 				if #v_u_33 < 2 then
0354 | 					p_u_28.TouchThrottle = 0
0355 | 					p_u_28.TouchSteer = 0
0356 | 					p_u_28.KeyBrake = true
0357 | 					return
0358 | 				else
0359 | 					local v159, v160 = v_u_115(v145, math.max(v154, 0) * 0.45 + 9)
0360 | 					if os.clock() < v_u_40 then
0361 | 						v159 = v159 + (Vector3.new(0, 1, 0)):Cross(v160) * 2.6 * v_u_41
0362 | 					end
0363 | 					local v161 = v159 - v145
0364 | 					local v162
0365 | 					if v161.Magnitude > 0.5 then
0366 | 						local v163 = v161.Unit
0367 | 						local v164 = v150.X * v163.Z - v150.Z * v163.X
0368 | 						local v165 = v150.X * v163.X + v150.Z * v163.Z
0369 | 						v162 = math.atan2(v164, v165)
0370 | 					else
0371 | 						v162 = 0
0372 | 					end
0373 | 					local v166 = v162 * 2.1
0374 | 					local v167 = math.clamp(v166, -1, 1)
0375 | 					local _, v168 = v_u_115(v145, 2)
0376 | 					local _, v169 = v_u_115(v145, 26)
0377 | 					local v170 = v168.X * v169.Z - v168.Z * v169.X
0378 | 					local v171 = v168.X * v169.X + v168.Z * v169.Z
0379 | 					local v172 = math.atan2(v170, v171)
0380 | 					local v173 = math.abs(v172) / 1.5707963267948966
0381 | 					local v174 = v157 * (1 - math.clamp(v173, 0, 1) * 0.7)
0382 | 					local v175 = math.min(11, v157)
0383 | 					local v176 = math.max(v174, v175)
0384 | 					local v177 = math.abs(v162) - 0.35
0385 | 					local v178 = v176 * (1 - math.clamp(v177, 0, 1) * 0.5)
0386 | 					local v179 = (v_u_33[#v_u_33] - v145).Magnitude
0387 | 					if v158 then
0388 | 						local v180 = (v158 - v145).Magnitude
0389 | 						if v180 <= 3.5 then
0390 | 							v178 = 0
0391 | 						else
0392 | 							local v181 = 28 * (v180 - 3.5)
0393 | 							local v182 = math.sqrt(v181) + 1
0394 | 							v178 = math.min(v178, v182)
0395 | 						end
0396 | 					elseif v179 < 30 then
0397 | 						v178 = math.min(v178, 14)
0398 | 					end
0399 | 					local v183 = v154 * v154 / 28 + 7 + 6
0400 | 					local v184 = v_u_138(v140, v141.Position, v150, v183)
0401 | 					if v184 < (1 / 0) then
0402 | 						local v185 = v184 - 7
0403 | 						local v186 = math.max(v185, 0) * 28
0404 | 						local v187 = math.sqrt(v186)
0405 | 						local v188 = math.max(0, v187)
0406 | 						v178 = math.min(v178, v188)
0407 | 					end
0408 | 					local v189 = os.clock()
0409 | 					local v190
0410 | 					if v178 > 4 or v184 < 8 then
0411 | 						local v191
0412 | 						if v158 then
0413 | 							v191 = (v158 - v145).Magnitude <= 5.5
0414 | 						else
0415 | 							v191 = v158
0416 | 						end
0417 | 						v190 = not v191
0418 | 					else
0419 | 						v190 = false
0420 | 					end
0421 | 					if v190 and (math.abs(v154) < 1 and not v140:GetAttribute("MotorLocked")) then
0422 | 						v_u_37 = v_u_37 + p139
0423 | 					else
0424 | 						local v192 = v_u_37 - p139 * 2
0425 | 						v_u_37 = math.max(0, v192)
0426 | 					end
0427 | 					if v_u_37 > 2 then
0428 | 						v_u_37 = 0
0429 | 						v_u_38 = v189 + 1.4
0430 | 						v_u_41 = -v_u_41
0431 | 						v_u_40 = v_u_38 + 3
0432 | 					end
0433 | 					if v189 < v_u_38 then
0434 | 						local v193 = v_u_4:Spherecast(v141.Position + Vector3.new(0, 2.4, 0), 1.7, -v150 * 5, v_u_43)
0435 | 						if v193 and v193.Normal.Y < 0.7 then
0436 | 							v_u_38 = v189
0437 | 						end
0438 | 					end
0439 | 					if v189 < v_u_38 then
0440 | 						local v194 = v154 < -4
0441 | 						p_u_28.TouchThrottle = v194 and 0 or -0.3
0442 | 						p_u_28.TouchSteer = -v167
0443 | 						p_u_28.KeyBrake = v194
0444 | 					else
0445 | 						local v195 = false
0446 | 						local v196
0447 | 						if v178 <= 0.5 or v178 + 3 < v154 then
0448 | 							v196 = 0
0449 | 							v195 = true
0450 | 						else
0451 | 							local v197 = v178 / v156
0452 | 							v196 = math.clamp(v197, 0.08, 1)
0453 | 						end
0454 | 						p_u_28.TouchThrottle = v196
0455 | 						p_u_28.TouchSteer = math.abs(v167) <= 0.06 and 0 or v167
0456 | 						p_u_28.KeyBrake = v195
0457 | 						if v189 - (v_u_10.ShownAt or 0) > 0.25 then
0458 | 							v_u_10.ShownAt = v189
0459 | 							local v198 = v_u_31
0460 | 							local v199 = string.format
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
0471 | 				p_u_28.TouchSteer = 0
0472 | 				p_u_28.KeyBrake = false
0473 | 				return
0474 | 			end
0475 | 		else
0476 | 			if v_u_32 then
0477 | 				v_u_32 = false
0478 | 				p_u_28.TouchThrottle = 0
0479 | 				p_u_28.TouchSteer = 0
0480 | 				p_u_28.KeyBrake = false
0481 | 				v_u_33 = {}
0482 | 				v_u_34 = nil
0483 | 				v_u_39 = nil
0484 | 			end
0485 | 			return
0486 | 		end
0487 | 	end)
0488 | end
0489 | return v_u_10
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.CustomerChatController
SOURCE_MODE=FULL | DecompiledLength=3701
----- BEGIN FULL SOURCE -----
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
0011 | local v_u_8 = {}
0012 | local v_u_9 = (-1 / 0)
0013 | local v_u_10 = nil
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
0027 | 			end
0028 | 		end
0029 | 		local v13 = p11.NewMessage
0030 | 		if type(v13) == "table" and not v_u_8[v13.MessageId] then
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
0051 | 						else
0052 | 							v15 = false
0053 | 						end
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
0065 | 					local v16 = v_u_4.Unread + 1
0066 | 					v_u_4.Unread = v16
0067 | 					v_u_5.SetChatUnread(v16)
0068 | 				end
0069 | 				v_u_7.Show(v13)
0070 | 				local v17 = v_u_5.Profile
0071 | 				if v17 then
0072 | 					v17 = v_u_5.Profile.Settings
0073 | 				end
0074 | 				local v18 = v_u_3.Rules.NotificationSoundGap
0075 | 				if not v17 or v17.UISoundEnabled ~= false then
0076 | 					if os.clock() - v_u_9 < v18 then
0077 | 						return
0078 | 					end
0079 | 					v_u_9 = os.clock()
0080 | 					v_u_10:Play()
0081 | 				end
0082 | 			end
0083 | 		else
0084 | 			return
0085 | 		end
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
0107 | function v_u_4.OnChatVisibilityChanged() -- name: OnChatVisibilityChanged
0108 | 	-- upvalues: (ref) v_u_6, (ref) v_u_5, (copy) v_u_4, (ref) v_u_7
0109 | 	local v20 = v_u_6.IsOpen
0110 | 	if v20 then
0111 | 		if v_u_6.ActiveApp == "Rojek" and v_u_5.UI.ChatModal ~= nil then
0112 | 			v20 = v_u_5.UI.ChatModal.Visible
0113 | 		else
0114 | 			v20 = false
0115 | 		end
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
0145 | return v_u_4
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.CustomerToastController
SOURCE_MODE=FULL | DecompiledLength=10019
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = game:GetService("TextService")
0002 | local v_u_2 = game:GetService("UserInputService")
0003 | local v_u_3 = require(script.Parent:WaitForChild("UITheme"))
0004 | local v_u_4 = v_u_3.Color
0005 | local v_u_5 = v_u_3.Font
0006 | local v_u_6 = v_u_2.TouchEnabled and 1 or 2
0007 | local v_u_7 = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
0008 | local v_u_8 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
0009 | local v_u_9 = {
0010 | 	["Entries"] = {},
0011 | 	["Container"] = nil,
0012 | 	["Stack"] = nil,
0013 | 	["OnToastClicked"] = nil
0014 | }
0015 | local function v_u_14(p10, p11) -- name: textLines
0016 | 	-- upvalues: (copy) v_u_1, (copy) v_u_5
0017 | 	local v12 = v_u_1:GetTextSize(p10, 15, v_u_5.Medium, Vector2.new(p11, 10000)).Y / v_u_1:GetTextSize("A", 15, v_u_5.Medium, Vector2.new(p11, 100)).Y - 0.01
0018 | 	local v13 = math.ceil(v12)
0019 | 	return math.max(1, v13)
0020 | end
0021 | local function v_u_38(p15, p16, p17) -- name: setVisibility
0022 | 	-- upvalues: (copy) v_u_3
0023 | 	local v18 = p15.Card
0024 | 	local v19 = {
0025 | 		["BackgroundTransparency"] = p17 and 0.04 or 1
0026 | 	}
0027 | 	if p16 then
0028 | 		v_u_3.Tween(v18, p16, v19)
0029 | 	else
0030 | 		for v20, v21 in pairs(v19) do
0031 | 			v18[v20] = v21
0032 | 		end
0033 | 	end
0034 | 	local v22 = p15.Stroke
0035 | 	local v23 = {
0036 | 		["Transparency"] = p17 and 0.62 or 1
0037 | 	}
0038 | 	if p16 then
0039 | 		v_u_3.Tween(v22, p16, v23)
0040 | 	else
0041 | 		for v24, v25 in pairs(v23) do
0042 | 			v22[v24] = v25
0043 | 		end
0044 | 	end
0045 | 	local v26 = p15.Accent
0046 | 	local v27 = {
0047 | 		["BackgroundTransparency"] = p17 and 0 or 1
0048 | 	}
0049 | 	if p16 then
0050 | 		v_u_3.Tween(v26, p16, v27)
0051 | 	else
0052 | 		for v28, v29 in pairs(v27) do
0053 | 			v26[v28] = v29
0054 | 		end
0055 | 	end
0056 | 	local v30 = p15.Name
0057 | 	local v31 = {
0058 | 		["TextTransparency"] = p17 and 0 or 1
0059 | 	}
0060 | 	if p16 then
0061 | 		v_u_3.Tween(v30, p16, v31)
0062 | 	else
0063 | 		for v32, v33 in pairs(v31) do
0064 | 			v30[v32] = v33
0065 | 		end
0066 | 	end
0067 | 	local v34 = p15.Body
0068 | 	local v35 = {
0069 | 		["TextTransparency"] = p17 and 0 or 1
0070 | 	}
0071 | 	if p16 then
0072 | 		v_u_3.Tween(v34, p16, v35)
0073 | 	else
0074 | 		for v36, v37 in pairs(v35) do
0075 | 			v34[v36] = v37
0076 | 		end
0077 | 	end
0078 | end
0079 | local function v_u_55(p39) -- name: layout
0080 | 	-- upvalues: (copy) v_u_9, (copy) v_u_3, (copy) v_u_7
0081 | 	local v40 = v_u_9.Stack.AbsolutePosition.Y - v_u_9.ScreenGui.AbsolutePosition.Y - 8
0082 | 	local v41 = math.max(0, v40)
0083 | 	local v42 = v_u_9.Entries
0084 | 	local v43 = 3
0085 | 	while v43 > 1 do
0086 | 		local v44 = (#v42 - 1) * 7
0087 | 		for _, v45 in ipairs(v42) do
0088 | 			local v46 = v45.Lines
0089 | 			v44 = v44 + (math.min(v46, v43) * 18 + 33)
0090 | 		end
0091 | 		if v44 <= v41 then
0092 | 			break
0093 | 		end
0094 | 		v43 = v43 - 1
0095 | 	end
0096 | 	local v47 = 0
0097 | 	for _, v48 in ipairs(v42) do
0098 | 		local v49 = v48.Lines
0099 | 		local v50 = math.min(v49, v43) * 18 + 33
0100 | 		local v51 = v48.Body
0101 | 		local v52 = UDim2.new
0102 | 		local v53 = v48.Lines
0103 | 		v51.Size = v52(1, -30, 0, math.min(v53, v43) * 18)
0104 | 		v48.Card.Size = UDim2.new(1, 0, 0, v50)
0105 | 		local v54 = UDim2.new(0, 0, 1, -v47)
0106 | 		if p39 then
0107 | 			v_u_3.Tween(v48.Card, v_u_7, {
0108 | 				["Position"] = v54
0109 | 			})
0110 | 		else
0111 | 			v48.Card.Position = v54
0112 | 		end
0113 | 		v47 = v47 + (v50 + 7)
0114 | 	end
0115 | end
0116 | local function v_u_58(p56) -- name: removeEntry
0117 | 	-- upvalues: (copy) v_u_9, (copy) v_u_55
0118 | 	if p56.Alive then
0119 | 		p56.Alive = false
0120 | 		local v57 = table.find(v_u_9.Entries, p56)
0121 | 		if v57 then
0122 | 			table.remove(v_u_9.Entries, v57)
0123 | 		end
0124 | 		p56.Card:Destroy()
0125 | 		v_u_55(true)
0126 | 	end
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
0142 | 	local v62 = Instance.new("Frame")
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
0159 | 		["Text"] = nil,
0160 | 		["ZIndex"] = 152,
0161 | 		["Size"] = UDim2.new(1, -30, 0, 17),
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
0172 | 		["Position"] = nil,
0173 | 		["Font"] = nil,
0174 | 		["TextSize"] = 15,
0175 | 		["TextColor3"] = nil,
0176 | 		["TextWrapped"] = true,
0177 | 		["TextYAlignment"] = nil,
0178 | 		["Text"] = nil,
0179 | 		["ZIndex"] = 152,
0180 | 		["Position"] = UDim2.new(0, 18, 0, 25),
0181 | 		["Font"] = v_u_5.Medium,
0182 | 		["TextColor3"] = Color3.fromRGB(245, 247, 250),
0183 | 		["TextYAlignment"] = Enum.TextYAlignment.Top
0184 | 	}
0185 | 	local v69 = p59.Text
0186 | 	v68.Text = tostring(v69)
0187 | 	local v70 = v67(v60, v68)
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
0206 | 		["Lines"] = v_u_14(v70.Text, v71)
0207 | 	}
0208 | end
0209 | function v_u_9.Show(p73) -- name: Show
0210 | 	-- upvalues: (copy) v_u_9, (copy) v_u_6, (copy) v_u_58, (copy) v_u_72, (copy) v_u_38, (copy) v_u_55, (copy) v_u_3, (copy) v_u_7, (copy) v_u_8
0211 | 	local v74 = v_u_9.Entries
0212 | 	while v_u_6 <= #v74 do
0213 | 		v_u_58(v74[#v74])
0214 | 	end
0215 | 	local v_u_75 = v_u_72(p73)
0216 | 	table.insert(v74, 1, v_u_75)
0217 | 	v_u_38(v_u_75, nil, false)
0218 | 	v_u_55(true)
0219 | 	v_u_75.Card.Position = UDim2.new(0, 0, 1, 10)
0220 | 	v_u_3.Tween(v_u_75.Card, v_u_7, {
0221 | 		["Position"] = UDim2.new(0, 0, 1, 0)
0222 | 	})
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
0233 | 		if v_u_75.Alive then
0234 | 			v_u_38(v_u_75, v_u_8, false)
0235 | 		end
0236 | 	end)
0237 | 	task.delay(3, function()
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
0290 | 		local v_u_88 = nil
0291 | 		local v_u_89 = nil
0292 | 		local function v_u_91(p90) -- name: bindSlider
0293 | 			-- upvalues: (ref) v_u_88, (ref) v_u_89
0294 | 			if v_u_88 ~= p90 then
0295 | 				v_u_88 = p90
0296 | 				p90:GetPropertyChangedSignal("AbsolutePosition"):Connect(v_u_89)
0297 | 				p90:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_89)
0298 | 				p90:GetPropertyChangedSignal("Visible"):Connect(v_u_89)
0299 | 			end
0300 | 		end
0301 | 		v_u_89 = function()
0302 | 			-- upvalues: (ref) v_u_88, (copy) p_u_82, (copy) v_u_91, (copy) v_u_87, (ref) v_u_3
0303 | 			if not (v_u_88 and v_u_88.Parent) then
0304 | 				local v92 = p_u_82:FindFirstChild("SteeringArea", true)
0305 | 				if v92 and v92:IsA("GuiObject") then
0306 | 					v_u_91(v92)
0307 | 				end
0308 | 			end
0309 | 			local v93 = p_u_82.AbsoluteSize
0310 | 			if v_u_88 and (v_u_88.AbsoluteSize.X >= 80 and v_u_88.AbsolutePosition.Y > 80) then
0311 | 				local v94 = p_u_82.AbsolutePosition
0312 | 				local v95 = v_u_88.AbsolutePosition - v94
0313 | 				v_u_87.Size = UDim2.new(0, v_u_88.AbsoluteSize.X, 0, 1)
0314 | 				v_u_87.Position = UDim2.new(0, v95.X, 0, v95.Y - 11)
0315 | 			else
0316 | 				local v96 = v_u_3.ScreenScale(v93)
0317 | 				local v97 = 300 * v96
0318 | 				local v98 = math.round(v97)
0319 | 				local v99 = math.max(220, v98)
0320 | 				local v100 = 36 * v96
0321 | 				local v101 = math.round(v100)
0322 | 				local v102 = v93.Y
0323 | 				local v103 = 188 * v96
0324 | 				local v104 = v102 - math.round(v103)
0325 | 				v_u_87.Size = UDim2.new(0, v99, 0, 1)
0326 | 				v_u_87.Position = UDim2.new(0, v101, 0, v104)
0327 | 			end
0328 | 		end
0329 | 		p_u_82:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_89)
0330 | 		p_u_82.DescendantAdded:Connect(function(p105)
0331 | 			-- upvalues: (copy) v_u_91, (ref) v_u_89
0332 | 			if p105.Name == "SteeringArea" and p105:IsA("GuiObject") then
0333 | 				v_u_91(p105)
0334 | 				v_u_89()
0335 | 			end
0336 | 		end)
0337 | 		v_u_89()
0338 | 	end
0339 | 	local function v_u_114() -- name: followPhone
0340 | 		-- upvalues: (copy) p_u_82, (copy) p_u_83, (copy) v_u_85
0341 | 		local v106 = p_u_82.AbsolutePosition
0342 | 		local v107 = p_u_83.AbsolutePosition - v106
0343 | 		local v108 = p_u_83.AbsoluteSize.X
0344 | 		local v109 = math.max(220, v108)
0345 | 		local v110 = v107.X
0346 | 		local v111 = p_u_82.AbsoluteSize.X - v109 - 8
0347 | 		local v112 = math.max(8, v111)
0348 | 		local v113 = math.clamp(v110, 8, v112)
0349 | 		v_u_85.Size = UDim2.new(0, v109, 0, 1)
0350 | 		v_u_85.Position = UDim2.new(0, v113, 0, v107.Y - 11)
0351 | 	end
0352 | 	p_u_83:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
0353 | 		-- upvalues: (copy) v_u_114, (ref) v_u_55
0354 | 		v_u_114()
0355 | 		v_u_55(false)
0356 | 	end)
0357 | 	p_u_83:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_114)
0358 | 	p_u_82:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_114)
0359 | 	v_u_114()
0360 | end
0361 | return v_u_9
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.HolderPhoneView
SOURCE_MODE=FULL | DecompiledLength=12032
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = require(script.Parent.UITheme)
0002 | local v_u_2 = require(script.Parent.PhoneKit)
0003 | local v_u_3 = require(script.Parent.UIMap)
0004 | local v_u_4 = v_u_1.Font
0005 | local v5 = v_u_2.Light
0006 | local v_u_6 = {}
0007 | local v_u_7 = setmetatable({}, {
0008 | 	["__mode"] = "k"
0009 | })
0010 | v_u_6.Colors = {
0011 | 	["Header"] = v5.Green,
0012 | 	["Sheet"] = v5.Bg,
0013 | 	["Card"] = v5.Card,
0014 | 	["Line"] = v5.Line,
0015 | 	["Text"] = v5.Text,
0016 | 	["Muted"] = v5.Muted,
0017 | 	["Green"] = v5.Green
0018 | }
0019 | local function v_u_14(p8, p9, p10) -- name: text
0020 | 	local v11 = Instance.new("TextLabel")
0021 | 	v11.Name = p9
0022 | 	v11.BackgroundTransparency = 1
0023 | 	v11.TextXAlignment = Enum.TextXAlignment.Left
0024 | 	v11.TextTruncate = Enum.TextTruncate.AtEnd
0025 | 	for v12, v13 in pairs(p10) do
0026 | 		v11[v12] = v13
0027 | 	end
0028 | 	v11.Parent = p8
0029 | 	return v11
0030 | end
0031 | function v_u_6.Ensure(p15) -- name: Ensure
0032 | 	-- upvalues: (copy) v_u_7, (copy) v_u_6, (copy) v_u_3, (copy) v_u_1, (copy) v_u_2, (copy) v_u_14, (copy) v_u_4
0033 | 	local v16 = p15:FindFirstChild("HP_LayarSurface")
0034 | 	if not (v16 and v16:IsA("BasePart")) then
0035 | 		v16 = Instance.new("Part")
0036 | 		v16.Name = "HP_LayarSurface"
0037 | 		v16.Size = Vector3.new(0.336, 0.652, 0.012)
0038 | 		v16.CFrame = p15.CFrame * CFrame.Angles(0.3839724354387525, 0, 0) * CFrame.new(0, 0, -0.002)
0039 | 		v16.Transparency = 1
0040 | 		v16.Anchored = p15.Anchored
0041 | 		v16.CanCollide = false
0042 | 		v16.CanTouch = false
0043 | 		v16.CanQuery = false
0044 | 		v16.Massless = true
0045 | 		v16.CastShadow = false
0046 | 		v16.Parent = p15
0047 | 		if not p15.Anchored then
0048 | 			local v17 = Instance.new("WeldConstraint")
0049 | 			v17.Name = "SurfaceWeld"
0050 | 			v17.Part0 = p15
0051 | 			v17.Part1 = v16
0052 | 			v17.Parent = v16
0053 | 		end
0054 | 	end
0055 | 	local v18 = v_u_7[p15]
0056 | 	local v19 = p15:FindFirstChild("HolderPhoneGui")
0057 | 	if v18 and (v19 and (v19.Parent == p15 and v18.Gui == v19)) then
0058 | 		if v19.Adornee ~= v16 then
0059 | 			v19.Adornee = v16
0060 | 		end
0061 | 		return v19, v18
0062 | 	end
0063 | 	if v19 then
0064 | 		v19:Destroy()
0065 | 	end
0066 | 	local v20 = Instance.new("SurfaceGui")
0067 | 	v20.Name = "HolderPhoneGui"
0068 | 	v20.Face = Enum.NormalId.Front
0069 | 	v20.LightInfluence = 0
0070 | 	v20.Brightness = 1.6
0071 | 	v20.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
0072 | 	v20.CanvasSize = Vector2.new(400, 776)
0073 | 	v20.ClipsDescendants = true
0074 | 	v20.ResetOnSpawn = false
0075 | 	v20.Adornee = v16
0076 | 	v20.Parent = p15
0077 | 	local v21 = v_u_6.Colors
0078 | 	local v22 = UDim2.new()
0079 | 	local v23 = UDim2.fromOffset(200, 388)
0080 | 	local v24 = v21.Sheet
0081 | 	local v25 = Instance.new("Frame")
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
0092 | 	v26.Parent = v25
0093 | 	local v27 = UDim2.fromOffset(6, 130)
0094 | 	local v28 = UDim2.fromOffset(188, 232)
0095 | 	local v29 = Color3.fromRGB(24, 24, 26)
0096 | 	local v30 = Instance.new("Frame")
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
0115 | 	local v35 = v21.Sheet
0116 | 	local v36 = Instance.new("Frame")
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
0127 | 	local v39 = v21.Sheet
0128 | 	local v40 = Instance.new("Frame")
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
0139 | 	local v43 = v21.Sheet
0140 | 	local v44 = Instance.new("Frame")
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
0151 | 	local v47 = v21.Sheet
0152 | 	local v48 = Instance.new("Frame")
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
0175 | 	local v53 = UDim2.fromScale(0.5, 0.5)
0176 | 	local v54 = UDim2.fromOffset(16, 16)
0177 | 	local v55 = Color3.fromRGB(46, 213, 102)
0178 | 	local v56 = Instance.new("Frame")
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
0189 | 	v57.Color = Color3.new(1, 1, 1)
0190 | 	v57.Thickness = 1.5
0191 | 	v57.Parent = v56
0192 | 	v_u_14(v56, "Arrow", {
0193 | 		["Size"] = nil,
0194 | 		["Font"] = nil,
0195 | 		["TextSize"] = 10,
0196 | 		["TextColor3"] = nil,
0197 | 		["TextXAlignment"] = nil,
0198 | 		["Text"] = "\226\150\178",
0199 | 		["ZIndex"] = 19,
0200 | 		["Size"] = UDim2.fromScale(1, 1),
0201 | 		["Font"] = v_u_4.Display,
0202 | 		["TextColor3"] = Color3.fromRGB(16, 24, 20),
0203 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0204 | 	})
0205 | 	local v58 = v_u_14(v52, "RimArrow", {
0206 | 		["Size"] = nil,
0207 | 		["Position"] = nil,
0208 | 		["AnchorPoint"] = nil,
0209 | 		["Font"] = nil,
0210 | 		["TextSize"] = 14,
0211 | 		["TextColor3"] = nil,
0212 | 		["TextXAlignment"] = nil,
0213 | 		["Text"] = "\226\150\178",
0214 | 		["Visible"] = false,
0215 | 		["ZIndex"] = 18,
0216 | 		["Size"] = UDim2.fromOffset(16, 16),
0217 | 		["Position"] = UDim2.fromScale(0.5, 0.5),
0218 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5),
0219 | 		["Font"] = v_u_4.Display,
0220 | 		["TextColor3"] = Color3.fromRGB(46, 213, 102),
0221 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0222 | 	})
0223 | 	local v59 = UDim2.new()
0224 | 	local v60 = UDim2.fromOffset(200, 80)
0225 | 	local v61 = v21.Header
0226 | 	local v62 = Instance.new("Frame")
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
0237 | 		["Font"] = nil,
0238 | 		["TextSize"] = 12,
0239 | 		["TextColor3"] = nil,
0240 | 		["Text"] = "--:--",
0241 | 		["ZIndex"] = 20,
0242 | 		["Size"] = UDim2.fromOffset(50, 20),
0243 | 		["Position"] = UDim2.fromOffset(16, 3),
0244 | 		["Font"] = v_u_4.Bold,
0245 | 		["TextColor3"] = Color3.new(1, 1, 1)
0246 | 	})
0247 | 	v63:SetAttribute("NoLang", true)
0248 | 	local v64 = UDim2.new(0.5, 0, 0, 6)
0249 | 	local v65 = UDim2.fromOffset(52, 13)
0250 | 	local v66 = Color3.fromRGB(10, 10, 12)
0251 | 	local v67 = Instance.new("Frame")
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
0262 | 		local v69 = v68 * 2 + 3
0263 | 		local v70 = "Signal" .. v68
0264 | 		local v71 = UDim2.fromOffset((v68 - 1) * 4 + 150, 15 - v69)
0265 | 		local v72 = UDim2.fromOffset(3, v69)
0266 | 		local v73 = Color3.new(1, 1, 1)
0267 | 		local v74 = Instance.new("Frame")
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
0278 | 	local v77 = Color3.new(1, 1, 1)
0279 | 	local v78 = Instance.new("Frame")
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
0290 | 		["Position"] = nil,
0291 | 		["Font"] = nil,
0292 | 		["TextSize"] = 16,
0293 | 		["TextColor3"] = nil,
0294 | 		["Text"] = "ROJEK DRIVER",
0295 | 		["ZIndex"] = 20,
0296 | 		["Size"] = UDim2.new(1, -28, 0, 20),
0297 | 		["Position"] = UDim2.fromOffset(14, 20),
0298 | 		["Font"] = v_u_4.Display,
0299 | 		["TextColor3"] = Color3.new(1, 1, 1)
0300 | 	})
0301 | 	local v80 = v_u_14(v62, "Status", {
0302 | 		["Size"] = nil,
0303 | 		["Position"] = nil,
0304 | 		["BackgroundTransparency"] = 0.8,
0305 | 		["BackgroundColor3"] = nil,
0306 | 		["Font"] = nil,
0307 | 		["TextSize"] = 11,
0308 | 		["TextColor3"] = nil,
0309 | 		["TextXAlignment"] = nil,
0310 | 		["Text"] = "OFFLINE",
0311 | 		["ZIndex"] = 20,
0312 | 		["Size"] = UDim2.new(1, -28, 0, 18),
0313 | 		["Position"] = UDim2.fromOffset(14, 42),
0314 | 		["BackgroundColor3"] = Color3.new(1, 1, 1),
0315 | 		["Font"] = v_u_4.Bold,
0316 | 		["TextColor3"] = Color3.new(1, 1, 1),
0317 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0318 | 	})
0319 | 	v_u_1.Corner(v80, 9)
0320 | 	local v81 = UDim2.fromOffset(0, 64)
0321 | 	local v82 = UDim2.fromOffset(200, 30)
0322 | 	local v83 = v21.Sheet
0323 | 	local v84 = Instance.new("Frame")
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
0334 | 	local v87 = v21.Card
0335 | 	local v88 = Instance.new("Frame")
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
0346 | 	v89.PaddingTop = UDim.new(0, 5)
0347 | 	v89.PaddingBottom = UDim.new(0, 5)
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
0368 | 	local v92 = v_u_14(v88, "Dist", {
0369 | 		["Size"] = nil,
0370 | 		["Font"] = nil,
0371 | 		["TextSize"] = 11,
0372 | 		["TextYAlignment"] = nil,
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
0383 | 		["TextColor3"] = v21.Muted
0384 | 	})
0385 | 	local v93 = UDim2.fromOffset(14, 369)
0386 | 	local v94 = UDim2.new(1, -28, 0, 6)
0387 | 	local v95 = v21.Line
0388 | 	local v96 = Instance.new("Frame")
0389 | 	v96.Name = "TimerTrack"
0390 | 	v96.Position = v93
0391 | 	v96.Size = v94
0392 | 	v96.BackgroundColor3 = v95
0393 | 	v96.BorderSizePixel = 0
0394 | 	v96.ZIndex = 20
0395 | 	v96.Parent = v25
0396 | 	v_u_1.Corner(v96, 3)
0397 | 	local v97 = UDim2.new()
0398 | 	local v98 = UDim2.fromScale(1, 1)
0399 | 	local v99 = v21.Green
0400 | 	local v100 = Instance.new("Frame")
0401 | 	v100.Name = "TimerFill"
0402 | 	v100.Position = v97
0403 | 	v100.Size = v98
0404 | 	v100.BackgroundColor3 = v99
0405 | 	v100.BorderSizePixel = 0
0406 | 	v100.ZIndex = 21
0407 | 	v100.Parent = v96
0408 | 	v_u_1.Corner(v100, 3)
0409 | 	local v101 = UDim2.new(0.5, 0, 1, -8)
0410 | 	local v102 = UDim2.fromOffset(64, 4)
0411 | 	local v103 = Color3.fromRGB(40, 44, 50)
0412 | 	local v104 = Instance.new("Frame")
0413 | 	v104.Name = "HomeBar"
0414 | 	v104.Position = v101
0415 | 	v104.Size = v102
0416 | 	v104.BackgroundColor3 = v103
0417 | 	v104.BorderSizePixel = 0
0418 | 	v104.ZIndex = 20
0419 | 	v104.Parent = v25
0420 | 	v104.AnchorPoint = Vector2.new(0.5, 0)
0421 | 	v_u_1.Corner(v104)
0422 | 	local v105 = {
0423 | 		["Gui"] = nil,
0424 | 		["Bg"] = nil,
0425 | 		["Header"] = nil,
0426 | 		["Clock"] = nil,
0427 | 		["Badge"] = nil,
0428 | 		["Status"] = nil,
0429 | 		["FareCard"] = nil,
0430 | 		["Fare"] = nil,
0431 | 		["Dist"] = nil,
0432 | 		["TimerTrack"] = nil,
0433 | 		["TimerFill"] = nil,
0434 | 		["Masks"] = nil,
0435 | 		["Map"] = nil,
0436 | 		["MapViewport"] = nil,
0437 | 		["RimArrow"] = nil,
0438 | 		["RimHalf"] = nil,
0439 | 		["Rotation"] = nil,
0440 | 		["LastAt"] = nil,
0441 | 		["Gui"] = v20,
0442 | 		["Bg"] = v25,
0443 | 		["Header"] = v62,
0444 | 		["Clock"] = v63,
0445 | 		["Badge"] = v79,
0446 | 		["Status"] = v80,
0447 | 		["FareCard"] = v88,
0448 | 		["Fare"] = v91,
0449 | 		["Dist"] = v92,
0450 | 		["TimerTrack"] = v96,
0451 | 		["TimerFill"] = v100,
0452 | 		["Masks"] = v32,
0453 | 		["Map"] = v31,
0454 | 		["MapViewport"] = v30,
0455 | 		["RimArrow"] = v58,
0456 | 		["RimHalf"] = Vector2.new(82, 104),
0457 | 		["LastAt"] = os.clock()
0458 | 	}
0459 | 	v_u_7[p15] = v105
0460 | 	return v20, v105
0461 | end
0462 | return v_u_6
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.HudController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=57304
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
0018 | local v_u_18 = UDim2.new(0, 14, 0, 10)
0019 | local v_u_19 = {
0020 | 	["ScreenGui"] = nil,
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
0032 | local v_u_20 = UDim2.new(0, 460, 0, 54)
0033 | local v_u_21 = UDim2.new(0, 230, 0, 34)
0034 | local v_u_22 = UDim2.new(0.5, 0, 0, game:GetService("UserInputService").TouchEnabled and -14 or 10)
...
0117 | 	else
0118 | 		return
0119 | 	end
0120 | end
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
0142 | 				return string.format("Antar makanan ke %s.", v46.DropoffDisplayName)
0143 | 			elseif v46.ServiceType == "Romart" then
0144 | 				return string.format("Antar belanjaan ke %s.", v46.DropoffDisplayName)
0145 | 			else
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
...
0164 | 			if v47 then
0165 | 				return "Ikuti rute menuju " .. v47.DisplayName .. "."
0166 | 			end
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
...
0294 | 	-- upvalues: (copy) v_u_19, (ref) v_u_27, (copy) v_u_10, (copy) v_u_17, (copy) v_u_22
0295 | 	local v_u_87 = v_u_19.UI
0296 | 	if v_u_87.Objective and v_u_27 ~= p86 then
0297 | 		v_u_27 = p86
0298 | 		if p86 then
0299 | 			v_u_10.Tween(v_u_87.Objective, v_u_17.Exit, {
0300 | 				["Position"] = UDim2.new(0.5, 0, 0, -70)
0301 | 			}).Completed:Connect(function()
0302 | 				-- upvalues: (ref) v_u_27, (copy) v_u_87
0303 | 				if v_u_27 then
0304 | 					v_u_87.Objective.Visible = false
0305 | 				end
0306 | 			end)
0307 | 		else
0308 | 			v_u_87.Objective.Visible = true
...
0318 | local function v_u_106(p90, p91) -- name: updateObjective
0319 | 	-- upvalues: (copy) v_u_19, (copy) v_u_8, (copy) v_u_5, (copy) v_u_61, (copy) v_u_15, (copy) v_u_49, (copy) v_u_6, (copy) v_u_10, (copy) v_u_17, (copy) v_u_71, (copy) v_u_1, (copy) v_u_9, (copy) v_u_43
0320 | 	local v92 = v_u_19.UI
0321 | 	local v93 = p91.TutorialStep
0322 | 	local v94 = tonumber(v93) or 1
0323 | 	local _ = #v_u_8.TutorialSteps
0324 | 	local _ = v_u_8.TutorialSteps[v94]
0325 | 	local v95 = p90.Availability == v_u_5.Availability.Offline
0326 | 	local v96 = v_u_61(p91)
0327 | 	local v97 = "Siap narik"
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
...
0344 | 	v92.TargetCountLabel.Text = ""
0345 | 	v_u_10.Tween(v92.TargetProgressFill, v_u_17.Slow, {
0346 | 		["Size"] = UDim2.new(0, 0, 1, 0)
0347 | 	})
0348 | 	local v100 = v96 > 0
0349 | 	local v101 = v_u_71(p91)
0350 | 	v92.MissionBadge.Visible = v100 or v101
0351 | 	v_u_1.LocalPlayer:SetAttribute("TabDot_Missions", v100)
0352 | 	v_u_1.LocalPlayer:SetAttribute("TabDot_Bonus", v101)
0353 | 	if v92.GarageBadge then
0354 | 		local v102 = v92.GarageBadge
0355 | 		local v103 = v_u_9.IsFreeSpinReady
0356 | 		local v104 = p91.Gacha
0357 | 		local v105 = p91.Passes
0358 | 		if v105 then
0359 | 			v105 = p91.Passes.VIP == true
...
0383 | 	v_u_10.Tween(v_u_109, v_u_17.Slow, {
0384 | 		["Position"] = UDim2.new(0, 72, 0, 56)
0385 | 	})
0386 | 	task.delay(1.1, function()
0387 | 		-- upvalues: (ref) v_u_10, (copy) v_u_109, (ref) v_u_17
0388 | 		v_u_10.Tween(v_u_109, v_u_17.Smooth, {
0389 | 			["TextTransparency"] = 1
0390 | 		}).Completed:Wait()
0391 | 		v_u_109:Destroy()
0392 | 	end)
0393 | end
0394 | local function v_u_113(p111) -- name: updateBalance
0395 | 	-- upvalues: (copy) v_u_19, (ref) v_u_25, (copy) v_u_6, (copy) v_u_110, (copy) v_u_10, (copy) v_u_17
0396 | 	local v112 = v_u_19.UI
0397 | 	if v_u_25 == nil then
...
0407 | 		v_u_10.Tween(v112.BalanceValue, v_u_17.Slow, {
0408 | 			["Value"] = p111
0409 | 		})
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
...
0426 | 	-- upvalues: (copy) v_u_19, (copy) v_u_5, (copy) v_u_89
0427 | 	v_u_19.RoBoxActive = p115 == true
0428 | 	local v116 = v_u_19.CurrentSnapshot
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
0439 | 	local v118 = v_u_19.Map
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
0450 | 			v121 = v119.JobState
0451 | 		else
0452 | 			v121 = v119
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
0489 | 		v118:SetRoute(v_u_19.ActiveWaypoints, v125)
0490 | 		local v128, v129, v130, v131 = v_u_19.GetServiceNavigation()
0491 | 		v118:SetServiceMarker(v128, v129, v131)
0492 | 		v118:SetServiceRoute(v130, v131 or v_u_15.Dropoff)
0493 | 		local v132 = v_u_19.UI
0494 | 		if v124 == nil then
0495 | 			v132.MinimapRimArrow.Visible = false
0496 | 		else
0497 | 			v132.MinimapRimArrow.TextColor3 = v125
0498 | 		end
0499 | 		if v132.MinimapServiceRimArrow then
...
0534 | 		local v151 = v_u_17.Slow
0535 | 		local v152 = {}
0536 | 		local v153 = UDim2.new
0537 | 		local v154 = v145 / v148
0538 | 		v152.Size = v153(math.clamp(v154, 0, 1), 0, 1, 0)
0539 | 		v149(v150, v151, v152)
0540 | 		v_u_106(p134, v135)
0541 | 		v_u_89(v_u_5.IsActiveOrder(p134.JobState) or v_u_19.RoBoxActive)
0542 | 		local v155 = v135.Settings or {}
0543 | 		v136.MinimapContainer.Visible = v155.ShowMinimap ~= false
0544 | 		if p134.ActiveRoute and p134.ActiveRoute.Waypoints then
0545 | 			v_u_19.ActiveWaypoints = p134.ActiveRoute.Waypoints
0546 | 		elseif not (p134.CurrentOrder or p134.FacilityTargetLocationId) then
0547 | 			v_u_19.ActiveWaypoints = {}
0548 | 		end
0549 | 		v_u_133()
0550 | 	end
0551 | end
0552 | function v_u_19.SetRoute(p156) -- name: SetRoute
0553 | 	-- upvalues: (copy) v_u_19, (copy) v_u_133
...
0857 | 	if type(p235) ~= "table" then
0858 | 		return nil
0859 | 	end
0860 | 	local v236 = p235.Balance
0861 | 	local v237 = tonumber(v236) or 0
0862 | 	local v238 = p235.OwnedMotorcycles or {}
0863 | 	for _, v239 in ipairs(v_u_234.OrderedIds) do
0864 | 		local v240 = v_u_234.Vehicles[v239]
0865 | 		local v241
0866 | 		if v240 then
0867 | 			local v242 = v240.Price
0868 | 			v241 = tonumber(v242) or 0
0869 | 		else
0870 | 			v241 = 0
0871 | 		end
...
0972 | 		["Size"] = UDim2.fromOffset(26, 20),
0973 | 		["BackgroundColor3"] = v_u_15.Accent,
0974 | 		["Font"] = v_u_16.Display,
0975 | 		["TextColor3"] = v_u_15.OnAccent,
0976 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0977 | 	})
0978 | 	v_u_10.Corner(v267, 6)
0979 | 	v267:SetAttribute("NoLang", true)
0980 | 	v_u_10.Label(v_u_263, {
0981 | 		["Name"] = "Text",
0982 | 		["LayoutOrder"] = 2,
0983 | 		["Size"] = nil,
0984 | 		["AutomaticSize"] = nil,
0985 | 		["Font"] = nil,
0986 | 		["TextSize"] = 14,
...
1118 | 		-- upvalues: (ref) v_u_19, (ref) v_u_14, (copy) v_u_263, (copy) v_u_268, (ref) v_u_260, (copy) v_u_269, (ref) v_u_275, (copy) v_u_270, (copy) v_u_271, (ref) v_u_277, (ref) v_u_10, (copy) v_u_273, (ref) v_u_17, (ref) v_u_62, (ref) v_u_6, (copy) v_u_274, (ref) v_u_15
1119 | 		local v278 = v_u_19.CurrentSnapshot
1120 | 		if v278 then
1121 | 			v278 = v278.Profile
1122 | 		end
1123 | 		local v279 = v_u_19.RoBoxActive
1124 | 		local v280 = v_u_14
1125 | 		local v281 = (tonumber(v280:GetAttribute("Boost2xEndsAt")) or 0) - workspace:GetServerTimeNow()
1126 | 		local v282 = v_u_263
1127 | 		local v283
1128 | 		if v281 > 0 then
1129 | 			v283 = not v279
1130 | 		else
1131 | 			v283 = false
1132 | 		end
...
1301 | 			if v325 then
1302 | 				v_u_326.Size = UDim2.new(0, 18, 0, 18)
1303 | 				v_u_326.Position = UDim2.new(1, 4, 0, -4)
1304 | 				v_u_326.Font = v_u_16.Bold
1305 | 				v_u_326.TextSize = 13
1306 | 				v_u_326.TextColor3 = Color3.new(1, 1, 1)
1307 | 				v_u_326.Text = "!"
1308 | 				v_u_326:SetAttribute("NoLang", true)
1309 | 			else
1310 | 				v_u_326.Size = UDim2.new(0, 11, 0, 11)
1311 | 				v_u_326.Position = UDim2.new(1, -3, 0, 3)
1312 | 			end
1313 | 			v_u_326.AnchorPoint = Vector2.new(1, 0)
1314 | 			v_u_326.BackgroundColor3 = v_u_15.Danger
1315 | 			v_u_326.Visible = false
...
1352 | 					v335 = v333
1353 | 				end
1354 | 				local v336 = v333 and v333.Passes
1355 | 				if v336 then
1356 | 					v336 = v333.Passes.VIP == true
1357 | 				end
1358 | 				v_u_326.Visible = v334(v335, v336)
1359 | 				workspace:GetAttributeChangedSignal("MysteryBoxEnabled"):Connect(v332)
1360 | 				if v_u_2:IsRunning() then
1361 | 					task.spawn(function()
1362 | 						-- upvalues: (copy) v_u_326, (ref) v_u_19, (ref) v_u_9
1363 | 						while v_u_326.Parent do
1364 | 							local v337 = v_u_19.CurrentSnapshot
1365 | 							if v337 then
1366 | 								v337 = v337.Profile
...
1518 | 		["Text"] = "",
1519 | 		["ZIndex"] = 25,
1520 | 		["Size"] = UDim2.new(1, -46, 0, 15),
1521 | 		["Position"] = UDim2.fromOffset(42, 23),
1522 | 		["Font"] = v_u_16.Bold,
1523 | 		["TextColor3"] = v_u_15.Ink
1524 | 	})
1525 | 	v_u_353:SetAttribute("NoLang", true)
1526 | 	v313.StarterButton = v_u_351
1527 | 	local function v_u_361() -- name: refreshStarterButton
1528 | 		-- upvalues: (ref) v_u_19, (copy) v_u_351, (copy) v_u_353
1529 | 		local v354 = v_u_19.CurrentSnapshot
1530 | 		local v355 = v354 and v354.Profile
1531 | 		if v355 then
1532 | 			v355 = v354.Profile.Shop
...
1864 | 		["TextTruncate"] = nil,
1865 | 		["Text"] = "\226\150\178",
1866 | 		["Visible"] = false,
1867 | 		["ZIndex"] = 27,
1868 | 		["Size"] = UDim2.new(0, 16, 0, 16),
1869 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5),
1870 | 		["Font"] = v_u_16.Display,
1871 | 		["TextColor3"] = v_u_15.Pickup,
1872 | 		["TextStrokeColor3"] = v_u_15.Ink,
1873 | 		["TextXAlignment"] = Enum.TextXAlignment.Center,
1874 | 		["TextTruncate"] = Enum.TextTruncate.None
1875 | 	})
1876 | 	v_u_371.MinimapServiceRimArrow = v_u_371.MinimapRimArrow:Clone()
1877 | 	v_u_371.MinimapServiceRimArrow.Name = "ServiceRimArrow"
1878 | 	v_u_371.MinimapServiceRimArrow.ZIndex = 28
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.MotorArrivalController
SOURCE_MODE=FULL | DecompiledLength=137
----- BEGIN FULL SOURCE -----
0001 | game:GetService("Players")
0002 | game:GetService("RunService")
0003 | game:GetService("Workspace")
0004 | return {
0005 | 	["Init"] = function() -- name: Init end
0006 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.NavigationController
SOURCE_MODE=FULL | DecompiledLength=6058
----- BEGIN FULL SOURCE -----
0001 | local v1 = game:GetService("Players")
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
0012 | local v_u_7 = v_u_4.Font
0013 | local v_u_8 = v_u_4.Motion
0014 | local v_u_9 = UDim2.new(0.5, 0, 0, 10)
0015 | local v_u_10 = UDim2.new(0.5, 0, 0, -96)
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
0026 | }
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
0044 | 			local v22 = v_u_11.RoBoxState
0045 | 			local v23
0046 | 			if v22 then
0047 | 				v23 = v22.Job
0048 | 			else
0049 | 				v23 = v22
0050 | 			end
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
0082 | function v_u_11.SetRoBoxState(p34) -- name: SetRoBoxState
0083 | 	-- upvalues: (copy) v_u_11, (copy) v_u_30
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
0094 | 	end
0095 | end
0096 | function v_u_11.SetPhoneOpen(p36) -- name: SetPhoneOpen
0097 | 	-- upvalues: (copy) v_u_11
0098 | 	v_u_11.IsPhoneOpen = p36
0099 | 	v_u_11.RefreshCompactHudVisibility()
0100 | end
0101 | function v_u_11.RefreshCompactHudVisibility() -- name: RefreshCompactHudVisibility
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
0115 | 			v39 = v_u_11.RoBoxState.Job ~= nil
0116 | 		end
0117 | 		if v38 or v39 then
0118 | 			v39 = not v_u_11.IsPhoneOpen
0119 | 		end
0120 | 		if v39 == v_u_11.HudShown then
0121 | 			return
0122 | 		else
0123 | 			v_u_11.HudShown = v39
0124 | 			if v39 then
0125 | 				v_u_37.Visible = true
0126 | 				local v40 = {
0127 | 					["Position"] = v_u_9
0128 | 				}
0129 | 				v_u_4.Tween(v_u_37, v_u_8.Smooth, v40)
0130 | 			else
0131 | 				local v41 = {
0132 | 					["Position"] = v_u_10
0133 | 				}
0134 | 				v_u_4.Tween(v_u_37, v_u_8.Exit, v41).Completed:Connect(function()
0135 | 					-- upvalues: (ref) v_u_11, (copy) v_u_37
0136 | 					if not v_u_11.HudShown then
0137 | 						v_u_37.Visible = false
0138 | 					end
0139 | 				end)
0140 | 			end
0141 | 		end
0142 | 	else
0143 | 		return
0144 | 	end
0145 | end
0146 | function v_u_11.Init(p42) -- name: Init
0147 | 	-- upvalues: (copy) v_u_10, (copy) v_u_4, (copy) v_u_11, (copy) v_u_7
0148 | 	local v43 = p42:FindFirstChild("CompactNavHud")
0149 | 	if v43 then
0150 | 		v43:Destroy()
0151 | 	end
0152 | 	local v44 = Instance.new("Frame")
0153 | 	v44.Name = "CompactNavHud"
0154 | 	v44.Size = UDim2.new(0, 0, 0, 40)
0155 | 	v44.AutomaticSize = Enum.AutomaticSize.X
0156 | 	v44.Position = v_u_10
0157 | 	v44.AnchorPoint = Vector2.new(0.5, 0)
0158 | 	v44.Visible = false
0159 | 	v44.ZIndex = 40
0160 | 	v44.Parent = p42
0161 | 	v_u_4.Glass(v44, 20)
0162 | 	local v45 = Instance.new("UIPadding")
0163 | 	v45.PaddingLeft = UDim.new(0, 20)
0164 | 	v45.PaddingRight = UDim.new(0, 20)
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
0175 | 		["AutomaticSize"] = nil,
0176 | 		["Font"] = nil,
0177 | 		["TextSize"] = 15,
0178 | 		["TextTruncate"] = nil,
0179 | 		["TextWrapped"] = false,
0180 | 		["RichText"] = true,
0181 | 		["Text"] = "",
0182 | 		["ZIndex"] = 41,
0183 | 		["Size"] = UDim2.new(0, 0, 1, 0),
0184 | 		["AutomaticSize"] = Enum.AutomaticSize.X,
0185 | 		["Font"] = v_u_7.Bold,
0186 | 		["TextTruncate"] = Enum.TextTruncate.None
0187 | 	})
0188 | 	v_u_11.StatusLabel.LayoutOrder = 1
0189 | 	v_u_11.HudFrame = v44
0190 | end
0191 | return v_u_11
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OfferPopupController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=20968
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0117 | 		})
0118 | 		if v24 then
0119 | 			v_u_33.TextWrapped = true
0120 | 			v_u_33.Size = UDim2.new(1, -28, 0, 35)
0121 | 			v_u_34.Position = UDim2.new(0, 14, 0, 66)
0122 | 		end
0123 | 		local v35 = Instance.new("TextButton")
0124 | 		v35.Name = "AcceptOffer"
0125 | 		v35.Size = UDim2.new(1, -124, 0, 42)
0126 | 		v35.Position = UDim2.new(0, 14, 1, -52)
0127 | 		v35.BackgroundColor3 = v_u_9.Color.Accent
0128 | 		v35.AutoButtonColor = true
0129 | 		v35.Font = v_u_13.Bold
0130 | 		v35.TextSize = 15
0131 | 		v35.TextColor3 = v_u_9.Color.OnAccent
0132 | 		v35.Text = "TERIMA"
0133 | 		v35.ZIndex = 162
0134 | 		v35.Parent = v_u_25
0135 | 		v_u_9.Corner(v35, 11)
0136 | 		local v36 = Instance.new("TextButton")
0137 | 		v36.Name = "DeclineOffer"
0138 | 		v36.Size = UDim2.new(0, 88, 0, 42)
0139 | 		v36.Position = UDim2.new(1, -14, 1, -52)
0140 | 		v36.AnchorPoint = Vector2.new(1, 0)
0141 | 		v36.BackgroundColor3 = Color3.fromRGB(46, 46, 46)
0142 | 		v36.AutoButtonColor = true
0143 | 		v36.Font = v_u_13.Bold
0144 | 		v36.TextSize = 15
0145 | 		v36.TextColor3 = Color3.new(1, 1, 1)
0146 | 		v36.Text = "TOLAK"
0147 | 		v36.ZIndex = 162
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
...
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
0182 | 		local function v_u_44(p41) -- name: setShown
0183 | 			-- upvalues: (ref) v_u_39, (copy) v_u_25, (ref) v_u_9, (ref) v_u_16, (ref) v_u_14, (ref) v_u_15
...
0195 | 					v_u_9.Tween(v_u_25, v_u_16, v42)
0196 | 				else
0197 | 					local v43 = {
0198 | 						["Position"] = nil,
0199 | 						["GroupTransparency"] = 1,
0200 | 						["Position"] = v_u_15
0201 | 					}
0202 | 					v_u_9.Tween(v_u_25, v_u_16, v43).Completed:Connect(function()
0203 | 						-- upvalues: (ref) v_u_39, (ref) v_u_25
0204 | 						if not v_u_39 then
0205 | 							v_u_25.Visible = false
0206 | 						end
0207 | 					end)
0208 | 				end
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
0221 | 		local v_u_49 = v47.Colors.Header
0222 | 		local v_u_50 = Color3.fromRGB(202, 138, 4)
0223 | 		local v_u_51 = Color3.fromRGB(37, 99, 235)
0224 | 		local v_u_52 = Color3.fromRGB(104, 112, 124)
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
0235 | 			end
0236 | 			local v60
...
0265 | 						local v68 = p56 or v67 - (v66.LastAt or v67)
0266 | 						local v69 = math.clamp(v68, 0.001, 0.12)
0267 | 						v66.LastAt = v67
0268 | 						local v70
0269 | 						if p53 == nil then
0270 | 							v70 = false
0271 | 						else
0272 | 							v70 = p54 == v_u_7.JobState.OfferPending
0273 | 						end
0274 | 						local v71
0275 | 						if p53 == nil then
0276 | 							v71 = false
0277 | 						else
0278 | 							v71 = v_u_7.IsActiveOrder(p54)
0279 | 						end
...
0312 | 								v80 = Color3.fromRGB(161, 98, 7)
0313 | 							else
0314 | 								v80 = v_u_49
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
...
0391 | 							v62.Color = Color3.fromRGB(18, 22, 26)
0392 | 							if v65 then
0393 | 								v65.Enabled = true
0394 | 								v65.Brightness = 0.25
0395 | 								v65.Range = 2.5
0396 | 								v65.Color = Color3.fromRGB(70, 190, 130)
0397 | 							end
0398 | 							local v116 = v_u_45:GetAttribute("ConvoyPartnerId") ~= nil
0399 | 							local v117 = v_u_22.Availability == v_u_7.Availability.Online
0400 | 							local v118 = v66.Header
0401 | 							local v119
0402 | 							if v116 then
0403 | 								v119 = v_u_51
0404 | 							elseif v117 then
0405 | 								v119 = v_u_49
0406 | 							else
...
0428 | 							local v128 = (v127 - v66.Rotation + 180) % 360 - 180
0429 | 							local v129 = v66.Rotation
0430 | 							local v130 = math.min(v69, 0.1) * -7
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
...
0521 | 		local v_u_173 = 0
0522 | 		v_u_3:BindToRenderStep("RojekHolderPhoneMap", Enum.RenderPriority.Camera.Value, function(p174)
0523 | 			-- upvalues: (ref) v_u_173, (copy) v_u_22, (ref) v_u_5, (copy) v_u_171, (ref) v_u_7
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
0541 | 			end
0542 | 			local v180 = not v178 and 0 or (v178.ExpiresAt or 0) - v_u_5:GetServerTimeNow()
0543 | 			local v181 = v_u_44
0544 | 			local v182
0545 | 			if v179 then
0546 | 				v182 = not v_u_23.IsOpen
0547 | 			else
...
0558 | 					else
0559 | 						v184 = v_u_9.Color.Ink
0560 | 					end
0561 | 					v183.BackgroundColor3 = v184
0562 | 					v_u_31.Text = (not v178.IsGolden and "" or v_u_11.T("ORDER EMAS") .. "  ") .. string.upper(v178.ServiceType) .. (v178.IsPremium and "  PREMIUM" or "") .. (not v178.TraitLabel and "" or "  \226\128\162  " .. v_u_11.T(v178.TraitLabel)) .. (not v178.RaceRival and "" or "  \226\128\162  " .. v_u_11.T("BALAPAN") .. " vs " .. v178.RaceRival) .. (not v178.GroupPartner and "" or "  \226\128\162  " .. v_u_11.T("BARENG") .. " " .. v178.GroupPartner)
0563 | 					local v185 = v_u_12.PayBonusPercent(v178.ServiceType)
0564 | 					v_u_32.Text = (v185 <= 0 and "" or string.format("<font color=\"#20D66B\" size=\"13\">+%d%%</font>  ", v185)) .. v_u_8.FormatRp(v178.LockedFare)
0565 | 					v_u_33.Text = string.format("%s  \226\134\146  %s", v178.PickupDisplayName, v178.DropoffDisplayName)
0566 | 					local v186 = v_u_34
0567 | 					local v187 = string.format
0568 | 					local v188 = v178.DriverToPickupKm
0569 | 					local v189 = tonumber(v188) or 0.1
0570 | 					local v190 = v178.DeliveryDistanceKm
0571 | 					v186.Text = v187("Ke pickup %.1f km  \226\128\162  Antar %.1f km", v189, tonumber(v190) or 0.1)
0572 | 				end
0573 | 				local v191 = v_u_38
0574 | 				local v192 = UDim2.new
0575 | 				local v193 = v180 / v_u_6.OFFER_DURATION
0576 | 				v191.Size = v192(math.clamp(v193, 0, 1), 0, 1, 0)
0577 | 				local v194
0578 | 				if v180 < 5 then
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderDuoController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=22388
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
...
0347 | 		end
0348 | 		local function v_u_102() -- name: openRoster
0349 | 			-- upvalues: (ref) v_u_83, (ref) v_u_74, (ref) v_u_75, (ref) v_u_86, (copy) v_u_69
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
0360 | 					["Title"] = "",
0361 | 					["Detail"] = nil,
0362 | 					["Icon"] = nil,
0363 | 					["Detail"] = v103.userId == v_u_73.leaderId and "Ketua grup" or "Driver",
0364 | 					["Icon"] = v103.userId == v_u_73.leaderId and "trophy" or "scooter"
0365 | 				}).Body.CardTitle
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
0383 | 		v_u_79 = function()
0384 | 			-- upvalues: (copy) v_u_101, (ref) v_u_7, (ref) v_u_81, (ref) v_u_73, (copy) v_u_70, (ref) v_u_72, (ref) v_u_65, (ref) v_u_74, (ref) v_u_75, (ref) v_u_85, (copy) v_u_69, (copy) p_u_66, (ref) v_u_5, (ref) v_u_83, (copy) v_u_106, (ref) v_u_71, (ref) v_u_79, (copy) v_u_102
...
0405 | 				v112 = v107 == "ended" and {} or v_u_73
0406 | 			end
0407 | 			v_u_65(v_u_81, v112)
0408 | 			if v_u_74 then
0409 | 				v_u_7.Banner(v_u_81, v_u_74, "info")
0410 | 				if v_u_75 then
0411 | 					local v113 = v_u_7.Note(v_u_81, "")
0412 | 					v113:SetAttribute("NoLang", true)
0413 | 					v113.Text = v_u_75
0414 | 				end
0415 | 			end
0416 | 			if v_u_72 then
0417 | 				local v_u_114 = v_u_72
0418 | 				v_u_7.Banner(v_u_81, "Undangan Order Bareng", "users", "green")
0419 | 				local v115 = v_u_7.Note(v_u_81, "")
0420 | 				v115:SetAttribute("NoLang", true)
0421 | 				v115.Text = v_u_114.displayName or (v_u_114.name or "")
0422 | 				local v117 = {
0423 | 					["Text"] = "Terima undangan",
0424 | 					["OnClick"] = nil,
0425 | 					["OnClick"] = function() -- name: OnClick
0426 | 						-- upvalues: (copy) v_u_114, (ref) v_u_85, (ref) v_u_69
0427 | 						local v116 = v_u_114.userId
0428 | 						if os.clock() - v_u_85 >= 0.4 then
0429 | 							v_u_85 = os.clock()
0430 | 							v_u_69:FireServer("Accept", v116)
0431 | 						end
0432 | 					end
0433 | 				}
0434 | 				v_u_7.Button(v_u_81, v117)
0435 | 				local v119 = {
0436 | 					["Text"] = "Tolak undangan",
0437 | 					["Quiet"] = true,
0438 | 					["OnClick"] = nil,
0439 | 					["OnClick"] = function() -- name: OnClick
0440 | 						-- upvalues: (copy) v_u_114, (ref) v_u_85, (ref) v_u_69
0441 | 						local v118 = v_u_114.userId
0442 | 						if os.clock() - v_u_85 >= 0.4 then
0443 | 							v_u_85 = os.clock()
0444 | 							v_u_69:FireServer("Decline", v118)
0445 | 						end
0446 | 					end
0447 | 				}
0448 | 				v_u_7.Button(v_u_81, v119)
0449 | 				return
0450 | 			elseif v107 == "waiting" or (v107 == "ready" or v107 == "active") then
0451 | 				local v120 = v107 == "waiting" and "Menunggu teman menerima undangan." or (v107 == "ready" and "Buka app Rojek dan terima order kalian." or "Bonus cair setelah semua pengantaran selesai.")
...
0465 | 					["Text"] = "Keluar dari Order Bareng",
0466 | 					["Quiet"] = true,
0467 | 					["OnClick"] = nil,
0468 | 					["OnClick"] = function() -- name: OnClick
0469 | 						-- upvalues: (ref) v_u_85, (ref) v_u_69
0470 | 						if os.clock() - v_u_85 >= 0.4 then
0471 | 							v_u_85 = os.clock()
0472 | 							v_u_69:FireServer("Leave", nil)
0473 | 						end
0474 | 					end
0475 | 				}
0476 | 				v_u_7.Button(v_u_81, v122)
0477 | 				return
0478 | 			else
0479 | 				if v107 == "completed" then
0480 | 					v_u_7.Card(v_u_81, {
0481 | 						["Title"] = "Order Bareng selesai!",
0482 | 						["Right"] = nil,
0483 | 						["Icon"] = "check",
0484 | 						["Highlight"] = true,
0485 | 						["Right"] = "+" .. v_u_5.FormatRp(v_u_73.bonus or 0)
0486 | 					})
...
0488 | 						local v123 = {
0489 | 							["Text"] = "Ajak grup main lagi",
0490 | 							["OnClick"] = nil,
0491 | 							["OnClick"] = function() -- name: OnClick
0492 | 								-- upvalues: (ref) v_u_85, (ref) v_u_69
0493 | 								if os.clock() - v_u_85 >= 0.4 then
0494 | 									v_u_85 = os.clock()
0495 | 									v_u_69:FireServer("Replay", nil)
0496 | 								end
0497 | 							end
0498 | 						}
0499 | 						v_u_7.Button(v_u_81, v123)
0500 | 					end
0501 | 				end
0502 | 				if v108 and not v_u_83 then
...
0509 | 							["Enabled"] = nil,
0510 | 							["OnClick"] = nil,
0511 | 							["Enabled"] = v124 >= 2,
0512 | 							["OnClick"] = function() -- name: OnClick
0513 | 								-- upvalues: (ref) v_u_85, (ref) v_u_69
0514 | 								if os.clock() - v_u_85 >= 0.4 then
0515 | 									v_u_85 = os.clock()
0516 | 									v_u_69:FireServer("Start", nil)
0517 | 								end
0518 | 							end
0519 | 						})
0520 | 					end
0521 | 					if (v_u_73.pending or 0) > 0 then
0522 | 						v_u_7.Note(v_u_81, string.format("%d undangan menunggu jawaban", v_u_73.pending))
0523 | 					end
...
0542 | 								["Chevron"] = true,
0543 | 								["OnClick"] = nil,
0544 | 								["OnClick"] = function() -- name: OnClick
0545 | 									-- upvalues: (copy) v_u_127, (ref) v_u_85, (ref) v_u_69
0546 | 									local v128 = v_u_127.userId
0547 | 									if os.clock() - v_u_85 >= 0.4 then
0548 | 										v_u_85 = os.clock()
0549 | 										v_u_69:FireServer("Invite", v128)
0550 | 									end
0551 | 								end
0552 | 							}
0553 | 							local v130 = v_u_7.Card(v_u_81, v129).Body.CardTitle
0554 | 							v130:SetAttribute("NoLang", true)
0555 | 							v130.Text = (v_u_127.displayName or v_u_127.name) .. "  @" .. v_u_127.name
0556 | 						end
0557 | 						if v126 == 0 then
0558 | 							v_u_7.Note(v_u_81, v108 and "Tidak ada teman lain yang bisa diundang." or "Belum ada teman di server ini.")
0559 | 						end
0560 | 					else
0561 | 						v_u_7.Note(v_u_81, "Memuat teman\226\128\166")
...
0568 | 							-- upvalues: (ref) v_u_83, (ref) v_u_79
0569 | 							v_u_83 = false
0570 | 							v_u_79()
0571 | 						end
0572 | 					}
0573 | 					v_u_7.Button(v_u_81, v131)
0574 | 				else
0575 | 					if not v108 and v107 ~= "completed" then
0576 | 						v_u_7.Note(v_u_81, "Ajak sampai 4 teman. Bonus bertambah 10% per driver dan cair kalau semua order selesai.")
0577 | 					end
0578 | 					local v132 = {
0579 | 						["Title"] = "Ajak teman di server",
0580 | 						["Detail"] = "Kirim undangan lewat HP.",
0581 | 						["Icon"] = "users",
0582 | 						["Chevron"] = true,
...
0591 | 						["Icon"] = "send",
0592 | 						["Chevron"] = true,
0593 | 						["OnClick"] = nil,
0594 | 						["OnClick"] = function() -- name: OnClick
0595 | 							-- upvalues: (ref) v_u_85, (ref) v_u_69
0596 | 							if os.clock() - v_u_85 >= 0.4 then
0597 | 								v_u_85 = os.clock()
0598 | 								v_u_69:FireServer("Roblox", nil)
0599 | 							end
0600 | 						end
0601 | 					}
0602 | 					v_u_7.Card(v_u_81, v133)
0603 | 					local v134 = {
0604 | 						["Title"] = "Bagikan tautan",
0605 | 						["Detail"] = "Kirim link lewat aplikasi lain.",
0606 | 						["Icon"] = "arrow-right",
0607 | 						["Chevron"] = true,
0608 | 						["OnClick"] = nil,
0609 | 						["OnClick"] = function() -- name: OnClick
0610 | 							-- upvalues: (ref) v_u_85, (ref) v_u_69
0611 | 							if os.clock() - v_u_85 >= 0.4 then
0612 | 								v_u_85 = os.clock()
0613 | 								v_u_69:FireServer("Share", nil)
0614 | 							end
0615 | 						end
0616 | 					}
0617 | 					v_u_7.Card(v_u_81, v134)
0618 | 					if v108 then
0619 | 						v_u_106()
0620 | 					end
0621 | 				end
0622 | 			end
0623 | 		end
0624 | 		local function v_u_135() -- name: refreshRoster
0625 | 			-- upvalues: (ref) v_u_83, (copy) p_u_66, (copy) v_u_69
0626 | 			if v_u_83 and (p_u_66.ActiveApp == "OrderBareng" and p_u_66.IsOpen) then
0627 | 				v_u_69:FireServer("List")
0628 | 			end
0629 | 		end
0630 | 		v_u_1.PlayerAdded:Connect(v_u_135)
0631 | 		v_u_1.PlayerRemoving:Connect(function()
0632 | 			-- upvalues: (copy) v_u_135
0633 | 			task.defer(v_u_135)
0634 | 		end)
0635 | 		v_u_69.OnClientEvent:Connect(function(p136, p_u_137)
0636 | 			-- upvalues: (ref) v_u_71, (ref) v_u_72, (ref) v_u_74, (ref) v_u_75, (copy) p_u_66, (copy) p_u_68, (ref) v_u_6, (ref) v_u_3, (ref) v_u_1, (ref) v_u_84, (ref) v_u_14, (ref) v_u_73, (ref) v_u_83, (copy) v_u_70, (ref) v_u_79, (copy) v_u_101
0637 | 			if type(p_u_137) == "table" then
0638 | 				if p136 == "List" then
0639 | 					v_u_71 = p_u_137
0640 | 				elseif p136 == "Invite" then
0641 | 					v_u_72 = p_u_137
0642 | 					v_u_74 = nil
...
0714 | 					v_u_101()
0715 | 				end
0716 | 			else
0717 | 				return
0718 | 			end
0719 | 		end)
0720 | 		v_u_79()
0721 | 		v_u_69:FireServer("Sync")
0722 | 	else
0723 | 		warn("[Order Bareng] RemoteEvent unavailable")
0724 | 	end
0725 | end
0726 | return v9
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderStatusController
SOURCE_MODE=FULL | DecompiledLength=5723
----- BEGIN FULL SOURCE -----
0001 | local v1 = game:GetService("ReplicatedStorage")
0002 | local v_u_2 = game:GetService("RunService")
0003 | local v_u_3 = game:GetService("Workspace")
0004 | local v_u_4 = require(v1.Rojek.Shared.OrderStates)
0005 | local v_u_5 = require(script.Parent:WaitForChild("UITheme"))
0006 | local v_u_6 = require(script.Parent:WaitForChild("NavigationController"))
0007 | local v_u_7 = v_u_5.Color
0008 | local v_u_8 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
0009 | local v_u_9 = Color3.fromRGB(239, 68, 68)
0010 | local v_u_10 = {
0011 | 	["Mabuk"] = true,
0012 | 	["Ujian"] = true,
0013 | 	["Ngobrol"] = true,
0014 | 	["Nenek"] = true
0015 | }
0016 | return {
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
0047 | 				["Name"] = nil,
0048 | 				["Size"] = nil,
0049 | 				["AutomaticSize"] = nil,
0050 | 				["Font"] = nil,
0051 | 				["TextSize"] = 14,
0052 | 				["TextTruncate"] = nil,
0053 | 				["Text"] = "",
0054 | 				["ZIndex"] = 45,
0055 | 				["Name"] = p17,
0056 | 				["Size"] = UDim2.new(0, 0, 1, 0),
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
0067 | 		local v_u_23 = Instance.new("Frame")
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
0092 | 				v28 = v27
0093 | 			end
0094 | 			local v29
0095 | 			if v26 == nil or v26.DeadlineAt == nil then
0096 | 				v29 = false
0097 | 			else
0098 | 				v29 = p_u_12.JobState == v_u_4.JobState.ToDropoff
0099 | 			end
0100 | 			local v30 = not v29
0101 | 			if v30 then
0102 | 				v30 = v28 ~= nil
0103 | 			end
0104 | 			local v31 = v29 or v30
0105 | 			if v29 then
0106 | 				v_u_21.Visible = true
0107 | 				v_u_23.Visible = true
0108 | 				local v32 = v26.DeadlineAt - v_u_3:GetServerTimeNow()
0109 | 				local v33 = math.abs(v32)
0110 | 				local v34 = math.ceil(v33)
0111 | 				v_u_21.Text = string.format("%s%d:%02d", v32 < 0 and "-" or "", v34 // 60, v34 % 60)
0112 | 				local v35 = v_u_21
0113 | 				local v36
0114 | 				if v32 < 15 then
0115 | 					v36 = v_u_9
0116 | 				else
0117 | 					v36 = v_u_7.Text
0118 | 				end
0119 | 				v35.TextColor3 = v36
0120 | 				local v37 = v26.Condition or 100
0121 | 				v_u_24.Size = UDim2.new(v37 / 100, 0, 1, 0)
0122 | 				local v38 = v_u_24
0123 | 				local v39
0124 | 				if v37 < 60 then
0125 | 					v39 = v_u_9
0126 | 				else
0127 | 					v39 = v_u_7.Accent
0128 | 				end
0129 | 				v38.BackgroundColor3 = v39
0130 | 				v_u_22.Text = v26.TraitLabel or ""
0131 | 				v_u_22.Visible = v26.TraitLabel ~= nil
0132 | 			elseif v30 then
0133 | 				local v40 = v_u_3:GetServerTimeNow()
0134 | 				if v27.ActionEnds == nil then
0135 | 					if v27.Phase == "ToDropoff" and (v27.StartedAt and v28.Limit) then
0136 | 						local v41 = v28.Limit - (v40 - v27.StartedAt)
0137 | 						local v42 = math.abs(v41)
0138 | 						local v43 = math.ceil(v42)
0139 | 						v_u_21.Visible = true
0140 | 						v_u_21.Text = string.format("%s%d:%02d", v41 < 0 and "-" or "", v43 // 60, v43 % 60)
0141 | 						local v44 = v_u_21
0142 | 						local v45
0143 | 						if v41 < 15 then
0144 | 							v45 = v_u_9
0145 | 						else
0146 | 							v45 = v_u_7.Text
0147 | 						end
0148 | 						v44.TextColor3 = v45
0149 | 					else
0150 | 						v_u_21.Visible = false
0151 | 					end
0152 | 				else
0153 | 					v_u_21.Visible = true
0154 | 					local v46 = v_u_21
0155 | 					local v47 = string.format
0156 | 					local v48 = v27.ActionEnds - v40
0157 | 					v46.Text = v47("Proses %.0f dtk", (math.max(0, v48)))
0158 | 					v_u_21.TextColor3 = v_u_7.Accent
0159 | 				end
0160 | 				if v27.Phase == "ToDropoff" then
0161 | 					local v49 = v27.Condition or 100
0162 | 					v_u_23.Visible = true
0163 | 					local v50 = v_u_24
0164 | 					local v51 = UDim2.new
0165 | 					local v52 = v49 / 100
0166 | 					v50.Size = v51(math.clamp(v52, 0, 1), 0, 1, 0)
0167 | 					local v53 = v_u_24
0168 | 					local v54
0169 | 					if v49 < 60 then
0170 | 						v54 = v_u_9
0171 | 					else
0172 | 						v54 = v_u_7.Accent
0173 | 					end
0174 | 					v53.BackgroundColor3 = v54
0175 | 				else
0176 | 					v_u_23.Visible = false
0177 | 				end
0178 | 				local v55 = v_u_22
0179 | 				local v56 = string.format
0180 | 				local v57 = v28.CargoName or ""
0181 | 				local v58 = tostring(v57)
0182 | 				local v59 = v28.Kg
0183 | 				v55.Text = v56("%s, %d kg", v58, tonumber(v59) or 0)
0184 | 				v_u_22.Visible = true
0185 | 			end
0186 | 			if v31 ~= v_u_25 then
0187 | 				v_u_25 = v31
0188 | 				v_u_14.Visible = v31
0189 | 			end
0190 | 		end)
0191 | 	end
0192 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderWaitController
SOURCE_MODE=FULL | DecompiledLength=7458
----- BEGIN FULL SOURCE -----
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
0018 | 		v_u_10.ZIndex = 45
0019 | 		v_u_10.Parent = p8
0020 | 		v_u_6.Glass(v_u_10, 20)
0021 | 		local v_u_11 = Instance.new("Frame")
0022 | 		v_u_11.Name = "ProgressRing"
0023 | 		v_u_11.Size = UDim2.new(0, 24, 0, 24)
0024 | 		v_u_11.Position = UDim2.new(0, 13, 0.5, 0)
0025 | 		v_u_11.AnchorPoint = Vector2.new(0, 0.5)
0026 | 		v_u_11.BackgroundTransparency = 1
0027 | 		v_u_11.ZIndex = 46
0028 | 		v_u_11.Parent = v_u_10
0029 | 		local function v_u_18(p12, p13, p14, p15) -- name: makeRing
0030 | 			-- upvalues: (ref) v_u_6
0031 | 			local v16 = Instance.new("Frame")
0032 | 			v16.Size = UDim2.new(0, 18, 0, 18)
0033 | 			v16.Position = UDim2.new(0, p13, 0, 3)
0034 | 			v16.BackgroundTransparency = 1
0035 | 			v16.ZIndex = 47
0036 | 			v16.Parent = p12
0037 | 			v_u_6.Corner(v16)
0038 | 			local v17 = Instance.new("UIStroke")
0039 | 			v17.Thickness = 3
0040 | 			v17.Color = p14
0041 | 			v17.Transparency = p15
0042 | 			v17.Parent = v16
0043 | 			return v17
0044 | 		end
0045 | 		v_u_18(v_u_11, 3, Color3.new(1, 1, 1), 0.82)
0046 | 		local function v23(p19) -- name: makeHalf
0047 | 			-- upvalues: (copy) v_u_11, (copy) v_u_18, (ref) v_u_6
0048 | 			local v20 = Instance.new("Frame")
0049 | 			v20.Size = UDim2.new(0, 12, 0, 24)
0050 | 			v20.Position = UDim2.new(0, p19 and 12 or 0, 0, 0)
0051 | 			v20.BackgroundTransparency = 1
0052 | 			v20.ClipsDescendants = true
0053 | 			v20.ZIndex = 47
0054 | 			v20.Parent = v_u_11
0055 | 			local v21 = v_u_18(v20, p19 and -9 or 3, v_u_6.Color.Accent, 0)
0056 | 			local v22 = Instance.new("UIGradient")
0057 | 			v22.Transparency = NumberSequence.new({
0058 | 				NumberSequenceKeypoint.new(0, 1),
0059 | 				NumberSequenceKeypoint.new(0.499, 1),
0060 | 				NumberSequenceKeypoint.new(0.5, 0),
0061 | 				NumberSequenceKeypoint.new(1, 0)
0062 | 			})
0063 | 			v22.Parent = v21
0064 | 			return v20, v22
0065 | 		end
0066 | 		local _, v_u_24 = v23(true)
0067 | 		local v_u_25, v_u_26 = v23(false)
0068 | 		local v_u_27 = Instance.new("Frame")
0069 | 		v_u_27.Name = "Spinner"
0070 | 		v_u_27.Size = UDim2.new(0, 18, 0, 18)
0071 | 		v_u_27.Position = UDim2.new(0, 16, 0.5, 0)
0072 | 		v_u_27.AnchorPoint = Vector2.new(0, 0.5)
0073 | 		v_u_27.BackgroundTransparency = 1
0074 | 		v_u_27.ZIndex = 46
0075 | 		v_u_27.Parent = v_u_10
0076 | 		v_u_6.Corner(v_u_27)
0077 | 		local v28 = Instance.new("UIStroke")
0078 | 		v28.Thickness = 3
0079 | 		v28.Color = v_u_6.Color.Accent
0080 | 		v28.Parent = v_u_27
0081 | 		local v_u_29 = Instance.new("UIGradient")
0082 | 		v_u_29.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.15), NumberSequenceKeypoint.new(1, 1) })
0083 | 		v_u_29.Parent = v28
0084 | 		local v_u_30 = v_u_6.Label(v_u_10, {
0085 | 			["Name"] = "WaitLabel",
0086 | 			["Size"] = nil,
0087 | 			["Position"] = nil,
0088 | 			["Font"] = nil,
0089 | 			["TextSize"] = 15,
0090 | 			["Text"] = "",
0091 | 			["ZIndex"] = 46,
0092 | 			["Size"] = UDim2.new(1, -56, 1, 0),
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
0103 | 		v_u_31.Visible = false
0104 | 		v_u_31.ZIndex = 45
0105 | 		v_u_31.Parent = p8
0106 | 		v_u_6.Glass(v_u_31, 16);
0107 | 		(v_u_31:FindFirstChildOfClass("UIStroke") or v_u_6.Outline(v_u_31, 0.4)).Color = Color3.fromRGB(245, 196, 81)
0108 | 		v_u_6.Interact(v_u_31, 1.03, 0.96)
0109 | 		v_u_6.Label(v_u_31, {
0110 | 			["Name"] = "HintLabel",
0111 | 			["Size"] = nil,
0112 | 			["Position"] = nil,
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
0123 | 			["TextXAlignment"] = Enum.TextXAlignment.Center
0124 | 		})
0125 | 		local v_u_32 = nil
0126 | 		local v_u_33 = 0
0127 | 		local v_u_34 = false
0128 | 		v_u_31.Activated:Connect(function()
0129 | 			-- upvalues: (ref) v_u_34, (ref) v_u_1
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
0144 | 					v_u_34 = false
0145 | 				end)
0146 | 			end
0147 | 		end)
0148 | 		local function v_u_41(p36) -- name: hintWanted
0149 | 			-- upvalues: (ref) v_u_4, (ref) v_u_3, (ref) v_u_32, (ref) v_u_33
0150 | 			if not (p36 and (p36.PrepFinishesAt and p36.PrepStartedAt)) then
0151 | 				return false
0152 | 			end
0153 | 			if v_u_4.LocalPlayer:GetAttribute("RadarKilat") == true then
0154 | 				return false
0155 | 			end
0156 | 			local v37 = v_u_3:GetServerTimeNow()
0157 | 			local v38 = p36.PrepFinishesAt - p36.PrepStartedAt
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
0168 | 			end
0169 | 			v_u_32 = v40
0170 | 			v_u_33 = v_u_33 + 1
0171 | 			return true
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
0183 | 				else
0184 | 					local v47 = (v46 - v44.PrepStartedAt) / (v44.PrepFinishesAt - v44.PrepStartedAt)
0185 | 					v45 = math.clamp(v47, 0, 1)
0186 | 				end
0187 | 			else
0188 | 				v45 = nil
0189 | 			end
0190 | 			local v48 = nil
0191 | 			if v45 then
0192 | 				local v49 = v45 * 360
0193 | 				v_u_25.Visible = v49 > 180
0194 | 				v_u_24.Rotation = v49 > 180 and 0 or v49 + 180
0195 | 				v_u_26.Rotation = v49 + 180
0196 | 				v48 = "Menunggu pesanan siap"
0197 | 			else
0198 | 				local v50 = p_u_9.JobState
0199 | 				local v51
0200 | 				if v44 == nil or (v50 ~= v_u_5.JobState.AtDropoff or v44.ServiceType == "Rojek") then
0201 | 					v51 = false
0202 | 				else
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
0213 | 			end
0214 | 			v_u_27.Visible = v45 == nil
0215 | 			v_u_11.Visible = v45 ~= nil
0216 | 			local v52 = v48 ~= nil
0217 | 			if v52 ~= v_u_42 then
0218 | 				v_u_42 = v52
0219 | 				if v52 then
0220 | 					v_u_10.Visible = true
0221 | 				end
0222 | 				v_u_6.Tween(v_u_10, v_u_7, {
0223 | 					["GroupTransparency"] = v52 and 0 or 1
0224 | 				}).Completed:Connect(function()
0225 | 					-- upvalues: (ref) v_u_42, (ref) v_u_10
0226 | 					if not v_u_42 then
0227 | 						v_u_10.Visible = false
0228 | 					end
0229 | 				end)
0230 | 			end
0231 | 		end)
0232 | 	end
0233 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.PanelsController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=44853
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
0021 | 	["HudController"] = nil,
0022 | 	["OnStateReceived"] = nil,
0023 | 	["ActivePanelId"] = nil,
0024 | 	["CurrentSnapshot"] = nil,
0025 | 	["SelectedPreviewColorId"] = "Hijau",
0026 | 	["PendingConfirmMotorId"] = nil,
0027 | 	["ActionBusy"] = false,
0028 | 	["UI"] = {}
0029 | }
0030 | local function v_u_21(p_u_14, p_u_15) -- name: invokeServerAction
0031 | 	-- upvalues: (copy) v_u_13, (copy) v_u_11
0032 | 	if not v_u_13.ActionBusy then
0033 | 		v_u_13.ActionBusy = true
0034 | 		task.spawn(function()
0035 | 			-- upvalues: (ref) v_u_11, (copy) p_u_14, (copy) p_u_15, (ref) v_u_13
0036 | 			local function v16()
0037 | 				-- upvalues: (ref) v_u_11, (ref) p_u_14, (ref) p_u_15
0038 | 				return v_u_11:InvokeServer(p_u_14, p_u_15 or {})
0039 | 			end
0040 | 			local v17, v18 = pcall(v16)
0041 | 			v_u_13.ActionBusy = false
0042 | 			if v17 and type(v18) == "table" then
0043 | 				if v18.State and v_u_13.OnStateReceived then
0044 | 					v_u_13.OnStateReceived(v18.State)
0045 | 				end
...
0054 | end
0055 | function v_u_13.Report(p_u_22, p_u_23) -- name: Report
0056 | 	-- upvalues: (copy) v_u_11
0057 | 	task.spawn(function()
0058 | 		-- upvalues: (ref) v_u_11, (copy) p_u_22, (copy) p_u_23
0059 | 		local function v24()
0060 | 			-- upvalues: (ref) v_u_11, (ref) p_u_22, (ref) p_u_23
0061 | 			v_u_11:InvokeServer("Analytics", {
0062 | 				["Event"] = p_u_22,
0063 | 				["Info"] = p_u_23
0064 | 			})
0065 | 		end
0066 | 		pcall(v24)
0067 | 	end)
0068 | end
...
0072 | 	local v26 = v_u_13.HudController
0073 | 	if v25 and v26 then
0074 | 		local v27, v28, _, v29, v30 = v26.GetMapNavigation()
0075 | 		v25:SetMarkers(v27, v28, nil)
0076 | 		v25:SetRoute(v29, v30)
0077 | 		local v31, v32, v33, v34 = v26.GetServiceNavigation()
0078 | 		v25:SetServiceMarker(v31, v32, v34)
0079 | 		v25:SetServiceRoute(v33, v34 or v_u_9.Color.Dropoff)
0080 | 		local v35 = game:GetService("Players").LocalPlayer.Character
0081 | 		if v35 then
0082 | 			local v36 = v35:GetPivot().Position
0083 | 			v25:TrimRoute(v36)
0084 | 			v25:TrimServiceRoute(v36)
0085 | 		end
0086 | 	end
...
0229 | 					v_u_13.MapView.Focus()
0230 | 				end
0231 | 				v_u_37()
0232 | 			end
0233 | 			v_u_13.RefreshActivePanel()
0234 | 			if not v63 then
0235 | 				for _, v_u_77 in ipairs(v60:GetDescendants()) do
0236 | 					if not v_u_77:IsA("UIListLayout") or (v_u_77.FillDirection ~= Enum.FillDirection.Vertical or (not v_u_77.Parent:IsA("ScrollingFrame") or v_u_77:GetAttribute("Settling"))) then
0237 | 						continue
0238 | 					end
0239 | 					local v_u_78 = v_u_77.Padding
0240 | 					v_u_77:SetAttribute("Settling", true)
0241 | 					v_u_77.Padding = UDim.new(v_u_78.Scale, v_u_78.Offset + 16)
0242 | 					v_u_9.Tween(v_u_77, v_u_9.Motion.Smooth, {
0243 | 						["Padding"] = v_u_78
0244 | 					}).Completed:Once(function()
0245 | 						-- upvalues: (copy) v_u_77, (copy) v_u_78
0246 | 						v_u_77.Padding = v_u_78
0247 | 						v_u_77:SetAttribute("Settling", nil)
0248 | 					end)
0249 | 				end
0250 | 				for _, v79 in ipairs(v60:GetDescendants()) do
0251 | 					if v79.Name ~= "Fill" or (not v79:IsA("Frame") or (v79.Parent.Name ~= "Bar" or v79.Size.X.Scale <= 0)) then
0252 | 						continue
0253 | 					end
0254 | 					local v80 = v79.Size
...
0331 | 			v_u_93.Position = UDim2.new(1, 20, 0, -6)
0332 | 			v_u_93.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
0333 | 			v_u_93.Font = v_u_9.Font.Bold
0334 | 			v_u_93.TextSize = 12
0335 | 			v_u_93.TextColor3 = Color3.new(1, 1, 1)
0336 | 			v_u_93.Text = "!"
0337 | 			v_u_93.ZIndex = 86
0338 | 			v_u_93:SetAttribute("NoLang", true)
0339 | 			v_u_93.Parent = v89
0340 | 			v_u_9.Corner(v_u_93, 8)
0341 | 			local v_u_94 = "TabDot_" .. v_u_87.Id
0342 | 			local function v95() -- name: refreshDot
0343 | 				-- upvalues: (copy) v_u_93, (ref) v_u_2, (copy) v_u_94
0344 | 				v_u_93.Visible = v_u_2.LocalPlayer:GetAttribute(v_u_94) == true
0345 | 			end
0346 | 			v_u_93.Visible = v_u_2.LocalPlayer:GetAttribute(v_u_94) == true
0347 | 			v_u_2.LocalPlayer:GetAttributeChangedSignal(v_u_94):Connect(v95)
0348 | 		end
0349 | 	end
0350 | end
0351 | function v_u_13.ApplySnapshot(p96) -- name: ApplySnapshot
0352 | 	-- upvalues: (copy) v_u_13, (copy) v_u_37
0353 | 	if type(p96) == "table" then
0354 | 		v_u_13.CurrentSnapshot = p96
...
0646 | 				if not v_u_13.ActionBusy then
0647 | 					v_u_13.ActionBusy = true
0648 | 					local v_u_164 = "NavigateFacility"
0649 | 					task.spawn(function()
0650 | 						-- upvalues: (ref) v_u_11, (copy) v_u_164, (copy) v_u_163, (ref) v_u_13
0651 | 						local function v165()
0652 | 							-- upvalues: (ref) v_u_11, (ref) v_u_164, (ref) v_u_163
0653 | 							return v_u_11:InvokeServer(v_u_164, v_u_163 or {})
0654 | 						end
0655 | 						local v166, v167 = pcall(v165)
0656 | 						v_u_13.ActionBusy = false
0657 | 						if v166 and type(v167) == "table" then
0658 | 							if v167.State and v_u_13.OnStateReceived then
0659 | 								v_u_13.OnStateReceived(v167.State)
0660 | 							end
...
1057 | 				if not v_u_13.ActionBusy then
1058 | 					v_u_13.ActionBusy = true
1059 | 					local v_u_261 = "NavigateFacility"
1060 | 					task.spawn(function()
1061 | 						-- upvalues: (ref) v_u_11, (copy) v_u_261, (copy) v_u_260, (ref) v_u_13
1062 | 						local function v262()
1063 | 							-- upvalues: (ref) v_u_11, (ref) v_u_261, (ref) v_u_260
1064 | 							return v_u_11:InvokeServer(v_u_261, v_u_260 or {})
1065 | 						end
1066 | 						local v263, v264 = pcall(v262)
1067 | 						v_u_13.ActionBusy = false
1068 | 						if v263 and type(v264) == "table" then
1069 | 							if v264.State and v_u_13.OnStateReceived then
1070 | 								v_u_13.OnStateReceived(v264.State)
1071 | 							end
...
1104 | 		if not v_u_13.ActionBusy then
1105 | 			v_u_13.ActionBusy = true
1106 | 			local v_u_270 = "NavigateFacility"
1107 | 			task.spawn(function()
1108 | 				-- upvalues: (ref) v_u_11, (copy) v_u_270, (copy) v_u_269, (ref) v_u_13
1109 | 				local function v271()
1110 | 					-- upvalues: (ref) v_u_11, (ref) v_u_270, (ref) v_u_269
1111 | 					return v_u_11:InvokeServer(v_u_270, v_u_269 or {})
1112 | 				end
1113 | 				local v272, v273 = pcall(v271)
1114 | 				v_u_13.ActionBusy = false
1115 | 				if v272 and type(v273) == "table" then
1116 | 					if v273.State and v_u_13.OnStateReceived then
1117 | 						v_u_13.OnStateReceived(v273.State)
1118 | 					end
...
1229 | 			["Key"] = "LowGraphics",
1230 | 			["Label"] = "Kualitas Grafis",
1231 | 			["Default"] = false,
1232 | 			["OnText"] = "LOW",
1233 | 			["OffText"] = "HIGH"
1234 | 		},
1235 | 		{
1236 | 			["Key"] = "MotorSteerSlider",
1237 | 			["Label"] = "Setir Motor (HP)",
1238 | 			["Default"] = false,
1239 | 			["OnText"] = "SLIDER",
1240 | 			["OffText"] = "TOMBOL \226\128\185 \226\128\186"
1241 | 		}
1242 | 	}
1243 | 	local v309 = {}
...
1314 | 				if not v_u_13.ActionBusy then
1315 | 					v_u_13.ActionBusy = true
1316 | 					local v_u_326 = "UpdateSettings"
1317 | 					task.spawn(function()
1318 | 						-- upvalues: (ref) v_u_11, (copy) v_u_326, (copy) v_u_325, (ref) v_u_13
1319 | 						local function v327()
1320 | 							-- upvalues: (ref) v_u_11, (ref) v_u_326, (ref) v_u_325
1321 | 							return v_u_11:InvokeServer(v_u_326, v_u_325 or {})
1322 | 						end
1323 | 						local v328, v329 = pcall(v327)
1324 | 						v_u_13.ActionBusy = false
1325 | 						if v328 and type(v329) == "table" then
1326 | 							if v329.State and v_u_13.OnStateReceived then
1327 | 								v_u_13.OnStateReceived(v329.State)
1328 | 							end
...
1410 | 		if not v_u_13.ActionBusy then
1411 | 			v_u_13.ActionBusy = true
1412 | 			local v_u_344 = "UpdateSettings"
1413 | 			task.spawn(function()
1414 | 				-- upvalues: (ref) v_u_11, (copy) v_u_344, (copy) v_u_343, (ref) v_u_13
1415 | 				local function v345()
1416 | 					-- upvalues: (ref) v_u_11, (ref) v_u_344, (ref) v_u_343
1417 | 					return v_u_11:InvokeServer(v_u_344, v_u_343 or {})
1418 | 				end
1419 | 				local v346, v347 = pcall(v345)
1420 | 				v_u_13.ActionBusy = false
1421 | 				if v346 and type(v347) == "table" then
1422 | 					if v347.State and v_u_13.OnStateReceived then
1423 | 						v_u_13.OnStateReceived(v347.State)
1424 | 					end
----- END RELEVANT SOURCE EXCERPTS -----

[OTHER MODULES WITH ORDER/DRIVE CALL SITES]

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AdminPanel
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=172088
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0008 | local v_u_8 = v_u_6.Font
0009 | local v_u_9 = v_u_5.Text
0010 | local v_u_10 = v4.FormatRp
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
0028 | 	} or v21
0029 | end
...
0275 | 			local v87
0276 | 			if v_u_85.UserId == v_u_54 then
0277 | 				v87 = v_u_7.Accent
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
0289 | 			local v89 = Instance.new("ImageLabel")
0290 | 			v89.Size = UDim2.fromOffset(40, 40)
...
0545 | 				["TextColor3"] = v_u_7.TextMuted
0546 | 			}
0547 | 			local v143 = string.format
0548 | 			local v144 = v97.Motors or 1
0549 | 			local v145 = v97.ActiveMotor
0550 | 			local v146 = tostring(v145)
0551 | 			local v147 = v97.Damage or 0
0552 | 			local v148 = v97.Availability
0553 | 			local v149 = tostring(v148)
0554 | 			local v150 = v97.JobState
0555 | 			v142.Text = v143("%d motor (aktif %s, rusak %d/10)  \226\128\162  %s  \226\128\162  %s%s", v144, v146, v147, v149, tostring(v150), v97.Temporary and "  \226\128\162  sesi sementara (tidak disimpan)" or "")
0556 | 			v141(v136, v142)
0557 | 			local v151 = v_u_5.Block(v_u_68, "Money", 140)
0558 | 			v_u_44(v151, "Uang", 10)
0559 | 			local v_u_152 = v_u_32(v151, "Jumlah, mis. 100000", UDim2.new(0.4, -14, 0, 38), UDim2.fromOffset(14, 40), true)
0560 | 			local v161 = {
0561 | 				["Text"] = "+ Beri",
...
3446 | 	local function v_u_1078() -- name: renderCodes
3447 | 		-- upvalues: (ref) v_u_5, (copy) v_u_70, (ref) v_u_44, (ref) v_u_32, (ref) v_u_980, (ref) v_u_9, (ref) v_u_8, (ref) v_u_7, (ref) v_u_10, (copy) v_u_57, (ref) v_u_22, (ref) v_u_12, (ref) v_u_979, (ref) v_u_52, (ref) v_u_55, (copy) v_u_981, (ref) v_u_46, (ref) v_u_40
3448 | 		v_u_5.Clear(v_u_70)
3449 | 		local v986 = v_u_5.Block(v_u_70, "CreateCode", 146)
3450 | 		v_u_44(v986, "Buat kode baru (berlaku di semua server, tiap pemain 1x pakai)", 10)
3451 | 		local v_u_987 = v_u_32(v986, "Kode, mis. ROJEK2026", UDim2.new(0.3, -18, 0, 38), UDim2.fromOffset(14, 42))
3452 | 		v_u_987.Name = "CodeInput"
3453 | 		v_u_987:SetAttribute("NoLang", true)
3454 | 		local v_u_988 = v_u_32(v986, "Hadiah (Rp)", UDim2.new(0.25, -8, 0, 38), UDim2.new(0.3, 2, 0, 42), true)
3455 | 		v_u_988.Name = "RewardInput"
3456 | 		local v_u_989 = v_u_32(v986, "Hari (kosong = selamanya)", UDim2.new(0.25, -8, 0, 38), UDim2.new(0.55, 2, 0, 42), true)
3457 | 		v_u_989.Name = "DaysInput"
3458 | 		local v_u_990 = v_u_32(v986, "Kuota (kosong = \226\136\158)", UDim2.new(0.2, -16, 0, 38), UDim2.new(0.8, 2, 0, 42), true)
3459 | 		v_u_990.Name = "MaxUsesInput"
3460 | 		local v991 = v_u_980.Code
...
3475 | 			["Text"] = "",
3476 | 			["Size"] = UDim2.new(0.65, -14, 0, 38),
3477 | 			["Position"] = UDim2.fromOffset(14, 94),
3478 | 			["Font"] = v_u_8.Medium,
3479 | 			["TextColor3"] = v_u_7.TextMuted
3480 | 		})
3481 | 		v_u_995.TextWrapped = true
3482 | 		v_u_995:SetAttribute("NoLang", true)
3483 | 		local function v_u_1002() -- name: updatePreview
3484 | 			-- upvalues: (copy) v_u_988, (copy) v_u_989, (copy) v_u_990, (copy) v_u_987, (copy) v_u_995, (ref) v_u_10
3485 | 			local v996 = v_u_988.Text
3486 | 			local v997 = tonumber(v996)
3487 | 			local v998 = v_u_989.Text
3488 | 			local v999 = tonumber(v998)
3489 | 			local v1000 = v_u_990.Text
...
3609 | 						["TextSize"] = 18,
3610 | 						["Text"] = nil,
3611 | 						["Size"] = UDim2.new(0.6, -14, 0, 24),
3612 | 						["Position"] = UDim2.fromOffset(14, 8),
3613 | 						["Font"] = v_u_8.Bold,
3614 | 						["Text"] = v_u_1030.Code
3615 | 					})
3616 | 					v1032:SetAttribute("NoLang", true)
3617 | 					v1032.Text = v_u_1030.Code
3618 | 					local v1033 = v_u_981[v_u_1030.Status] or v_u_981.inactive
3619 | 					local v1034 = v_u_9(v1031, {
3620 | 						["Name"] = "Status",
3621 | 						["Size"] = nil,
3622 | 						["Position"] = nil,
3623 | 						["Font"] = nil,
...
3627 | 						["Size"] = UDim2.new(0.4, -14, 0, 24),
3628 | 						["Position"] = UDim2.new(0.6, 0, 0, 8),
3629 | 						["Font"] = v_u_8.Bold,
3630 | 						["TextColor3"] = v1033[2],
3631 | 						["Text"] = (v_u_1030.Status == "active" and "\226\156\147 VALID  \226\128\162  " or "\195\151 TIDAK VALID  \226\128\162  ") .. v1033[1]
3632 | 					})
3633 | 					v1034.TextXAlignment = Enum.TextXAlignment.Right
3634 | 					v1034:SetAttribute("NoLang", true)
3635 | 					v1034.Text = (v_u_1030.Status == "active" and "\226\156\147 VALID  \226\128\162  " or "\195\151 TIDAK VALID  \226\128\162  ") .. v1033[1]
3636 | 					local v1035
3637 | 					if v_u_1030.ExpiresAt then
3638 | 						if v1028 < v_u_1030.ExpiresAt then
3639 | 							local v1036 = "s/d "
3640 | 							local v1037 = v_u_1030.ExpiresAt
3641 | 							local v1038 = not v1037 and "" or os.date("%d/%m %H:%M", v1037)
...
3677 | 					local v1050 = string.format
3678 | 					local v1051 = v_u_10(v_u_1030.Reward)
3679 | 					local v1052 = v_u_1030.Uses
3680 | 					local v1053 = not v_u_1030.MaxUses and "" or " / " .. v_u_1030.MaxUses
3681 | 					local v1054 = v_u_1030.CreatedBy
3682 | 					v1049.Text = v1050("Hadiah %s  \226\128\162  dipakai %d%s pemain  \226\128\162  %s  \226\128\162  dibuat %s, %s", v1051, v1052, v1053, v1035, tostring(v1054), v_u_46(v_u_1030.CreatedAt))
3683 | 					local v1055 = v1048(v1031, v1049)
3684 | 					v1055:SetAttribute("NoLang", true)
3685 | 					v1055.Text = v1055.Text .. ""
3686 | 					v_u_40(v1031, v_u_1030.Active and "Nonaktifkan" or "Aktifkan", UDim2.fromOffset(130, 32), UDim2.fromOffset(14, 60), function()
3687 | 						-- upvalues: (copy) v_u_1030, (ref) v_u_57, (ref) v_u_7, (ref) v_u_22, (ref) v_u_12, (ref) v_u_979, (ref) v_u_980, (ref) v_u_52, (ref) v_u_55, (ref) v_u_70
3688 | 						local v_u_1056 = {
3689 | 							["Code"] = v_u_1030.Code,
3690 | 							["Active"] = not v_u_1030.Active
3691 | 						}
...
3846 | 		-- upvalues: (copy) v_u_49, (copy) v_u_61
3847 | 		if v_u_49.Visible then
3848 | 			task.spawn(v_u_61)
3849 | 		end
3850 | 	end)
3851 | 	local function v1085() -- name: open
3852 | 		-- upvalues: (ref) v_u_11, (copy) p_u_47
3853 | 		if v_u_11:GetAttribute("RojekAdmin") then
3854 | 			p_u_47.OpenPanel("Admin")
3855 | 		end
3856 | 	end
3857 | 	v_u_14.Open = v1085
3858 | 	local v_u_1086 = Instance.new("ScreenGui")
3859 | 	v_u_1086.Name = "AdminCheatGui"
3860 | 	v_u_1086.ResetOnSpawn = false
...
3883 | 	v_u_1089.Parent = v_u_1088
3884 | 	local v_u_1090 = false
3885 | 	local v_u_1091 = nil
3886 | 	local v_u_1092 = nil
3887 | 	local v_u_1093 = nil
3888 | 	local function v_u_1098() -- name: fitWindow
3889 | 		-- upvalues: (copy) v_u_1086, (ref) v_u_6, (copy) v_u_1089, (copy) v_u_1088, (ref) v_u_1090, (ref) v_u_1092, (ref) v_u_1093
3890 | 		local v1094 = v_u_1086:GetAttribute("TestSize") or v_u_1086.AbsoluteSize
3891 | 		if v1094.X > 0 then
3892 | 			local v1095 = v_u_6.ScreenScale(v1094)
3893 | 			local v1096 = math.max(v1095, 0.75)
3894 | 			v_u_1089.Scale = v1096
3895 | 			v_u_1088.Size = UDim2.fromScale(0.96 / v1096, 0.92 / v1096)
3896 | 			local v1097 = v_u_1090
3897 | 			v_u_1090 = v1094.X * 0.96 / v1096 < 1250
...
3900 | 			end
3901 | 			if v1097 ~= v_u_1090 and (v_u_1093 and v_u_1086.Enabled) then
3902 | 				v_u_1093()
3903 | 			end
3904 | 		end
3905 | 	end
3906 | 	v_u_1086:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_1098)
3907 | 	v_u_1086:GetAttributeChangedSignal("TestSize"):Connect(v_u_1098)
3908 | 	v_u_9(v_u_1088, {
3909 | 		["Name"] = "Title",
3910 | 		["Size"] = nil,
3911 | 		["Position"] = nil,
3912 | 		["Font"] = nil,
3913 | 		["TextSize"] = 20,
3914 | 		["Text"] = "PEMAIN MENCURIGAKAN (CHEAT)",
...
3935 | 		["Text"] = "",
3936 | 		["Size"] = UDim2.new(1, -200, 0, 26),
3937 | 		["Position"] = UDim2.new(0, 14, 1, -6),
3938 | 		["AnchorPoint"] = Vector2.new(0, 1),
3939 | 		["Font"] = v_u_8.Medium,
3940 | 		["TextColor3"] = v_u_7.TextMuted
3941 | 	})
3942 | 	v_u_1101:SetAttribute("NoLang", true)
3943 | 	local v_u_1102 = v_u_9(v_u_1088, {
3944 | 		["Name"] = "Summary",
3945 | 		["Size"] = nil,
3946 | 		["Position"] = nil,
3947 | 		["Font"] = nil,
3948 | 		["TextSize"] = 14,
3949 | 		["TextColor3"] = nil,
3950 | 		["Text"] = "",
3951 | 		["Size"] = UDim2.new(0.45, -14, 0, 36),
3952 | 		["Position"] = UDim2.fromOffset(20, 56),
3953 | 		["Font"] = v_u_8.Medium,
3954 | 		["TextColor3"] = v_u_7.TextMuted
3955 | 	})
3956 | 	v_u_1102:SetAttribute("NoLang", true)
3957 | 	v_u_1102.TextWrapped = true
3958 | 	local v_u_1103 = nil
3959 | 	local function v_u_1110() -- name: loadCheats
3960 | 		-- upvalues: (copy) v_u_1101, (ref) v_u_7, (ref) v_u_22, (ref) v_u_1103, (copy) v_u_1100, (ref) v_u_1093
3961 | 		v_u_1101.Text = "Memuat..."
3962 | 		v_u_1101.TextColor3 = v_u_7.TextMuted
3963 | 		local v1104 = v_u_22("CheatList")
...
4238 | 		["Quiet"] = true,
4239 | 		["OnClick"] = nil,
4240 | 		["Size"] = UDim2.fromOffset(110, 34),
4241 | 		["Position"] = UDim2.new(1, -60, 0, 9),
4242 | 		["OnClick"] = function()
4243 | 			-- upvalues: (copy) v_u_1086, (ref) v_u_11, (copy) p_u_47
4244 | 			v_u_1086.Enabled = false
4245 | 			if v_u_11:GetAttribute("RojekAdmin") then
4246 | 				p_u_47.OpenPanel("Admin")
4247 | 			end
4248 | 		end
4249 | 	}
4250 | 	local v1169 = v_u_5.Button(v_u_1088, v1168)
4251 | 	v1169.TextSize = 14
4252 | 	v1169.AnchorPoint = Vector2.new(1, 0)
...
4261 | 		["Position"] = UDim2.new(1, -14, 0, 9),
4262 | 		["OnClick"] = v1167
4263 | 	}
4264 | 	local v1171 = v_u_5.Button(v_u_1088, v1170)
4265 | 	v1171.TextSize = 14
4266 | 	v1171.AnchorPoint = Vector2.new(1, 0)
4267 | 	v1171.Name = "CloseCheats"
4268 | 	v1171:SetAttribute("NoLang", true)
4269 | 	v1087.Activated:Connect(v1167)
4270 | 	local function v_u_1180(p1172) -- name: kindsText
4271 | 		-- upvalues: (ref) v_u_1111
4272 | 		local v1173 = v_u_1111 and v_u_1111.KindNames or {}
4273 | 		local v1174 = {}
4274 | 		for v1175, v1176 in pairs(p1172 or {}) do
4275 | 			local v1177 = string.format
...
4417 | 						v1220 = v_u_13
4418 | 					end
4419 | 					v1219.TextColor3 = v1220
4420 | 					local v1221 = v_u_1207.Count
4421 | 					v1219.Text = tostring(v1221) .. "\195\151"
4422 | 					local v1222 = v1217(v1218, v1219)
4423 | 					v1222.TextXAlignment = Enum.TextXAlignment.Center
4424 | 					v1222:SetAttribute("NoLang", true)
4425 | 					local v1223 = v_u_9
4426 | 					local v1224 = {
4427 | 						["Name"] = "PlayerName",
4428 | 						["Size"] = nil,
4429 | 						["Position"] = nil,
4430 | 						["Font"] = nil,
4431 | 						["TextSize"] = 17,
...
4443 | 					local v1230
4444 | 					if v_u_1207.Disabled then
4445 | 						v1230 = v_u_12
4446 | 					else
4447 | 						v1230 = v_u_7.Text
4448 | 					end
4449 | 					v1229.TextColor3 = v1230
4450 | 					v1229:SetAttribute("NoLang", true)
4451 | 					v1229.TextTruncate = Enum.TextTruncate.AtEnd
4452 | 					local v1231 = v_u_9
4453 | 					local v1232 = {
4454 | 						["Name"] = "Info",
4455 | 						["Size"] = nil,
4456 | 						["Position"] = nil,
4457 | 						["Font"] = nil,
...
4464 | 						["TextColor3"] = v_u_7.TextMuted
4465 | 					}
4466 | 					local v1233 = string.format
4467 | 					local v1234 = v_u_1207.UserId
4468 | 					local v1235 = v_u_1207.Last
4469 | 					v1232.Text = v1233("UserId %d  \226\128\162  terakhir %s  \226\128\162  %s", v1234, not v1235 and "" or os.date("%d/%m %H:%M", v1235), v_u_1180(v_u_1207.Kinds))
4470 | 					local v1236 = v1231(v1216, v1232)
4471 | 					v1236:SetAttribute("NoLang", true)
4472 | 					v1236.TextTruncate = Enum.TextTruncate.AtEnd
4473 | 					local v1237 = v_u_9
4474 | 					local v1238 = v1216
4475 | 					local v1239 = {
4476 | 						["Name"] = "Last",
4477 | 						["Size"] = nil,
4478 | 						["Position"] = nil,
...
4495 | 						local v1244 = v1205[v_u_1207.LastKind] or (v_u_1207.LastKind or "?")
4496 | 						local v1245 = tostring(v1244)
4497 | 						local v1246 = v_u_1207.LastDetail or ""
4498 | 						v1240 = v1243("Terakhir: %s  \226\128\148  %s", v1245, (tostring(v1246)))
4499 | 					end
4500 | 					v1239.Text = v1240
4501 | 					local v1247 = v1237(v1238, v1239)
4502 | 					v1247:SetAttribute("NoLang", true)
4503 | 					v1247.TextTruncate = Enum.TextTruncate.AtEnd
4504 | 					if type(v1208) == "table" then
4505 | 						local v1248 = v1208.Recent
4506 | 						if type(v1248) == "table" then
4507 | 							for v1249, v1250 in ipairs(v1208.Recent) do
4508 | 								local v1251 = v_u_9
4509 | 								local v1252 = {
...
4524 | 								local v1254 = v1250.At
4525 | 								local v1255 = not v1254 and "" or os.date("%d/%m %H:%M", v1254)
4526 | 								local v1256 = v1205[v1250.Kind] or v1250.Kind
4527 | 								local v1257 = tostring(v1256)
4528 | 								local v1258 = v1250.Detail or ""
4529 | 								v1252.Text = v1253("%s  \226\128\162  %s  \226\128\162  %s", v1255, v1257, (tostring(v1258)))
4530 | 								local v1259 = v1251(v1216, v1252)
4531 | 								v1259:SetAttribute("NoLang", true)
4532 | 								v1259.TextTruncate = Enum.TextTruncate.AtEnd
4533 | 							end
4534 | 							local v1260 = #v1208.Recent * 20 + 82 + 4
4535 | 							for v1261, v_u_1262 in ipairs(v1209) do
4536 | 								local v1263 = v1260 + (v1261 - 1) * 34
4537 | 								local v1264 = {
4538 | 									["Text"] = "Putar",
...
4570 | 								local v1270 = not v1269 and "" or os.date("%d/%m %H:%M", v1269)
4571 | 								local v1271 = v_u_1262.Seconds or 0
4572 | 								local v1272 = v_u_1262.Number or "?"
4573 | 								local v1273 = tostring(v1272)
4574 | 								local v1274 = v1205[v_u_1262.Kind] or v_u_1262.Kind
4575 | 								v1267.Text = v1268("Rekaman %s  \226\128\162  %d dtk  \226\128\162  deteksi ke-%s: %s", v1270, v1271, v1273, (tostring(v1274)))
4576 | 								local v1275 = v1266(v1216, v1267)
4577 | 								v1275:SetAttribute("NoLang", true)
4578 | 								v1275.TextTruncate = Enum.TextTruncate.AtEnd
4579 | 							end
4580 | 						end
4581 | 					end
4582 | 					local v_u_1276 = v_u_1207.UserId
4583 | 					local v1277 = v1208 and "Tutup" or "Riwayat"
4584 | 					local v1278 = UDim2.fromOffset(100, 36)
...
4678 | 							end
4679 | 						}
4680 | 						local v1293 = v_u_5.Button(v1216, v1292)
4681 | 						v1293.TextSize = 14
4682 | 						v1293.Name = "PlayRecording"
4683 | 						v1293.BackgroundColor3 = v_u_13
4684 | 						v1293.TextColor3 = Color3.new(0, 0, 0)
4685 | 						v1293:SetAttribute("NoLang", true)
4686 | 					end
4687 | 					local v_u_1294 = 0
4688 | 					local v_u_1295 = nil
4689 | 					local v1296 = v_u_40
4690 | 					local v1297 = "Wipe data"
4691 | 					local v1298 = UDim2.fromOffset(110, 36)
4692 | 					local v1299
...
5090 | 				v1389 = v_u_12
5091 | 			end
5092 | 			v1388.TextColor3 = v1389
5093 | 		end)
5094 | 	end
5095 | 	local function v1390() -- name: openCheats
5096 | 		-- upvalues: (ref) v_u_11, (copy) p_u_47, (copy) v_u_1086, (copy) v_u_1098, (ref) v_u_1093, (copy) v_u_1110
5097 | 		if v_u_11:GetAttribute("RojekAdmin") then
5098 | 			p_u_47.CloseAllPanels()
5099 | 			v_u_1086.Enabled = true
5100 | 			v_u_1098()
5101 | 			v_u_1093()
5102 | 			task.spawn(v_u_1110)
5103 | 		end
5104 | 	end
...
5125 | 		["ZIndex"] = 41,
5126 | 		["Position"] = UDim2.fromScale(0.5, 0.5),
5127 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5)
5128 | 	})
5129 | 	v_u_1392.Activated:Connect(v1085)
5130 | 	local function v1393() -- name: showButton
5131 | 		-- upvalues: (copy) v_u_1392, (ref) v_u_11
5132 | 		v_u_1392.Visible = v_u_11:GetAttribute("RojekAdmin") == true
5133 | 	end
5134 | 	v_u_11:GetAttributeChangedSignal("RojekAdmin"):Connect(v1393)
5135 | 	v_u_1392.Visible = v_u_11:GetAttribute("RojekAdmin") == true
5136 | 	v_u_3.InputBegan:Connect(function(p1394, p1395)
5137 | 		-- upvalues: (copy) p_u_47, (ref) v_u_11
5138 | 		if not p1395 and p1394.KeyCode == Enum.KeyCode.F4 then
5139 | 			if p_u_47.ActivePanelId == "Admin" then
5140 | 				p_u_47.CloseAllPanels()
5141 | 				return
5142 | 			end
5143 | 			if v_u_11:GetAttribute("RojekAdmin") then
5144 | 				p_u_47.OpenPanel("Admin")
5145 | 			end
5146 | 		end
5147 | 	end)
5148 | end
5149 | return v_u_14
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AppController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=85967
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0007 | local v_u_7 = require(v3.Rojek.Shared.ServiceDefinitions)
0008 | local v_u_8 = require(v3.Rojek.Shared.CurrencyFormatter)
0009 | local v_u_9 = require(v3.Rojek.Shared.CustomerDialogueData)
0010 | local v_u_10 = require(script.Parent:WaitForChild("PhoneKit"))
0011 | local v_u_11 = require(script.Parent:WaitForChild("PhoneIcons"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("UITheme"))
0013 | local v_u_13 = game:GetService("TextService")
0014 | local v_u_14 = v3.Rojek.Remotes:WaitForChild("PlayerAction")
0015 | local v_u_15 = v_u_1.LocalPlayer
0016 | local v_u_377 = {
0017 | 	["Container"] = nil,
0018 | 	["PhoneController"] = nil,
0019 | 	["MapController"] = nil,
0020 | 	["NavigationController"] = nil,
0021 | 	["NotificationController"] = nil,
0022 | 	["HudController"] = nil,
0023 | 	["PanelsController"] = nil,
0024 | 	["CurrentStateVersion"] = 0,
0025 | 	["ServerTimeOffset"] = 0,
0026 | 	["Availability"] = v_u_5.Availability.Offline,
0027 | 	["JobState"] = v_u_5.JobState.None,
0028 | 	["Profile"] = nil,
0029 | 	["CurrentOrder"] = nil,
0030 | 	["ChatMessages"] = {},
0031 | 	["CancelPenaltyPreview"] = 0,
0032 | 	["ShownCompletionOrderId"] = nil,
0033 | 	["SelectedCancelReason"] = v_u_5.CancelReasons[1],
0034 | 	["UI"] = {},
0035 | 	["HEADER_H"] = 92,
0036 | 	["PAGE_TOP"] = 84,
...
0077 | 			local v24 = v_u_377.UI.QuickChatButtons
0078 | 			if v24 then
0079 | 				v24 = v_u_377.UI.QuickChatButtons[v23.Id]
0080 | 			end
0081 | 			if not v24 then
0082 | 				continue
0083 | 			end
0084 | 			local v25 = table.find(v23.States, v_u_377.JobState) ~= nil
0085 | 			v24.LayoutOrder = (v25 and 0 or 100) + table.find(v_u_9.QuickChats, v23)
0086 | 			v24.Visible = v25
0087 | 			v24.Interactable = v25
0088 | 			v24.Active = v25
0089 | 			v24.AutoButtonColor = v25
0090 | 			local v26
0091 | 			if v25 then
...
0140 | 		if v_u_377.OnPageChanged then
0141 | 			v_u_377.OnPageChanged(p30)
0142 | 		end
0143 | 	end,
0144 | 	["SelectWorkTab"] = function(p37) -- name: SelectWorkTab
0145 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5
0146 | 		v_u_377.WorkTab = p37
0147 | 		if not v_u_5.IsActiveOrder(v_u_377.JobState) then
0148 | 			v_u_377.ShowPage("Dashboard")
0149 | 		end
0150 | 	end,
0151 | 	["InvokeAction"] = function(p_u_38, p_u_39) -- name: InvokeAction
0152 | 		-- upvalues: (copy) v_u_14, (copy) v_u_377
0153 | 		task.spawn(function()
0154 | 			-- upvalues: (ref) v_u_14, (copy) p_u_38, (copy) p_u_39, (ref) v_u_377
0155 | 			local function v40()
0156 | 				-- upvalues: (ref) v_u_14, (ref) p_u_38, (ref) p_u_39
0157 | 				return v_u_14:InvokeServer(p_u_38, p_u_39)
0158 | 			end
0159 | 			local v41, v42 = pcall(v40)
0160 | 			if v41 and type(v42) == "table" then
0161 | 				if v42.State then
0162 | 					v_u_377.ApplyServerState(v42.State)
0163 | 				end
0164 | 				if v42.Message and (not v42.Success and v_u_377.NotificationController) then
...
0547 | 			["ZIndex"] = 73,
0548 | 			["Position"] = UDim2.fromScale(0.5, 0.5),
0549 | 			["AnchorPoint"] = Vector2.new(0.5, 0.5)
0550 | 		})
0551 | 		v44.RadarCoreBtn = v109
0552 | 		v109.Activated:Connect(function()
0553 | 			-- upvalues: (ref) v_u_5, (ref) v_u_377, (ref) v_u_1
0554 | 			if v_u_5.IsActiveOrder(v_u_377.JobState) then
0555 | 				return
0556 | 			elseif v_u_1.LocalPlayer:GetAttribute("RoBoxBusy") == true and v_u_377.Availability ~= v_u_5.Availability.Online then
0557 | 				return
0558 | 			elseif v_u_1.LocalPlayer:GetAttribute("ConvoyPartnerId") == nil or v_u_377.Availability == v_u_5.Availability.Online then
0559 | 				local v112 = v_u_377.Availability ~= v_u_5.Availability.Online
0560 | 				v_u_377.InvokeAction("SetOnline", {
0561 | 					["Online"] = v112
0562 | 				})
0563 | 			else
0564 | 				v_u_377.InvokeAction("SetOnline", {
0565 | 					["Online"] = true
0566 | 				})
0567 | 			end
0568 | 		end)
0569 | 		v44.RadarTitleLabel = v_u_72(v93, {
0570 | 			["Name"] = "RadarTitle",
0571 | 			["Size"] = nil,
...
0691 | 			v_u_113.BackgroundColor3 = v_u_114
0692 | 		end)
0693 | 		local v_u_121 = false
0694 | 		v_u_113.Activated:Connect(function()
0695 | 			-- upvalues: (ref) v_u_121, (ref) v_u_377
0696 | 			if not v_u_121 then
0697 | 				v_u_121 = true
0698 | 				v_u_377.InvokeAction("SpawnMotor", {})
0699 | 				v_u_121 = false
0700 | 			end
0701 | 		end)
0702 | 		v44.SpawnMotorCard = v_u_113
0703 | 		local v122 = Instance.new("Frame")
0704 | 		v122.Name = "ServicesHeader"
0705 | 		v122.Size = UDim2.new(1, 0, 0, 24)
...
0734 | 				local v125 = v_u_377.Profile and v_u_377.Profile.ActiveServices
0735 | 				if v125 then
0736 | 					v125 = v_u_377.Profile.ActiveServices[v124]
0737 | 				end
0738 | 				if v125 then
0739 | 					continue
0740 | 				end
0741 | 				v_u_377.InvokeAction("ToggleService", {
0742 | 					["ServiceType"] = nil,
0743 | 					["Enabled"] = true,
0744 | 					["ServiceType"] = v124
0745 | 				})
0746 | 			end
0747 | 		end)
0748 | 		local v126 = Instance.new("Frame")
...
0877 | 			}
0878 | 			v132.Activated:Connect(function()
0879 | 				-- upvalues: (ref) v_u_377, (copy) v_u_130
0880 | 				local v146 = {
0881 | 					["ServiceType"] = v_u_130,
0882 | 					["Enabled"] = not (not (v_u_377.Profile and v_u_377.Profile.ActiveServices) and true or v_u_377.Profile.ActiveServices[v_u_130] == true)
0883 | 				}
0884 | 				v_u_377.InvokeAction("ToggleService", v146)
0885 | 			end)
0886 | 		end
0887 | 		local v147 = Instance.new("Frame")
0888 | 		v147.Name = "OrderAktifPage"
0889 | 		v147.Size = UDim2.new(1, 0, 1, -v_u_377.PAGE_TOP)
0890 | 		v147.Position = UDim2.new(0, 0, 0, v_u_377.PAGE_TOP)
0891 | 		v147.BackgroundColor3 = v_u_4.COLORS.Background
...
1001 | 		v162.Name = "ActiveServiceLabel"
1002 | 		v162.Size = UDim2.new(0.62, 0, 1, 0)
1003 | 		v162.BackgroundTransparency = 1
1004 | 		v162.Font = Enum.Font.GothamBlack
1005 | 		v162.TextColor3 = v_u_4.COLORS.TextDark
1006 | 		v162.TextSize = 14
1007 | 		v162.TextXAlignment = Enum.TextXAlignment.Left
1008 | 		v162.Text = "ROJEK \226\128\162 Menuju Pickup"
1009 | 		v162.ZIndex = 70
1010 | 		v162.Parent = v161
1011 | 		v44.ActiveServiceLabel = v162
1012 | 		local v163 = Instance.new("TextLabel")
1013 | 		v163.Name = "ActivePriceBadge"
1014 | 		v163.Size = UDim2.new(0.36, 0, 0, 24)
1015 | 		v163.Position = UDim2.new(0.64, 0, 0, 1)
...
1038 | 		local v168 = Instance.new("UIStroke")
1039 | 		v168.Color = v167
1040 | 		v168.Thickness = 1
1041 | 		v168.Parent = v165
1042 | 		local v169 = Instance.new("Frame")
1043 | 		v169.Size = UDim2.new(0, 10, 0, 10)
1044 | 		v169.Position = UDim2.new(0, 10, 0, 14)
1045 | 		v169.BackgroundColor3 = v_u_4.COLORS.PickupBlue
1046 | 		v169.ZIndex = 71
1047 | 		v169.Parent = v165
1048 | 		local v170 = Instance.new("UICorner")
1049 | 		v170.CornerRadius = UDim.new(0, 5)
1050 | 		v170.Parent = v169
1051 | 		local v171 = Instance.new("TextLabel")
1052 | 		v171.Name = "PickupTitle"
1053 | 		v171.Size = UDim2.new(1, -30, 0, 14)
1054 | 		v171.Position = UDim2.new(0, 26, 0, 4)
1055 | 		v171.BackgroundTransparency = 1
1056 | 		v171.Font = Enum.Font.GothamBold
1057 | 		v171.TextColor3 = v_u_4.COLORS.PickupBlue
1058 | 		v171.TextSize = 10
1059 | 		v171.TextXAlignment = Enum.TextXAlignment.Left
1060 | 		v171.Text = "PICKUP"
1061 | 		v171.ZIndex = 71
1062 | 		v171.Parent = v165
1063 | 		v44.ActivePickupTitle = v171
1064 | 		local v172 = Instance.new("TextLabel")
1065 | 		v172.Name = "PickupAddress"
1066 | 		v172.Size = UDim2.new(1, -30, 0, 18)
1067 | 		v172.Position = UDim2.new(0, 26, 0, 17)
1068 | 		v172.BackgroundTransparency = 1
1069 | 		v172.Font = Enum.Font.GothamBold
1070 | 		v172.TextColor3 = v_u_4.COLORS.TextDark
1071 | 		v172.TextSize = 12
1072 | 		v172.TextXAlignment = Enum.TextXAlignment.Left
1073 | 		v172.TextTruncate = Enum.TextTruncate.AtEnd
1074 | 		v172.Text = "-"
1075 | 		v172.ZIndex = 71
1076 | 		v172.Parent = v165
1077 | 		v44.ActivePickupAddress = v172
1078 | 		local v173 = Instance.new("Frame")
1079 | 		v173.Size = UDim2.new(0, 10, 0, 10)
1080 | 		v173.Position = UDim2.new(0, 10, 0, 50)
1081 | 		v173.BackgroundColor3 = v_u_4.COLORS.DropoffOrange
1082 | 		v173.ZIndex = 71
1083 | 		v173.Parent = v165
1084 | 		local v174 = Instance.new("UICorner")
1085 | 		v174.CornerRadius = UDim.new(0, 5)
1086 | 		v174.Parent = v173
1087 | 		local v175 = Instance.new("TextLabel")
1088 | 		v175.Name = "DropoffTitle"
1089 | 		v175.Size = UDim2.new(1, -30, 0, 14)
1090 | 		v175.Position = UDim2.new(0, 26, 0, 40)
1091 | 		v175.BackgroundTransparency = 1
1092 | 		v175.Font = Enum.Font.GothamBold
1093 | 		v175.TextColor3 = v_u_4.COLORS.DropoffOrange
1094 | 		v175.TextSize = 10
1095 | 		v175.TextXAlignment = Enum.TextXAlignment.Left
1096 | 		v175.Text = "TUJUAN"
1097 | 		v175.ZIndex = 71
1098 | 		v175.Parent = v165
1099 | 		v44.ActiveDropoffTitle = v175
1100 | 		local v176 = Instance.new("TextLabel")
1101 | 		v176.Name = "DropoffAddress"
1102 | 		v176.Size = UDim2.new(1, -30, 0, 18)
1103 | 		v176.Position = UDim2.new(0, 26, 0, 53)
1104 | 		v176.BackgroundTransparency = 1
1105 | 		v176.Font = Enum.Font.GothamBold
1106 | 		v176.TextColor3 = v_u_4.COLORS.TextDark
1107 | 		v176.TextSize = 12
1108 | 		v176.TextXAlignment = Enum.TextXAlignment.Left
1109 | 		v176.TextTruncate = Enum.TextTruncate.AtEnd
1110 | 		v176.Text = "-"
1111 | 		v176.ZIndex = 71
1112 | 		v176.Parent = v165
1113 | 		v44.ActiveDropoffAddress = v176
1114 | 		local v177 = Instance.new("Frame")
1115 | 		v177.Name = "ItemsBox"
1116 | 		v177.Size = UDim2.new(1, -4, 0, 82)
1117 | 		v177.Position = UDim2.new(0, 2, 0, 114)
1118 | 		v177.BackgroundColor3 = v_u_4.COLORS.CardWhite
1119 | 		v177.ZIndex = 70
1120 | 		v177.Parent = v160
...
1149 | 		v182.BackgroundTransparency = 1
1150 | 		v182.ZIndex = 71
1151 | 		v182.Parent = v157
1152 | 		local v_u_183 = Instance.new("TextButton")
1153 | 		v_u_183.Name = "PrimaryActionBtn"
1154 | 		v_u_183.Size = UDim2.new(1, 0, 0, 42)
1155 | 		v_u_183.Position = UDim2.new(0, 0, 0, 0)
1156 | 		v_u_183.BackgroundColor3 = v_u_4.COLORS.PickupBlue
1157 | 		v_u_183.Font = Enum.Font.GothamBlack
1158 | 		v_u_183.TextColor3 = Color3.fromRGB(255, 255, 255)
1159 | 		v_u_183.TextSize = 13
1160 | 		v_u_183.Text = "SAYA SUDAH SAMPAI"
1161 | 		v_u_183.ZIndex = 72
1162 | 		v_u_183.Parent = v182
1163 | 		local v184 = Instance.new("UICorner")
1164 | 		v184.CornerRadius = UDim.new(0, 16)
1165 | 		v184.Parent = v_u_183
1166 | 		v44.PrimaryActionBtn = v_u_183
1167 | 		v_u_183.Activated:Connect(function()
1168 | 			-- upvalues: (ref) v_u_377, (copy) v_u_183
1169 | 			local v185 = v_u_377.CurrentOrder
1170 | 			if v185 and v_u_183.Interactable then
1171 | 				v_u_377.InvokeAction("DeliveryHandover", {
1172 | 					["OrderId"] = v185.OrderId
1173 | 				})
1174 | 			end
1175 | 		end)
1176 | 		local v186 = Instance.new("TextButton")
1177 | 		v186.Name = "CancelOrderBtn"
1178 | 		v186.Size = UDim2.new(1, 0, 0, 26)
...
1310 | 		v44.IncServiceTag = v203
1311 | 		local v205 = Instance.new("TextLabel")
1312 | 		v205.Name = "CountdownLabel"
1313 | 		v205.Size = UDim2.new(0, 70, 0, 24)
1314 | 		v205.Position = UDim2.new(0, 110, 0, 28)
1315 | 		v205.BackgroundTransparency = 1
1316 | 		v205.Font = Enum.Font.GothamBlack
1317 | 		v205.TextColor3 = v_u_4.COLORS.DropoffOrange
1318 | 		v205.TextSize = 12
1319 | 		v205.TextXAlignment = Enum.TextXAlignment.Left
1320 | 		v205.Text = "15 dtk"
1321 | 		v205.ZIndex = 82
1322 | 		v205.Parent = v197
1323 | 		v44.IncCountdownLabel = v205
1324 | 		local v206 = Instance.new("TextLabel")
...
1353 | 		v208.Size = UDim2.new(1, -28, 0, 20)
1354 | 		v208.Position = UDim2.new(0, 14, 0, 80)
1355 | 		v208.BackgroundTransparency = 1
1356 | 		v208.Font = Enum.Font.GothamBold
1357 | 		v208.TextColor3 = v_u_4.COLORS.TextMuted
1358 | 		v208.TextSize = 11
1359 | 		v208.TextXAlignment = Enum.TextXAlignment.Left
1360 | 		v208.Text = "Ke Pickup: 0.3 km  \226\128\162  Jarak Antar: 1.2 km"
1361 | 		v208.ZIndex = 82
1362 | 		v208.Parent = v197
1363 | 		v44.IncDistancesLabel = v208
1364 | 		local v209 = Instance.new("Frame")
1365 | 		v209.Size = UDim2.new(1, -28, 0, 118)
1366 | 		v209.Position = UDim2.new(0, 14, 0, 104)
1367 | 		v209.BackgroundColor3 = v_u_4.COLORS.Background
...
1380 | 		v213.Position = UDim2.new(0, 10, 0, 6)
1381 | 		v213.BackgroundTransparency = 1
1382 | 		v213.Font = Enum.Font.GothamBold
1383 | 		v213.TextColor3 = v_u_4.COLORS.TextDark
1384 | 		v213.TextSize = 12
1385 | 		v213.TextXAlignment = Enum.TextXAlignment.Left
1386 | 		v213.TextWrapped = true
1387 | 		v213.Text = "PICKUP:\n-"
1388 | 		v213.ZIndex = 83
1389 | 		v213.Parent = v209
1390 | 		v44.IncPickupLabel = v213
1391 | 		local v214 = Instance.new("TextLabel")
1392 | 		v214.Size = UDim2.new(1, -20, 0, 48)
1393 | 		v214.Position = UDim2.new(0, 10, 0, 62)
1394 | 		v214.BackgroundTransparency = 1
1395 | 		v214.Font = Enum.Font.GothamBold
1396 | 		v214.TextColor3 = v_u_4.COLORS.TextDark
1397 | 		v214.TextSize = 12
1398 | 		v214.TextXAlignment = Enum.TextXAlignment.Left
1399 | 		v214.TextWrapped = true
1400 | 		v214.Text = "TUJUAN:\n-"
1401 | 		v214.ZIndex = 83
1402 | 		v214.Parent = v209
1403 | 		v44.IncDropoffLabel = v214
1404 | 		local v215 = Instance.new("TextLabel")
1405 | 		v215.Name = "ItemsSummary"
1406 | 		v215.Size = UDim2.new(1, -28, 0, 64)
1407 | 		v215.Position = UDim2.new(0, 14, 0, 230)
1408 | 		v215.BackgroundTransparency = 1
1409 | 		v215.Font = Enum.Font.GothamMedium
1410 | 		v215.TextColor3 = v_u_4.COLORS.TextMuted
...
1413 | 		v215.TextYAlignment = Enum.TextYAlignment.Top
1414 | 		v215.TextWrapped = true
1415 | 		v215.Text = ""
1416 | 		v215.ZIndex = 82
1417 | 		v215.Parent = v197
1418 | 		v44.IncItemsLabel = v215
1419 | 		local v216 = Instance.new("TextButton")
1420 | 		v216.Name = "AcceptOfferBtn"
1421 | 		v216.Size = UDim2.new(0.57, -19, 0, 46)
1422 | 		v216.Position = UDim2.new(0, 14, 1, -60)
1423 | 		v216.BackgroundColor3 = v_u_4.COLORS.PrimaryGreen
1424 | 		v216.Font = Enum.Font.GothamBlack
1425 | 		v216.TextColor3 = Color3.fromRGB(255, 255, 255)
1426 | 		v216.TextSize = 15
1427 | 		v216.Text = "TERIMA"
1428 | 		v216.ZIndex = 83
1429 | 		v216.Parent = v197
1430 | 		local v217 = Instance.new("UICorner")
1431 | 		v217.CornerRadius = UDim.new(0, 16)
1432 | 		v217.Parent = v216
1433 | 		local v218 = v216:Clone()
1434 | 		v218.Name = "DeclineOfferBtn"
1435 | 		v218.Size = UDim2.new(0.43, -17, 0, 46)
1436 | 		v218.Position = UDim2.new(0.57, 3, 1, -60)
1437 | 		v218.BackgroundColor3 = Color3.fromRGB(229, 234, 240)
1438 | 		v218.TextColor3 = Color3.fromRGB(35, 46, 62)
1439 | 		v218.Text = "TOLAK"
1440 | 		v218.Parent = v197
1441 | 		v218.Activated:Connect(function()
1442 | 			-- upvalues: (ref) v_u_377
1443 | 			if v_u_377.CurrentOrder then
1444 | 				v_u_377.InvokeAction("DeclineOffer", {
1445 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId
1446 | 				})
1447 | 			end
1448 | 		end)
1449 | 		v216.Activated:Connect(function()
1450 | 			-- upvalues: (ref) v_u_377
1451 | 			if v_u_377.CurrentOrder then
1452 | 				v_u_377.InvokeAction("AcceptOffer", {
1453 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId
1454 | 				})
1455 | 			end
1456 | 		end)
1457 | 		local v219 = Instance.new("Frame")
1458 | 		v219.Name = "ChatPelangganModal"
1459 | 		v219.Size = UDim2.new(1, 0, 1, 0)
1460 | 		v219.BackgroundColor3 = v_u_4.COLORS.CardWhite
...
1558 | 			local v233 = Instance.new("UIStroke")
1559 | 			v233.Color = v232
1560 | 			v233.Thickness = 1
1561 | 			v233.Parent = v_u_230
1562 | 			v44.QuickChatButtons[v_u_229.Id] = v_u_230
1563 | 			v_u_230.Activated:Connect(function()
1564 | 				-- upvalues: (ref) v_u_377, (copy) v_u_230, (copy) v_u_229
1565 | 				if v_u_377.CurrentOrder and v_u_230.Active then
1566 | 					v_u_377.InvokeAction("SendChat", {
1567 | 						["OrderId"] = v_u_377.CurrentOrder.OrderId,
1568 | 						["QuickChatId"] = v_u_229.Id
1569 | 					})
1570 | 				end
1571 | 			end)
1572 | 		end
1573 | 		local v234 = Instance.new("Frame")
1574 | 		v234.Name = "KonfirmasiPembatalanModal"
...
1622 | 		v242.Position = UDim2.new(0, 8, 0, 4)
1623 | 		v242.BackgroundTransparency = 1
1624 | 		v242.Font = Enum.Font.GothamBold
1625 | 		v242.TextColor3 = v_u_4.COLORS.CancelRed
1626 | 		v242.TextSize = 11
1627 | 		v242.TextWrapped = true
1628 | 		v242.TextXAlignment = Enum.TextXAlignment.Left
1629 | 		v242.Text = "Belum pickup: Pembatalan gratis (Potongan Rp0)."
1630 | 		v242.ZIndex = 88
1631 | 		v242.Parent = v238
1632 | 		v44.CancelPenaltyText = v242
1633 | 		v44.CancelReasonButtons = {}
1634 | 		for v243, v_u_244 in ipairs(v_u_5.CancelReasons) do
1635 | 			local v245 = Instance.new("TextButton")
1636 | 			v245.Name = "Reason_" .. tostring(v243)
...
1693 | 		v252.Parent = v251
1694 | 		v249.Activated:Connect(function()
1695 | 			-- upvalues: (ref) v_u_377
1696 | 			v_u_377.OpenModal(nil)
1697 | 		end)
1698 | 		v251.Activated:Connect(function()
1699 | 			-- upvalues: (ref) v_u_377
1700 | 			if v_u_377.CurrentOrder then
1701 | 				v_u_377.InvokeAction("CancelOrder", {
1702 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId,
1703 | 					["Reason"] = v_u_377.SelectedCancelReason
1704 | 				})
1705 | 			end
1706 | 			v_u_377.OpenModal(nil)
1707 | 		end)
1708 | 		local v253 = Instance.new("Frame")
1709 | 		v253.Name = "HasilOrderModal"
...
1818 | 			v_u_377.OpenModal(nil)
1819 | 			v_u_377.ShowPage("Dashboard")
1820 | 		end)
1821 | 	end,
1822 | 	["UpdateCancelModalUI"] = function() -- name: UpdateCancelModalUI
1823 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_4, (copy) v_u_8
1824 | 		local v268 = v_u_377.UI
1825 | 		if v_u_5.IsPickedUp(v_u_377.JobState) then
1826 | 			local v269 = v_u_377.CancelPenaltyPreview or 0
1827 | 			v268.CancelPenaltyBox.BackgroundColor3 = v_u_4.COLORS.LightRed
1828 | 			v268.CancelPenaltyText.TextColor3 = v_u_4.COLORS.CancelRed
1829 | 			v268.CancelPenaltyText.Text = string.format("PERINGATAN: Sudah pickup! Membatalkan order sekarang memotong saldo sebesar %s.", v_u_8.FormatRp(v269))
1830 | 		else
1831 | 			v268.CancelPenaltyBox.BackgroundColor3 = v_u_4.COLORS.SoftGreen
1832 | 			v268.CancelPenaltyText.TextColor3 = v_u_4.COLORS.DarkGreen
1833 | 			v268.CancelPenaltyText.Text = "Belum pickup: Pembatalan order ini gratis (Potongan Rp0)."
1834 | 		end
1835 | 		for _, v270 in ipairs(v268.CancelReasonButtons or {}) do
1836 | 			local v271 = v270.Reason == v_u_377.SelectedCancelReason
1837 | 			local v272 = v270.Button
1838 | 			local v273
1839 | 			if v271 then
1840 | 				v273 = v_u_4.COLORS.CancelRed
...
2037 | 					v325.BackgroundTransparency = 1
2038 | 					v325.Font = Enum.Font.GothamMedium
2039 | 					v325.TextColor3 = v_u_4.COLORS.TextDark
2040 | 					v325.TextSize = 11
2041 | 					v325.TextXAlignment = Enum.TextXAlignment.Left
2042 | 					v325.TextWrapped = true
2043 | 					local v326 = string.format
2044 | 					local v327 = v310.PickupDisplayName or "-"
2045 | 					local v328 = tostring(v327)
2046 | 					local v329 = v310.DropoffDisplayName or "-"
2047 | 					local v330 = tostring(v329)
2048 | 					local v331 = v310.CustomerName or "-"
2049 | 					v325.Text = v326("%s \226\134\146 %s (%s)", v328, v330, (tostring(v331)))
2050 | 					v325.ZIndex = 69
2051 | 					v325.Parent = v311
2052 | 				end
2053 | 			end
2054 | 		else
2055 | 			return
2056 | 		end
2057 | 	end,
2058 | 	["RefreshActionButtonRealtime"] = function() -- name: RefreshActionButtonRealtime
2059 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_15, (copy) v_u_4
2060 | 		local v332 = v_u_377.UI
2061 | 		local v333 = v_u_377.CurrentOrder
2062 | 		local v334 = v_u_377.JobState
2063 | 		if v333 and (v_u_5.IsActiveOrder(v334) and v332.PrimaryActionBtn) then
2064 | 			local v335 = v_u_15
2065 | 			if v335 then
2066 | 				v335 = v_u_15.Character
2067 | 			end
2068 | 			local v336
2069 | 			if v335 then
...
2089 | 				v338 = v337.Position
2090 | 			else
2091 | 				v338 = not v336 and Vector3.new(0, 0, 0) or v336.Position
2092 | 			end
2093 | 			local v339 = v_u_5.IsPickedUp(v334)
2094 | 			local v340
2095 | 			if v339 then
2096 | 				v340 = v333.HandoverPosition or v333.DropoffPosition
2097 | 			else
2098 | 				v340 = v333.PickupPosition
2099 | 			end
2100 | 			local v341 = v338.X
2101 | 			local v342 = v338.Z
2102 | 			local v343 = Vector3.new(v341, 0, v342)
2103 | 			local v344 = v340.X
2104 | 			local v345 = v340.Z
2105 | 			local v346 = (v343 - Vector3.new(v344, 0, v345)).Magnitude
...
2111 | 					v339 = not v333.DeliveryBusy
2112 | 				else
2113 | 					v339 = v347
2114 | 				end
2115 | 			end
2116 | 			v332.PrimaryActionBtn.Interactable = v339
2117 | 			v332.PrimaryActionBtn.AutoButtonColor = v339
2118 | 			if v334 == v_u_5.JobState.ToPickup then
2119 | 				local v348 = v332.PrimaryActionBtn
2120 | 				local v349
2121 | 				if v347 then
2122 | 					v349 = v_u_4.COLORS.PickupBlue
2123 | 				else
2124 | 					v349 = Color3.fromRGB(100, 116, 139)
2125 | 				end
2126 | 				v348.BackgroundColor3 = v349
2127 | 				local v350 = v332.PrimaryActionBtn
2128 | 				local v351
2129 | 				if v347 then
2130 | 					v351 = v333.ServiceType == "Rojek" and "BERHENTI DI DEPAN PENUMPANG" or "BERHENTI DI LOKASI PICKUP"
2131 | 				else
2132 | 					v351 = string.format("MENUJU PICKUP (%.0f m)", v346)
2133 | 				end
2134 | 				v350.Text = v351
2135 | 				return
2136 | 			elseif v334 == v_u_5.JobState.PickupProcessing then
2137 | 				local v352
2138 | 				if v333.PrepFinishesAt then
2139 | 					local v353 = v333.PrepFinishesAt - workspace:GetServerTimeNow()
2140 | 					local v354 = math.ceil(v353)
2141 | 					v352 = math.max(0, v354)
2142 | 				else
2143 | 					v352 = 0
2144 | 				end
2145 | 				v332.PrimaryActionBtn.BackgroundColor3 = Color3.fromRGB(217, 119, 6)
2146 | 				v332.PrimaryActionBtn.Text = string.format("MENYIAPKAN PESANAN... (%ds)", v352)
2147 | 				return
2148 | 			elseif v334 == v_u_5.JobState.AtPickup then
2149 | 				v332.PrimaryActionBtn.BackgroundColor3 = v_u_4.COLORS.DropoffOrange
2150 | 				if v333.ServiceType == "Rojek" then
2151 | 					if v333.ServiceType == "Rojek" then
2152 | 						v332.PrimaryActionBtn.Text = "PENUMPANG SEDANG NAIK..."
2153 | 						return
2154 | 					elseif v333.ServiceType == "Rofood" then
2155 | 						v332.PrimaryActionBtn.Text = "AMBIL MAKANAN"
2156 | 						return
...
2173 | 						v357 = false
2174 | 					else
2175 | 						v357 = v356.SeatPart ~= nil
2176 | 					end
2177 | 					v355.Text = v357 and "TURUN DARI MOTOR DULU" or "JALAN KE TITIK HIJAU"
2178 | 					return
2179 | 				end
2180 | 			elseif v334 == v_u_5.JobState.ToDropoff then
2181 | 				local v358 = v332.PrimaryActionBtn
2182 | 				local v359
2183 | 				if v347 then
2184 | 					v359 = v_u_4.COLORS.PrimaryGreen
2185 | 				else
2186 | 					v359 = Color3.fromRGB(100, 116, 139)
2187 | 				end
2188 | 				v358.BackgroundColor3 = v359
2189 | 				v332.PrimaryActionBtn.Text = v339 and "SERAHKAN PESANAN" or (v347 and "BERHENTI DI DEPAN TUJUAN" or string.format("MENUJU TUJUAN (%.0f m)", v346))
2190 | 			elseif v334 == v_u_5.JobState.AtDropoff then
2191 | 				v332.PrimaryActionBtn.BackgroundColor3 = v_u_4.COLORS.PrimaryGreen
2192 | 				if v333.ServiceType ~= "Rojek" and v333.DeliveryBusy then
2193 | 					v332.PrimaryActionBtn.BackgroundColor3 = Color3.fromRGB(100, 116, 139)
2194 | 					v332.PrimaryActionBtn.Text = "MENUNGGU PELANGGAN KELUAR..."
2195 | 					return
2196 | 				end
2197 | 				if v333.ServiceType == "Rojek" then
...
2212 | 			return
2213 | 		end
2214 | 	end,
2215 | 	["RefreshRadar"] = function() -- name: RefreshRadar
2216 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_1, (copy) v_u_10, (copy) v_u_4
2217 | 		local v360 = v_u_377.UI
2218 | 		if v360.RadarCoreBtn and v360.RadarStatusLabel then
2219 | 			local v361 = v_u_377.Availability == v_u_5.Availability.Online
2220 | 			local v362 = v_u_5.IsActiveOrder(v_u_377.JobState)
2221 | 			local v363
2222 | 			if v_u_1.LocalPlayer:GetAttribute("RoBoxBusy") == true then
2223 | 				v363 = not v361
2224 | 				if v363 then
2225 | 					v363 = not v362
2226 | 				end
2227 | 			else
2228 | 				v363 = false
2229 | 			end
2230 | 			local v364
2231 | 			if v_u_1.LocalPlayer:GetAttribute("ConvoyPartnerId") == nil then
2232 | 				v364 = false
2233 | 			else
2234 | 				v364 = not v361
2235 | 				if v364 then
2236 | 					v364 = not v362
2237 | 				end
2238 | 			end
2239 | 			local v365 = v363 or v364
2240 | 			local v366 = v_u_10.Light
2241 | 			local v367, v368
2242 | 			if v_u_377.JobState == v_u_5.JobState.OfferPending then
2243 | 				v367 = "Ada Order Masuk!"
2244 | 				v368 = "Cek penawaran dan terima sebelum habis waktu"
2245 | 			elseif v362 then
2246 | 				v367 = "Sedang Antar Order"
2247 | 				v368 = "Selesaikan order yang sedang jalan"
2248 | 			elseif v361 then
2249 | 				v367 = "Sedang Narik"
...
2296 | 					end
2297 | 					v375.Color = v376
2298 | 				end
2299 | 			end
2300 | 		end
2301 | 	end
2302 | }
2303 | v_u_1.LocalPlayer:GetAttributeChangedSignal("RoBoxBusy"):Connect(function()
2304 | 	-- upvalues: (copy) v_u_377
2305 | 	v_u_377.RefreshRadar()
2306 | end)
2307 | v_u_1.LocalPlayer:GetAttributeChangedSignal("ConvoyPartnerId"):Connect(function()
2308 | 	-- upvalues: (copy) v_u_377
2309 | 	v_u_377.RefreshRadar()
2310 | end)
2311 | function v_u_377.ApplyServerState(p378) -- name: ApplyServerState
2312 | 	-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_8, (copy) v_u_10, (copy) v_u_4
2313 | 	if type(p378) == "table" then
2314 | 		if p378.Version and p378.Version < v_u_377.CurrentStateVersion then
2315 | 			return
2316 | 		else
2317 | 			local v379 = v_u_377.JobState
2318 | 			local v380 = v_u_377.CurrentOrder
2319 | 			if v380 then
2320 | 				v380 = v_u_377.CurrentOrder.OrderId
2321 | 			end
2322 | 			local v381 = v_u_377.Profile
2323 | 			local v382
2324 | 			if v381 then
2325 | 				v382 = v381.Balance
2326 | 			else
2327 | 				v382 = v381
2328 | 			end
2329 | 			if v381 then
2330 | 				v381 = v381.Level
2331 | 			end
2332 | 			v_u_377.CurrentStateVersion = p378.Version or v_u_377.CurrentStateVersion
2333 | 			v_u_377.Availability = p378.Availability or v_u_5.Availability.Offline
2334 | 			v_u_377.JobState = p378.JobState or v_u_5.JobState.None
2335 | 			v_u_377.Profile = p378.Profile or v_u_377.Profile
2336 | 			v_u_377.CurrentOrder = p378.CurrentOrder
2337 | 			v_u_377.ChatMessages = p378.ChatMessages or {}
2338 | 			v_u_377.RefreshQuickChats()
2339 | 			if v_u_377.OnStateChanged and v_u_377.Profile then
2340 | 				v_u_377.OnStateChanged({
2341 | 					["JobState"] = v379,
2342 | 					["Balance"] = v382,
2343 | 					["Level"] = v381
2344 | 				}, {
2345 | 					["JobState"] = v_u_377.JobState,
2346 | 					["Balance"] = v_u_377.Profile.Balance,
2347 | 					["Level"] = v_u_377.Profile.Level
2348 | 				})
2349 | 			end
2350 | 			if v_u_377.OnOrderState then
2351 | 				local v383 = v_u_377.OnOrderState
2352 | 				local v384
2353 | 				if v_u_5.IsActiveOrder(v_u_377.JobState) and v_u_377.CurrentOrder then
2354 | 					v384 = v_u_377.CurrentOrder.OrderId
2355 | 				else
2356 | 					v384 = nil
2357 | 				end
2358 | 				v383(v384)
2359 | 			end
2360 | 			v_u_377.CancelPenaltyPreview = p378.CancelPenaltyPreview or 0
2361 | 			local v385 = v_u_377.UI
...
2436 | 						v406 = v394.Green
2437 | 					else
2438 | 						v406 = v394.Muted
2439 | 					end
2440 | 					v405.ImageColor3 = v406
2441 | 				end
2442 | 			end
2443 | 			local _ = v_u_377.Availability == v_u_5.Availability.Online
2444 | 			local v407 = v_u_5.IsActiveOrder(v_u_377.JobState)
2445 | 			v_u_377.RefreshRadar()
2446 | 			if v_u_377.PhoneController then
2447 | 				v_u_377.PhoneController.SetBadgeVisible(v_u_377.JobState == v_u_5.JobState.OfferPending and true or v407)
2448 | 				v_u_377.PhoneController.SetAttention(v_u_377.JobState == v_u_5.JobState.OfferPending)
2449 | 			end
2450 | 			if v_u_377.JobState == v_u_5.JobState.OfferPending and v_u_377.CurrentOrder then
2451 | 				local v408 = v_u_377.CurrentOrder
2452 | 				v385.IncServiceTag.Text = string.upper(v408.ServiceType)
2453 | 				v385.IncPriceLabel.Text = v_u_8.FormatRp(v408.LockedFare)
2454 | 				local v409 = v385.IncCustomerLabel
2455 | 				local v410 = v408.CustomerName
2456 | 				v409.Text = "Pelanggan: " .. tostring(v410) .. (not v408.TraitLabel and "" or "  \226\128\162  " .. v408.TraitLabel) .. (v408.IsPremium and "  \226\128\162  Premium" or "") .. (not v408.RaceRival and "" or "  \226\128\162  BALAPAN vs " .. v408.RaceRival) .. ((v408.DeliveredBefore or 0) <= 0 and "" or "  \226\128\162  " .. v408.DeliveredBefore .. "x antar")
2457 | 				local v411 = v385.IncDistancesLabel
2458 | 				local v412 = string.format
2459 | 				local v413 = v408.DriverToPickupKm
2460 | 				local v414 = tonumber(v413) or 0.1
2461 | 				local v415 = v408.DeliveryDistanceKm
2462 | 				v411.Text = v412("Jarak ke Pickup: %.1f km  \226\128\162  Jarak Antar: %.1f km", v414, tonumber(v415) or 0.1)
2463 | 				local v416 = v385.IncPickupLabel
2464 | 				local v417 = v408.PickupDisplayName
2465 | 				v416.Text = "PICKUP: " .. tostring(v417)
2466 | 				local v418 = v385.IncDropoffLabel
2467 | 				local v419 = v408.DropoffDisplayName
2468 | 				v418.Text = "TUJUAN: " .. tostring(v419)
2469 | 				if v408.Items and #v408.Items > 0 then
2470 | 					local v420 = {}
2471 | 					for _, v421 in ipairs(v408.Items) do
2472 | 						local v422 = v421.Formatted
2473 | 						local v423 = "\226\128\162 " .. tostring(v422)
2474 | 						table.insert(v420, v423)
...
2476 | 					v385.IncItemsLabel.Text = "Rincian Barang:\n" .. table.concat(v420, "\n")
2477 | 				else
2478 | 					v385.IncItemsLabel.Text = "Layanan antar jemput penumpang."
2479 | 				end
2480 | 				v_u_377.ShowPage("Dashboard")
2481 | 				v_u_377.OpenModal("PenawaranOrder")
2482 | 				return
2483 | 			elseif v407 and v_u_377.CurrentOrder then
2484 | 				local v424 = v_u_377.CurrentOrder
2485 | 				local v425 = v380 ~= v424.OrderId and true or not v_u_5.IsActiveOrder(v379)
2486 | 				local v426 = v385.ActiveCustInitial
2487 | 				local v427 = string.upper
2488 | 				local v428 = v424.CustomerName or "P"
2489 | 				v426.Text = v427((string.sub(v428, 1, 1)))
2490 | 				if v424.ServiceType == "Rosend" and (v424.SenderName and v424.RecipientName) then
2491 | 					v385.ActiveCustName.Text = string.format("%s \226\134\146 %s", v424.SenderName, v424.RecipientName)
...
2493 | 					local v429 = v385.ActiveCustName
2494 | 					local v430 = v424.CustomerName
2495 | 					v429.Text = "Pelanggan: " .. tostring(v430)
2496 | 				end
2497 | 				local v431 = v385.ChatCustTitle
2498 | 				local v432 = v424.CustomerName
2499 | 				v431.Text = tostring(v432)
2500 | 				local v433 = v_u_5.IsPickedUp(v_u_377.JobState) and "Pengantaran" or "Menuju Pickup"
2501 | 				v385.ActiveServiceLabel.Text = string.format("%s \226\128\162 %s", v424.ServiceType, v433)
2502 | 				v385.ActivePriceLabel.Text = v_u_8.FormatRp(v424.LockedFare)
2503 | 				local v434 = v_u_5.IsPickedUp(v_u_377.JobState)
2504 | 				v385.ActivePickupTitle.Text = v434 and "PICKUP (SELESAI \226\156\147)" or "TITIK PICKUP"
2505 | 				local v435 = v385.ActivePickupTitle
2506 | 				local v436
2507 | 				if v434 then
2508 | 					v436 = v_u_4.COLORS.PrimaryGreen
2509 | 				else
2510 | 					v436 = v_u_4.COLORS.PickupBlue
2511 | 				end
2512 | 				v435.TextColor3 = v436
2513 | 				local v437 = v385.ActivePickupAddress
2514 | 				local v438 = v424.PickupDisplayName
2515 | 				v437.Text = tostring(v438)
2516 | 				local v439 = v385.ActiveDropoffAddress
2517 | 				local v440 = v424.DropoffDisplayName
2518 | 				v439.Text = tostring(v440)
2519 | 				if v424.Items and #v424.Items > 0 then
2520 | 					v385.ActiveItemsBox.Visible = true
2521 | 					local v441 = { "Rincian Pesanan / Barang:" }
2522 | 					for _, v442 in ipairs(v424.Items) do
2523 | 						local v443 = v442.Formatted
2524 | 						local v444 = "\226\156\147 " .. tostring(v443)
2525 | 						table.insert(v441, v444)
2526 | 					end
2527 | 					v385.ActiveItemsText.Text = table.concat(v441, "\n")
2528 | 				else
2529 | 					v385.ActiveItemsBox.Visible = false
2530 | 				end
2531 | 				v_u_377.ShowPage("OrderAktif")
2532 | 				if v379 == v_u_5.JobState.OfferPending then
2533 | 					v_u_377.OpenModal(nil)
2534 | 				end
2535 | 				if v_u_377.MapController then
2536 | 					v_u_377.MapController.UpdateOrderAndState(v424, v_u_377.JobState, v425)
2537 | 					if p378.ActiveRoute then
2538 | 						v_u_377.MapController.SetRoute(p378.ActiveRoute)
2539 | 					end
2540 | 				end
2541 | 				if v_u_377.NavigationController then
2542 | 					v_u_377.NavigationController.UpdateOrderState(v424, v_u_377.JobState)
2543 | 					if p378.ActiveRoute then
2544 | 						v_u_377.NavigationController.SetRoute(p378.ActiveRoute)
2545 | 					end
2546 | 				end
2547 | 				v_u_377.RefreshActionButtonRealtime()
2548 | 				return
2549 | 			else
2550 | 				if v_u_377.MapController then
2551 | 					v_u_377.MapController.UpdateOrderAndState(nil, v_u_5.JobState.None, false)
2552 | 				end
2553 | 				if v_u_377.NavigationController then
2554 | 					v_u_377.NavigationController.UpdateOrderState(nil, v_u_5.JobState.None, p378.FacilityTargetLocationId)
2555 | 					if p378.ActiveRoute then
2556 | 						v_u_377.NavigationController.SetRoute(p378.ActiveRoute)
2557 | 					end
2558 | 				end
2559 | 				local v445 = p378.LastCompletionResult
2560 | 				if v445 and (v445.OrderId and v445.OrderId ~= v_u_377.ShownCompletionOrderId) then
2561 | 					v_u_377.ShownCompletionOrderId = v445.OrderId
...
2601 | 	v_u_377.HudController = p459.HudController
2602 | 	v_u_377.PanelsController = p459.PanelsController
2603 | 	v_u_377.BuildUI(v_u_377.Container)
2604 | 	local v_u_460 = 0
2605 | 	v_u_2.RenderStepped:Connect(function(p461)
2606 | 		-- upvalues: (ref) v_u_377, (ref) v_u_5, (ref) v_u_460, (ref) v_u_4
2607 | 		local v462
2608 | 		if v_u_377.Availability == v_u_5.Availability.Online then
2609 | 			v462 = v_u_377.JobState == v_u_5.JobState.None
2610 | 		else
2611 | 			v462 = false
2612 | 		end
2613 | 		if v_u_377.UI.RadarWaves then
2614 | 			if v462 then
2615 | 				v_u_460 = (v_u_460 + p461 * 0.55) % 1
2616 | 				for v463, v464 in ipairs(v_u_377.UI.RadarWaves) do
...
2622 | 				end
2623 | 			else
2624 | 				for _, v467 in ipairs(v_u_377.UI.RadarWaves) do
2625 | 					v467.Frame.Visible = false
2626 | 				end
2627 | 			end
2628 | 		end
2629 | 		if v_u_377.JobState == v_u_5.JobState.OfferPending and v_u_377.CurrentOrder then
2630 | 			local v468 = (v_u_377.CurrentOrder.ExpiresAt or 0) - workspace:GetServerTimeNow()
2631 | 			local v469 = math.max(0, v468)
2632 | 			local v470 = v469 / v_u_4.OFFER_DURATION
2633 | 			local v471 = math.clamp(v470, 0, 1)
2634 | 			if v_u_377.UI.OfferTimerBar then
2635 | 				v_u_377.UI.OfferTimerBar.Size = UDim2.new(v471, 0, 1, 0)
2636 | 			end
2637 | 			if v_u_377.UI.IncCountdownLabel then
2638 | 				v_u_377.UI.IncCountdownLabel.Text = string.format("%d dtk", (math.ceil(v469)))
2639 | 			end
2640 | 		end
2641 | 		if v_u_5.IsActiveOrder(v_u_377.JobState) then
2642 | 			v_u_377.RefreshActionButtonRealtime()
2643 | 		end
2644 | 	end)
2645 | end
2646 | return v_u_377
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.BusinessController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=99077
----- BEGIN RELEVANT SOURCE EXCERPTS -----
0001 | local v_u_1 = game:GetService("Players")
0002 | local v_u_2 = game:GetService("ReplicatedStorage")
0003 | local v_u_3 = game:GetService("RunService")
0004 | local v_u_4 = game:GetService("TweenService")
0005 | local v_u_5 = game:GetService("ProximityPromptService")
0006 | local v_u_6 = game:GetService("Workspace")
0007 | local v_u_7 = require(v_u_2.Rojek.Shared.BusinessConfig)
0008 | local v8 = require(v_u_2.Rojek.Shared.CurrencyFormatter)
0009 | local v_u_9 = require(v_u_2.Rojek.Shared.RebelModelBuilder)
0010 | local v_u_10 = require(script.Parent:WaitForChild("UITheme"))
0011 | local v_u_11 = require(script.Parent:WaitForChild("PanelKit"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("NotificationController"))
...
0039 | 		return
0040 | 	else
0041 | 		v_u_25 = true
0042 | 		local v31
0043 | 		if v_u_17 then
0044 | 			local function v32()
0045 | 				-- upvalues: (ref) v_u_17, (copy) p_u_29, (copy) p_u_30
0046 | 				return v_u_17:InvokeServer(p_u_29, p_u_30)
0047 | 			end
0048 | 			local v33
0049 | 			v33, v31 = pcall(v32)
0050 | 			if not v33 or type(v31) ~= "table" then
0051 | 				v31 = nil
0052 | 			end
0053 | 		else
...
0683 | 					if v173 % 5 == 0 and not (v_u_25 or v_u_55) then
0684 | 						local v174
0685 | 						if v_u_17 then
0686 | 							local v_u_175 = "Snapshot"
0687 | 							local v_u_176 = nil
0688 | 							local function v177()
0689 | 								-- upvalues: (ref) v_u_17, (copy) v_u_175, (copy) v_u_176
0690 | 								return v_u_17:InvokeServer(v_u_175, v_u_176)
0691 | 							end
0692 | 							local v178
0693 | 							v178, v174 = pcall(v177)
0694 | 							if not v178 or type(v174) ~= "table" then
0695 | 								v174 = nil
0696 | 							end
0697 | 						else
...
0754 | 		if v195:IsA("BasePart") then
0755 | 			v195.Anchored = true
0756 | 			v195.CanCollide = false
0757 | 			v195.CanQuery = false
0758 | 			v195.CanTouch = false
0759 | 			v195.CastShadow = false
0760 | 			v195.Massless = true
0761 | 			v195:SetAttribute("BaseT", v195.Transparency)
0762 | 		elseif v195:IsA("Decal") then
0763 | 			v195:SetAttribute("BaseT", v195.Transparency)
0764 | 		else
0765 | 			if not (v195:IsA("LuaSourceContainer") or (v195:IsA("ProximityPrompt") or (v195:IsA("Sound") or v195:IsA("BillboardGui")))) then
0766 | 				continue
0767 | 			end
0768 | 			v195:Destroy()
0769 | 		end
0770 | 	end
0771 | end
0772 | local function v_u_204(p197, p198, p199) -- name: fade
...
0778 | 			v202.CanCollide = p198
0779 | 		end
0780 | 		for _, v203 in ipairs(v201:GetDescendants()) do
0781 | 			if not (v203:IsA("BasePart") or v203:IsA("Decal")) or v203.Name == "HumanoidRootPart" then
0782 | 				continue
0783 | 			end
0784 | 			v_u_4:Create(v203, v200, {
0785 | 				["Transparency"] = not p198 and 1 or (v203:GetAttribute("BaseT") or 0)
0786 | 			}):Play()
0787 | 		end
0788 | 	end
0789 | end
0790 | local function v_u_210(p205, p206) -- name: setVisible
0791 | 	for _, v207 in ipairs(p205) do
0792 | 		local v208 = v207:FindFirstChild("Collider")
0793 | 		if v208 and v208:IsA("BasePart") then
0794 | 			v208.CanCollide = p206
0795 | 		end
0796 | 		for _, v209 in ipairs(v207:GetDescendants()) do
0797 | 			if not (v209:IsA("BasePart") or v209:IsA("Decal")) or v209.Name == "HumanoidRootPart" then
0798 | 				continue
0799 | 			end
0800 | 			v209.Transparency = p206 and (v209:GetAttribute("BaseT") or 0) or 1
0801 | 		end
0802 | 	end
0803 | end
0804 | local v_u_211 = {
0805 | 	["Left Arm"] = {
0806 | 		["Name"] = "Left Arm",
0807 | 		["Pivot"] = nil,
...
0840 | 	v222.Size = p217
0841 | 	v222.CFrame = p218
0842 | 	v222.Color = p219
0843 | 	v222.Material = p220 or Enum.Material.SmoothPlastic
0844 | 	v222.TopSurface = Enum.SurfaceType.Smooth
0845 | 	v222.BottomSurface = Enum.SurfaceType.Smooth
0846 | 	if p221 then
0847 | 		v222:SetAttribute("Follow", p221)
0848 | 	end
0849 | 	v222.Parent = p215
0850 | 	return v222
0851 | end
0852 | local function v_u_235(p224) -- name: dressWorker
0853 | 	-- upvalues: (copy) v_u_223
0854 | 	local v225 = p224:FindFirstChild("Torso")
...
0912 | 		v251.Size = v249
0913 | 		v251.CFrame = v250
0914 | 		v251.Color = v239
0915 | 		v251.Material = Enum.Material.SmoothPlastic
0916 | 		v251.TopSurface = Enum.SurfaceType.Smooth
0917 | 		v251.BottomSurface = Enum.SurfaceType.Smooth
0918 | 		v251.Parent = p237
0919 | 		v251:SetAttribute("Accent", true)
0920 | 		local v252 = v242.Z + 0.16
0921 | 		local v253 = Vector3.new(1.1, 0.2, v252)
0922 | 		local v254 = v241 * CFrame.new(0, v242.Y / 2 - 0.06, 0)
0923 | 		local v255 = Instance.new("Part")
0924 | 		v255.Name = "JacketCollar"
0925 | 		v255.Size = v253
0926 | 		v255.CFrame = v254
0927 | 		v255.Color = v239
0928 | 		v255.Material = Enum.Material.SmoothPlastic
0929 | 		v255.TopSurface = Enum.SurfaceType.Smooth
0930 | 		v255.BottomSurface = Enum.SurfaceType.Smooth
0931 | 		v255.Parent = p237
0932 | 		v255:SetAttribute("Accent", true)
0933 | 		local v256 = v242.X + 0.14
0934 | 		local v257 = v242.Z + 0.14
0935 | 		local v258 = Vector3.new(v256, 0.14, v257)
0936 | 		local v259 = v241 * CFrame.new(0, -v242.Y / 2 + 0.1, 0)
0937 | 		local v260 = Instance.new("Part")
0938 | 		v260.Name = "JacketHem"
0939 | 		v260.Size = v258
0940 | 		v260.CFrame = v259
0941 | 		v260.Color = v239
0942 | 		v260.Material = Enum.Material.SmoothPlastic
0943 | 		v260.TopSurface = Enum.SurfaceType.Smooth
0944 | 		v260.BottomSurface = Enum.SurfaceType.Smooth
0945 | 		v260.Parent = p237
0946 | 		v260:SetAttribute("Accent", true)
0947 | 	end
0948 | 	for _, v261 in ipairs({ "Left Arm", "Right Arm" }) do
0949 | 		local v262 = p237:FindFirstChild(v261)
0950 | 		if not v262 then
0951 | 			continue
0952 | 		end
0953 | 		local v263 = v262.CFrame
...
0956 | 		local v266 = v264.X + 0.08
0957 | 		local v267 = v264.Y - 0.3
0958 | 		local v268 = v264.Z + 0.08
0959 | 		v265(p237, "Sleeve", Vector3.new(v266, v267, v268), v263 * CFrame.new(0, 0.15, 0), v_u_236, Enum.Material.Fabric, v261)
0960 | 		local v269 = v_u_223
0961 | 		local v270 = v264.X + 0.12
0962 | 		local v271 = v264.Z + 0.12
0963 | 		v269(p237, "Cuff", Vector3.new(v270, 0.18, v271), v263 * CFrame.new(0, -v264.Y / 2 + 0.36, 0), v239, nil, v261):SetAttribute("Accent", true)
0964 | 		local v272 = v_u_223
0965 | 		local v273 = v264.X + 0.12
0966 | 		local v274 = v264.Z + 0.12
0967 | 		v272(p237, "Shoulder", Vector3.new(v273, 0.16, v274), v263 * CFrame.new(0, v264.Y / 2 - 0.25, 0), v239, nil, v261):SetAttribute("Accent", true)
0968 | 	end
0969 | 	local v275 = p237:FindFirstChild("Head")
0970 | 	if v275 then
0971 | 		local v276 = v275.CFrame
0972 | 		local v277 = v276 * CFrame.new(0, 0.2, 0.03)
0973 | 		local v278 = Instance.new("Part")
0974 | 		v278.Name = "Helmet"
0975 | 		v278.Size = Vector3.new(1.5, 1.35, 1.5)
0976 | 		v278.CFrame = v277
0977 | 		v278.Color = v239




ROJEK SIMULATOR DEEP TARGETED DIAGNOSTIC | v4.0.0
UTC=2026-12-09 20:35:45
PlaceId=132183479688792 | GameId=10773797495 | JobId=1dfd6b30-4a60-4ffa-975a-b8e091c26ff3
Player=Kertia911 | UserId=8861459559
READ ONLY: no remotes invoked, no input simulation, no value edits, no movement.

[TARGETED MODULE SOURCE]
Source API: decompile available
ModuleScripts found=168
Target HudController = 1
Target PanelsController = 1
Target MotorArrivalController = 1
Target AutoDriveController = 1
Target HolderPhoneView = 1
Target OrderWaitController = 1
Target OfferPopupController = 1
Target CustomerChatController = 1
Target NavigationController = 1
Target OrderStatusController = 1
Target CustomerToastController = 1
Target OrderDuoController = 1

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AutoDriveController
SOURCE_MODE=FULL | DecompiledLength=13961
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = game:GetService("Players")
0002 | local v2 = game:GetService("ReplicatedStorage")
0003 | local v_u_3 = game:GetService("RunService")
0004 | local v_u_4 = game:GetService("Workspace")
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
0017 | local v_u_10 = {}
0018 | local function v_u_27(p11) -- name: roadWidthAt
0019 | 	-- upvalues: (copy) v_u_5
0020 | 	local v12 = (1 / 0)
0021 | 	local v13 = 0
0022 | 	for _, v14 in ipairs(v_u_5.Roads) do
0023 | 		local v15 = v14.A
0024 | 		local v16 = v15.X
0025 | 		local v17 = v15.Z
0026 | 		local v18 = Vector3.new(v16, 0, v17)
0027 | 		local v19 = v14.B
0028 | 		local v20 = v19.X
0029 | 		local v21 = v19.Z
0030 | 		local v22 = Vector3.new(v20, 0, v21) - v18
0031 | 		local v23 = v22:Dot(v22)
0032 | 		local v24
0033 | 		if v23 > 0 then
0034 | 			local v25 = (p11 - v18):Dot(v22) / v23
0035 | 			v24 = math.clamp(v25, 0, 1)
0036 | 		else
0037 | 			v24 = 0
0038 | 		end
0039 | 		local v26 = (p11 - (v18 + v22 * v24)).Magnitude
0040 | 		if v26 >= v12 then
0041 | 			continue
0042 | 		end
0043 | 		v13 = v14.Width or 0
0044 | 		v12 = v26
0045 | 	end
0046 | 	return v12 >= 20 and 0 or v13
0047 | end
0048 | function v_u_10.Init(p_u_28, p_u_29, p_u_30) -- name: Init
0049 | 	-- upvalues: (copy) v_u_1, (copy) v_u_27, (copy) v_u_5, (copy) v_u_6, (copy) v_u_8, (copy) v_u_9, (copy) v_u_4, (copy) v_u_7, (copy) v_u_10, (copy) v_u_3
0050 | 	local v_u_31 = v_u_1.LocalPlayer
0051 | 	local v_u_32 = false
0052 | 	local v_u_33 = {}
0053 | 	local v_u_34 = nil
0054 | 	local v_u_35 = 1
0055 | 	local v_u_36 = 0
0056 | 	local v_u_37 = 0
0057 | 	local v_u_38 = 0
0058 | 	local v_u_39 = nil
0059 | 	local v_u_40 = 0
0060 | 	local v_u_41 = 1
0061 | 	local v_u_42 = 0
0062 | 	local v_u_43 = RaycastParams.new()
0063 | 	v_u_43.FilterType = Enum.RaycastFilterType.Exclude
0064 | 	local function v_u_67(p44, p45) -- name: laneOf
0065 | 		-- upvalues: (ref) v_u_27
0066 | 		local v46 = {}
0067 | 		for v47, v60 in ipairs(p44) do
0068 | 			local v49 = p44[v47 - 1] or v60
0069 | 			local v50 = (p44[v47 + 1] or v60) - v49
0070 | 			local v51 = v50.X
0071 | 			local v52 = v50.Z
0072 | 			local v53 = Vector3.new(v51, 0, v52)
0073 | 			local v54 = v_u_27
0074 | 			local v55 = v60.X
0075 | 			local v56 = v60.Z
0076 | 			local v57 = v54((Vector3.new(v55, 0, v56)))
0077 | 			if v53.Magnitude > 0.1 and v57 >= 14 then
0078 | 				local v58 = (Vector3.new(0, 1, 0)):Cross(v53.Unit)
0079 | 				local v59 = v57 / 4
0080 | 				local v60 = v60 + v58 * math.min(3.6, v59)
0081 | 			end
0082 | 			local v61 = v60.X
0083 | 			local v62 = v60.Z
0084 | 			local v63 = Vector3.new(v61, 0, v62)
0085 | 			table.insert(v46, v63)
0086 | 		end
0087 | 		if p45 then
0088 | 			local v64 = p45.X
0089 | 			local v65 = p45.Z
0090 | 			local v66 = Vector3.new(v64, 0, v65)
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
0105 | 				v71 = v70.Id or v70.LocationId
0106 | 			else
0107 | 				v71 = v70
0108 | 			end
0109 | 			if v70 then
0110 | 				v70 = v70.InteractionPosition or v70.WorldPosition
0111 | 			end
0112 | 			if not (v71 and v70) then
0113 | 				continue
0114 | 			end
0115 | 			local v72 = v70.X
0116 | 			local v73 = v70.Z
0117 | 			local v74 = Vector3.new(v72, 0, v73)
0118 | 			local v75 = p68.X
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
0129 | 			table.remove(v80)
0130 | 			return v80
0131 | 		end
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
0152 | 				v_u_34 = v91
0153 | 				v_u_33 = v_u_67(v86, v85)
0154 | 				v_u_35 = 1
0155 | 			end
0156 | 			local v92 = v85.X
0157 | 			local v93 = v85.Z
0158 | 			return Vector3.new(v92, 0, v93)
0159 | 		end
0160 | 		local v94, v95, v96
0161 | 		if #v_u_33 < 2 or v_u_35 >= #v_u_33 - 1 then
0162 | 			v94 = true
0163 | 			if v94 and v_u_36 <= os.clock() then
0164 | 				v_u_36 = os.clock() + 2
0165 | 				v95 = v_u_81(p82)
0166 | 				if v95 then
0167 | 					v96 = os.clock
0168 | 					v_u_34 = "wander" .. tostring(v96())
0169 | 					v_u_33 = v_u_67(v95, nil)
0170 | 					v_u_35 = 1
0171 | 				end
0172 | 			end
0173 | 			return nil
0174 | 		else
0175 | 			if v_u_34 then
0176 | 				local v97 = v_u_34
0177 | 				if string.sub(v97, 1, 6) ~= "wander" then
0178 | 					v94 = true
0179 | 					if v94 and v_u_36 <= os.clock() then
0180 | 						v_u_36 = os.clock() + 2
0181 | 						v95 = v_u_81(p82)
0182 | 						if v95 then
0183 | 							v96 = os.clock
0184 | 							v_u_34 = "wander" .. tostring(v96())
0185 | 							v_u_33 = v_u_67(v95, nil)
0186 | 							v_u_35 = 1
0187 | 						end
0188 | 					end
0189 | 					return nil
0190 | 				end
0191 | 				v94 = (v_u_33[#v_u_33] - p82).Magnitude < 25
0192 | 			else
0193 | 				v94 = (v_u_33[#v_u_33] - p82).Magnitude < 25
0194 | 			end
0195 | 			if v94 and v_u_36 <= os.clock() then
0196 | 				v_u_36 = os.clock() + 2
0197 | 				v95 = v_u_81(p82)
0198 | 				if v95 then
0199 | 					v96 = os.clock
0200 | 					v_u_34 = "wander" .. tostring(v96())
0201 | 					v_u_33 = v_u_67(v95, nil)
0202 | 					v_u_35 = 1
0203 | 				end
0204 | 			end
0205 | 			return nil
0206 | 		end
0207 | 	end
0208 | 	local function v_u_115(p99, p100) -- name: pointAhead
0209 | 		-- upvalues: (ref) v_u_35, (ref) v_u_33
0210 | 		while v_u_35 < #v_u_33 - 1 do
0211 | 			local v101 = v_u_33[v_u_35]
0212 | 			local v102 = v_u_33[v_u_35 + 1] - v101
0213 | 			if (v102.Magnitude <= 0 and 1 or (p99 - v101):Dot(v102) / v102:Dot(v102)) < 1 then
0214 | 				break
0215 | 			end
0216 | 			v_u_35 = v_u_35 + 1
0217 | 		end
0218 | 		local v103 = v_u_33[v_u_35]
0219 | 		local v104 = v_u_33
0220 | 		local v105 = v_u_35 + 1
0221 | 		local v106 = #v_u_33
0222 | 		local v107 = v104[math.min(v105, v106)] - v103
0223 | 		local v108
0224 | 		if v107.Magnitude > 0 then
0225 | 			local v109 = (p99 - v103):Dot(v107) / v107:Dot(v107)
0226 | 			v108 = math.clamp(v109, 0, 1)
0227 | 		else
0228 | 			v108 = 1
0229 | 		end
0230 | 		local v110 = v103 + v107 * v108
0231 | 		local v111 = v_u_35
0232 | 		while true do
0233 | 			local v112 = v_u_33[v111 + 1]
0234 | 			if not v112 then
0235 | 				break
0236 | 			end
0237 | 			local v113 = (v112 - v110).Magnitude
0238 | 			if p100 <= v113 then
0239 | 				local v114 = (v112 - v110).Unit
0240 | 				return v110 + v114 * p100, v114
0241 | 			end
0242 | 			p100 = p100 - v113
0243 | 			v111 = v111 + 1
0244 | 			v110 = v112
0245 | 		end
0246 | 		if v107.Magnitude > 0 then
0247 | 			return v110, v107.Unit
0248 | 		else
0249 | 			return v110, Vector3.new(0, 0, 1)
0250 | 		end
0251 | 	end
0252 | 	local function v_u_138(p116, p117, p118, p119) -- name: roomAhead
0253 | 		-- upvalues: (ref) v_u_4, (copy) v_u_31, (copy) v_u_43, (ref) v_u_7, (ref) v_u_10
0254 | 		local v120 = v_u_4:FindFirstChild("RojekRuntime")
0255 | 		local v121 = { p116, v_u_4.Terrain }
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
0274 | 			table.insert(v121, v124)
0275 | 		end
0276 | 		v_u_43.FilterDescendantsInstances = v121
0277 | 		local v125 = v_u_4:Spherecast(p117 + Vector3.new(0, 2.4, 0) + p118 * 1.5, 1.7, p118 * p119, v_u_43)
0278 | 		local v126 = (not v125 or (v125.Normal.Y >= 0.7 or v125.Instance.Transparency >= 0.95)) and (1 / 0) or v125.Distance
0279 | 		for _, v127 in ipairs(v_u_7) do
0280 | 			local v128 = v_u_4.CurrentCamera:FindFirstChild(v127)
0281 | 			for _, v129 in ipairs(v128 and v128:GetDescendants() or {}) do
0282 | 				if not v129:IsA("BasePart") or (v129.Transparency >= 0.95 or v129.LocalTransparencyModifier >= 0.95) then
0283 | 					continue
0284 | 				end
0285 | 				local v130 = v129.Position - p117
0286 | 				local v131 = v130.Y
0287 | 				if math.abs(v131) >= 9 then
0288 | 					continue
0289 | 				end
0290 | 				local v132 = v130.X
0291 | 				local v133 = v130.Z
0292 | 				local v134 = Vector3.new(v132, 0, v133)
0293 | 				local v135 = v134:Dot(p118)
0294 | 				if v135 <= 0 or (v135 >= math.min(v126, p119) or (v134 - p118 * v135).Magnitude >= 2.2 + v129.Size.X / 2) then
0295 | 					continue
0296 | 				end
0297 | 				v126 = v135
0298 | 			end
0299 | 		end
0300 | 		local v136 = v_u_10.TrafficSim
0301 | 		if v136 and v136.IsCarAt then
0302 | 			for v137 = 4, math.min(p119, 40), 4 do
0303 | 				if v126 > v137 then
0304 | 					if not v136.IsCarAt(p117 + p118 * v137) then
0305 | 						continue
0306 | 					end
0307 | 					return v137
0308 | 				end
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
0321 | 			if v140 then
0322 | 				v140 = v140.SeatPart
0323 | 			end
0324 | 			if v140 then
0325 | 				v140 = v140.Parent
0326 | 			end
0327 | 			if not (v140 and (v140:IsA("Model") and (v140.PrimaryPart and v140:GetAttribute("EffectiveSpeed")))) then
0328 | 				v140 = nil
0329 | 			end
0330 | 			if v140 then
0331 | 				local v141 = v140.PrimaryPart
0332 | 				local v142 = v141.Position
0333 | 				local v143 = v142.X
0334 | 				local v144 = v142.Z
0335 | 				local v145 = Vector3.new(v143, 0, v144)
0336 | 				local v146 = v141.CFrame.LookVector
0337 | 				local v147 = v146.X
0338 | 				local v148 = v146.Z
0339 | 				local v149 = Vector3.new(v147, 0, v148)
0340 | 				local v150 = v149.Magnitude <= 0.01 and Vector3.new(0, 0, 1) or v149.Unit
0341 | 				if v_u_39 and p139 > 0 then
0342 | 					local v151 = v_u_42
0343 | 					local v152 = (v145 - v_u_39):Dot(v150) / p139 - v_u_42
0344 | 					local v153 = -8 * p139
0345 | 					v_u_42 = v151 + v152 * (1 - math.exp(v153))
0346 | 				end
0347 | 				v_u_39 = v145
0348 | 				local v154 = v_u_42
0349 | 				local v155 = v140:GetAttribute("EffectiveSpeed") or 40
0350 | 				local v156 = math.max(v155, 10)
0351 | 				local v157 = math.min(v156, 34)
0352 | 				local v158 = v_u_98(v145)
0353 | 				if #v_u_33 < 2 then
0354 | 					p_u_28.TouchThrottle = 0
0355 | 					p_u_28.TouchSteer = 0
0356 | 					p_u_28.KeyBrake = true
0357 | 					return
0358 | 				else
0359 | 					local v159, v160 = v_u_115(v145, math.max(v154, 0) * 0.45 + 9)
0360 | 					if os.clock() < v_u_40 then
0361 | 						v159 = v159 + (Vector3.new(0, 1, 0)):Cross(v160) * 2.6 * v_u_41
0362 | 					end
0363 | 					local v161 = v159 - v145
0364 | 					local v162
0365 | 					if v161.Magnitude > 0.5 then
0366 | 						local v163 = v161.Unit
0367 | 						local v164 = v150.X * v163.Z - v150.Z * v163.X
0368 | 						local v165 = v150.X * v163.X + v150.Z * v163.Z
0369 | 						v162 = math.atan2(v164, v165)
0370 | 					else
0371 | 						v162 = 0
0372 | 					end
0373 | 					local v166 = v162 * 2.1
0374 | 					local v167 = math.clamp(v166, -1, 1)
0375 | 					local _, v168 = v_u_115(v145, 2)
0376 | 					local _, v169 = v_u_115(v145, 26)
0377 | 					local v170 = v168.X * v169.Z - v168.Z * v169.X
0378 | 					local v171 = v168.X * v169.X + v168.Z * v169.Z
0379 | 					local v172 = math.atan2(v170, v171)
0380 | 					local v173 = math.abs(v172) / 1.5707963267948966
0381 | 					local v174 = v157 * (1 - math.clamp(v173, 0, 1) * 0.7)
0382 | 					local v175 = math.min(11, v157)
0383 | 					local v176 = math.max(v174, v175)
0384 | 					local v177 = math.abs(v162) - 0.35
0385 | 					local v178 = v176 * (1 - math.clamp(v177, 0, 1) * 0.5)
0386 | 					local v179 = (v_u_33[#v_u_33] - v145).Magnitude
0387 | 					if v158 then
0388 | 						local v180 = (v158 - v145).Magnitude
0389 | 						if v180 <= 3.5 then
0390 | 							v178 = 0
0391 | 						else
0392 | 							local v181 = 28 * (v180 - 3.5)
0393 | 							local v182 = math.sqrt(v181) + 1
0394 | 							v178 = math.min(v178, v182)
0395 | 						end
0396 | 					elseif v179 < 30 then
0397 | 						v178 = math.min(v178, 14)
0398 | 					end
0399 | 					local v183 = v154 * v154 / 28 + 7 + 6
0400 | 					local v184 = v_u_138(v140, v141.Position, v150, v183)
0401 | 					if v184 < (1 / 0) then
0402 | 						local v185 = v184 - 7
0403 | 						local v186 = math.max(v185, 0) * 28
0404 | 						local v187 = math.sqrt(v186)
0405 | 						local v188 = math.max(0, v187)
0406 | 						v178 = math.min(v178, v188)
0407 | 					end
0408 | 					local v189 = os.clock()
0409 | 					local v190
0410 | 					if v178 > 4 or v184 < 8 then
0411 | 						local v191
0412 | 						if v158 then
0413 | 							v191 = (v158 - v145).Magnitude <= 5.5
0414 | 						else
0415 | 							v191 = v158
0416 | 						end
0417 | 						v190 = not v191
0418 | 					else
0419 | 						v190 = false
0420 | 					end
0421 | 					if v190 and (math.abs(v154) < 1 and not v140:GetAttribute("MotorLocked")) then
0422 | 						v_u_37 = v_u_37 + p139
0423 | 					else
0424 | 						local v192 = v_u_37 - p139 * 2
0425 | 						v_u_37 = math.max(0, v192)
0426 | 					end
0427 | 					if v_u_37 > 2 then
0428 | 						v_u_37 = 0
0429 | 						v_u_38 = v189 + 1.4
0430 | 						v_u_41 = -v_u_41
0431 | 						v_u_40 = v_u_38 + 3
0432 | 					end
0433 | 					if v189 < v_u_38 then
0434 | 						local v193 = v_u_4:Spherecast(v141.Position + Vector3.new(0, 2.4, 0), 1.7, -v150 * 5, v_u_43)
0435 | 						if v193 and v193.Normal.Y < 0.7 then
0436 | 							v_u_38 = v189
0437 | 						end
0438 | 					end
0439 | 					if v189 < v_u_38 then
0440 | 						local v194 = v154 < -4
0441 | 						p_u_28.TouchThrottle = v194 and 0 or -0.3
0442 | 						p_u_28.TouchSteer = -v167
0443 | 						p_u_28.KeyBrake = v194
0444 | 					else
0445 | 						local v195 = false
0446 | 						local v196
0447 | 						if v178 <= 0.5 or v178 + 3 < v154 then
0448 | 							v196 = 0
0449 | 							v195 = true
0450 | 						else
0451 | 							local v197 = v178 / v156
0452 | 							v196 = math.clamp(v197, 0.08, 1)
0453 | 						end
0454 | 						p_u_28.TouchThrottle = v196
0455 | 						p_u_28.TouchSteer = math.abs(v167) <= 0.06 and 0 or v167
0456 | 						p_u_28.KeyBrake = v195
0457 | 						if v189 - (v_u_10.ShownAt or 0) > 0.25 then
0458 | 							v_u_10.ShownAt = v189
0459 | 							local v198 = v_u_31
0460 | 							local v199 = string.format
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
0471 | 				p_u_28.TouchSteer = 0
0472 | 				p_u_28.KeyBrake = false
0473 | 				return
0474 | 			end
0475 | 		else
0476 | 			if v_u_32 then
0477 | 				v_u_32 = false
0478 | 				p_u_28.TouchThrottle = 0
0479 | 				p_u_28.TouchSteer = 0
0480 | 				p_u_28.KeyBrake = false
0481 | 				v_u_33 = {}
0482 | 				v_u_34 = nil
0483 | 				v_u_39 = nil
0484 | 			end
0485 | 			return
0486 | 		end
0487 | 	end)
0488 | end
0489 | return v_u_10
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.CustomerChatController
SOURCE_MODE=FULL | DecompiledLength=3701
----- BEGIN FULL SOURCE -----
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
0011 | local v_u_8 = {}
0012 | local v_u_9 = (-1 / 0)
0013 | local v_u_10 = nil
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
0027 | 			end
0028 | 		end
0029 | 		local v13 = p11.NewMessage
0030 | 		if type(v13) == "table" and not v_u_8[v13.MessageId] then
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
0051 | 						else
0052 | 							v15 = false
0053 | 						end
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
0065 | 					local v16 = v_u_4.Unread + 1
0066 | 					v_u_4.Unread = v16
0067 | 					v_u_5.SetChatUnread(v16)
0068 | 				end
0069 | 				v_u_7.Show(v13)
0070 | 				local v17 = v_u_5.Profile
0071 | 				if v17 then
0072 | 					v17 = v_u_5.Profile.Settings
0073 | 				end
0074 | 				local v18 = v_u_3.Rules.NotificationSoundGap
0075 | 				if not v17 or v17.UISoundEnabled ~= false then
0076 | 					if os.clock() - v_u_9 < v18 then
0077 | 						return
0078 | 					end
0079 | 					v_u_9 = os.clock()
0080 | 					v_u_10:Play()
0081 | 				end
0082 | 			end
0083 | 		else
0084 | 			return
0085 | 		end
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
0107 | function v_u_4.OnChatVisibilityChanged() -- name: OnChatVisibilityChanged
0108 | 	-- upvalues: (ref) v_u_6, (ref) v_u_5, (copy) v_u_4, (ref) v_u_7
0109 | 	local v20 = v_u_6.IsOpen
0110 | 	if v20 then
0111 | 		if v_u_6.ActiveApp == "Rojek" and v_u_5.UI.ChatModal ~= nil then
0112 | 			v20 = v_u_5.UI.ChatModal.Visible
0113 | 		else
0114 | 			v20 = false
0115 | 		end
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
0145 | return v_u_4
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.CustomerToastController
SOURCE_MODE=FULL | DecompiledLength=10019
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = game:GetService("TextService")
0002 | local v_u_2 = game:GetService("UserInputService")
0003 | local v_u_3 = require(script.Parent:WaitForChild("UITheme"))
0004 | local v_u_4 = v_u_3.Color
0005 | local v_u_5 = v_u_3.Font
0006 | local v_u_6 = v_u_2.TouchEnabled and 1 or 2
0007 | local v_u_7 = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
0008 | local v_u_8 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
0009 | local v_u_9 = {
0010 | 	["Entries"] = {},
0011 | 	["Container"] = nil,
0012 | 	["Stack"] = nil,
0013 | 	["OnToastClicked"] = nil
0014 | }
0015 | local function v_u_14(p10, p11) -- name: textLines
0016 | 	-- upvalues: (copy) v_u_1, (copy) v_u_5
0017 | 	local v12 = v_u_1:GetTextSize(p10, 15, v_u_5.Medium, Vector2.new(p11, 10000)).Y / v_u_1:GetTextSize("A", 15, v_u_5.Medium, Vector2.new(p11, 100)).Y - 0.01
0018 | 	local v13 = math.ceil(v12)
0019 | 	return math.max(1, v13)
0020 | end
0021 | local function v_u_38(p15, p16, p17) -- name: setVisibility
0022 | 	-- upvalues: (copy) v_u_3
0023 | 	local v18 = p15.Card
0024 | 	local v19 = {
0025 | 		["BackgroundTransparency"] = p17 and 0.04 or 1
0026 | 	}
0027 | 	if p16 then
0028 | 		v_u_3.Tween(v18, p16, v19)
0029 | 	else
0030 | 		for v20, v21 in pairs(v19) do
0031 | 			v18[v20] = v21
0032 | 		end
0033 | 	end
0034 | 	local v22 = p15.Stroke
0035 | 	local v23 = {
0036 | 		["Transparency"] = p17 and 0.62 or 1
0037 | 	}
0038 | 	if p16 then
0039 | 		v_u_3.Tween(v22, p16, v23)
0040 | 	else
0041 | 		for v24, v25 in pairs(v23) do
0042 | 			v22[v24] = v25
0043 | 		end
0044 | 	end
0045 | 	local v26 = p15.Accent
0046 | 	local v27 = {
0047 | 		["BackgroundTransparency"] = p17 and 0 or 1
0048 | 	}
0049 | 	if p16 then
0050 | 		v_u_3.Tween(v26, p16, v27)
0051 | 	else
0052 | 		for v28, v29 in pairs(v27) do
0053 | 			v26[v28] = v29
0054 | 		end
0055 | 	end
0056 | 	local v30 = p15.Name
0057 | 	local v31 = {
0058 | 		["TextTransparency"] = p17 and 0 or 1
0059 | 	}
0060 | 	if p16 then
0061 | 		v_u_3.Tween(v30, p16, v31)
0062 | 	else
0063 | 		for v32, v33 in pairs(v31) do
0064 | 			v30[v32] = v33
0065 | 		end
0066 | 	end
0067 | 	local v34 = p15.Body
0068 | 	local v35 = {
0069 | 		["TextTransparency"] = p17 and 0 or 1
0070 | 	}
0071 | 	if p16 then
0072 | 		v_u_3.Tween(v34, p16, v35)
0073 | 	else
0074 | 		for v36, v37 in pairs(v35) do
0075 | 			v34[v36] = v37
0076 | 		end
0077 | 	end
0078 | end
0079 | local function v_u_55(p39) -- name: layout
0080 | 	-- upvalues: (copy) v_u_9, (copy) v_u_3, (copy) v_u_7
0081 | 	local v40 = v_u_9.Stack.AbsolutePosition.Y - v_u_9.ScreenGui.AbsolutePosition.Y - 8
0082 | 	local v41 = math.max(0, v40)
0083 | 	local v42 = v_u_9.Entries
0084 | 	local v43 = 3
0085 | 	while v43 > 1 do
0086 | 		local v44 = (#v42 - 1) * 7
0087 | 		for _, v45 in ipairs(v42) do
0088 | 			local v46 = v45.Lines
0089 | 			v44 = v44 + (math.min(v46, v43) * 18 + 33)
0090 | 		end
0091 | 		if v44 <= v41 then
0092 | 			break
0093 | 		end
0094 | 		v43 = v43 - 1
0095 | 	end
0096 | 	local v47 = 0
0097 | 	for _, v48 in ipairs(v42) do
0098 | 		local v49 = v48.Lines
0099 | 		local v50 = math.min(v49, v43) * 18 + 33
0100 | 		local v51 = v48.Body
0101 | 		local v52 = UDim2.new
0102 | 		local v53 = v48.Lines
0103 | 		v51.Size = v52(1, -30, 0, math.min(v53, v43) * 18)
0104 | 		v48.Card.Size = UDim2.new(1, 0, 0, v50)
0105 | 		local v54 = UDim2.new(0, 0, 1, -v47)
0106 | 		if p39 then
0107 | 			v_u_3.Tween(v48.Card, v_u_7, {
0108 | 				["Position"] = v54
0109 | 			})
0110 | 		else
0111 | 			v48.Card.Position = v54
0112 | 		end
0113 | 		v47 = v47 + (v50 + 7)
0114 | 	end
0115 | end
0116 | local function v_u_58(p56) -- name: removeEntry
0117 | 	-- upvalues: (copy) v_u_9, (copy) v_u_55
0118 | 	if p56.Alive then
0119 | 		p56.Alive = false
0120 | 		local v57 = table.find(v_u_9.Entries, p56)
0121 | 		if v57 then
0122 | 			table.remove(v_u_9.Entries, v57)
0123 | 		end
0124 | 		p56.Card:Destroy()
0125 | 		v_u_55(true)
0126 | 	end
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
0142 | 	local v62 = Instance.new("Frame")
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
0159 | 		["Text"] = nil,
0160 | 		["ZIndex"] = 152,
0161 | 		["Size"] = UDim2.new(1, -30, 0, 17),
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
0172 | 		["Position"] = nil,
0173 | 		["Font"] = nil,
0174 | 		["TextSize"] = 15,
0175 | 		["TextColor3"] = nil,
0176 | 		["TextWrapped"] = true,
0177 | 		["TextYAlignment"] = nil,
0178 | 		["Text"] = nil,
0179 | 		["ZIndex"] = 152,
0180 | 		["Position"] = UDim2.new(0, 18, 0, 25),
0181 | 		["Font"] = v_u_5.Medium,
0182 | 		["TextColor3"] = Color3.fromRGB(245, 247, 250),
0183 | 		["TextYAlignment"] = Enum.TextYAlignment.Top
0184 | 	}
0185 | 	local v69 = p59.Text
0186 | 	v68.Text = tostring(v69)
0187 | 	local v70 = v67(v60, v68)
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
0206 | 		["Lines"] = v_u_14(v70.Text, v71)
0207 | 	}
0208 | end
0209 | function v_u_9.Show(p73) -- name: Show
0210 | 	-- upvalues: (copy) v_u_9, (copy) v_u_6, (copy) v_u_58, (copy) v_u_72, (copy) v_u_38, (copy) v_u_55, (copy) v_u_3, (copy) v_u_7, (copy) v_u_8
0211 | 	local v74 = v_u_9.Entries
0212 | 	while v_u_6 <= #v74 do
0213 | 		v_u_58(v74[#v74])
0214 | 	end
0215 | 	local v_u_75 = v_u_72(p73)
0216 | 	table.insert(v74, 1, v_u_75)
0217 | 	v_u_38(v_u_75, nil, false)
0218 | 	v_u_55(true)
0219 | 	v_u_75.Card.Position = UDim2.new(0, 0, 1, 10)
0220 | 	v_u_3.Tween(v_u_75.Card, v_u_7, {
0221 | 		["Position"] = UDim2.new(0, 0, 1, 0)
0222 | 	})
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
0233 | 		if v_u_75.Alive then
0234 | 			v_u_38(v_u_75, v_u_8, false)
0235 | 		end
0236 | 	end)
0237 | 	task.delay(3, function()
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
0290 | 		local v_u_88 = nil
0291 | 		local v_u_89 = nil
0292 | 		local function v_u_91(p90) -- name: bindSlider
0293 | 			-- upvalues: (ref) v_u_88, (ref) v_u_89
0294 | 			if v_u_88 ~= p90 then
0295 | 				v_u_88 = p90
0296 | 				p90:GetPropertyChangedSignal("AbsolutePosition"):Connect(v_u_89)
0297 | 				p90:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_89)
0298 | 				p90:GetPropertyChangedSignal("Visible"):Connect(v_u_89)
0299 | 			end
0300 | 		end
0301 | 		v_u_89 = function()
0302 | 			-- upvalues: (ref) v_u_88, (copy) p_u_82, (copy) v_u_91, (copy) v_u_87, (ref) v_u_3
0303 | 			if not (v_u_88 and v_u_88.Parent) then
0304 | 				local v92 = p_u_82:FindFirstChild("SteeringArea", true)
0305 | 				if v92 and v92:IsA("GuiObject") then
0306 | 					v_u_91(v92)
0307 | 				end
0308 | 			end
0309 | 			local v93 = p_u_82.AbsoluteSize
0310 | 			if v_u_88 and (v_u_88.AbsoluteSize.X >= 80 and v_u_88.AbsolutePosition.Y > 80) then
0311 | 				local v94 = p_u_82.AbsolutePosition
0312 | 				local v95 = v_u_88.AbsolutePosition - v94
0313 | 				v_u_87.Size = UDim2.new(0, v_u_88.AbsoluteSize.X, 0, 1)
0314 | 				v_u_87.Position = UDim2.new(0, v95.X, 0, v95.Y - 11)
0315 | 			else
0316 | 				local v96 = v_u_3.ScreenScale(v93)
0317 | 				local v97 = 300 * v96
0318 | 				local v98 = math.round(v97)
0319 | 				local v99 = math.max(220, v98)
0320 | 				local v100 = 36 * v96
0321 | 				local v101 = math.round(v100)
0322 | 				local v102 = v93.Y
0323 | 				local v103 = 188 * v96
0324 | 				local v104 = v102 - math.round(v103)
0325 | 				v_u_87.Size = UDim2.new(0, v99, 0, 1)
0326 | 				v_u_87.Position = UDim2.new(0, v101, 0, v104)
0327 | 			end
0328 | 		end
0329 | 		p_u_82:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_89)
0330 | 		p_u_82.DescendantAdded:Connect(function(p105)
0331 | 			-- upvalues: (copy) v_u_91, (ref) v_u_89
0332 | 			if p105.Name == "SteeringArea" and p105:IsA("GuiObject") then
0333 | 				v_u_91(p105)
0334 | 				v_u_89()
0335 | 			end
0336 | 		end)
0337 | 		v_u_89()
0338 | 	end
0339 | 	local function v_u_114() -- name: followPhone
0340 | 		-- upvalues: (copy) p_u_82, (copy) p_u_83, (copy) v_u_85
0341 | 		local v106 = p_u_82.AbsolutePosition
0342 | 		local v107 = p_u_83.AbsolutePosition - v106
0343 | 		local v108 = p_u_83.AbsoluteSize.X
0344 | 		local v109 = math.max(220, v108)
0345 | 		local v110 = v107.X
0346 | 		local v111 = p_u_82.AbsoluteSize.X - v109 - 8
0347 | 		local v112 = math.max(8, v111)
0348 | 		local v113 = math.clamp(v110, 8, v112)
0349 | 		v_u_85.Size = UDim2.new(0, v109, 0, 1)
0350 | 		v_u_85.Position = UDim2.new(0, v113, 0, v107.Y - 11)
0351 | 	end
0352 | 	p_u_83:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
0353 | 		-- upvalues: (copy) v_u_114, (ref) v_u_55
0354 | 		v_u_114()
0355 | 		v_u_55(false)
0356 | 	end)
0357 | 	p_u_83:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_114)
0358 | 	p_u_82:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_114)
0359 | 	v_u_114()
0360 | end
0361 | return v_u_9
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.HolderPhoneView
SOURCE_MODE=FULL | DecompiledLength=12032
----- BEGIN FULL SOURCE -----
0001 | local v_u_1 = require(script.Parent.UITheme)
0002 | local v_u_2 = require(script.Parent.PhoneKit)
0003 | local v_u_3 = require(script.Parent.UIMap)
0004 | local v_u_4 = v_u_1.Font
0005 | local v5 = v_u_2.Light
0006 | local v_u_6 = {}
0007 | local v_u_7 = setmetatable({}, {
0008 | 	["__mode"] = "k"
0009 | })
0010 | v_u_6.Colors = {
0011 | 	["Header"] = v5.Green,
0012 | 	["Sheet"] = v5.Bg,
0013 | 	["Card"] = v5.Card,
0014 | 	["Line"] = v5.Line,
0015 | 	["Text"] = v5.Text,
0016 | 	["Muted"] = v5.Muted,
0017 | 	["Green"] = v5.Green
0018 | }
0019 | local function v_u_14(p8, p9, p10) -- name: text
0020 | 	local v11 = Instance.new("TextLabel")
0021 | 	v11.Name = p9
0022 | 	v11.BackgroundTransparency = 1
0023 | 	v11.TextXAlignment = Enum.TextXAlignment.Left
0024 | 	v11.TextTruncate = Enum.TextTruncate.AtEnd
0025 | 	for v12, v13 in pairs(p10) do
0026 | 		v11[v12] = v13
0027 | 	end
0028 | 	v11.Parent = p8
0029 | 	return v11
0030 | end
0031 | function v_u_6.Ensure(p15) -- name: Ensure
0032 | 	-- upvalues: (copy) v_u_7, (copy) v_u_6, (copy) v_u_3, (copy) v_u_1, (copy) v_u_2, (copy) v_u_14, (copy) v_u_4
0033 | 	local v16 = p15:FindFirstChild("HP_LayarSurface")
0034 | 	if not (v16 and v16:IsA("BasePart")) then
0035 | 		v16 = Instance.new("Part")
0036 | 		v16.Name = "HP_LayarSurface"
0037 | 		v16.Size = Vector3.new(0.336, 0.652, 0.012)
0038 | 		v16.CFrame = p15.CFrame * CFrame.Angles(0.3839724354387525, 0, 0) * CFrame.new(0, 0, -0.002)
0039 | 		v16.Transparency = 1
0040 | 		v16.Anchored = p15.Anchored
0041 | 		v16.CanCollide = false
0042 | 		v16.CanTouch = false
0043 | 		v16.CanQuery = false
0044 | 		v16.Massless = true
0045 | 		v16.CastShadow = false
0046 | 		v16.Parent = p15
0047 | 		if not p15.Anchored then
0048 | 			local v17 = Instance.new("WeldConstraint")
0049 | 			v17.Name = "SurfaceWeld"
0050 | 			v17.Part0 = p15
0051 | 			v17.Part1 = v16
0052 | 			v17.Parent = v16
0053 | 		end
0054 | 	end
0055 | 	local v18 = v_u_7[p15]
0056 | 	local v19 = p15:FindFirstChild("HolderPhoneGui")
0057 | 	if v18 and (v19 and (v19.Parent == p15 and v18.Gui == v19)) then
0058 | 		if v19.Adornee ~= v16 then
0059 | 			v19.Adornee = v16
0060 | 		end
0061 | 		return v19, v18
0062 | 	end
0063 | 	if v19 then
0064 | 		v19:Destroy()
0065 | 	end
0066 | 	local v20 = Instance.new("SurfaceGui")
0067 | 	v20.Name = "HolderPhoneGui"
0068 | 	v20.Face = Enum.NormalId.Front
0069 | 	v20.LightInfluence = 0
0070 | 	v20.Brightness = 1.6
0071 | 	v20.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
0072 | 	v20.CanvasSize = Vector2.new(400, 776)
0073 | 	v20.ClipsDescendants = true
0074 | 	v20.ResetOnSpawn = false
0075 | 	v20.Adornee = v16
0076 | 	v20.Parent = p15
0077 | 	local v21 = v_u_6.Colors
0078 | 	local v22 = UDim2.new()
0079 | 	local v23 = UDim2.fromOffset(200, 388)
0080 | 	local v24 = v21.Sheet
0081 | 	local v25 = Instance.new("Frame")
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
0092 | 	v26.Parent = v25
0093 | 	local v27 = UDim2.fromOffset(6, 130)
0094 | 	local v28 = UDim2.fromOffset(188, 232)
0095 | 	local v29 = Color3.fromRGB(24, 24, 26)
0096 | 	local v30 = Instance.new("Frame")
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
0115 | 	local v35 = v21.Sheet
0116 | 	local v36 = Instance.new("Frame")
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
0127 | 	local v39 = v21.Sheet
0128 | 	local v40 = Instance.new("Frame")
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
0139 | 	local v43 = v21.Sheet
0140 | 	local v44 = Instance.new("Frame")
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
0151 | 	local v47 = v21.Sheet
0152 | 	local v48 = Instance.new("Frame")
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
0175 | 	local v53 = UDim2.fromScale(0.5, 0.5)
0176 | 	local v54 = UDim2.fromOffset(16, 16)
0177 | 	local v55 = Color3.fromRGB(46, 213, 102)
0178 | 	local v56 = Instance.new("Frame")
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
0189 | 	v57.Color = Color3.new(1, 1, 1)
0190 | 	v57.Thickness = 1.5
0191 | 	v57.Parent = v56
0192 | 	v_u_14(v56, "Arrow", {
0193 | 		["Size"] = nil,
0194 | 		["Font"] = nil,
0195 | 		["TextSize"] = 10,
0196 | 		["TextColor3"] = nil,
0197 | 		["TextXAlignment"] = nil,
0198 | 		["Text"] = "\226\150\178",
0199 | 		["ZIndex"] = 19,
0200 | 		["Size"] = UDim2.fromScale(1, 1),
0201 | 		["Font"] = v_u_4.Display,
0202 | 		["TextColor3"] = Color3.fromRGB(16, 24, 20),
0203 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0204 | 	})
0205 | 	local v58 = v_u_14(v52, "RimArrow", {
0206 | 		["Size"] = nil,
0207 | 		["Position"] = nil,
0208 | 		["AnchorPoint"] = nil,
0209 | 		["Font"] = nil,
0210 | 		["TextSize"] = 14,
0211 | 		["TextColor3"] = nil,
0212 | 		["TextXAlignment"] = nil,
0213 | 		["Text"] = "\226\150\178",
0214 | 		["Visible"] = false,
0215 | 		["ZIndex"] = 18,
0216 | 		["Size"] = UDim2.fromOffset(16, 16),
0217 | 		["Position"] = UDim2.fromScale(0.5, 0.5),
0218 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5),
0219 | 		["Font"] = v_u_4.Display,
0220 | 		["TextColor3"] = Color3.fromRGB(46, 213, 102),
0221 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0222 | 	})
0223 | 	local v59 = UDim2.new()
0224 | 	local v60 = UDim2.fromOffset(200, 80)
0225 | 	local v61 = v21.Header
0226 | 	local v62 = Instance.new("Frame")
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
0237 | 		["Font"] = nil,
0238 | 		["TextSize"] = 12,
0239 | 		["TextColor3"] = nil,
0240 | 		["Text"] = "--:--",
0241 | 		["ZIndex"] = 20,
0242 | 		["Size"] = UDim2.fromOffset(50, 20),
0243 | 		["Position"] = UDim2.fromOffset(16, 3),
0244 | 		["Font"] = v_u_4.Bold,
0245 | 		["TextColor3"] = Color3.new(1, 1, 1)
0246 | 	})
0247 | 	v63:SetAttribute("NoLang", true)
0248 | 	local v64 = UDim2.new(0.5, 0, 0, 6)
0249 | 	local v65 = UDim2.fromOffset(52, 13)
0250 | 	local v66 = Color3.fromRGB(10, 10, 12)
0251 | 	local v67 = Instance.new("Frame")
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
0262 | 		local v69 = v68 * 2 + 3
0263 | 		local v70 = "Signal" .. v68
0264 | 		local v71 = UDim2.fromOffset((v68 - 1) * 4 + 150, 15 - v69)
0265 | 		local v72 = UDim2.fromOffset(3, v69)
0266 | 		local v73 = Color3.new(1, 1, 1)
0267 | 		local v74 = Instance.new("Frame")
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
0278 | 	local v77 = Color3.new(1, 1, 1)
0279 | 	local v78 = Instance.new("Frame")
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
0290 | 		["Position"] = nil,
0291 | 		["Font"] = nil,
0292 | 		["TextSize"] = 16,
0293 | 		["TextColor3"] = nil,
0294 | 		["Text"] = "ROJEK DRIVER",
0295 | 		["ZIndex"] = 20,
0296 | 		["Size"] = UDim2.new(1, -28, 0, 20),
0297 | 		["Position"] = UDim2.fromOffset(14, 20),
0298 | 		["Font"] = v_u_4.Display,
0299 | 		["TextColor3"] = Color3.new(1, 1, 1)
0300 | 	})
0301 | 	local v80 = v_u_14(v62, "Status", {
0302 | 		["Size"] = nil,
0303 | 		["Position"] = nil,
0304 | 		["BackgroundTransparency"] = 0.8,
0305 | 		["BackgroundColor3"] = nil,
0306 | 		["Font"] = nil,
0307 | 		["TextSize"] = 11,
0308 | 		["TextColor3"] = nil,
0309 | 		["TextXAlignment"] = nil,
0310 | 		["Text"] = "OFFLINE",
0311 | 		["ZIndex"] = 20,
0312 | 		["Size"] = UDim2.new(1, -28, 0, 18),
0313 | 		["Position"] = UDim2.fromOffset(14, 42),
0314 | 		["BackgroundColor3"] = Color3.new(1, 1, 1),
0315 | 		["Font"] = v_u_4.Bold,
0316 | 		["TextColor3"] = Color3.new(1, 1, 1),
0317 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0318 | 	})
0319 | 	v_u_1.Corner(v80, 9)
0320 | 	local v81 = UDim2.fromOffset(0, 64)
0321 | 	local v82 = UDim2.fromOffset(200, 30)
0322 | 	local v83 = v21.Sheet
0323 | 	local v84 = Instance.new("Frame")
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
0334 | 	local v87 = v21.Card
0335 | 	local v88 = Instance.new("Frame")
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
0346 | 	v89.PaddingTop = UDim.new(0, 5)
0347 | 	v89.PaddingBottom = UDim.new(0, 5)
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
0368 | 	local v92 = v_u_14(v88, "Dist", {
0369 | 		["Size"] = nil,
0370 | 		["Font"] = nil,
0371 | 		["TextSize"] = 11,
0372 | 		["TextYAlignment"] = nil,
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
0383 | 		["TextColor3"] = v21.Muted
0384 | 	})
0385 | 	local v93 = UDim2.fromOffset(14, 369)
0386 | 	local v94 = UDim2.new(1, -28, 0, 6)
0387 | 	local v95 = v21.Line
0388 | 	local v96 = Instance.new("Frame")
0389 | 	v96.Name = "TimerTrack"
0390 | 	v96.Position = v93
0391 | 	v96.Size = v94
0392 | 	v96.BackgroundColor3 = v95
0393 | 	v96.BorderSizePixel = 0
0394 | 	v96.ZIndex = 20
0395 | 	v96.Parent = v25
0396 | 	v_u_1.Corner(v96, 3)
0397 | 	local v97 = UDim2.new()
0398 | 	local v98 = UDim2.fromScale(1, 1)
0399 | 	local v99 = v21.Green
0400 | 	local v100 = Instance.new("Frame")
0401 | 	v100.Name = "TimerFill"
0402 | 	v100.Position = v97
0403 | 	v100.Size = v98
0404 | 	v100.BackgroundColor3 = v99
0405 | 	v100.BorderSizePixel = 0
0406 | 	v100.ZIndex = 21
0407 | 	v100.Parent = v96
0408 | 	v_u_1.Corner(v100, 3)
0409 | 	local v101 = UDim2.new(0.5, 0, 1, -8)
0410 | 	local v102 = UDim2.fromOffset(64, 4)
0411 | 	local v103 = Color3.fromRGB(40, 44, 50)
0412 | 	local v104 = Instance.new("Frame")
0413 | 	v104.Name = "HomeBar"
0414 | 	v104.Position = v101
0415 | 	v104.Size = v102
0416 | 	v104.BackgroundColor3 = v103
0417 | 	v104.BorderSizePixel = 0
0418 | 	v104.ZIndex = 20
0419 | 	v104.Parent = v25
0420 | 	v104.AnchorPoint = Vector2.new(0.5, 0)
0421 | 	v_u_1.Corner(v104)
0422 | 	local v105 = {
0423 | 		["Gui"] = nil,
0424 | 		["Bg"] = nil,
0425 | 		["Header"] = nil,
0426 | 		["Clock"] = nil,
0427 | 		["Badge"] = nil,
0428 | 		["Status"] = nil,
0429 | 		["FareCard"] = nil,
0430 | 		["Fare"] = nil,
0431 | 		["Dist"] = nil,
0432 | 		["TimerTrack"] = nil,
0433 | 		["TimerFill"] = nil,
0434 | 		["Masks"] = nil,
0435 | 		["Map"] = nil,
0436 | 		["MapViewport"] = nil,
0437 | 		["RimArrow"] = nil,
0438 | 		["RimHalf"] = nil,
0439 | 		["Rotation"] = nil,
0440 | 		["LastAt"] = nil,
0441 | 		["Gui"] = v20,
0442 | 		["Bg"] = v25,
0443 | 		["Header"] = v62,
0444 | 		["Clock"] = v63,
0445 | 		["Badge"] = v79,
0446 | 		["Status"] = v80,
0447 | 		["FareCard"] = v88,
0448 | 		["Fare"] = v91,
0449 | 		["Dist"] = v92,
0450 | 		["TimerTrack"] = v96,
0451 | 		["TimerFill"] = v100,
0452 | 		["Masks"] = v32,
0453 | 		["Map"] = v31,
0454 | 		["MapViewport"] = v30,
0455 | 		["RimArrow"] = v58,
0456 | 		["RimHalf"] = Vector2.new(82, 104),
0457 | 		["LastAt"] = os.clock()
0458 | 	}
0459 | 	v_u_7[p15] = v105
0460 | 	return v20, v105
0461 | end
0462 | return v_u_6
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.HudController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=57304
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
0018 | local v_u_18 = UDim2.new(0, 14, 0, 10)
0019 | local v_u_19 = {
0020 | 	["ScreenGui"] = nil,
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
0032 | local v_u_20 = UDim2.new(0, 460, 0, 54)
0033 | local v_u_21 = UDim2.new(0, 230, 0, 34)
0034 | local v_u_22 = UDim2.new(0.5, 0, 0, game:GetService("UserInputService").TouchEnabled and -14 or 10)
...
0117 | 	else
0118 | 		return
0119 | 	end
0120 | end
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
0142 | 				return string.format("Antar makanan ke %s.", v46.DropoffDisplayName)
0143 | 			elseif v46.ServiceType == "Romart" then
0144 | 				return string.format("Antar belanjaan ke %s.", v46.DropoffDisplayName)
0145 | 			else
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
...
0164 | 			if v47 then
0165 | 				return "Ikuti rute menuju " .. v47.DisplayName .. "."
0166 | 			end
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
...
0294 | 	-- upvalues: (copy) v_u_19, (ref) v_u_27, (copy) v_u_10, (copy) v_u_17, (copy) v_u_22
0295 | 	local v_u_87 = v_u_19.UI
0296 | 	if v_u_87.Objective and v_u_27 ~= p86 then
0297 | 		v_u_27 = p86
0298 | 		if p86 then
0299 | 			v_u_10.Tween(v_u_87.Objective, v_u_17.Exit, {
0300 | 				["Position"] = UDim2.new(0.5, 0, 0, -70)
0301 | 			}).Completed:Connect(function()
0302 | 				-- upvalues: (ref) v_u_27, (copy) v_u_87
0303 | 				if v_u_27 then
0304 | 					v_u_87.Objective.Visible = false
0305 | 				end
0306 | 			end)
0307 | 		else
0308 | 			v_u_87.Objective.Visible = true
...
0318 | local function v_u_106(p90, p91) -- name: updateObjective
0319 | 	-- upvalues: (copy) v_u_19, (copy) v_u_8, (copy) v_u_5, (copy) v_u_61, (copy) v_u_15, (copy) v_u_49, (copy) v_u_6, (copy) v_u_10, (copy) v_u_17, (copy) v_u_71, (copy) v_u_1, (copy) v_u_9, (copy) v_u_43
0320 | 	local v92 = v_u_19.UI
0321 | 	local v93 = p91.TutorialStep
0322 | 	local v94 = tonumber(v93) or 1
0323 | 	local _ = #v_u_8.TutorialSteps
0324 | 	local _ = v_u_8.TutorialSteps[v94]
0325 | 	local v95 = p90.Availability == v_u_5.Availability.Offline
0326 | 	local v96 = v_u_61(p91)
0327 | 	local v97 = "Siap narik"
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
...
0344 | 	v92.TargetCountLabel.Text = ""
0345 | 	v_u_10.Tween(v92.TargetProgressFill, v_u_17.Slow, {
0346 | 		["Size"] = UDim2.new(0, 0, 1, 0)
0347 | 	})
0348 | 	local v100 = v96 > 0
0349 | 	local v101 = v_u_71(p91)
0350 | 	v92.MissionBadge.Visible = v100 or v101
0351 | 	v_u_1.LocalPlayer:SetAttribute("TabDot_Missions", v100)
0352 | 	v_u_1.LocalPlayer:SetAttribute("TabDot_Bonus", v101)
0353 | 	if v92.GarageBadge then
0354 | 		local v102 = v92.GarageBadge
0355 | 		local v103 = v_u_9.IsFreeSpinReady
0356 | 		local v104 = p91.Gacha
0357 | 		local v105 = p91.Passes
0358 | 		if v105 then
0359 | 			v105 = p91.Passes.VIP == true
...
0383 | 	v_u_10.Tween(v_u_109, v_u_17.Slow, {
0384 | 		["Position"] = UDim2.new(0, 72, 0, 56)
0385 | 	})
0386 | 	task.delay(1.1, function()
0387 | 		-- upvalues: (ref) v_u_10, (copy) v_u_109, (ref) v_u_17
0388 | 		v_u_10.Tween(v_u_109, v_u_17.Smooth, {
0389 | 			["TextTransparency"] = 1
0390 | 		}).Completed:Wait()
0391 | 		v_u_109:Destroy()
0392 | 	end)
0393 | end
0394 | local function v_u_113(p111) -- name: updateBalance
0395 | 	-- upvalues: (copy) v_u_19, (ref) v_u_25, (copy) v_u_6, (copy) v_u_110, (copy) v_u_10, (copy) v_u_17
0396 | 	local v112 = v_u_19.UI
0397 | 	if v_u_25 == nil then
...
0407 | 		v_u_10.Tween(v112.BalanceValue, v_u_17.Slow, {
0408 | 			["Value"] = p111
0409 | 		})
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
...
0426 | 	-- upvalues: (copy) v_u_19, (copy) v_u_5, (copy) v_u_89
0427 | 	v_u_19.RoBoxActive = p115 == true
0428 | 	local v116 = v_u_19.CurrentSnapshot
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
0439 | 	local v118 = v_u_19.Map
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
0450 | 			v121 = v119.JobState
0451 | 		else
0452 | 			v121 = v119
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
0489 | 		v118:SetRoute(v_u_19.ActiveWaypoints, v125)
0490 | 		local v128, v129, v130, v131 = v_u_19.GetServiceNavigation()
0491 | 		v118:SetServiceMarker(v128, v129, v131)
0492 | 		v118:SetServiceRoute(v130, v131 or v_u_15.Dropoff)
0493 | 		local v132 = v_u_19.UI
0494 | 		if v124 == nil then
0495 | 			v132.MinimapRimArrow.Visible = false
0496 | 		else
0497 | 			v132.MinimapRimArrow.TextColor3 = v125
0498 | 		end
0499 | 		if v132.MinimapServiceRimArrow then
...
0534 | 		local v151 = v_u_17.Slow
0535 | 		local v152 = {}
0536 | 		local v153 = UDim2.new
0537 | 		local v154 = v145 / v148
0538 | 		v152.Size = v153(math.clamp(v154, 0, 1), 0, 1, 0)
0539 | 		v149(v150, v151, v152)
0540 | 		v_u_106(p134, v135)
0541 | 		v_u_89(v_u_5.IsActiveOrder(p134.JobState) or v_u_19.RoBoxActive)
0542 | 		local v155 = v135.Settings or {}
0543 | 		v136.MinimapContainer.Visible = v155.ShowMinimap ~= false
0544 | 		if p134.ActiveRoute and p134.ActiveRoute.Waypoints then
0545 | 			v_u_19.ActiveWaypoints = p134.ActiveRoute.Waypoints
0546 | 		elseif not (p134.CurrentOrder or p134.FacilityTargetLocationId) then
0547 | 			v_u_19.ActiveWaypoints = {}
0548 | 		end
0549 | 		v_u_133()
0550 | 	end
0551 | end
0552 | function v_u_19.SetRoute(p156) -- name: SetRoute
0553 | 	-- upvalues: (copy) v_u_19, (copy) v_u_133
...
0857 | 	if type(p235) ~= "table" then
0858 | 		return nil
0859 | 	end
0860 | 	local v236 = p235.Balance
0861 | 	local v237 = tonumber(v236) or 0
0862 | 	local v238 = p235.OwnedMotorcycles or {}
0863 | 	for _, v239 in ipairs(v_u_234.OrderedIds) do
0864 | 		local v240 = v_u_234.Vehicles[v239]
0865 | 		local v241
0866 | 		if v240 then
0867 | 			local v242 = v240.Price
0868 | 			v241 = tonumber(v242) or 0
0869 | 		else
0870 | 			v241 = 0
0871 | 		end
...
0972 | 		["Size"] = UDim2.fromOffset(26, 20),
0973 | 		["BackgroundColor3"] = v_u_15.Accent,
0974 | 		["Font"] = v_u_16.Display,
0975 | 		["TextColor3"] = v_u_15.OnAccent,
0976 | 		["TextXAlignment"] = Enum.TextXAlignment.Center
0977 | 	})
0978 | 	v_u_10.Corner(v267, 6)
0979 | 	v267:SetAttribute("NoLang", true)
0980 | 	v_u_10.Label(v_u_263, {
0981 | 		["Name"] = "Text",
0982 | 		["LayoutOrder"] = 2,
0983 | 		["Size"] = nil,
0984 | 		["AutomaticSize"] = nil,
0985 | 		["Font"] = nil,
0986 | 		["TextSize"] = 14,
...
1118 | 		-- upvalues: (ref) v_u_19, (ref) v_u_14, (copy) v_u_263, (copy) v_u_268, (ref) v_u_260, (copy) v_u_269, (ref) v_u_275, (copy) v_u_270, (copy) v_u_271, (ref) v_u_277, (ref) v_u_10, (copy) v_u_273, (ref) v_u_17, (ref) v_u_62, (ref) v_u_6, (copy) v_u_274, (ref) v_u_15
1119 | 		local v278 = v_u_19.CurrentSnapshot
1120 | 		if v278 then
1121 | 			v278 = v278.Profile
1122 | 		end
1123 | 		local v279 = v_u_19.RoBoxActive
1124 | 		local v280 = v_u_14
1125 | 		local v281 = (tonumber(v280:GetAttribute("Boost2xEndsAt")) or 0) - workspace:GetServerTimeNow()
1126 | 		local v282 = v_u_263
1127 | 		local v283
1128 | 		if v281 > 0 then
1129 | 			v283 = not v279
1130 | 		else
1131 | 			v283 = false
1132 | 		end
...
1301 | 			if v325 then
1302 | 				v_u_326.Size = UDim2.new(0, 18, 0, 18)
1303 | 				v_u_326.Position = UDim2.new(1, 4, 0, -4)
1304 | 				v_u_326.Font = v_u_16.Bold
1305 | 				v_u_326.TextSize = 13
1306 | 				v_u_326.TextColor3 = Color3.new(1, 1, 1)
1307 | 				v_u_326.Text = "!"
1308 | 				v_u_326:SetAttribute("NoLang", true)
1309 | 			else
1310 | 				v_u_326.Size = UDim2.new(0, 11, 0, 11)
1311 | 				v_u_326.Position = UDim2.new(1, -3, 0, 3)
1312 | 			end
1313 | 			v_u_326.AnchorPoint = Vector2.new(1, 0)
1314 | 			v_u_326.BackgroundColor3 = v_u_15.Danger
1315 | 			v_u_326.Visible = false
...
1352 | 					v335 = v333
1353 | 				end
1354 | 				local v336 = v333 and v333.Passes
1355 | 				if v336 then
1356 | 					v336 = v333.Passes.VIP == true
1357 | 				end
1358 | 				v_u_326.Visible = v334(v335, v336)
1359 | 				workspace:GetAttributeChangedSignal("MysteryBoxEnabled"):Connect(v332)
1360 | 				if v_u_2:IsRunning() then
1361 | 					task.spawn(function()
1362 | 						-- upvalues: (copy) v_u_326, (ref) v_u_19, (ref) v_u_9
1363 | 						while v_u_326.Parent do
1364 | 							local v337 = v_u_19.CurrentSnapshot
1365 | 							if v337 then
1366 | 								v337 = v337.Profile
...
1518 | 		["Text"] = "",
1519 | 		["ZIndex"] = 25,
1520 | 		["Size"] = UDim2.new(1, -46, 0, 15),
1521 | 		["Position"] = UDim2.fromOffset(42, 23),
1522 | 		["Font"] = v_u_16.Bold,
1523 | 		["TextColor3"] = v_u_15.Ink
1524 | 	})
1525 | 	v_u_353:SetAttribute("NoLang", true)
1526 | 	v313.StarterButton = v_u_351
1527 | 	local function v_u_361() -- name: refreshStarterButton
1528 | 		-- upvalues: (ref) v_u_19, (copy) v_u_351, (copy) v_u_353
1529 | 		local v354 = v_u_19.CurrentSnapshot
1530 | 		local v355 = v354 and v354.Profile
1531 | 		if v355 then
1532 | 			v355 = v354.Profile.Shop
...
1864 | 		["TextTruncate"] = nil,
1865 | 		["Text"] = "\226\150\178",
1866 | 		["Visible"] = false,
1867 | 		["ZIndex"] = 27,
1868 | 		["Size"] = UDim2.new(0, 16, 0, 16),
1869 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5),
1870 | 		["Font"] = v_u_16.Display,
1871 | 		["TextColor3"] = v_u_15.Pickup,
1872 | 		["TextStrokeColor3"] = v_u_15.Ink,
1873 | 		["TextXAlignment"] = Enum.TextXAlignment.Center,
1874 | 		["TextTruncate"] = Enum.TextTruncate.None
1875 | 	})
1876 | 	v_u_371.MinimapServiceRimArrow = v_u_371.MinimapRimArrow:Clone()
1877 | 	v_u_371.MinimapServiceRimArrow.Name = "ServiceRimArrow"
1878 | 	v_u_371.MinimapServiceRimArrow.ZIndex = 28
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.MotorArrivalController
SOURCE_MODE=FULL | DecompiledLength=137
----- BEGIN FULL SOURCE -----
0001 | game:GetService("Players")
0002 | game:GetService("RunService")
0003 | game:GetService("Workspace")
0004 | return {
0005 | 	["Init"] = function() -- name: Init end
0006 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.NavigationController
SOURCE_MODE=FULL | DecompiledLength=6058
----- BEGIN FULL SOURCE -----
0001 | local v1 = game:GetService("Players")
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
0012 | local v_u_7 = v_u_4.Font
0013 | local v_u_8 = v_u_4.Motion
0014 | local v_u_9 = UDim2.new(0.5, 0, 0, 10)
0015 | local v_u_10 = UDim2.new(0.5, 0, 0, -96)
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
0026 | }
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
0044 | 			local v22 = v_u_11.RoBoxState
0045 | 			local v23
0046 | 			if v22 then
0047 | 				v23 = v22.Job
0048 | 			else
0049 | 				v23 = v22
0050 | 			end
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
0082 | function v_u_11.SetRoBoxState(p34) -- name: SetRoBoxState
0083 | 	-- upvalues: (copy) v_u_11, (copy) v_u_30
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
0094 | 	end
0095 | end
0096 | function v_u_11.SetPhoneOpen(p36) -- name: SetPhoneOpen
0097 | 	-- upvalues: (copy) v_u_11
0098 | 	v_u_11.IsPhoneOpen = p36
0099 | 	v_u_11.RefreshCompactHudVisibility()
0100 | end
0101 | function v_u_11.RefreshCompactHudVisibility() -- name: RefreshCompactHudVisibility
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
0115 | 			v39 = v_u_11.RoBoxState.Job ~= nil
0116 | 		end
0117 | 		if v38 or v39 then
0118 | 			v39 = not v_u_11.IsPhoneOpen
0119 | 		end
0120 | 		if v39 == v_u_11.HudShown then
0121 | 			return
0122 | 		else
0123 | 			v_u_11.HudShown = v39
0124 | 			if v39 then
0125 | 				v_u_37.Visible = true
0126 | 				local v40 = {
0127 | 					["Position"] = v_u_9
0128 | 				}
0129 | 				v_u_4.Tween(v_u_37, v_u_8.Smooth, v40)
0130 | 			else
0131 | 				local v41 = {
0132 | 					["Position"] = v_u_10
0133 | 				}
0134 | 				v_u_4.Tween(v_u_37, v_u_8.Exit, v41).Completed:Connect(function()
0135 | 					-- upvalues: (ref) v_u_11, (copy) v_u_37
0136 | 					if not v_u_11.HudShown then
0137 | 						v_u_37.Visible = false
0138 | 					end
0139 | 				end)
0140 | 			end
0141 | 		end
0142 | 	else
0143 | 		return
0144 | 	end
0145 | end
0146 | function v_u_11.Init(p42) -- name: Init
0147 | 	-- upvalues: (copy) v_u_10, (copy) v_u_4, (copy) v_u_11, (copy) v_u_7
0148 | 	local v43 = p42:FindFirstChild("CompactNavHud")
0149 | 	if v43 then
0150 | 		v43:Destroy()
0151 | 	end
0152 | 	local v44 = Instance.new("Frame")
0153 | 	v44.Name = "CompactNavHud"
0154 | 	v44.Size = UDim2.new(0, 0, 0, 40)
0155 | 	v44.AutomaticSize = Enum.AutomaticSize.X
0156 | 	v44.Position = v_u_10
0157 | 	v44.AnchorPoint = Vector2.new(0.5, 0)
0158 | 	v44.Visible = false
0159 | 	v44.ZIndex = 40
0160 | 	v44.Parent = p42
0161 | 	v_u_4.Glass(v44, 20)
0162 | 	local v45 = Instance.new("UIPadding")
0163 | 	v45.PaddingLeft = UDim.new(0, 20)
0164 | 	v45.PaddingRight = UDim.new(0, 20)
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
0175 | 		["AutomaticSize"] = nil,
0176 | 		["Font"] = nil,
0177 | 		["TextSize"] = 15,
0178 | 		["TextTruncate"] = nil,
0179 | 		["TextWrapped"] = false,
0180 | 		["RichText"] = true,
0181 | 		["Text"] = "",
0182 | 		["ZIndex"] = 41,
0183 | 		["Size"] = UDim2.new(0, 0, 1, 0),
0184 | 		["AutomaticSize"] = Enum.AutomaticSize.X,
0185 | 		["Font"] = v_u_7.Bold,
0186 | 		["TextTruncate"] = Enum.TextTruncate.None
0187 | 	})
0188 | 	v_u_11.StatusLabel.LayoutOrder = 1
0189 | 	v_u_11.HudFrame = v44
0190 | end
0191 | return v_u_11
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OfferPopupController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=20968
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0117 | 		})
0118 | 		if v24 then
0119 | 			v_u_33.TextWrapped = true
0120 | 			v_u_33.Size = UDim2.new(1, -28, 0, 35)
0121 | 			v_u_34.Position = UDim2.new(0, 14, 0, 66)
0122 | 		end
0123 | 		local v35 = Instance.new("TextButton")
0124 | 		v35.Name = "AcceptOffer"
0125 | 		v35.Size = UDim2.new(1, -124, 0, 42)
0126 | 		v35.Position = UDim2.new(0, 14, 1, -52)
0127 | 		v35.BackgroundColor3 = v_u_9.Color.Accent
0128 | 		v35.AutoButtonColor = true
0129 | 		v35.Font = v_u_13.Bold
0130 | 		v35.TextSize = 15
0131 | 		v35.TextColor3 = v_u_9.Color.OnAccent
0132 | 		v35.Text = "TERIMA"
0133 | 		v35.ZIndex = 162
0134 | 		v35.Parent = v_u_25
0135 | 		v_u_9.Corner(v35, 11)
0136 | 		local v36 = Instance.new("TextButton")
0137 | 		v36.Name = "DeclineOffer"
0138 | 		v36.Size = UDim2.new(0, 88, 0, 42)
0139 | 		v36.Position = UDim2.new(1, -14, 1, -52)
0140 | 		v36.AnchorPoint = Vector2.new(1, 0)
0141 | 		v36.BackgroundColor3 = Color3.fromRGB(46, 46, 46)
0142 | 		v36.AutoButtonColor = true
0143 | 		v36.Font = v_u_13.Bold
0144 | 		v36.TextSize = 15
0145 | 		v36.TextColor3 = Color3.new(1, 1, 1)
0146 | 		v36.Text = "TOLAK"
0147 | 		v36.ZIndex = 162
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
...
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
0182 | 		local function v_u_44(p41) -- name: setShown
0183 | 			-- upvalues: (ref) v_u_39, (copy) v_u_25, (ref) v_u_9, (ref) v_u_16, (ref) v_u_14, (ref) v_u_15
...
0195 | 					v_u_9.Tween(v_u_25, v_u_16, v42)
0196 | 				else
0197 | 					local v43 = {
0198 | 						["Position"] = nil,
0199 | 						["GroupTransparency"] = 1,
0200 | 						["Position"] = v_u_15
0201 | 					}
0202 | 					v_u_9.Tween(v_u_25, v_u_16, v43).Completed:Connect(function()
0203 | 						-- upvalues: (ref) v_u_39, (ref) v_u_25
0204 | 						if not v_u_39 then
0205 | 							v_u_25.Visible = false
0206 | 						end
0207 | 					end)
0208 | 				end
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
0221 | 		local v_u_49 = v47.Colors.Header
0222 | 		local v_u_50 = Color3.fromRGB(202, 138, 4)
0223 | 		local v_u_51 = Color3.fromRGB(37, 99, 235)
0224 | 		local v_u_52 = Color3.fromRGB(104, 112, 124)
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
0235 | 			end
0236 | 			local v60
...
0265 | 						local v68 = p56 or v67 - (v66.LastAt or v67)
0266 | 						local v69 = math.clamp(v68, 0.001, 0.12)
0267 | 						v66.LastAt = v67
0268 | 						local v70
0269 | 						if p53 == nil then
0270 | 							v70 = false
0271 | 						else
0272 | 							v70 = p54 == v_u_7.JobState.OfferPending
0273 | 						end
0274 | 						local v71
0275 | 						if p53 == nil then
0276 | 							v71 = false
0277 | 						else
0278 | 							v71 = v_u_7.IsActiveOrder(p54)
0279 | 						end
...
0312 | 								v80 = Color3.fromRGB(161, 98, 7)
0313 | 							else
0314 | 								v80 = v_u_49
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
...
0391 | 							v62.Color = Color3.fromRGB(18, 22, 26)
0392 | 							if v65 then
0393 | 								v65.Enabled = true
0394 | 								v65.Brightness = 0.25
0395 | 								v65.Range = 2.5
0396 | 								v65.Color = Color3.fromRGB(70, 190, 130)
0397 | 							end
0398 | 							local v116 = v_u_45:GetAttribute("ConvoyPartnerId") ~= nil
0399 | 							local v117 = v_u_22.Availability == v_u_7.Availability.Online
0400 | 							local v118 = v66.Header
0401 | 							local v119
0402 | 							if v116 then
0403 | 								v119 = v_u_51
0404 | 							elseif v117 then
0405 | 								v119 = v_u_49
0406 | 							else
...
0428 | 							local v128 = (v127 - v66.Rotation + 180) % 360 - 180
0429 | 							local v129 = v66.Rotation
0430 | 							local v130 = math.min(v69, 0.1) * -7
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
...
0521 | 		local v_u_173 = 0
0522 | 		v_u_3:BindToRenderStep("RojekHolderPhoneMap", Enum.RenderPriority.Camera.Value, function(p174)
0523 | 			-- upvalues: (ref) v_u_173, (copy) v_u_22, (ref) v_u_5, (copy) v_u_171, (ref) v_u_7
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
0541 | 			end
0542 | 			local v180 = not v178 and 0 or (v178.ExpiresAt or 0) - v_u_5:GetServerTimeNow()
0543 | 			local v181 = v_u_44
0544 | 			local v182
0545 | 			if v179 then
0546 | 				v182 = not v_u_23.IsOpen
0547 | 			else
...
0558 | 					else
0559 | 						v184 = v_u_9.Color.Ink
0560 | 					end
0561 | 					v183.BackgroundColor3 = v184
0562 | 					v_u_31.Text = (not v178.IsGolden and "" or v_u_11.T("ORDER EMAS") .. "  ") .. string.upper(v178.ServiceType) .. (v178.IsPremium and "  PREMIUM" or "") .. (not v178.TraitLabel and "" or "  \226\128\162  " .. v_u_11.T(v178.TraitLabel)) .. (not v178.RaceRival and "" or "  \226\128\162  " .. v_u_11.T("BALAPAN") .. " vs " .. v178.RaceRival) .. (not v178.GroupPartner and "" or "  \226\128\162  " .. v_u_11.T("BARENG") .. " " .. v178.GroupPartner)
0563 | 					local v185 = v_u_12.PayBonusPercent(v178.ServiceType)
0564 | 					v_u_32.Text = (v185 <= 0 and "" or string.format("<font color=\"#20D66B\" size=\"13\">+%d%%</font>  ", v185)) .. v_u_8.FormatRp(v178.LockedFare)
0565 | 					v_u_33.Text = string.format("%s  \226\134\146  %s", v178.PickupDisplayName, v178.DropoffDisplayName)
0566 | 					local v186 = v_u_34
0567 | 					local v187 = string.format
0568 | 					local v188 = v178.DriverToPickupKm
0569 | 					local v189 = tonumber(v188) or 0.1
0570 | 					local v190 = v178.DeliveryDistanceKm
0571 | 					v186.Text = v187("Ke pickup %.1f km  \226\128\162  Antar %.1f km", v189, tonumber(v190) or 0.1)
0572 | 				end
0573 | 				local v191 = v_u_38
0574 | 				local v192 = UDim2.new
0575 | 				local v193 = v180 / v_u_6.OFFER_DURATION
0576 | 				v191.Size = v192(math.clamp(v193, 0, 1), 0, 1, 0)
0577 | 				local v194
0578 | 				if v180 < 5 then
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderDuoController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=22388
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
...
0347 | 		end
0348 | 		local function v_u_102() -- name: openRoster
0349 | 			-- upvalues: (ref) v_u_83, (ref) v_u_74, (ref) v_u_75, (ref) v_u_86, (copy) v_u_69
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
0360 | 					["Title"] = "",
0361 | 					["Detail"] = nil,
0362 | 					["Icon"] = nil,
0363 | 					["Detail"] = v103.userId == v_u_73.leaderId and "Ketua grup" or "Driver",
0364 | 					["Icon"] = v103.userId == v_u_73.leaderId and "trophy" or "scooter"
0365 | 				}).Body.CardTitle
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
0383 | 		v_u_79 = function()
0384 | 			-- upvalues: (copy) v_u_101, (ref) v_u_7, (ref) v_u_81, (ref) v_u_73, (copy) v_u_70, (ref) v_u_72, (ref) v_u_65, (ref) v_u_74, (ref) v_u_75, (ref) v_u_85, (copy) v_u_69, (copy) p_u_66, (ref) v_u_5, (ref) v_u_83, (copy) v_u_106, (ref) v_u_71, (ref) v_u_79, (copy) v_u_102
...
0405 | 				v112 = v107 == "ended" and {} or v_u_73
0406 | 			end
0407 | 			v_u_65(v_u_81, v112)
0408 | 			if v_u_74 then
0409 | 				v_u_7.Banner(v_u_81, v_u_74, "info")
0410 | 				if v_u_75 then
0411 | 					local v113 = v_u_7.Note(v_u_81, "")
0412 | 					v113:SetAttribute("NoLang", true)
0413 | 					v113.Text = v_u_75
0414 | 				end
0415 | 			end
0416 | 			if v_u_72 then
0417 | 				local v_u_114 = v_u_72
0418 | 				v_u_7.Banner(v_u_81, "Undangan Order Bareng", "users", "green")
0419 | 				local v115 = v_u_7.Note(v_u_81, "")
0420 | 				v115:SetAttribute("NoLang", true)
0421 | 				v115.Text = v_u_114.displayName or (v_u_114.name or "")
0422 | 				local v117 = {
0423 | 					["Text"] = "Terima undangan",
0424 | 					["OnClick"] = nil,
0425 | 					["OnClick"] = function() -- name: OnClick
0426 | 						-- upvalues: (copy) v_u_114, (ref) v_u_85, (ref) v_u_69
0427 | 						local v116 = v_u_114.userId
0428 | 						if os.clock() - v_u_85 >= 0.4 then
0429 | 							v_u_85 = os.clock()
0430 | 							v_u_69:FireServer("Accept", v116)
0431 | 						end
0432 | 					end
0433 | 				}
0434 | 				v_u_7.Button(v_u_81, v117)
0435 | 				local v119 = {
0436 | 					["Text"] = "Tolak undangan",
0437 | 					["Quiet"] = true,
0438 | 					["OnClick"] = nil,
0439 | 					["OnClick"] = function() -- name: OnClick
0440 | 						-- upvalues: (copy) v_u_114, (ref) v_u_85, (ref) v_u_69
0441 | 						local v118 = v_u_114.userId
0442 | 						if os.clock() - v_u_85 >= 0.4 then
0443 | 							v_u_85 = os.clock()
0444 | 							v_u_69:FireServer("Decline", v118)
0445 | 						end
0446 | 					end
0447 | 				}
0448 | 				v_u_7.Button(v_u_81, v119)
0449 | 				return
0450 | 			elseif v107 == "waiting" or (v107 == "ready" or v107 == "active") then
0451 | 				local v120 = v107 == "waiting" and "Menunggu teman menerima undangan." or (v107 == "ready" and "Buka app Rojek dan terima order kalian." or "Bonus cair setelah semua pengantaran selesai.")
...
0465 | 					["Text"] = "Keluar dari Order Bareng",
0466 | 					["Quiet"] = true,
0467 | 					["OnClick"] = nil,
0468 | 					["OnClick"] = function() -- name: OnClick
0469 | 						-- upvalues: (ref) v_u_85, (ref) v_u_69
0470 | 						if os.clock() - v_u_85 >= 0.4 then
0471 | 							v_u_85 = os.clock()
0472 | 							v_u_69:FireServer("Leave", nil)
0473 | 						end
0474 | 					end
0475 | 				}
0476 | 				v_u_7.Button(v_u_81, v122)
0477 | 				return
0478 | 			else
0479 | 				if v107 == "completed" then
0480 | 					v_u_7.Card(v_u_81, {
0481 | 						["Title"] = "Order Bareng selesai!",
0482 | 						["Right"] = nil,
0483 | 						["Icon"] = "check",
0484 | 						["Highlight"] = true,
0485 | 						["Right"] = "+" .. v_u_5.FormatRp(v_u_73.bonus or 0)
0486 | 					})
...
0488 | 						local v123 = {
0489 | 							["Text"] = "Ajak grup main lagi",
0490 | 							["OnClick"] = nil,
0491 | 							["OnClick"] = function() -- name: OnClick
0492 | 								-- upvalues: (ref) v_u_85, (ref) v_u_69
0493 | 								if os.clock() - v_u_85 >= 0.4 then
0494 | 									v_u_85 = os.clock()
0495 | 									v_u_69:FireServer("Replay", nil)
0496 | 								end
0497 | 							end
0498 | 						}
0499 | 						v_u_7.Button(v_u_81, v123)
0500 | 					end
0501 | 				end
0502 | 				if v108 and not v_u_83 then
...
0509 | 							["Enabled"] = nil,
0510 | 							["OnClick"] = nil,
0511 | 							["Enabled"] = v124 >= 2,
0512 | 							["OnClick"] = function() -- name: OnClick
0513 | 								-- upvalues: (ref) v_u_85, (ref) v_u_69
0514 | 								if os.clock() - v_u_85 >= 0.4 then
0515 | 									v_u_85 = os.clock()
0516 | 									v_u_69:FireServer("Start", nil)
0517 | 								end
0518 | 							end
0519 | 						})
0520 | 					end
0521 | 					if (v_u_73.pending or 0) > 0 then
0522 | 						v_u_7.Note(v_u_81, string.format("%d undangan menunggu jawaban", v_u_73.pending))
0523 | 					end
...
0542 | 								["Chevron"] = true,
0543 | 								["OnClick"] = nil,
0544 | 								["OnClick"] = function() -- name: OnClick
0545 | 									-- upvalues: (copy) v_u_127, (ref) v_u_85, (ref) v_u_69
0546 | 									local v128 = v_u_127.userId
0547 | 									if os.clock() - v_u_85 >= 0.4 then
0548 | 										v_u_85 = os.clock()
0549 | 										v_u_69:FireServer("Invite", v128)
0550 | 									end
0551 | 								end
0552 | 							}
0553 | 							local v130 = v_u_7.Card(v_u_81, v129).Body.CardTitle
0554 | 							v130:SetAttribute("NoLang", true)
0555 | 							v130.Text = (v_u_127.displayName or v_u_127.name) .. "  @" .. v_u_127.name
0556 | 						end
0557 | 						if v126 == 0 then
0558 | 							v_u_7.Note(v_u_81, v108 and "Tidak ada teman lain yang bisa diundang." or "Belum ada teman di server ini.")
0559 | 						end
0560 | 					else
0561 | 						v_u_7.Note(v_u_81, "Memuat teman\226\128\166")
...
0568 | 							-- upvalues: (ref) v_u_83, (ref) v_u_79
0569 | 							v_u_83 = false
0570 | 							v_u_79()
0571 | 						end
0572 | 					}
0573 | 					v_u_7.Button(v_u_81, v131)
0574 | 				else
0575 | 					if not v108 and v107 ~= "completed" then
0576 | 						v_u_7.Note(v_u_81, "Ajak sampai 4 teman. Bonus bertambah 10% per driver dan cair kalau semua order selesai.")
0577 | 					end
0578 | 					local v132 = {
0579 | 						["Title"] = "Ajak teman di server",
0580 | 						["Detail"] = "Kirim undangan lewat HP.",
0581 | 						["Icon"] = "users",
0582 | 						["Chevron"] = true,
...
0591 | 						["Icon"] = "send",
0592 | 						["Chevron"] = true,
0593 | 						["OnClick"] = nil,
0594 | 						["OnClick"] = function() -- name: OnClick
0595 | 							-- upvalues: (ref) v_u_85, (ref) v_u_69
0596 | 							if os.clock() - v_u_85 >= 0.4 then
0597 | 								v_u_85 = os.clock()
0598 | 								v_u_69:FireServer("Roblox", nil)
0599 | 							end
0600 | 						end
0601 | 					}
0602 | 					v_u_7.Card(v_u_81, v133)
0603 | 					local v134 = {
0604 | 						["Title"] = "Bagikan tautan",
0605 | 						["Detail"] = "Kirim link lewat aplikasi lain.",
0606 | 						["Icon"] = "arrow-right",
0607 | 						["Chevron"] = true,
0608 | 						["OnClick"] = nil,
0609 | 						["OnClick"] = function() -- name: OnClick
0610 | 							-- upvalues: (ref) v_u_85, (ref) v_u_69
0611 | 							if os.clock() - v_u_85 >= 0.4 then
0612 | 								v_u_85 = os.clock()
0613 | 								v_u_69:FireServer("Share", nil)
0614 | 							end
0615 | 						end
0616 | 					}
0617 | 					v_u_7.Card(v_u_81, v134)
0618 | 					if v108 then
0619 | 						v_u_106()
0620 | 					end
0621 | 				end
0622 | 			end
0623 | 		end
0624 | 		local function v_u_135() -- name: refreshRoster
0625 | 			-- upvalues: (ref) v_u_83, (copy) p_u_66, (copy) v_u_69
0626 | 			if v_u_83 and (p_u_66.ActiveApp == "OrderBareng" and p_u_66.IsOpen) then
0627 | 				v_u_69:FireServer("List")
0628 | 			end
0629 | 		end
0630 | 		v_u_1.PlayerAdded:Connect(v_u_135)
0631 | 		v_u_1.PlayerRemoving:Connect(function()
0632 | 			-- upvalues: (copy) v_u_135
0633 | 			task.defer(v_u_135)
0634 | 		end)
0635 | 		v_u_69.OnClientEvent:Connect(function(p136, p_u_137)
0636 | 			-- upvalues: (ref) v_u_71, (ref) v_u_72, (ref) v_u_74, (ref) v_u_75, (copy) p_u_66, (copy) p_u_68, (ref) v_u_6, (ref) v_u_3, (ref) v_u_1, (ref) v_u_84, (ref) v_u_14, (ref) v_u_73, (ref) v_u_83, (copy) v_u_70, (ref) v_u_79, (copy) v_u_101
0637 | 			if type(p_u_137) == "table" then
0638 | 				if p136 == "List" then
0639 | 					v_u_71 = p_u_137
0640 | 				elseif p136 == "Invite" then
0641 | 					v_u_72 = p_u_137
0642 | 					v_u_74 = nil
...
0714 | 					v_u_101()
0715 | 				end
0716 | 			else
0717 | 				return
0718 | 			end
0719 | 		end)
0720 | 		v_u_79()
0721 | 		v_u_69:FireServer("Sync")
0722 | 	else
0723 | 		warn("[Order Bareng] RemoteEvent unavailable")
0724 | 	end
0725 | end
0726 | return v9
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderStatusController
SOURCE_MODE=FULL | DecompiledLength=5723
----- BEGIN FULL SOURCE -----
0001 | local v1 = game:GetService("ReplicatedStorage")
0002 | local v_u_2 = game:GetService("RunService")
0003 | local v_u_3 = game:GetService("Workspace")
0004 | local v_u_4 = require(v1.Rojek.Shared.OrderStates)
0005 | local v_u_5 = require(script.Parent:WaitForChild("UITheme"))
0006 | local v_u_6 = require(script.Parent:WaitForChild("NavigationController"))
0007 | local v_u_7 = v_u_5.Color
0008 | local v_u_8 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
0009 | local v_u_9 = Color3.fromRGB(239, 68, 68)
0010 | local v_u_10 = {
0011 | 	["Mabuk"] = true,
0012 | 	["Ujian"] = true,
0013 | 	["Ngobrol"] = true,
0014 | 	["Nenek"] = true
0015 | }
0016 | return {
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
0047 | 				["Name"] = nil,
0048 | 				["Size"] = nil,
0049 | 				["AutomaticSize"] = nil,
0050 | 				["Font"] = nil,
0051 | 				["TextSize"] = 14,
0052 | 				["TextTruncate"] = nil,
0053 | 				["Text"] = "",
0054 | 				["ZIndex"] = 45,
0055 | 				["Name"] = p17,
0056 | 				["Size"] = UDim2.new(0, 0, 1, 0),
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
0067 | 		local v_u_23 = Instance.new("Frame")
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
0092 | 				v28 = v27
0093 | 			end
0094 | 			local v29
0095 | 			if v26 == nil or v26.DeadlineAt == nil then
0096 | 				v29 = false
0097 | 			else
0098 | 				v29 = p_u_12.JobState == v_u_4.JobState.ToDropoff
0099 | 			end
0100 | 			local v30 = not v29
0101 | 			if v30 then
0102 | 				v30 = v28 ~= nil
0103 | 			end
0104 | 			local v31 = v29 or v30
0105 | 			if v29 then
0106 | 				v_u_21.Visible = true
0107 | 				v_u_23.Visible = true
0108 | 				local v32 = v26.DeadlineAt - v_u_3:GetServerTimeNow()
0109 | 				local v33 = math.abs(v32)
0110 | 				local v34 = math.ceil(v33)
0111 | 				v_u_21.Text = string.format("%s%d:%02d", v32 < 0 and "-" or "", v34 // 60, v34 % 60)
0112 | 				local v35 = v_u_21
0113 | 				local v36
0114 | 				if v32 < 15 then
0115 | 					v36 = v_u_9
0116 | 				else
0117 | 					v36 = v_u_7.Text
0118 | 				end
0119 | 				v35.TextColor3 = v36
0120 | 				local v37 = v26.Condition or 100
0121 | 				v_u_24.Size = UDim2.new(v37 / 100, 0, 1, 0)
0122 | 				local v38 = v_u_24
0123 | 				local v39
0124 | 				if v37 < 60 then
0125 | 					v39 = v_u_9
0126 | 				else
0127 | 					v39 = v_u_7.Accent
0128 | 				end
0129 | 				v38.BackgroundColor3 = v39
0130 | 				v_u_22.Text = v26.TraitLabel or ""
0131 | 				v_u_22.Visible = v26.TraitLabel ~= nil
0132 | 			elseif v30 then
0133 | 				local v40 = v_u_3:GetServerTimeNow()
0134 | 				if v27.ActionEnds == nil then
0135 | 					if v27.Phase == "ToDropoff" and (v27.StartedAt and v28.Limit) then
0136 | 						local v41 = v28.Limit - (v40 - v27.StartedAt)
0137 | 						local v42 = math.abs(v41)
0138 | 						local v43 = math.ceil(v42)
0139 | 						v_u_21.Visible = true
0140 | 						v_u_21.Text = string.format("%s%d:%02d", v41 < 0 and "-" or "", v43 // 60, v43 % 60)
0141 | 						local v44 = v_u_21
0142 | 						local v45
0143 | 						if v41 < 15 then
0144 | 							v45 = v_u_9
0145 | 						else
0146 | 							v45 = v_u_7.Text
0147 | 						end
0148 | 						v44.TextColor3 = v45
0149 | 					else
0150 | 						v_u_21.Visible = false
0151 | 					end
0152 | 				else
0153 | 					v_u_21.Visible = true
0154 | 					local v46 = v_u_21
0155 | 					local v47 = string.format
0156 | 					local v48 = v27.ActionEnds - v40
0157 | 					v46.Text = v47("Proses %.0f dtk", (math.max(0, v48)))
0158 | 					v_u_21.TextColor3 = v_u_7.Accent
0159 | 				end
0160 | 				if v27.Phase == "ToDropoff" then
0161 | 					local v49 = v27.Condition or 100
0162 | 					v_u_23.Visible = true
0163 | 					local v50 = v_u_24
0164 | 					local v51 = UDim2.new
0165 | 					local v52 = v49 / 100
0166 | 					v50.Size = v51(math.clamp(v52, 0, 1), 0, 1, 0)
0167 | 					local v53 = v_u_24
0168 | 					local v54
0169 | 					if v49 < 60 then
0170 | 						v54 = v_u_9
0171 | 					else
0172 | 						v54 = v_u_7.Accent
0173 | 					end
0174 | 					v53.BackgroundColor3 = v54
0175 | 				else
0176 | 					v_u_23.Visible = false
0177 | 				end
0178 | 				local v55 = v_u_22
0179 | 				local v56 = string.format
0180 | 				local v57 = v28.CargoName or ""
0181 | 				local v58 = tostring(v57)
0182 | 				local v59 = v28.Kg
0183 | 				v55.Text = v56("%s, %d kg", v58, tonumber(v59) or 0)
0184 | 				v_u_22.Visible = true
0185 | 			end
0186 | 			if v31 ~= v_u_25 then
0187 | 				v_u_25 = v31
0188 | 				v_u_14.Visible = v31
0189 | 			end
0190 | 		end)
0191 | 	end
0192 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.OrderWaitController
SOURCE_MODE=FULL | DecompiledLength=7458
----- BEGIN FULL SOURCE -----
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
0018 | 		v_u_10.ZIndex = 45
0019 | 		v_u_10.Parent = p8
0020 | 		v_u_6.Glass(v_u_10, 20)
0021 | 		local v_u_11 = Instance.new("Frame")
0022 | 		v_u_11.Name = "ProgressRing"
0023 | 		v_u_11.Size = UDim2.new(0, 24, 0, 24)
0024 | 		v_u_11.Position = UDim2.new(0, 13, 0.5, 0)
0025 | 		v_u_11.AnchorPoint = Vector2.new(0, 0.5)
0026 | 		v_u_11.BackgroundTransparency = 1
0027 | 		v_u_11.ZIndex = 46
0028 | 		v_u_11.Parent = v_u_10
0029 | 		local function v_u_18(p12, p13, p14, p15) -- name: makeRing
0030 | 			-- upvalues: (ref) v_u_6
0031 | 			local v16 = Instance.new("Frame")
0032 | 			v16.Size = UDim2.new(0, 18, 0, 18)
0033 | 			v16.Position = UDim2.new(0, p13, 0, 3)
0034 | 			v16.BackgroundTransparency = 1
0035 | 			v16.ZIndex = 47
0036 | 			v16.Parent = p12
0037 | 			v_u_6.Corner(v16)
0038 | 			local v17 = Instance.new("UIStroke")
0039 | 			v17.Thickness = 3
0040 | 			v17.Color = p14
0041 | 			v17.Transparency = p15
0042 | 			v17.Parent = v16
0043 | 			return v17
0044 | 		end
0045 | 		v_u_18(v_u_11, 3, Color3.new(1, 1, 1), 0.82)
0046 | 		local function v23(p19) -- name: makeHalf
0047 | 			-- upvalues: (copy) v_u_11, (copy) v_u_18, (ref) v_u_6
0048 | 			local v20 = Instance.new("Frame")
0049 | 			v20.Size = UDim2.new(0, 12, 0, 24)
0050 | 			v20.Position = UDim2.new(0, p19 and 12 or 0, 0, 0)
0051 | 			v20.BackgroundTransparency = 1
0052 | 			v20.ClipsDescendants = true
0053 | 			v20.ZIndex = 47
0054 | 			v20.Parent = v_u_11
0055 | 			local v21 = v_u_18(v20, p19 and -9 or 3, v_u_6.Color.Accent, 0)
0056 | 			local v22 = Instance.new("UIGradient")
0057 | 			v22.Transparency = NumberSequence.new({
0058 | 				NumberSequenceKeypoint.new(0, 1),
0059 | 				NumberSequenceKeypoint.new(0.499, 1),
0060 | 				NumberSequenceKeypoint.new(0.5, 0),
0061 | 				NumberSequenceKeypoint.new(1, 0)
0062 | 			})
0063 | 			v22.Parent = v21
0064 | 			return v20, v22
0065 | 		end
0066 | 		local _, v_u_24 = v23(true)
0067 | 		local v_u_25, v_u_26 = v23(false)
0068 | 		local v_u_27 = Instance.new("Frame")
0069 | 		v_u_27.Name = "Spinner"
0070 | 		v_u_27.Size = UDim2.new(0, 18, 0, 18)
0071 | 		v_u_27.Position = UDim2.new(0, 16, 0.5, 0)
0072 | 		v_u_27.AnchorPoint = Vector2.new(0, 0.5)
0073 | 		v_u_27.BackgroundTransparency = 1
0074 | 		v_u_27.ZIndex = 46
0075 | 		v_u_27.Parent = v_u_10
0076 | 		v_u_6.Corner(v_u_27)
0077 | 		local v28 = Instance.new("UIStroke")
0078 | 		v28.Thickness = 3
0079 | 		v28.Color = v_u_6.Color.Accent
0080 | 		v28.Parent = v_u_27
0081 | 		local v_u_29 = Instance.new("UIGradient")
0082 | 		v_u_29.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.15), NumberSequenceKeypoint.new(1, 1) })
0083 | 		v_u_29.Parent = v28
0084 | 		local v_u_30 = v_u_6.Label(v_u_10, {
0085 | 			["Name"] = "WaitLabel",
0086 | 			["Size"] = nil,
0087 | 			["Position"] = nil,
0088 | 			["Font"] = nil,
0089 | 			["TextSize"] = 15,
0090 | 			["Text"] = "",
0091 | 			["ZIndex"] = 46,
0092 | 			["Size"] = UDim2.new(1, -56, 1, 0),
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
0103 | 		v_u_31.Visible = false
0104 | 		v_u_31.ZIndex = 45
0105 | 		v_u_31.Parent = p8
0106 | 		v_u_6.Glass(v_u_31, 16);
0107 | 		(v_u_31:FindFirstChildOfClass("UIStroke") or v_u_6.Outline(v_u_31, 0.4)).Color = Color3.fromRGB(245, 196, 81)
0108 | 		v_u_6.Interact(v_u_31, 1.03, 0.96)
0109 | 		v_u_6.Label(v_u_31, {
0110 | 			["Name"] = "HintLabel",
0111 | 			["Size"] = nil,
0112 | 			["Position"] = nil,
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
0123 | 			["TextXAlignment"] = Enum.TextXAlignment.Center
0124 | 		})
0125 | 		local v_u_32 = nil
0126 | 		local v_u_33 = 0
0127 | 		local v_u_34 = false
0128 | 		v_u_31.Activated:Connect(function()
0129 | 			-- upvalues: (ref) v_u_34, (ref) v_u_1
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
0144 | 					v_u_34 = false
0145 | 				end)
0146 | 			end
0147 | 		end)
0148 | 		local function v_u_41(p36) -- name: hintWanted
0149 | 			-- upvalues: (ref) v_u_4, (ref) v_u_3, (ref) v_u_32, (ref) v_u_33
0150 | 			if not (p36 and (p36.PrepFinishesAt and p36.PrepStartedAt)) then
0151 | 				return false
0152 | 			end
0153 | 			if v_u_4.LocalPlayer:GetAttribute("RadarKilat") == true then
0154 | 				return false
0155 | 			end
0156 | 			local v37 = v_u_3:GetServerTimeNow()
0157 | 			local v38 = p36.PrepFinishesAt - p36.PrepStartedAt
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
0168 | 			end
0169 | 			v_u_32 = v40
0170 | 			v_u_33 = v_u_33 + 1
0171 | 			return true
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
0183 | 				else
0184 | 					local v47 = (v46 - v44.PrepStartedAt) / (v44.PrepFinishesAt - v44.PrepStartedAt)
0185 | 					v45 = math.clamp(v47, 0, 1)
0186 | 				end
0187 | 			else
0188 | 				v45 = nil
0189 | 			end
0190 | 			local v48 = nil
0191 | 			if v45 then
0192 | 				local v49 = v45 * 360
0193 | 				v_u_25.Visible = v49 > 180
0194 | 				v_u_24.Rotation = v49 > 180 and 0 or v49 + 180
0195 | 				v_u_26.Rotation = v49 + 180
0196 | 				v48 = "Menunggu pesanan siap"
0197 | 			else
0198 | 				local v50 = p_u_9.JobState
0199 | 				local v51
0200 | 				if v44 == nil or (v50 ~= v_u_5.JobState.AtDropoff or v44.ServiceType == "Rojek") then
0201 | 					v51 = false
0202 | 				else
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
0213 | 			end
0214 | 			v_u_27.Visible = v45 == nil
0215 | 			v_u_11.Visible = v45 ~= nil
0216 | 			local v52 = v48 ~= nil
0217 | 			if v52 ~= v_u_42 then
0218 | 				v_u_42 = v52
0219 | 				if v52 then
0220 | 					v_u_10.Visible = true
0221 | 				end
0222 | 				v_u_6.Tween(v_u_10, v_u_7, {
0223 | 					["GroupTransparency"] = v52 and 0 or 1
0224 | 				}).Completed:Connect(function()
0225 | 					-- upvalues: (ref) v_u_42, (ref) v_u_10
0226 | 					if not v_u_42 then
0227 | 						v_u_10.Visible = false
0228 | 					end
0229 | 				end)
0230 | 			end
0231 | 		end)
0232 | 	end
0233 | }
----- END FULL SOURCE -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.PanelsController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=44853
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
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
0021 | 	["HudController"] = nil,
0022 | 	["OnStateReceived"] = nil,
0023 | 	["ActivePanelId"] = nil,
0024 | 	["CurrentSnapshot"] = nil,
0025 | 	["SelectedPreviewColorId"] = "Hijau",
0026 | 	["PendingConfirmMotorId"] = nil,
0027 | 	["ActionBusy"] = false,
0028 | 	["UI"] = {}
0029 | }
0030 | local function v_u_21(p_u_14, p_u_15) -- name: invokeServerAction
0031 | 	-- upvalues: (copy) v_u_13, (copy) v_u_11
0032 | 	if not v_u_13.ActionBusy then
0033 | 		v_u_13.ActionBusy = true
0034 | 		task.spawn(function()
0035 | 			-- upvalues: (ref) v_u_11, (copy) p_u_14, (copy) p_u_15, (ref) v_u_13
0036 | 			local function v16()
0037 | 				-- upvalues: (ref) v_u_11, (ref) p_u_14, (ref) p_u_15
0038 | 				return v_u_11:InvokeServer(p_u_14, p_u_15 or {})
0039 | 			end
0040 | 			local v17, v18 = pcall(v16)
0041 | 			v_u_13.ActionBusy = false
0042 | 			if v17 and type(v18) == "table" then
0043 | 				if v18.State and v_u_13.OnStateReceived then
0044 | 					v_u_13.OnStateReceived(v18.State)
0045 | 				end
...
0054 | end
0055 | function v_u_13.Report(p_u_22, p_u_23) -- name: Report
0056 | 	-- upvalues: (copy) v_u_11
0057 | 	task.spawn(function()
0058 | 		-- upvalues: (ref) v_u_11, (copy) p_u_22, (copy) p_u_23
0059 | 		local function v24()
0060 | 			-- upvalues: (ref) v_u_11, (ref) p_u_22, (ref) p_u_23
0061 | 			v_u_11:InvokeServer("Analytics", {
0062 | 				["Event"] = p_u_22,
0063 | 				["Info"] = p_u_23
0064 | 			})
0065 | 		end
0066 | 		pcall(v24)
0067 | 	end)
0068 | end
...
0072 | 	local v26 = v_u_13.HudController
0073 | 	if v25 and v26 then
0074 | 		local v27, v28, _, v29, v30 = v26.GetMapNavigation()
0075 | 		v25:SetMarkers(v27, v28, nil)
0076 | 		v25:SetRoute(v29, v30)
0077 | 		local v31, v32, v33, v34 = v26.GetServiceNavigation()
0078 | 		v25:SetServiceMarker(v31, v32, v34)
0079 | 		v25:SetServiceRoute(v33, v34 or v_u_9.Color.Dropoff)
0080 | 		local v35 = game:GetService("Players").LocalPlayer.Character
0081 | 		if v35 then
0082 | 			local v36 = v35:GetPivot().Position
0083 | 			v25:TrimRoute(v36)
0084 | 			v25:TrimServiceRoute(v36)
0085 | 		end
0086 | 	end
...
0229 | 					v_u_13.MapView.Focus()
0230 | 				end
0231 | 				v_u_37()
0232 | 			end
0233 | 			v_u_13.RefreshActivePanel()
0234 | 			if not v63 then
0235 | 				for _, v_u_77 in ipairs(v60:GetDescendants()) do
0236 | 					if not v_u_77:IsA("UIListLayout") or (v_u_77.FillDirection ~= Enum.FillDirection.Vertical or (not v_u_77.Parent:IsA("ScrollingFrame") or v_u_77:GetAttribute("Settling"))) then
0237 | 						continue
0238 | 					end
0239 | 					local v_u_78 = v_u_77.Padding
0240 | 					v_u_77:SetAttribute("Settling", true)
0241 | 					v_u_77.Padding = UDim.new(v_u_78.Scale, v_u_78.Offset + 16)
0242 | 					v_u_9.Tween(v_u_77, v_u_9.Motion.Smooth, {
0243 | 						["Padding"] = v_u_78
0244 | 					}).Completed:Once(function()
0245 | 						-- upvalues: (copy) v_u_77, (copy) v_u_78
0246 | 						v_u_77.Padding = v_u_78
0247 | 						v_u_77:SetAttribute("Settling", nil)
0248 | 					end)
0249 | 				end
0250 | 				for _, v79 in ipairs(v60:GetDescendants()) do
0251 | 					if v79.Name ~= "Fill" or (not v79:IsA("Frame") or (v79.Parent.Name ~= "Bar" or v79.Size.X.Scale <= 0)) then
0252 | 						continue
0253 | 					end
0254 | 					local v80 = v79.Size
...
0331 | 			v_u_93.Position = UDim2.new(1, 20, 0, -6)
0332 | 			v_u_93.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
0333 | 			v_u_93.Font = v_u_9.Font.Bold
0334 | 			v_u_93.TextSize = 12
0335 | 			v_u_93.TextColor3 = Color3.new(1, 1, 1)
0336 | 			v_u_93.Text = "!"
0337 | 			v_u_93.ZIndex = 86
0338 | 			v_u_93:SetAttribute("NoLang", true)
0339 | 			v_u_93.Parent = v89
0340 | 			v_u_9.Corner(v_u_93, 8)
0341 | 			local v_u_94 = "TabDot_" .. v_u_87.Id
0342 | 			local function v95() -- name: refreshDot
0343 | 				-- upvalues: (copy) v_u_93, (ref) v_u_2, (copy) v_u_94
0344 | 				v_u_93.Visible = v_u_2.LocalPlayer:GetAttribute(v_u_94) == true
0345 | 			end
0346 | 			v_u_93.Visible = v_u_2.LocalPlayer:GetAttribute(v_u_94) == true
0347 | 			v_u_2.LocalPlayer:GetAttributeChangedSignal(v_u_94):Connect(v95)
0348 | 		end
0349 | 	end
0350 | end
0351 | function v_u_13.ApplySnapshot(p96) -- name: ApplySnapshot
0352 | 	-- upvalues: (copy) v_u_13, (copy) v_u_37
0353 | 	if type(p96) == "table" then
0354 | 		v_u_13.CurrentSnapshot = p96
...
0646 | 				if not v_u_13.ActionBusy then
0647 | 					v_u_13.ActionBusy = true
0648 | 					local v_u_164 = "NavigateFacility"
0649 | 					task.spawn(function()
0650 | 						-- upvalues: (ref) v_u_11, (copy) v_u_164, (copy) v_u_163, (ref) v_u_13
0651 | 						local function v165()
0652 | 							-- upvalues: (ref) v_u_11, (ref) v_u_164, (ref) v_u_163
0653 | 							return v_u_11:InvokeServer(v_u_164, v_u_163 or {})
0654 | 						end
0655 | 						local v166, v167 = pcall(v165)
0656 | 						v_u_13.ActionBusy = false
0657 | 						if v166 and type(v167) == "table" then
0658 | 							if v167.State and v_u_13.OnStateReceived then
0659 | 								v_u_13.OnStateReceived(v167.State)
0660 | 							end
...
1057 | 				if not v_u_13.ActionBusy then
1058 | 					v_u_13.ActionBusy = true
1059 | 					local v_u_261 = "NavigateFacility"
1060 | 					task.spawn(function()
1061 | 						-- upvalues: (ref) v_u_11, (copy) v_u_261, (copy) v_u_260, (ref) v_u_13
1062 | 						local function v262()
1063 | 							-- upvalues: (ref) v_u_11, (ref) v_u_261, (ref) v_u_260
1064 | 							return v_u_11:InvokeServer(v_u_261, v_u_260 or {})
1065 | 						end
1066 | 						local v263, v264 = pcall(v262)
1067 | 						v_u_13.ActionBusy = false
1068 | 						if v263 and type(v264) == "table" then
1069 | 							if v264.State and v_u_13.OnStateReceived then
1070 | 								v_u_13.OnStateReceived(v264.State)
1071 | 							end
...
1104 | 		if not v_u_13.ActionBusy then
1105 | 			v_u_13.ActionBusy = true
1106 | 			local v_u_270 = "NavigateFacility"
1107 | 			task.spawn(function()
1108 | 				-- upvalues: (ref) v_u_11, (copy) v_u_270, (copy) v_u_269, (ref) v_u_13
1109 | 				local function v271()
1110 | 					-- upvalues: (ref) v_u_11, (ref) v_u_270, (ref) v_u_269
1111 | 					return v_u_11:InvokeServer(v_u_270, v_u_269 or {})
1112 | 				end
1113 | 				local v272, v273 = pcall(v271)
1114 | 				v_u_13.ActionBusy = false
1115 | 				if v272 and type(v273) == "table" then
1116 | 					if v273.State and v_u_13.OnStateReceived then
1117 | 						v_u_13.OnStateReceived(v273.State)
1118 | 					end
...
1229 | 			["Key"] = "LowGraphics",
1230 | 			["Label"] = "Kualitas Grafis",
1231 | 			["Default"] = false,
1232 | 			["OnText"] = "LOW",
1233 | 			["OffText"] = "HIGH"
1234 | 		},
1235 | 		{
1236 | 			["Key"] = "MotorSteerSlider",
1237 | 			["Label"] = "Setir Motor (HP)",
1238 | 			["Default"] = false,
1239 | 			["OnText"] = "SLIDER",
1240 | 			["OffText"] = "TOMBOL \226\128\185 \226\128\186"
1241 | 		}
1242 | 	}
1243 | 	local v309 = {}
...
1314 | 				if not v_u_13.ActionBusy then
1315 | 					v_u_13.ActionBusy = true
1316 | 					local v_u_326 = "UpdateSettings"
1317 | 					task.spawn(function()
1318 | 						-- upvalues: (ref) v_u_11, (copy) v_u_326, (copy) v_u_325, (ref) v_u_13
1319 | 						local function v327()
1320 | 							-- upvalues: (ref) v_u_11, (ref) v_u_326, (ref) v_u_325
1321 | 							return v_u_11:InvokeServer(v_u_326, v_u_325 or {})
1322 | 						end
1323 | 						local v328, v329 = pcall(v327)
1324 | 						v_u_13.ActionBusy = false
1325 | 						if v328 and type(v329) == "table" then
1326 | 							if v329.State and v_u_13.OnStateReceived then
1327 | 								v_u_13.OnStateReceived(v329.State)
1328 | 							end
...
1410 | 		if not v_u_13.ActionBusy then
1411 | 			v_u_13.ActionBusy = true
1412 | 			local v_u_344 = "UpdateSettings"
1413 | 			task.spawn(function()
1414 | 				-- upvalues: (ref) v_u_11, (copy) v_u_344, (copy) v_u_343, (ref) v_u_13
1415 | 				local function v345()
1416 | 					-- upvalues: (ref) v_u_11, (ref) v_u_344, (ref) v_u_343
1417 | 					return v_u_11:InvokeServer(v_u_344, v_u_343 or {})
1418 | 				end
1419 | 				local v346, v347 = pcall(v345)
1420 | 				v_u_13.ActionBusy = false
1421 | 				if v346 and type(v347) == "table" then
1422 | 					if v347.State and v_u_13.OnStateReceived then
1423 | 						v_u_13.OnStateReceived(v347.State)
1424 | 					end
----- END RELEVANT SOURCE EXCERPTS -----

[OTHER MODULES WITH ORDER/DRIVE CALL SITES]

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AdminPanel
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=172088
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0008 | local v_u_8 = v_u_6.Font
0009 | local v_u_9 = v_u_5.Text
0010 | local v_u_10 = v4.FormatRp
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
0028 | 	} or v21
0029 | end
...
0275 | 			local v87
0276 | 			if v_u_85.UserId == v_u_54 then
0277 | 				v87 = v_u_7.Accent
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
0289 | 			local v89 = Instance.new("ImageLabel")
0290 | 			v89.Size = UDim2.fromOffset(40, 40)
...
0545 | 				["TextColor3"] = v_u_7.TextMuted
0546 | 			}
0547 | 			local v143 = string.format
0548 | 			local v144 = v97.Motors or 1
0549 | 			local v145 = v97.ActiveMotor
0550 | 			local v146 = tostring(v145)
0551 | 			local v147 = v97.Damage or 0
0552 | 			local v148 = v97.Availability
0553 | 			local v149 = tostring(v148)
0554 | 			local v150 = v97.JobState
0555 | 			v142.Text = v143("%d motor (aktif %s, rusak %d/10)  \226\128\162  %s  \226\128\162  %s%s", v144, v146, v147, v149, tostring(v150), v97.Temporary and "  \226\128\162  sesi sementara (tidak disimpan)" or "")
0556 | 			v141(v136, v142)
0557 | 			local v151 = v_u_5.Block(v_u_68, "Money", 140)
0558 | 			v_u_44(v151, "Uang", 10)
0559 | 			local v_u_152 = v_u_32(v151, "Jumlah, mis. 100000", UDim2.new(0.4, -14, 0, 38), UDim2.fromOffset(14, 40), true)
0560 | 			local v161 = {
0561 | 				["Text"] = "+ Beri",
...
3446 | 	local function v_u_1078() -- name: renderCodes
3447 | 		-- upvalues: (ref) v_u_5, (copy) v_u_70, (ref) v_u_44, (ref) v_u_32, (ref) v_u_980, (ref) v_u_9, (ref) v_u_8, (ref) v_u_7, (ref) v_u_10, (copy) v_u_57, (ref) v_u_22, (ref) v_u_12, (ref) v_u_979, (ref) v_u_52, (ref) v_u_55, (copy) v_u_981, (ref) v_u_46, (ref) v_u_40
3448 | 		v_u_5.Clear(v_u_70)
3449 | 		local v986 = v_u_5.Block(v_u_70, "CreateCode", 146)
3450 | 		v_u_44(v986, "Buat kode baru (berlaku di semua server, tiap pemain 1x pakai)", 10)
3451 | 		local v_u_987 = v_u_32(v986, "Kode, mis. ROJEK2026", UDim2.new(0.3, -18, 0, 38), UDim2.fromOffset(14, 42))
3452 | 		v_u_987.Name = "CodeInput"
3453 | 		v_u_987:SetAttribute("NoLang", true)
3454 | 		local v_u_988 = v_u_32(v986, "Hadiah (Rp)", UDim2.new(0.25, -8, 0, 38), UDim2.new(0.3, 2, 0, 42), true)
3455 | 		v_u_988.Name = "RewardInput"
3456 | 		local v_u_989 = v_u_32(v986, "Hari (kosong = selamanya)", UDim2.new(0.25, -8, 0, 38), UDim2.new(0.55, 2, 0, 42), true)
3457 | 		v_u_989.Name = "DaysInput"
3458 | 		local v_u_990 = v_u_32(v986, "Kuota (kosong = \226\136\158)", UDim2.new(0.2, -16, 0, 38), UDim2.new(0.8, 2, 0, 42), true)
3459 | 		v_u_990.Name = "MaxUsesInput"
3460 | 		local v991 = v_u_980.Code
...
3475 | 			["Text"] = "",
3476 | 			["Size"] = UDim2.new(0.65, -14, 0, 38),
3477 | 			["Position"] = UDim2.fromOffset(14, 94),
3478 | 			["Font"] = v_u_8.Medium,
3479 | 			["TextColor3"] = v_u_7.TextMuted
3480 | 		})
3481 | 		v_u_995.TextWrapped = true
3482 | 		v_u_995:SetAttribute("NoLang", true)
3483 | 		local function v_u_1002() -- name: updatePreview
3484 | 			-- upvalues: (copy) v_u_988, (copy) v_u_989, (copy) v_u_990, (copy) v_u_987, (copy) v_u_995, (ref) v_u_10
3485 | 			local v996 = v_u_988.Text
3486 | 			local v997 = tonumber(v996)
3487 | 			local v998 = v_u_989.Text
3488 | 			local v999 = tonumber(v998)
3489 | 			local v1000 = v_u_990.Text
...
3609 | 						["TextSize"] = 18,
3610 | 						["Text"] = nil,
3611 | 						["Size"] = UDim2.new(0.6, -14, 0, 24),
3612 | 						["Position"] = UDim2.fromOffset(14, 8),
3613 | 						["Font"] = v_u_8.Bold,
3614 | 						["Text"] = v_u_1030.Code
3615 | 					})
3616 | 					v1032:SetAttribute("NoLang", true)
3617 | 					v1032.Text = v_u_1030.Code
3618 | 					local v1033 = v_u_981[v_u_1030.Status] or v_u_981.inactive
3619 | 					local v1034 = v_u_9(v1031, {
3620 | 						["Name"] = "Status",
3621 | 						["Size"] = nil,
3622 | 						["Position"] = nil,
3623 | 						["Font"] = nil,
...
3627 | 						["Size"] = UDim2.new(0.4, -14, 0, 24),
3628 | 						["Position"] = UDim2.new(0.6, 0, 0, 8),
3629 | 						["Font"] = v_u_8.Bold,
3630 | 						["TextColor3"] = v1033[2],
3631 | 						["Text"] = (v_u_1030.Status == "active" and "\226\156\147 VALID  \226\128\162  " or "\195\151 TIDAK VALID  \226\128\162  ") .. v1033[1]
3632 | 					})
3633 | 					v1034.TextXAlignment = Enum.TextXAlignment.Right
3634 | 					v1034:SetAttribute("NoLang", true)
3635 | 					v1034.Text = (v_u_1030.Status == "active" and "\226\156\147 VALID  \226\128\162  " or "\195\151 TIDAK VALID  \226\128\162  ") .. v1033[1]
3636 | 					local v1035
3637 | 					if v_u_1030.ExpiresAt then
3638 | 						if v1028 < v_u_1030.ExpiresAt then
3639 | 							local v1036 = "s/d "
3640 | 							local v1037 = v_u_1030.ExpiresAt
3641 | 							local v1038 = not v1037 and "" or os.date("%d/%m %H:%M", v1037)
...
3677 | 					local v1050 = string.format
3678 | 					local v1051 = v_u_10(v_u_1030.Reward)
3679 | 					local v1052 = v_u_1030.Uses
3680 | 					local v1053 = not v_u_1030.MaxUses and "" or " / " .. v_u_1030.MaxUses
3681 | 					local v1054 = v_u_1030.CreatedBy
3682 | 					v1049.Text = v1050("Hadiah %s  \226\128\162  dipakai %d%s pemain  \226\128\162  %s  \226\128\162  dibuat %s, %s", v1051, v1052, v1053, v1035, tostring(v1054), v_u_46(v_u_1030.CreatedAt))
3683 | 					local v1055 = v1048(v1031, v1049)
3684 | 					v1055:SetAttribute("NoLang", true)
3685 | 					v1055.Text = v1055.Text .. ""
3686 | 					v_u_40(v1031, v_u_1030.Active and "Nonaktifkan" or "Aktifkan", UDim2.fromOffset(130, 32), UDim2.fromOffset(14, 60), function()
3687 | 						-- upvalues: (copy) v_u_1030, (ref) v_u_57, (ref) v_u_7, (ref) v_u_22, (ref) v_u_12, (ref) v_u_979, (ref) v_u_980, (ref) v_u_52, (ref) v_u_55, (ref) v_u_70
3688 | 						local v_u_1056 = {
3689 | 							["Code"] = v_u_1030.Code,
3690 | 							["Active"] = not v_u_1030.Active
3691 | 						}
...
3846 | 		-- upvalues: (copy) v_u_49, (copy) v_u_61
3847 | 		if v_u_49.Visible then
3848 | 			task.spawn(v_u_61)
3849 | 		end
3850 | 	end)
3851 | 	local function v1085() -- name: open
3852 | 		-- upvalues: (ref) v_u_11, (copy) p_u_47
3853 | 		if v_u_11:GetAttribute("RojekAdmin") then
3854 | 			p_u_47.OpenPanel("Admin")
3855 | 		end
3856 | 	end
3857 | 	v_u_14.Open = v1085
3858 | 	local v_u_1086 = Instance.new("ScreenGui")
3859 | 	v_u_1086.Name = "AdminCheatGui"
3860 | 	v_u_1086.ResetOnSpawn = false
...
3883 | 	v_u_1089.Parent = v_u_1088
3884 | 	local v_u_1090 = false
3885 | 	local v_u_1091 = nil
3886 | 	local v_u_1092 = nil
3887 | 	local v_u_1093 = nil
3888 | 	local function v_u_1098() -- name: fitWindow
3889 | 		-- upvalues: (copy) v_u_1086, (ref) v_u_6, (copy) v_u_1089, (copy) v_u_1088, (ref) v_u_1090, (ref) v_u_1092, (ref) v_u_1093
3890 | 		local v1094 = v_u_1086:GetAttribute("TestSize") or v_u_1086.AbsoluteSize
3891 | 		if v1094.X > 0 then
3892 | 			local v1095 = v_u_6.ScreenScale(v1094)
3893 | 			local v1096 = math.max(v1095, 0.75)
3894 | 			v_u_1089.Scale = v1096
3895 | 			v_u_1088.Size = UDim2.fromScale(0.96 / v1096, 0.92 / v1096)
3896 | 			local v1097 = v_u_1090
3897 | 			v_u_1090 = v1094.X * 0.96 / v1096 < 1250
...
3900 | 			end
3901 | 			if v1097 ~= v_u_1090 and (v_u_1093 and v_u_1086.Enabled) then
3902 | 				v_u_1093()
3903 | 			end
3904 | 		end
3905 | 	end
3906 | 	v_u_1086:GetPropertyChangedSignal("AbsoluteSize"):Connect(v_u_1098)
3907 | 	v_u_1086:GetAttributeChangedSignal("TestSize"):Connect(v_u_1098)
3908 | 	v_u_9(v_u_1088, {
3909 | 		["Name"] = "Title",
3910 | 		["Size"] = nil,
3911 | 		["Position"] = nil,
3912 | 		["Font"] = nil,
3913 | 		["TextSize"] = 20,
3914 | 		["Text"] = "PEMAIN MENCURIGAKAN (CHEAT)",
...
3935 | 		["Text"] = "",
3936 | 		["Size"] = UDim2.new(1, -200, 0, 26),
3937 | 		["Position"] = UDim2.new(0, 14, 1, -6),
3938 | 		["AnchorPoint"] = Vector2.new(0, 1),
3939 | 		["Font"] = v_u_8.Medium,
3940 | 		["TextColor3"] = v_u_7.TextMuted
3941 | 	})
3942 | 	v_u_1101:SetAttribute("NoLang", true)
3943 | 	local v_u_1102 = v_u_9(v_u_1088, {
3944 | 		["Name"] = "Summary",
3945 | 		["Size"] = nil,
3946 | 		["Position"] = nil,
3947 | 		["Font"] = nil,
3948 | 		["TextSize"] = 14,
3949 | 		["TextColor3"] = nil,
3950 | 		["Text"] = "",
3951 | 		["Size"] = UDim2.new(0.45, -14, 0, 36),
3952 | 		["Position"] = UDim2.fromOffset(20, 56),
3953 | 		["Font"] = v_u_8.Medium,
3954 | 		["TextColor3"] = v_u_7.TextMuted
3955 | 	})
3956 | 	v_u_1102:SetAttribute("NoLang", true)
3957 | 	v_u_1102.TextWrapped = true
3958 | 	local v_u_1103 = nil
3959 | 	local function v_u_1110() -- name: loadCheats
3960 | 		-- upvalues: (copy) v_u_1101, (ref) v_u_7, (ref) v_u_22, (ref) v_u_1103, (copy) v_u_1100, (ref) v_u_1093
3961 | 		v_u_1101.Text = "Memuat..."
3962 | 		v_u_1101.TextColor3 = v_u_7.TextMuted
3963 | 		local v1104 = v_u_22("CheatList")
...
4238 | 		["Quiet"] = true,
4239 | 		["OnClick"] = nil,
4240 | 		["Size"] = UDim2.fromOffset(110, 34),
4241 | 		["Position"] = UDim2.new(1, -60, 0, 9),
4242 | 		["OnClick"] = function()
4243 | 			-- upvalues: (copy) v_u_1086, (ref) v_u_11, (copy) p_u_47
4244 | 			v_u_1086.Enabled = false
4245 | 			if v_u_11:GetAttribute("RojekAdmin") then
4246 | 				p_u_47.OpenPanel("Admin")
4247 | 			end
4248 | 		end
4249 | 	}
4250 | 	local v1169 = v_u_5.Button(v_u_1088, v1168)
4251 | 	v1169.TextSize = 14
4252 | 	v1169.AnchorPoint = Vector2.new(1, 0)
...
4261 | 		["Position"] = UDim2.new(1, -14, 0, 9),
4262 | 		["OnClick"] = v1167
4263 | 	}
4264 | 	local v1171 = v_u_5.Button(v_u_1088, v1170)
4265 | 	v1171.TextSize = 14
4266 | 	v1171.AnchorPoint = Vector2.new(1, 0)
4267 | 	v1171.Name = "CloseCheats"
4268 | 	v1171:SetAttribute("NoLang", true)
4269 | 	v1087.Activated:Connect(v1167)
4270 | 	local function v_u_1180(p1172) -- name: kindsText
4271 | 		-- upvalues: (ref) v_u_1111
4272 | 		local v1173 = v_u_1111 and v_u_1111.KindNames or {}
4273 | 		local v1174 = {}
4274 | 		for v1175, v1176 in pairs(p1172 or {}) do
4275 | 			local v1177 = string.format
...
4417 | 						v1220 = v_u_13
4418 | 					end
4419 | 					v1219.TextColor3 = v1220
4420 | 					local v1221 = v_u_1207.Count
4421 | 					v1219.Text = tostring(v1221) .. "\195\151"
4422 | 					local v1222 = v1217(v1218, v1219)
4423 | 					v1222.TextXAlignment = Enum.TextXAlignment.Center
4424 | 					v1222:SetAttribute("NoLang", true)
4425 | 					local v1223 = v_u_9
4426 | 					local v1224 = {
4427 | 						["Name"] = "PlayerName",
4428 | 						["Size"] = nil,
4429 | 						["Position"] = nil,
4430 | 						["Font"] = nil,
4431 | 						["TextSize"] = 17,
...
4443 | 					local v1230
4444 | 					if v_u_1207.Disabled then
4445 | 						v1230 = v_u_12
4446 | 					else
4447 | 						v1230 = v_u_7.Text
4448 | 					end
4449 | 					v1229.TextColor3 = v1230
4450 | 					v1229:SetAttribute("NoLang", true)
4451 | 					v1229.TextTruncate = Enum.TextTruncate.AtEnd
4452 | 					local v1231 = v_u_9
4453 | 					local v1232 = {
4454 | 						["Name"] = "Info",
4455 | 						["Size"] = nil,
4456 | 						["Position"] = nil,
4457 | 						["Font"] = nil,
...
4464 | 						["TextColor3"] = v_u_7.TextMuted
4465 | 					}
4466 | 					local v1233 = string.format
4467 | 					local v1234 = v_u_1207.UserId
4468 | 					local v1235 = v_u_1207.Last
4469 | 					v1232.Text = v1233("UserId %d  \226\128\162  terakhir %s  \226\128\162  %s", v1234, not v1235 and "" or os.date("%d/%m %H:%M", v1235), v_u_1180(v_u_1207.Kinds))
4470 | 					local v1236 = v1231(v1216, v1232)
4471 | 					v1236:SetAttribute("NoLang", true)
4472 | 					v1236.TextTruncate = Enum.TextTruncate.AtEnd
4473 | 					local v1237 = v_u_9
4474 | 					local v1238 = v1216
4475 | 					local v1239 = {
4476 | 						["Name"] = "Last",
4477 | 						["Size"] = nil,
4478 | 						["Position"] = nil,
...
4495 | 						local v1244 = v1205[v_u_1207.LastKind] or (v_u_1207.LastKind or "?")
4496 | 						local v1245 = tostring(v1244)
4497 | 						local v1246 = v_u_1207.LastDetail or ""
4498 | 						v1240 = v1243("Terakhir: %s  \226\128\148  %s", v1245, (tostring(v1246)))
4499 | 					end
4500 | 					v1239.Text = v1240
4501 | 					local v1247 = v1237(v1238, v1239)
4502 | 					v1247:SetAttribute("NoLang", true)
4503 | 					v1247.TextTruncate = Enum.TextTruncate.AtEnd
4504 | 					if type(v1208) == "table" then
4505 | 						local v1248 = v1208.Recent
4506 | 						if type(v1248) == "table" then
4507 | 							for v1249, v1250 in ipairs(v1208.Recent) do
4508 | 								local v1251 = v_u_9
4509 | 								local v1252 = {
...
4524 | 								local v1254 = v1250.At
4525 | 								local v1255 = not v1254 and "" or os.date("%d/%m %H:%M", v1254)
4526 | 								local v1256 = v1205[v1250.Kind] or v1250.Kind
4527 | 								local v1257 = tostring(v1256)
4528 | 								local v1258 = v1250.Detail or ""
4529 | 								v1252.Text = v1253("%s  \226\128\162  %s  \226\128\162  %s", v1255, v1257, (tostring(v1258)))
4530 | 								local v1259 = v1251(v1216, v1252)
4531 | 								v1259:SetAttribute("NoLang", true)
4532 | 								v1259.TextTruncate = Enum.TextTruncate.AtEnd
4533 | 							end
4534 | 							local v1260 = #v1208.Recent * 20 + 82 + 4
4535 | 							for v1261, v_u_1262 in ipairs(v1209) do
4536 | 								local v1263 = v1260 + (v1261 - 1) * 34
4537 | 								local v1264 = {
4538 | 									["Text"] = "Putar",
...
4570 | 								local v1270 = not v1269 and "" or os.date("%d/%m %H:%M", v1269)
4571 | 								local v1271 = v_u_1262.Seconds or 0
4572 | 								local v1272 = v_u_1262.Number or "?"
4573 | 								local v1273 = tostring(v1272)
4574 | 								local v1274 = v1205[v_u_1262.Kind] or v_u_1262.Kind
4575 | 								v1267.Text = v1268("Rekaman %s  \226\128\162  %d dtk  \226\128\162  deteksi ke-%s: %s", v1270, v1271, v1273, (tostring(v1274)))
4576 | 								local v1275 = v1266(v1216, v1267)
4577 | 								v1275:SetAttribute("NoLang", true)
4578 | 								v1275.TextTruncate = Enum.TextTruncate.AtEnd
4579 | 							end
4580 | 						end
4581 | 					end
4582 | 					local v_u_1276 = v_u_1207.UserId
4583 | 					local v1277 = v1208 and "Tutup" or "Riwayat"
4584 | 					local v1278 = UDim2.fromOffset(100, 36)
...
4678 | 							end
4679 | 						}
4680 | 						local v1293 = v_u_5.Button(v1216, v1292)
4681 | 						v1293.TextSize = 14
4682 | 						v1293.Name = "PlayRecording"
4683 | 						v1293.BackgroundColor3 = v_u_13
4684 | 						v1293.TextColor3 = Color3.new(0, 0, 0)
4685 | 						v1293:SetAttribute("NoLang", true)
4686 | 					end
4687 | 					local v_u_1294 = 0
4688 | 					local v_u_1295 = nil
4689 | 					local v1296 = v_u_40
4690 | 					local v1297 = "Wipe data"
4691 | 					local v1298 = UDim2.fromOffset(110, 36)
4692 | 					local v1299
...
5090 | 				v1389 = v_u_12
5091 | 			end
5092 | 			v1388.TextColor3 = v1389
5093 | 		end)
5094 | 	end
5095 | 	local function v1390() -- name: openCheats
5096 | 		-- upvalues: (ref) v_u_11, (copy) p_u_47, (copy) v_u_1086, (copy) v_u_1098, (ref) v_u_1093, (copy) v_u_1110
5097 | 		if v_u_11:GetAttribute("RojekAdmin") then
5098 | 			p_u_47.CloseAllPanels()
5099 | 			v_u_1086.Enabled = true
5100 | 			v_u_1098()
5101 | 			v_u_1093()
5102 | 			task.spawn(v_u_1110)
5103 | 		end
5104 | 	end
...
5125 | 		["ZIndex"] = 41,
5126 | 		["Position"] = UDim2.fromScale(0.5, 0.5),
5127 | 		["AnchorPoint"] = Vector2.new(0.5, 0.5)
5128 | 	})
5129 | 	v_u_1392.Activated:Connect(v1085)
5130 | 	local function v1393() -- name: showButton
5131 | 		-- upvalues: (copy) v_u_1392, (ref) v_u_11
5132 | 		v_u_1392.Visible = v_u_11:GetAttribute("RojekAdmin") == true
5133 | 	end
5134 | 	v_u_11:GetAttributeChangedSignal("RojekAdmin"):Connect(v1393)
5135 | 	v_u_1392.Visible = v_u_11:GetAttribute("RojekAdmin") == true
5136 | 	v_u_3.InputBegan:Connect(function(p1394, p1395)
5137 | 		-- upvalues: (copy) p_u_47, (ref) v_u_11
5138 | 		if not p1395 and p1394.KeyCode == Enum.KeyCode.F4 then
5139 | 			if p_u_47.ActivePanelId == "Admin" then
5140 | 				p_u_47.CloseAllPanels()
5141 | 				return
5142 | 			end
5143 | 			if v_u_11:GetAttribute("RojekAdmin") then
5144 | 				p_u_47.OpenPanel("Admin")
5145 | 			end
5146 | 		end
5147 | 	end)
5148 | end
5149 | return v_u_14
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.AppController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=85967
----- BEGIN RELEVANT SOURCE EXCERPTS -----
...
0007 | local v_u_7 = require(v3.Rojek.Shared.ServiceDefinitions)
0008 | local v_u_8 = require(v3.Rojek.Shared.CurrencyFormatter)
0009 | local v_u_9 = require(v3.Rojek.Shared.CustomerDialogueData)
0010 | local v_u_10 = require(script.Parent:WaitForChild("PhoneKit"))
0011 | local v_u_11 = require(script.Parent:WaitForChild("PhoneIcons"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("UITheme"))
0013 | local v_u_13 = game:GetService("TextService")
0014 | local v_u_14 = v3.Rojek.Remotes:WaitForChild("PlayerAction")
0015 | local v_u_15 = v_u_1.LocalPlayer
0016 | local v_u_377 = {
0017 | 	["Container"] = nil,
0018 | 	["PhoneController"] = nil,
0019 | 	["MapController"] = nil,
0020 | 	["NavigationController"] = nil,
0021 | 	["NotificationController"] = nil,
0022 | 	["HudController"] = nil,
0023 | 	["PanelsController"] = nil,
0024 | 	["CurrentStateVersion"] = 0,
0025 | 	["ServerTimeOffset"] = 0,
0026 | 	["Availability"] = v_u_5.Availability.Offline,
0027 | 	["JobState"] = v_u_5.JobState.None,
0028 | 	["Profile"] = nil,
0029 | 	["CurrentOrder"] = nil,
0030 | 	["ChatMessages"] = {},
0031 | 	["CancelPenaltyPreview"] = 0,
0032 | 	["ShownCompletionOrderId"] = nil,
0033 | 	["SelectedCancelReason"] = v_u_5.CancelReasons[1],
0034 | 	["UI"] = {},
0035 | 	["HEADER_H"] = 92,
0036 | 	["PAGE_TOP"] = 84,
...
0077 | 			local v24 = v_u_377.UI.QuickChatButtons
0078 | 			if v24 then
0079 | 				v24 = v_u_377.UI.QuickChatButtons[v23.Id]
0080 | 			end
0081 | 			if not v24 then
0082 | 				continue
0083 | 			end
0084 | 			local v25 = table.find(v23.States, v_u_377.JobState) ~= nil
0085 | 			v24.LayoutOrder = (v25 and 0 or 100) + table.find(v_u_9.QuickChats, v23)
0086 | 			v24.Visible = v25
0087 | 			v24.Interactable = v25
0088 | 			v24.Active = v25
0089 | 			v24.AutoButtonColor = v25
0090 | 			local v26
0091 | 			if v25 then
...
0140 | 		if v_u_377.OnPageChanged then
0141 | 			v_u_377.OnPageChanged(p30)
0142 | 		end
0143 | 	end,
0144 | 	["SelectWorkTab"] = function(p37) -- name: SelectWorkTab
0145 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5
0146 | 		v_u_377.WorkTab = p37
0147 | 		if not v_u_5.IsActiveOrder(v_u_377.JobState) then
0148 | 			v_u_377.ShowPage("Dashboard")
0149 | 		end
0150 | 	end,
0151 | 	["InvokeAction"] = function(p_u_38, p_u_39) -- name: InvokeAction
0152 | 		-- upvalues: (copy) v_u_14, (copy) v_u_377
0153 | 		task.spawn(function()
0154 | 			-- upvalues: (ref) v_u_14, (copy) p_u_38, (copy) p_u_39, (ref) v_u_377
0155 | 			local function v40()
0156 | 				-- upvalues: (ref) v_u_14, (ref) p_u_38, (ref) p_u_39
0157 | 				return v_u_14:InvokeServer(p_u_38, p_u_39)
0158 | 			end
0159 | 			local v41, v42 = pcall(v40)
0160 | 			if v41 and type(v42) == "table" then
0161 | 				if v42.State then
0162 | 					v_u_377.ApplyServerState(v42.State)
0163 | 				end
0164 | 				if v42.Message and (not v42.Success and v_u_377.NotificationController) then
...
0547 | 			["ZIndex"] = 73,
0548 | 			["Position"] = UDim2.fromScale(0.5, 0.5),
0549 | 			["AnchorPoint"] = Vector2.new(0.5, 0.5)
0550 | 		})
0551 | 		v44.RadarCoreBtn = v109
0552 | 		v109.Activated:Connect(function()
0553 | 			-- upvalues: (ref) v_u_5, (ref) v_u_377, (ref) v_u_1
0554 | 			if v_u_5.IsActiveOrder(v_u_377.JobState) then
0555 | 				return
0556 | 			elseif v_u_1.LocalPlayer:GetAttribute("RoBoxBusy") == true and v_u_377.Availability ~= v_u_5.Availability.Online then
0557 | 				return
0558 | 			elseif v_u_1.LocalPlayer:GetAttribute("ConvoyPartnerId") == nil or v_u_377.Availability == v_u_5.Availability.Online then
0559 | 				local v112 = v_u_377.Availability ~= v_u_5.Availability.Online
0560 | 				v_u_377.InvokeAction("SetOnline", {
0561 | 					["Online"] = v112
0562 | 				})
0563 | 			else
0564 | 				v_u_377.InvokeAction("SetOnline", {
0565 | 					["Online"] = true
0566 | 				})
0567 | 			end
0568 | 		end)
0569 | 		v44.RadarTitleLabel = v_u_72(v93, {
0570 | 			["Name"] = "RadarTitle",
0571 | 			["Size"] = nil,
...
0691 | 			v_u_113.BackgroundColor3 = v_u_114
0692 | 		end)
0693 | 		local v_u_121 = false
0694 | 		v_u_113.Activated:Connect(function()
0695 | 			-- upvalues: (ref) v_u_121, (ref) v_u_377
0696 | 			if not v_u_121 then
0697 | 				v_u_121 = true
0698 | 				v_u_377.InvokeAction("SpawnMotor", {})
0699 | 				v_u_121 = false
0700 | 			end
0701 | 		end)
0702 | 		v44.SpawnMotorCard = v_u_113
0703 | 		local v122 = Instance.new("Frame")
0704 | 		v122.Name = "ServicesHeader"
0705 | 		v122.Size = UDim2.new(1, 0, 0, 24)
...
0734 | 				local v125 = v_u_377.Profile and v_u_377.Profile.ActiveServices
0735 | 				if v125 then
0736 | 					v125 = v_u_377.Profile.ActiveServices[v124]
0737 | 				end
0738 | 				if v125 then
0739 | 					continue
0740 | 				end
0741 | 				v_u_377.InvokeAction("ToggleService", {
0742 | 					["ServiceType"] = nil,
0743 | 					["Enabled"] = true,
0744 | 					["ServiceType"] = v124
0745 | 				})
0746 | 			end
0747 | 		end)
0748 | 		local v126 = Instance.new("Frame")
...
0877 | 			}
0878 | 			v132.Activated:Connect(function()
0879 | 				-- upvalues: (ref) v_u_377, (copy) v_u_130
0880 | 				local v146 = {
0881 | 					["ServiceType"] = v_u_130,
0882 | 					["Enabled"] = not (not (v_u_377.Profile and v_u_377.Profile.ActiveServices) and true or v_u_377.Profile.ActiveServices[v_u_130] == true)
0883 | 				}
0884 | 				v_u_377.InvokeAction("ToggleService", v146)
0885 | 			end)
0886 | 		end
0887 | 		local v147 = Instance.new("Frame")
0888 | 		v147.Name = "OrderAktifPage"
0889 | 		v147.Size = UDim2.new(1, 0, 1, -v_u_377.PAGE_TOP)
0890 | 		v147.Position = UDim2.new(0, 0, 0, v_u_377.PAGE_TOP)
0891 | 		v147.BackgroundColor3 = v_u_4.COLORS.Background
...
1001 | 		v162.Name = "ActiveServiceLabel"
1002 | 		v162.Size = UDim2.new(0.62, 0, 1, 0)
1003 | 		v162.BackgroundTransparency = 1
1004 | 		v162.Font = Enum.Font.GothamBlack
1005 | 		v162.TextColor3 = v_u_4.COLORS.TextDark
1006 | 		v162.TextSize = 14
1007 | 		v162.TextXAlignment = Enum.TextXAlignment.Left
1008 | 		v162.Text = "ROJEK \226\128\162 Menuju Pickup"
1009 | 		v162.ZIndex = 70
1010 | 		v162.Parent = v161
1011 | 		v44.ActiveServiceLabel = v162
1012 | 		local v163 = Instance.new("TextLabel")
1013 | 		v163.Name = "ActivePriceBadge"
1014 | 		v163.Size = UDim2.new(0.36, 0, 0, 24)
1015 | 		v163.Position = UDim2.new(0.64, 0, 0, 1)
...
1038 | 		local v168 = Instance.new("UIStroke")
1039 | 		v168.Color = v167
1040 | 		v168.Thickness = 1
1041 | 		v168.Parent = v165
1042 | 		local v169 = Instance.new("Frame")
1043 | 		v169.Size = UDim2.new(0, 10, 0, 10)
1044 | 		v169.Position = UDim2.new(0, 10, 0, 14)
1045 | 		v169.BackgroundColor3 = v_u_4.COLORS.PickupBlue
1046 | 		v169.ZIndex = 71
1047 | 		v169.Parent = v165
1048 | 		local v170 = Instance.new("UICorner")
1049 | 		v170.CornerRadius = UDim.new(0, 5)
1050 | 		v170.Parent = v169
1051 | 		local v171 = Instance.new("TextLabel")
1052 | 		v171.Name = "PickupTitle"
1053 | 		v171.Size = UDim2.new(1, -30, 0, 14)
1054 | 		v171.Position = UDim2.new(0, 26, 0, 4)
1055 | 		v171.BackgroundTransparency = 1
1056 | 		v171.Font = Enum.Font.GothamBold
1057 | 		v171.TextColor3 = v_u_4.COLORS.PickupBlue
1058 | 		v171.TextSize = 10
1059 | 		v171.TextXAlignment = Enum.TextXAlignment.Left
1060 | 		v171.Text = "PICKUP"
1061 | 		v171.ZIndex = 71
1062 | 		v171.Parent = v165
1063 | 		v44.ActivePickupTitle = v171
1064 | 		local v172 = Instance.new("TextLabel")
1065 | 		v172.Name = "PickupAddress"
1066 | 		v172.Size = UDim2.new(1, -30, 0, 18)
1067 | 		v172.Position = UDim2.new(0, 26, 0, 17)
1068 | 		v172.BackgroundTransparency = 1
1069 | 		v172.Font = Enum.Font.GothamBold
1070 | 		v172.TextColor3 = v_u_4.COLORS.TextDark
1071 | 		v172.TextSize = 12
1072 | 		v172.TextXAlignment = Enum.TextXAlignment.Left
1073 | 		v172.TextTruncate = Enum.TextTruncate.AtEnd
1074 | 		v172.Text = "-"
1075 | 		v172.ZIndex = 71
1076 | 		v172.Parent = v165
1077 | 		v44.ActivePickupAddress = v172
1078 | 		local v173 = Instance.new("Frame")
1079 | 		v173.Size = UDim2.new(0, 10, 0, 10)
1080 | 		v173.Position = UDim2.new(0, 10, 0, 50)
1081 | 		v173.BackgroundColor3 = v_u_4.COLORS.DropoffOrange
1082 | 		v173.ZIndex = 71
1083 | 		v173.Parent = v165
1084 | 		local v174 = Instance.new("UICorner")
1085 | 		v174.CornerRadius = UDim.new(0, 5)
1086 | 		v174.Parent = v173
1087 | 		local v175 = Instance.new("TextLabel")
1088 | 		v175.Name = "DropoffTitle"
1089 | 		v175.Size = UDim2.new(1, -30, 0, 14)
1090 | 		v175.Position = UDim2.new(0, 26, 0, 40)
1091 | 		v175.BackgroundTransparency = 1
1092 | 		v175.Font = Enum.Font.GothamBold
1093 | 		v175.TextColor3 = v_u_4.COLORS.DropoffOrange
1094 | 		v175.TextSize = 10
1095 | 		v175.TextXAlignment = Enum.TextXAlignment.Left
1096 | 		v175.Text = "TUJUAN"
1097 | 		v175.ZIndex = 71
1098 | 		v175.Parent = v165
1099 | 		v44.ActiveDropoffTitle = v175
1100 | 		local v176 = Instance.new("TextLabel")
1101 | 		v176.Name = "DropoffAddress"
1102 | 		v176.Size = UDim2.new(1, -30, 0, 18)
1103 | 		v176.Position = UDim2.new(0, 26, 0, 53)
1104 | 		v176.BackgroundTransparency = 1
1105 | 		v176.Font = Enum.Font.GothamBold
1106 | 		v176.TextColor3 = v_u_4.COLORS.TextDark
1107 | 		v176.TextSize = 12
1108 | 		v176.TextXAlignment = Enum.TextXAlignment.Left
1109 | 		v176.TextTruncate = Enum.TextTruncate.AtEnd
1110 | 		v176.Text = "-"
1111 | 		v176.ZIndex = 71
1112 | 		v176.Parent = v165
1113 | 		v44.ActiveDropoffAddress = v176
1114 | 		local v177 = Instance.new("Frame")
1115 | 		v177.Name = "ItemsBox"
1116 | 		v177.Size = UDim2.new(1, -4, 0, 82)
1117 | 		v177.Position = UDim2.new(0, 2, 0, 114)
1118 | 		v177.BackgroundColor3 = v_u_4.COLORS.CardWhite
1119 | 		v177.ZIndex = 70
1120 | 		v177.Parent = v160
...
1149 | 		v182.BackgroundTransparency = 1
1150 | 		v182.ZIndex = 71
1151 | 		v182.Parent = v157
1152 | 		local v_u_183 = Instance.new("TextButton")
1153 | 		v_u_183.Name = "PrimaryActionBtn"
1154 | 		v_u_183.Size = UDim2.new(1, 0, 0, 42)
1155 | 		v_u_183.Position = UDim2.new(0, 0, 0, 0)
1156 | 		v_u_183.BackgroundColor3 = v_u_4.COLORS.PickupBlue
1157 | 		v_u_183.Font = Enum.Font.GothamBlack
1158 | 		v_u_183.TextColor3 = Color3.fromRGB(255, 255, 255)
1159 | 		v_u_183.TextSize = 13
1160 | 		v_u_183.Text = "SAYA SUDAH SAMPAI"
1161 | 		v_u_183.ZIndex = 72
1162 | 		v_u_183.Parent = v182
1163 | 		local v184 = Instance.new("UICorner")
1164 | 		v184.CornerRadius = UDim.new(0, 16)
1165 | 		v184.Parent = v_u_183
1166 | 		v44.PrimaryActionBtn = v_u_183
1167 | 		v_u_183.Activated:Connect(function()
1168 | 			-- upvalues: (ref) v_u_377, (copy) v_u_183
1169 | 			local v185 = v_u_377.CurrentOrder
1170 | 			if v185 and v_u_183.Interactable then
1171 | 				v_u_377.InvokeAction("DeliveryHandover", {
1172 | 					["OrderId"] = v185.OrderId
1173 | 				})
1174 | 			end
1175 | 		end)
1176 | 		local v186 = Instance.new("TextButton")
1177 | 		v186.Name = "CancelOrderBtn"
1178 | 		v186.Size = UDim2.new(1, 0, 0, 26)
...
1310 | 		v44.IncServiceTag = v203
1311 | 		local v205 = Instance.new("TextLabel")
1312 | 		v205.Name = "CountdownLabel"
1313 | 		v205.Size = UDim2.new(0, 70, 0, 24)
1314 | 		v205.Position = UDim2.new(0, 110, 0, 28)
1315 | 		v205.BackgroundTransparency = 1
1316 | 		v205.Font = Enum.Font.GothamBlack
1317 | 		v205.TextColor3 = v_u_4.COLORS.DropoffOrange
1318 | 		v205.TextSize = 12
1319 | 		v205.TextXAlignment = Enum.TextXAlignment.Left
1320 | 		v205.Text = "15 dtk"
1321 | 		v205.ZIndex = 82
1322 | 		v205.Parent = v197
1323 | 		v44.IncCountdownLabel = v205
1324 | 		local v206 = Instance.new("TextLabel")
...
1353 | 		v208.Size = UDim2.new(1, -28, 0, 20)
1354 | 		v208.Position = UDim2.new(0, 14, 0, 80)
1355 | 		v208.BackgroundTransparency = 1
1356 | 		v208.Font = Enum.Font.GothamBold
1357 | 		v208.TextColor3 = v_u_4.COLORS.TextMuted
1358 | 		v208.TextSize = 11
1359 | 		v208.TextXAlignment = Enum.TextXAlignment.Left
1360 | 		v208.Text = "Ke Pickup: 0.3 km  \226\128\162  Jarak Antar: 1.2 km"
1361 | 		v208.ZIndex = 82
1362 | 		v208.Parent = v197
1363 | 		v44.IncDistancesLabel = v208
1364 | 		local v209 = Instance.new("Frame")
1365 | 		v209.Size = UDim2.new(1, -28, 0, 118)
1366 | 		v209.Position = UDim2.new(0, 14, 0, 104)
1367 | 		v209.BackgroundColor3 = v_u_4.COLORS.Background
...
1380 | 		v213.Position = UDim2.new(0, 10, 0, 6)
1381 | 		v213.BackgroundTransparency = 1
1382 | 		v213.Font = Enum.Font.GothamBold
1383 | 		v213.TextColor3 = v_u_4.COLORS.TextDark
1384 | 		v213.TextSize = 12
1385 | 		v213.TextXAlignment = Enum.TextXAlignment.Left
1386 | 		v213.TextWrapped = true
1387 | 		v213.Text = "PICKUP:\n-"
1388 | 		v213.ZIndex = 83
1389 | 		v213.Parent = v209
1390 | 		v44.IncPickupLabel = v213
1391 | 		local v214 = Instance.new("TextLabel")
1392 | 		v214.Size = UDim2.new(1, -20, 0, 48)
1393 | 		v214.Position = UDim2.new(0, 10, 0, 62)
1394 | 		v214.BackgroundTransparency = 1
1395 | 		v214.Font = Enum.Font.GothamBold
1396 | 		v214.TextColor3 = v_u_4.COLORS.TextDark
1397 | 		v214.TextSize = 12
1398 | 		v214.TextXAlignment = Enum.TextXAlignment.Left
1399 | 		v214.TextWrapped = true
1400 | 		v214.Text = "TUJUAN:\n-"
1401 | 		v214.ZIndex = 83
1402 | 		v214.Parent = v209
1403 | 		v44.IncDropoffLabel = v214
1404 | 		local v215 = Instance.new("TextLabel")
1405 | 		v215.Name = "ItemsSummary"
1406 | 		v215.Size = UDim2.new(1, -28, 0, 64)
1407 | 		v215.Position = UDim2.new(0, 14, 0, 230)
1408 | 		v215.BackgroundTransparency = 1
1409 | 		v215.Font = Enum.Font.GothamMedium
1410 | 		v215.TextColor3 = v_u_4.COLORS.TextMuted
...
1413 | 		v215.TextYAlignment = Enum.TextYAlignment.Top
1414 | 		v215.TextWrapped = true
1415 | 		v215.Text = ""
1416 | 		v215.ZIndex = 82
1417 | 		v215.Parent = v197
1418 | 		v44.IncItemsLabel = v215
1419 | 		local v216 = Instance.new("TextButton")
1420 | 		v216.Name = "AcceptOfferBtn"
1421 | 		v216.Size = UDim2.new(0.57, -19, 0, 46)
1422 | 		v216.Position = UDim2.new(0, 14, 1, -60)
1423 | 		v216.BackgroundColor3 = v_u_4.COLORS.PrimaryGreen
1424 | 		v216.Font = Enum.Font.GothamBlack
1425 | 		v216.TextColor3 = Color3.fromRGB(255, 255, 255)
1426 | 		v216.TextSize = 15
1427 | 		v216.Text = "TERIMA"
1428 | 		v216.ZIndex = 83
1429 | 		v216.Parent = v197
1430 | 		local v217 = Instance.new("UICorner")
1431 | 		v217.CornerRadius = UDim.new(0, 16)
1432 | 		v217.Parent = v216
1433 | 		local v218 = v216:Clone()
1434 | 		v218.Name = "DeclineOfferBtn"
1435 | 		v218.Size = UDim2.new(0.43, -17, 0, 46)
1436 | 		v218.Position = UDim2.new(0.57, 3, 1, -60)
1437 | 		v218.BackgroundColor3 = Color3.fromRGB(229, 234, 240)
1438 | 		v218.TextColor3 = Color3.fromRGB(35, 46, 62)
1439 | 		v218.Text = "TOLAK"
1440 | 		v218.Parent = v197
1441 | 		v218.Activated:Connect(function()
1442 | 			-- upvalues: (ref) v_u_377
1443 | 			if v_u_377.CurrentOrder then
1444 | 				v_u_377.InvokeAction("DeclineOffer", {
1445 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId
1446 | 				})
1447 | 			end
1448 | 		end)
1449 | 		v216.Activated:Connect(function()
1450 | 			-- upvalues: (ref) v_u_377
1451 | 			if v_u_377.CurrentOrder then
1452 | 				v_u_377.InvokeAction("AcceptOffer", {
1453 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId
1454 | 				})
1455 | 			end
1456 | 		end)
1457 | 		local v219 = Instance.new("Frame")
1458 | 		v219.Name = "ChatPelangganModal"
1459 | 		v219.Size = UDim2.new(1, 0, 1, 0)
1460 | 		v219.BackgroundColor3 = v_u_4.COLORS.CardWhite
...
1558 | 			local v233 = Instance.new("UIStroke")
1559 | 			v233.Color = v232
1560 | 			v233.Thickness = 1
1561 | 			v233.Parent = v_u_230
1562 | 			v44.QuickChatButtons[v_u_229.Id] = v_u_230
1563 | 			v_u_230.Activated:Connect(function()
1564 | 				-- upvalues: (ref) v_u_377, (copy) v_u_230, (copy) v_u_229
1565 | 				if v_u_377.CurrentOrder and v_u_230.Active then
1566 | 					v_u_377.InvokeAction("SendChat", {
1567 | 						["OrderId"] = v_u_377.CurrentOrder.OrderId,
1568 | 						["QuickChatId"] = v_u_229.Id
1569 | 					})
1570 | 				end
1571 | 			end)
1572 | 		end
1573 | 		local v234 = Instance.new("Frame")
1574 | 		v234.Name = "KonfirmasiPembatalanModal"
...
1622 | 		v242.Position = UDim2.new(0, 8, 0, 4)
1623 | 		v242.BackgroundTransparency = 1
1624 | 		v242.Font = Enum.Font.GothamBold
1625 | 		v242.TextColor3 = v_u_4.COLORS.CancelRed
1626 | 		v242.TextSize = 11
1627 | 		v242.TextWrapped = true
1628 | 		v242.TextXAlignment = Enum.TextXAlignment.Left
1629 | 		v242.Text = "Belum pickup: Pembatalan gratis (Potongan Rp0)."
1630 | 		v242.ZIndex = 88
1631 | 		v242.Parent = v238
1632 | 		v44.CancelPenaltyText = v242
1633 | 		v44.CancelReasonButtons = {}
1634 | 		for v243, v_u_244 in ipairs(v_u_5.CancelReasons) do
1635 | 			local v245 = Instance.new("TextButton")
1636 | 			v245.Name = "Reason_" .. tostring(v243)
...
1693 | 		v252.Parent = v251
1694 | 		v249.Activated:Connect(function()
1695 | 			-- upvalues: (ref) v_u_377
1696 | 			v_u_377.OpenModal(nil)
1697 | 		end)
1698 | 		v251.Activated:Connect(function()
1699 | 			-- upvalues: (ref) v_u_377
1700 | 			if v_u_377.CurrentOrder then
1701 | 				v_u_377.InvokeAction("CancelOrder", {
1702 | 					["OrderId"] = v_u_377.CurrentOrder.OrderId,
1703 | 					["Reason"] = v_u_377.SelectedCancelReason
1704 | 				})
1705 | 			end
1706 | 			v_u_377.OpenModal(nil)
1707 | 		end)
1708 | 		local v253 = Instance.new("Frame")
1709 | 		v253.Name = "HasilOrderModal"
...
1818 | 			v_u_377.OpenModal(nil)
1819 | 			v_u_377.ShowPage("Dashboard")
1820 | 		end)
1821 | 	end,
1822 | 	["UpdateCancelModalUI"] = function() -- name: UpdateCancelModalUI
1823 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_4, (copy) v_u_8
1824 | 		local v268 = v_u_377.UI
1825 | 		if v_u_5.IsPickedUp(v_u_377.JobState) then
1826 | 			local v269 = v_u_377.CancelPenaltyPreview or 0
1827 | 			v268.CancelPenaltyBox.BackgroundColor3 = v_u_4.COLORS.LightRed
1828 | 			v268.CancelPenaltyText.TextColor3 = v_u_4.COLORS.CancelRed
1829 | 			v268.CancelPenaltyText.Text = string.format("PERINGATAN: Sudah pickup! Membatalkan order sekarang memotong saldo sebesar %s.", v_u_8.FormatRp(v269))
1830 | 		else
1831 | 			v268.CancelPenaltyBox.BackgroundColor3 = v_u_4.COLORS.SoftGreen
1832 | 			v268.CancelPenaltyText.TextColor3 = v_u_4.COLORS.DarkGreen
1833 | 			v268.CancelPenaltyText.Text = "Belum pickup: Pembatalan order ini gratis (Potongan Rp0)."
1834 | 		end
1835 | 		for _, v270 in ipairs(v268.CancelReasonButtons or {}) do
1836 | 			local v271 = v270.Reason == v_u_377.SelectedCancelReason
1837 | 			local v272 = v270.Button
1838 | 			local v273
1839 | 			if v271 then
1840 | 				v273 = v_u_4.COLORS.CancelRed
...
2037 | 					v325.BackgroundTransparency = 1
2038 | 					v325.Font = Enum.Font.GothamMedium
2039 | 					v325.TextColor3 = v_u_4.COLORS.TextDark
2040 | 					v325.TextSize = 11
2041 | 					v325.TextXAlignment = Enum.TextXAlignment.Left
2042 | 					v325.TextWrapped = true
2043 | 					local v326 = string.format
2044 | 					local v327 = v310.PickupDisplayName or "-"
2045 | 					local v328 = tostring(v327)
2046 | 					local v329 = v310.DropoffDisplayName or "-"
2047 | 					local v330 = tostring(v329)
2048 | 					local v331 = v310.CustomerName or "-"
2049 | 					v325.Text = v326("%s \226\134\146 %s (%s)", v328, v330, (tostring(v331)))
2050 | 					v325.ZIndex = 69
2051 | 					v325.Parent = v311
2052 | 				end
2053 | 			end
2054 | 		else
2055 | 			return
2056 | 		end
2057 | 	end,
2058 | 	["RefreshActionButtonRealtime"] = function() -- name: RefreshActionButtonRealtime
2059 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_15, (copy) v_u_4
2060 | 		local v332 = v_u_377.UI
2061 | 		local v333 = v_u_377.CurrentOrder
2062 | 		local v334 = v_u_377.JobState
2063 | 		if v333 and (v_u_5.IsActiveOrder(v334) and v332.PrimaryActionBtn) then
2064 | 			local v335 = v_u_15
2065 | 			if v335 then
2066 | 				v335 = v_u_15.Character
2067 | 			end
2068 | 			local v336
2069 | 			if v335 then
...
2089 | 				v338 = v337.Position
2090 | 			else
2091 | 				v338 = not v336 and Vector3.new(0, 0, 0) or v336.Position
2092 | 			end
2093 | 			local v339 = v_u_5.IsPickedUp(v334)
2094 | 			local v340
2095 | 			if v339 then
2096 | 				v340 = v333.HandoverPosition or v333.DropoffPosition
2097 | 			else
2098 | 				v340 = v333.PickupPosition
2099 | 			end
2100 | 			local v341 = v338.X
2101 | 			local v342 = v338.Z
2102 | 			local v343 = Vector3.new(v341, 0, v342)
2103 | 			local v344 = v340.X
2104 | 			local v345 = v340.Z
2105 | 			local v346 = (v343 - Vector3.new(v344, 0, v345)).Magnitude
...
2111 | 					v339 = not v333.DeliveryBusy
2112 | 				else
2113 | 					v339 = v347
2114 | 				end
2115 | 			end
2116 | 			v332.PrimaryActionBtn.Interactable = v339
2117 | 			v332.PrimaryActionBtn.AutoButtonColor = v339
2118 | 			if v334 == v_u_5.JobState.ToPickup then
2119 | 				local v348 = v332.PrimaryActionBtn
2120 | 				local v349
2121 | 				if v347 then
2122 | 					v349 = v_u_4.COLORS.PickupBlue
2123 | 				else
2124 | 					v349 = Color3.fromRGB(100, 116, 139)
2125 | 				end
2126 | 				v348.BackgroundColor3 = v349
2127 | 				local v350 = v332.PrimaryActionBtn
2128 | 				local v351
2129 | 				if v347 then
2130 | 					v351 = v333.ServiceType == "Rojek" and "BERHENTI DI DEPAN PENUMPANG" or "BERHENTI DI LOKASI PICKUP"
2131 | 				else
2132 | 					v351 = string.format("MENUJU PICKUP (%.0f m)", v346)
2133 | 				end
2134 | 				v350.Text = v351
2135 | 				return
2136 | 			elseif v334 == v_u_5.JobState.PickupProcessing then
2137 | 				local v352
2138 | 				if v333.PrepFinishesAt then
2139 | 					local v353 = v333.PrepFinishesAt - workspace:GetServerTimeNow()
2140 | 					local v354 = math.ceil(v353)
2141 | 					v352 = math.max(0, v354)
2142 | 				else
2143 | 					v352 = 0
2144 | 				end
2145 | 				v332.PrimaryActionBtn.BackgroundColor3 = Color3.fromRGB(217, 119, 6)
2146 | 				v332.PrimaryActionBtn.Text = string.format("MENYIAPKAN PESANAN... (%ds)", v352)
2147 | 				return
2148 | 			elseif v334 == v_u_5.JobState.AtPickup then
2149 | 				v332.PrimaryActionBtn.BackgroundColor3 = v_u_4.COLORS.DropoffOrange
2150 | 				if v333.ServiceType == "Rojek" then
2151 | 					if v333.ServiceType == "Rojek" then
2152 | 						v332.PrimaryActionBtn.Text = "PENUMPANG SEDANG NAIK..."
2153 | 						return
2154 | 					elseif v333.ServiceType == "Rofood" then
2155 | 						v332.PrimaryActionBtn.Text = "AMBIL MAKANAN"
2156 | 						return
...
2173 | 						v357 = false
2174 | 					else
2175 | 						v357 = v356.SeatPart ~= nil
2176 | 					end
2177 | 					v355.Text = v357 and "TURUN DARI MOTOR DULU" or "JALAN KE TITIK HIJAU"
2178 | 					return
2179 | 				end
2180 | 			elseif v334 == v_u_5.JobState.ToDropoff then
2181 | 				local v358 = v332.PrimaryActionBtn
2182 | 				local v359
2183 | 				if v347 then
2184 | 					v359 = v_u_4.COLORS.PrimaryGreen
2185 | 				else
2186 | 					v359 = Color3.fromRGB(100, 116, 139)
2187 | 				end
2188 | 				v358.BackgroundColor3 = v359
2189 | 				v332.PrimaryActionBtn.Text = v339 and "SERAHKAN PESANAN" or (v347 and "BERHENTI DI DEPAN TUJUAN" or string.format("MENUJU TUJUAN (%.0f m)", v346))
2190 | 			elseif v334 == v_u_5.JobState.AtDropoff then
2191 | 				v332.PrimaryActionBtn.BackgroundColor3 = v_u_4.COLORS.PrimaryGreen
2192 | 				if v333.ServiceType ~= "Rojek" and v333.DeliveryBusy then
2193 | 					v332.PrimaryActionBtn.BackgroundColor3 = Color3.fromRGB(100, 116, 139)
2194 | 					v332.PrimaryActionBtn.Text = "MENUNGGU PELANGGAN KELUAR..."
2195 | 					return
2196 | 				end
2197 | 				if v333.ServiceType == "Rojek" then
...
2212 | 			return
2213 | 		end
2214 | 	end,
2215 | 	["RefreshRadar"] = function() -- name: RefreshRadar
2216 | 		-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_1, (copy) v_u_10, (copy) v_u_4
2217 | 		local v360 = v_u_377.UI
2218 | 		if v360.RadarCoreBtn and v360.RadarStatusLabel then
2219 | 			local v361 = v_u_377.Availability == v_u_5.Availability.Online
2220 | 			local v362 = v_u_5.IsActiveOrder(v_u_377.JobState)
2221 | 			local v363
2222 | 			if v_u_1.LocalPlayer:GetAttribute("RoBoxBusy") == true then
2223 | 				v363 = not v361
2224 | 				if v363 then
2225 | 					v363 = not v362
2226 | 				end
2227 | 			else
2228 | 				v363 = false
2229 | 			end
2230 | 			local v364
2231 | 			if v_u_1.LocalPlayer:GetAttribute("ConvoyPartnerId") == nil then
2232 | 				v364 = false
2233 | 			else
2234 | 				v364 = not v361
2235 | 				if v364 then
2236 | 					v364 = not v362
2237 | 				end
2238 | 			end
2239 | 			local v365 = v363 or v364
2240 | 			local v366 = v_u_10.Light
2241 | 			local v367, v368
2242 | 			if v_u_377.JobState == v_u_5.JobState.OfferPending then
2243 | 				v367 = "Ada Order Masuk!"
2244 | 				v368 = "Cek penawaran dan terima sebelum habis waktu"
2245 | 			elseif v362 then
2246 | 				v367 = "Sedang Antar Order"
2247 | 				v368 = "Selesaikan order yang sedang jalan"
2248 | 			elseif v361 then
2249 | 				v367 = "Sedang Narik"
...
2296 | 					end
2297 | 					v375.Color = v376
2298 | 				end
2299 | 			end
2300 | 		end
2301 | 	end
2302 | }
2303 | v_u_1.LocalPlayer:GetAttributeChangedSignal("RoBoxBusy"):Connect(function()
2304 | 	-- upvalues: (copy) v_u_377
2305 | 	v_u_377.RefreshRadar()
2306 | end)
2307 | v_u_1.LocalPlayer:GetAttributeChangedSignal("ConvoyPartnerId"):Connect(function()
2308 | 	-- upvalues: (copy) v_u_377
2309 | 	v_u_377.RefreshRadar()
2310 | end)
2311 | function v_u_377.ApplyServerState(p378) -- name: ApplyServerState
2312 | 	-- upvalues: (copy) v_u_377, (copy) v_u_5, (copy) v_u_8, (copy) v_u_10, (copy) v_u_4
2313 | 	if type(p378) == "table" then
2314 | 		if p378.Version and p378.Version < v_u_377.CurrentStateVersion then
2315 | 			return
2316 | 		else
2317 | 			local v379 = v_u_377.JobState
2318 | 			local v380 = v_u_377.CurrentOrder
2319 | 			if v380 then
2320 | 				v380 = v_u_377.CurrentOrder.OrderId
2321 | 			end
2322 | 			local v381 = v_u_377.Profile
2323 | 			local v382
2324 | 			if v381 then
2325 | 				v382 = v381.Balance
2326 | 			else
2327 | 				v382 = v381
2328 | 			end
2329 | 			if v381 then
2330 | 				v381 = v381.Level
2331 | 			end
2332 | 			v_u_377.CurrentStateVersion = p378.Version or v_u_377.CurrentStateVersion
2333 | 			v_u_377.Availability = p378.Availability or v_u_5.Availability.Offline
2334 | 			v_u_377.JobState = p378.JobState or v_u_5.JobState.None
2335 | 			v_u_377.Profile = p378.Profile or v_u_377.Profile
2336 | 			v_u_377.CurrentOrder = p378.CurrentOrder
2337 | 			v_u_377.ChatMessages = p378.ChatMessages or {}
2338 | 			v_u_377.RefreshQuickChats()
2339 | 			if v_u_377.OnStateChanged and v_u_377.Profile then
2340 | 				v_u_377.OnStateChanged({
2341 | 					["JobState"] = v379,
2342 | 					["Balance"] = v382,
2343 | 					["Level"] = v381
2344 | 				}, {
2345 | 					["JobState"] = v_u_377.JobState,
2346 | 					["Balance"] = v_u_377.Profile.Balance,
2347 | 					["Level"] = v_u_377.Profile.Level
2348 | 				})
2349 | 			end
2350 | 			if v_u_377.OnOrderState then
2351 | 				local v383 = v_u_377.OnOrderState
2352 | 				local v384
2353 | 				if v_u_5.IsActiveOrder(v_u_377.JobState) and v_u_377.CurrentOrder then
2354 | 					v384 = v_u_377.CurrentOrder.OrderId
2355 | 				else
2356 | 					v384 = nil
2357 | 				end
2358 | 				v383(v384)
2359 | 			end
2360 | 			v_u_377.CancelPenaltyPreview = p378.CancelPenaltyPreview or 0
2361 | 			local v385 = v_u_377.UI
...
2436 | 						v406 = v394.Green
2437 | 					else
2438 | 						v406 = v394.Muted
2439 | 					end
2440 | 					v405.ImageColor3 = v406
2441 | 				end
2442 | 			end
2443 | 			local _ = v_u_377.Availability == v_u_5.Availability.Online
2444 | 			local v407 = v_u_5.IsActiveOrder(v_u_377.JobState)
2445 | 			v_u_377.RefreshRadar()
2446 | 			if v_u_377.PhoneController then
2447 | 				v_u_377.PhoneController.SetBadgeVisible(v_u_377.JobState == v_u_5.JobState.OfferPending and true or v407)
2448 | 				v_u_377.PhoneController.SetAttention(v_u_377.JobState == v_u_5.JobState.OfferPending)
2449 | 			end
2450 | 			if v_u_377.JobState == v_u_5.JobState.OfferPending and v_u_377.CurrentOrder then
2451 | 				local v408 = v_u_377.CurrentOrder
2452 | 				v385.IncServiceTag.Text = string.upper(v408.ServiceType)
2453 | 				v385.IncPriceLabel.Text = v_u_8.FormatRp(v408.LockedFare)
2454 | 				local v409 = v385.IncCustomerLabel
2455 | 				local v410 = v408.CustomerName
2456 | 				v409.Text = "Pelanggan: " .. tostring(v410) .. (not v408.TraitLabel and "" or "  \226\128\162  " .. v408.TraitLabel) .. (v408.IsPremium and "  \226\128\162  Premium" or "") .. (not v408.RaceRival and "" or "  \226\128\162  BALAPAN vs " .. v408.RaceRival) .. ((v408.DeliveredBefore or 0) <= 0 and "" or "  \226\128\162  " .. v408.DeliveredBefore .. "x antar")
2457 | 				local v411 = v385.IncDistancesLabel
2458 | 				local v412 = string.format
2459 | 				local v413 = v408.DriverToPickupKm
2460 | 				local v414 = tonumber(v413) or 0.1
2461 | 				local v415 = v408.DeliveryDistanceKm
2462 | 				v411.Text = v412("Jarak ke Pickup: %.1f km  \226\128\162  Jarak Antar: %.1f km", v414, tonumber(v415) or 0.1)
2463 | 				local v416 = v385.IncPickupLabel
2464 | 				local v417 = v408.PickupDisplayName
2465 | 				v416.Text = "PICKUP: " .. tostring(v417)
2466 | 				local v418 = v385.IncDropoffLabel
2467 | 				local v419 = v408.DropoffDisplayName
2468 | 				v418.Text = "TUJUAN: " .. tostring(v419)
2469 | 				if v408.Items and #v408.Items > 0 then
2470 | 					local v420 = {}
2471 | 					for _, v421 in ipairs(v408.Items) do
2472 | 						local v422 = v421.Formatted
2473 | 						local v423 = "\226\128\162 " .. tostring(v422)
2474 | 						table.insert(v420, v423)
...
2476 | 					v385.IncItemsLabel.Text = "Rincian Barang:\n" .. table.concat(v420, "\n")
2477 | 				else
2478 | 					v385.IncItemsLabel.Text = "Layanan antar jemput penumpang."
2479 | 				end
2480 | 				v_u_377.ShowPage("Dashboard")
2481 | 				v_u_377.OpenModal("PenawaranOrder")
2482 | 				return
2483 | 			elseif v407 and v_u_377.CurrentOrder then
2484 | 				local v424 = v_u_377.CurrentOrder
2485 | 				local v425 = v380 ~= v424.OrderId and true or not v_u_5.IsActiveOrder(v379)
2486 | 				local v426 = v385.ActiveCustInitial
2487 | 				local v427 = string.upper
2488 | 				local v428 = v424.CustomerName or "P"
2489 | 				v426.Text = v427((string.sub(v428, 1, 1)))
2490 | 				if v424.ServiceType == "Rosend" and (v424.SenderName and v424.RecipientName) then
2491 | 					v385.ActiveCustName.Text = string.format("%s \226\134\146 %s", v424.SenderName, v424.RecipientName)
...
2493 | 					local v429 = v385.ActiveCustName
2494 | 					local v430 = v424.CustomerName
2495 | 					v429.Text = "Pelanggan: " .. tostring(v430)
2496 | 				end
2497 | 				local v431 = v385.ChatCustTitle
2498 | 				local v432 = v424.CustomerName
2499 | 				v431.Text = tostring(v432)
2500 | 				local v433 = v_u_5.IsPickedUp(v_u_377.JobState) and "Pengantaran" or "Menuju Pickup"
2501 | 				v385.ActiveServiceLabel.Text = string.format("%s \226\128\162 %s", v424.ServiceType, v433)
2502 | 				v385.ActivePriceLabel.Text = v_u_8.FormatRp(v424.LockedFare)
2503 | 				local v434 = v_u_5.IsPickedUp(v_u_377.JobState)
2504 | 				v385.ActivePickupTitle.Text = v434 and "PICKUP (SELESAI \226\156\147)" or "TITIK PICKUP"
2505 | 				local v435 = v385.ActivePickupTitle
2506 | 				local v436
2507 | 				if v434 then
2508 | 					v436 = v_u_4.COLORS.PrimaryGreen
2509 | 				else
2510 | 					v436 = v_u_4.COLORS.PickupBlue
2511 | 				end
2512 | 				v435.TextColor3 = v436
2513 | 				local v437 = v385.ActivePickupAddress
2514 | 				local v438 = v424.PickupDisplayName
2515 | 				v437.Text = tostring(v438)
2516 | 				local v439 = v385.ActiveDropoffAddress
2517 | 				local v440 = v424.DropoffDisplayName
2518 | 				v439.Text = tostring(v440)
2519 | 				if v424.Items and #v424.Items > 0 then
2520 | 					v385.ActiveItemsBox.Visible = true
2521 | 					local v441 = { "Rincian Pesanan / Barang:" }
2522 | 					for _, v442 in ipairs(v424.Items) do
2523 | 						local v443 = v442.Formatted
2524 | 						local v444 = "\226\156\147 " .. tostring(v443)
2525 | 						table.insert(v441, v444)
2526 | 					end
2527 | 					v385.ActiveItemsText.Text = table.concat(v441, "\n")
2528 | 				else
2529 | 					v385.ActiveItemsBox.Visible = false
2530 | 				end
2531 | 				v_u_377.ShowPage("OrderAktif")
2532 | 				if v379 == v_u_5.JobState.OfferPending then
2533 | 					v_u_377.OpenModal(nil)
2534 | 				end
2535 | 				if v_u_377.MapController then
2536 | 					v_u_377.MapController.UpdateOrderAndState(v424, v_u_377.JobState, v425)
2537 | 					if p378.ActiveRoute then
2538 | 						v_u_377.MapController.SetRoute(p378.ActiveRoute)
2539 | 					end
2540 | 				end
2541 | 				if v_u_377.NavigationController then
2542 | 					v_u_377.NavigationController.UpdateOrderState(v424, v_u_377.JobState)
2543 | 					if p378.ActiveRoute then
2544 | 						v_u_377.NavigationController.SetRoute(p378.ActiveRoute)
2545 | 					end
2546 | 				end
2547 | 				v_u_377.RefreshActionButtonRealtime()
2548 | 				return
2549 | 			else
2550 | 				if v_u_377.MapController then
2551 | 					v_u_377.MapController.UpdateOrderAndState(nil, v_u_5.JobState.None, false)
2552 | 				end
2553 | 				if v_u_377.NavigationController then
2554 | 					v_u_377.NavigationController.UpdateOrderState(nil, v_u_5.JobState.None, p378.FacilityTargetLocationId)
2555 | 					if p378.ActiveRoute then
2556 | 						v_u_377.NavigationController.SetRoute(p378.ActiveRoute)
2557 | 					end
2558 | 				end
2559 | 				local v445 = p378.LastCompletionResult
2560 | 				if v445 and (v445.OrderId and v445.OrderId ~= v_u_377.ShownCompletionOrderId) then
2561 | 					v_u_377.ShownCompletionOrderId = v445.OrderId
...
2601 | 	v_u_377.HudController = p459.HudController
2602 | 	v_u_377.PanelsController = p459.PanelsController
2603 | 	v_u_377.BuildUI(v_u_377.Container)
2604 | 	local v_u_460 = 0
2605 | 	v_u_2.RenderStepped:Connect(function(p461)
2606 | 		-- upvalues: (ref) v_u_377, (ref) v_u_5, (ref) v_u_460, (ref) v_u_4
2607 | 		local v462
2608 | 		if v_u_377.Availability == v_u_5.Availability.Online then
2609 | 			v462 = v_u_377.JobState == v_u_5.JobState.None
2610 | 		else
2611 | 			v462 = false
2612 | 		end
2613 | 		if v_u_377.UI.RadarWaves then
2614 | 			if v462 then
2615 | 				v_u_460 = (v_u_460 + p461 * 0.55) % 1
2616 | 				for v463, v464 in ipairs(v_u_377.UI.RadarWaves) do
...
2622 | 				end
2623 | 			else
2624 | 				for _, v467 in ipairs(v_u_377.UI.RadarWaves) do
2625 | 					v467.Frame.Visible = false
2626 | 				end
2627 | 			end
2628 | 		end
2629 | 		if v_u_377.JobState == v_u_5.JobState.OfferPending and v_u_377.CurrentOrder then
2630 | 			local v468 = (v_u_377.CurrentOrder.ExpiresAt or 0) - workspace:GetServerTimeNow()
2631 | 			local v469 = math.max(0, v468)
2632 | 			local v470 = v469 / v_u_4.OFFER_DURATION
2633 | 			local v471 = math.clamp(v470, 0, 1)
2634 | 			if v_u_377.UI.OfferTimerBar then
2635 | 				v_u_377.UI.OfferTimerBar.Size = UDim2.new(v471, 0, 1, 0)
2636 | 			end
2637 | 			if v_u_377.UI.IncCountdownLabel then
2638 | 				v_u_377.UI.IncCountdownLabel.Text = string.format("%d dtk", (math.ceil(v469)))
2639 | 			end
2640 | 		end
2641 | 		if v_u_5.IsActiveOrder(v_u_377.JobState) then
2642 | 			v_u_377.RefreshActionButtonRealtime()
2643 | 		end
2644 | 	end)
2645 | end
2646 | return v_u_377
----- END RELEVANT SOURCE EXCERPTS -----

### MODULE | Players.Kertia911.PlayerScripts.RojekClient.BusinessController
SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=99077
----- BEGIN RELEVANT SOURCE EXCERPTS -----
0001 | local v_u_1 = game:GetService("Players")
0002 | local v_u_2 = game:GetService("ReplicatedStorage")
0003 | local v_u_3 = game:GetService("RunService")
0004 | local v_u_4 = game:GetService("TweenService")
0005 | local v_u_5 = game:GetService("ProximityPromptService")
0006 | local v_u_6 = game:GetService("Workspace")
0007 | local v_u_7 = require(v_u_2.Rojek.Shared.BusinessConfig)
0008 | local v8 = require(v_u_2.Rojek.Shared.CurrencyFormatter)
0009 | local v_u_9 = require(v_u_2.Rojek.Shared.RebelModelBuilder)
0010 | local v_u_10 = require(script.Parent:WaitForChild("UITheme"))
0011 | local v_u_11 = require(script.Parent:WaitForChild("PanelKit"))
0012 | local v_u_12 = require(script.Parent:WaitForChild("NotificationController"))
...
0039 | 		return
0040 | 	else
0041 | 		v_u_25 = true
0042 | 		local v31
0043 | 		if v_u_17 then
0044 | 			local function v32()
0045 | 				-- upvalues: (ref) v_u_17, (copy) p_u_29, (copy) p_u_30
0046 | 				return v_u_17:InvokeServer(p_u_29, p_u_30)
0047 | 			end
0048 | 			local v33
0049 | 			v33, v31 = pcall(v32)
0050 | 			if not v33 or type(v31) ~= "table" then
0051 | 				v31 = nil
0052 | 			end
0053 | 		else
...
0683 | 					if v173 % 5 == 0 and not (v_u_25 or v_u_55) then
0684 | 						local v174
0685 | 						if v_u_17 then
0686 | 							local v_u_175 = "Snapshot"
0687 | 							local v_u_176 = nil
0688 | 							local function v177()
0689 | 								-- upvalues: (ref) v_u_17, (copy) v_u_175, (copy) v_u_176
0690 | 								return v_u_17:InvokeServer(v_u_175, v_u_176)
0691 | 							end
0692 | 							local v178
0693 | 							v178, v174 = pcall(v177)
0694 | 							if not v178 or type(v174) ~= "table" then
0695 | 								v174 = nil
0696 | 							end
0697 | 						else
...
0754 | 		if v195:IsA("BasePart") then
0755 | 			v195.Anchored = true
0756 | 			v195.CanCollide = false
0757 | 			v195.CanQuery = false
0758 | 			v195.CanTouch = false
0759 | 			v195.CastShadow = false
0760 | 			v195.Massless = true
0761 | 			v195:SetAttribute("BaseT", v195.Transparency)
0762 | 		elseif v195:IsA("Decal") then
0763 | 			v195:SetAttribute("BaseT", v195.Transparency)
0764 | 		else
0765 | 			if not (v195:IsA("LuaSourceContainer") or (v195:IsA("ProximityPrompt") or (v195:IsA("Sound") or v195:IsA("BillboardGui")))) then
0766 | 				continue
0767 | 			end
0768 | 			v195:Destroy()
0769 | 		end
0770 | 	end
0771 | end
0772 | local function v_u_204(p197, p198, p199) -- name: fade
...
0778 | 			v202.CanCollide = p198
0779 | 		end
0780 | 		for _, v203 in ipairs(v201:GetDescendants()) do
0781 | 			if not (v203:IsA("BasePart") or v203:IsA("Decal")) or v203.Name == "HumanoidRootPart" then
0782 | 				continue
0783 | 			end
0784 | 			v_u_4:Create(v203, v200, {
0785 | 				["Transparency"] = not p198 and 1 or (v203:GetAttribute("BaseT") or 0)
0786 | 			}):Play()
0787 | 		end
0788 | 	end
0789 | end
0790 | local function v_u_210(p205, p206) -- name: setVisible
0791 | 	for _, v207 in ipairs(p205) do
0792 | 		local v208 = v207:FindFirstChild("Collider")
0793 | 		if v208 and v208:IsA("BasePart") then
0794 | 			v208.CanCollide = p206
0795 | 		end
0796 | 		for _, v209 in ipairs(v207:GetDescendants()) do
0797 | 			if not (v209:IsA("BasePart") or v209:IsA("Decal")) or v209.Name == "HumanoidRootPart" then
0798 | 				continue
0799 | 			end
0800 | 			v209.Transparency = p206 and (v209:GetAttribute("BaseT") or 0) or 1
0801 | 		end
0802 | 	end
0803 | end
0804 | local v_u_211 = {
0805 | 	["Left Arm"] = {
0806 | 		["Name"] = "Left Arm",
0807 | 		["Pivot"] = nil,
...
0840 | 	v222.Size = p217
0841 | 	v222.CFrame = p218
0842 | 	v222.Color = p219
0843 | 	v222.Material = p220 or Enum.Material.SmoothPlastic
0844 | 	v222.TopSurface = Enum.SurfaceType.Smooth
0845 | 	v222.BottomSurface = Enum.SurfaceType.Smooth
0846 | 	if p221 then
0847 | 		v222:SetAttribute("Follow", p221)
0848 | 	end
0849 | 	v222.Parent = p215
0850 | 	return v222
0851 | end
0852 | local function v_u_235(p224) -- name: dressWorker
0853 | 	-- upvalues: (copy) v_u_223
0854 | 	local v225 = p224:FindFirstChild("Torso")
...
0912 | 		v251.Size = v249
0913 | 		v251.CFrame = v250
0914 | 		v251.Color = v239
0915 | 		v251.Material = Enum.Material.SmoothPlastic
0916 | 		v251.TopSurface = Enum.SurfaceType.Smooth
0917 | 		v251.BottomSurface = Enum.SurfaceType.Smooth
0918 | 		v251.Parent = p237
0919 | 		v251:SetAttribute("Accent", true)
0920 | 		local v252 = v242.Z + 0.16
0921 | 		local v253 = Vector3.new(1.1, 0.2, v252)
0922 | 		local v254 = v241 * CFrame.new(0, v242.Y / 2 - 0.06, 0)
0923 | 		local v255 = Instance.new("Part")
0924 | 		v255.Name = "JacketCollar"
0925 | 		v255.Size = v253
0926 | 		v255.CFrame = v254
0927 | 		v255.Color = v239
0928 | 		v255.Material = Enum.Material.SmoothPlastic
0929 | 		v255.TopSurface = Enum.SurfaceType.Smooth
0930 | 		v255.BottomSurface = Enum.SurfaceType.Smooth
0931 | 		v255.Parent = p237
0932 | 		v255:SetAttribute("Accent", true)
0933 | 		local v256 = v242.X + 0.14
0934 | 		local v257 = v242.Z + 0.14
0935 | 		local v258 = Vector3.new(v256, 0.14, v257)
0936 | 		local v259 = v241 * CFrame.new(0, -v242.Y / 2 + 0.1, 0)
0937 | 		local v260 = Instance.new("Part")
0938 | 		v260.Name = "JacketHem"
0939 | 		v260.Size = v258
0940 | 		v260.CFrame = v259
0941 | 		v260.Color = v239
0942 | 		v260.Material = Enum.Material.SmoothPlastic
0943 | 		v260.TopSurface = Enum.SurfaceType.Smooth
0944 | 		v260.BottomSurface = Enum.SurfaceType.Smooth
0945 | 		v260.Parent = p237
0946 | 		v260:SetAttribute("Accent", true)
0947 | 	end
0948 | 	for _, v261 in ipairs({ "Left Arm", "Right Arm" }) do
0949 | 		local v262 = p237:FindFirstChild(v261)
0950 | 		if not v262 then
0951 | 			continue
0952 | 		end
0953 | 		local v263 = v262.CFrame
...
0956 | 		local v266 = v264.X + 0.08
0957 | 		local v267 = v264.Y - 0.3
0958 | 		local v268 = v264.Z + 0.08
0959 | 		v265(p237, "Sleeve", Vector3.new(v266, v267, v268), v263 * CFrame.new(0, 0.15, 0), v_u_236, Enum.Material.Fabric, v261)
0960 | 		local v269 = v_u_223
0961 | 		local v270 = v264.X + 0.12
0962 | 		local v271 = v264.Z + 0.12
0963 | 		v269(p237, "Cuff", Vector3.new(v270, 0.18, v271), v263 * CFrame.new(0, -v264.Y / 2 + 0.36, 0), v239, nil, v261):SetAttribute("Accent", true)
0964 | 		local v272 = v_u_223
0965 | 		local v273 = v264.X + 0.12
0966 | 		local v274 = v264.Z + 0.12
0967 | 		v272(p237, "Shoulder", Vector3.new(v273, 0.16, v274), v263 * CFrame.new(0, v264.Y / 2 - 0.25, 0), v239, nil, v261):SetAttribute("Accent", true)
0968 | 	end
0969 | 	local v275 = p237:FindFirstChild("Head")
0970 | 	if v275 then
0971 | 		local v276 = v275.CFrame
0972 | 		local v277 = v276 * CFrame.new(0, 0.2, 0.03)
0973 | 		local v278 = Instance.new("Part")
0974 | 		v278.Name = "Helmet"
0975 | 		v278.Size = Vector3.new(1.5, 1.35, 1.5)
0976 | 		v278.CFrame = v277
0977 | 		v278.Color = v239


