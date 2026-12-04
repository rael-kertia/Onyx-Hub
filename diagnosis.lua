=== TERNAK CONTROLLER DIAGNOSTIC ===

--- ReplicatedStorage.NKSystem.Controller.TernakController ---
local v_u_1 = game:GetService("Players")
local v_u_2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("HttpService")
local v_u_4 = game:GetService("RunService")
local v_u_5 = game:GetService("CollectionService")
local v_u_6 = game:GetService("ProximityPromptService")
local v_u_7 = game:GetService("TweenService")
local v_u_8 = game:GetService("UserInputService")
local v_u_9 = game:GetService("GuiService")
local v_u_10 = require(v_u_2.NKSystem.Packages.Knit)
local v_u_11 = require(v_u_2.NKSystem.Util.UITheme)
local v_u_12 = require(v_u_2.NKSystem.Config.TernakConfig)
local v_u_13 = require(v_u_2.NKSystem.Config.TernakAnimData)
local v_u_14, v_u_15 = pcall(function()
	-- upvalues: (copy) v_u_2
	return require(v_u_2.NKSystem.Util.Sfx)
end)
local v_u_16 = v_u_1.LocalPlayer
local v_u_17 = workspace.CurrentCamera
local v_u_18 = v_u_10.CreateController({
	["Name"] = "TernakController"
})
local v_u_19 = v_u_11.Krem
local v_u_20 = nil
local v_u_21 = nil
local v_u_22 = nil
local v_u_23 = nil
local v_u_24 = nil
local v_u_25 = nil
local v_u_26 = nil
local v_u_27 = nil
local v_u_28 = nil
local v_u_29 = nil
local v_u_30 = {}
local v_u_31 = nil
local v_u_32 = {}
local v_u_33 = false
local v_u_34 = {}
local v_u_35 = nil
local function v_u_40(p_u_36) -- name: decode
	-- upvalues: (copy) v_u_3
	local function v37()
		-- upvalues: (ref) v_u_3, (copy) p_u_36
		return v_u_3:JSONDecode(p_u_36 or "[]")
	end
	local v38, v39 = pcall(v37)
	return (not v38 or (type(v39) ~= "table" or not v39)) and {} or v39
end
local function v_u_64() -- name: muatKlip
	-- upvalues: (copy) v_u_13, (copy) v_u_34
	for v41, v42 in pairs(v_u_13) do
		local v43 = {
			["len"] = v42.len,
			["n"] = v42.n,
			["loop"] = v42.loop,
			["b"] = {}
		}
		for v44, v45 in pairs(v42.b) do
			local v46 = {}
			for _, v47 in ipairs(string.split(v45, ";")) do
				local v48 = string.split(v47, ",")
				local v49 = #v46 + 1
				local v50 = CFrame.new
				local v51 = v48[1]
				local v52 = tonumber(v51) / 1000
				local v53 = v48[2]
				local v54 = tonumber(v53) / 1000
				local v55 = v48[3]
				local v56 = tonumber(v55) / 1000
				local v57 = v48[4]
				local v58 = tonumber(v57) / 10000
				local v59 = v48[5]
				local v60 = tonumber(v59) / 10000
				local v61 = v48[6]
				local v62 = tonumber(v61) / 10000
				local v63 = v48[7]
				v46[v49] = v50(v52, v54, v56, v58, v60, v62, tonumber(v63) / 10000)
			end
			v43.b[v44] = v46
		end
		v_u_34[v41] = v43
	end
end
local function v_u_68(p65) -- name: cariTulang
	local v66 = {}
	for _, v67 in ipairs(p65:GetDescendants()) do
		if not v67:IsA("Bone") then
			continue
		end
		v66[v67.Name] = v67
	end
	return v66
end
local function v_u_80(p69, p70, p71) -- name: ambil
	local v72 = p69.b[p70]
	if not v72 then
		return CFrame.identity
	end
	local v73 = p71 / p69.len
	local v74 = math.clamp(v73, 0, 1) * (p69.n - 1)
	local v75 = math.floor(v74)
	local v76 = v74 - v75
	if v76 < 0.001 then
		return v72[v75 + 1]
	end
	local v77 = v72[v75 + 1]
	local v78 = v75 + 2
	local v79 = p69.n
	return v77:Lerp(v72[math.min(v78, v79)], v76)
end
local function v_u_91(p81, p82, p83, p84, p85, p86, p87) -- name: terapkan
	-- upvalues: (copy) v_u_80
	for v88, v89 in pairs(p81) do
		local v90 = v_u_80(p84, v88, p85)
		if p82 and p86 < 1 then
			v90 = v_u_80(p82, v88, p83):Lerp(v90, p86)
		end
		if p87 ~= 1 then
			v90 = v90.Rotation + v90.Position * p87
		end
		v89.Transform = v90
	end
end
local v_u_92 = Random.new()
local function v_u_98(p93, p94) -- name: ambilSuara
	-- upvalues: (copy) v_u_12
	local v95 = p93:FindFirstChild("SuaraDomba")
	if v95 then
		return v95
	end
	local v96 = Random.new(p94)
	local v97 = Instance.new("Sound")
	v97.Name = "SuaraDomba"
	v97.SoundId = v_u_12.SUARA
	v97.Volume = v96:NextNumber(v_u_12.VOLUME_MIN, v_u_12.VOLUME_MAX)
	v97.RollOffMode = Enum.RollOffMode.InverseTapered
	v97.RollOffMinDistance = 8
	v97.RollOffMaxDistance = v_u_12.SUARA_JAUH
	v97:SetAttribute("Nada", v96:NextNumber(v_u_12.NADA_MIN, v_u_12.NADA_MAX))
	v97.Parent = p93
	return v97
end
local function v_u_107(p99, p100, p101, p102, p103, p104) -- name: embik
	-- upvalues: (copy) v_u_92, (copy) v_u_98
	if p100 and p100.Parent then
		local v105 = os.clock()
		if v105 >= (p99.bunyiLagi or 0) then
			p99.bunyiLagi = v105 + v_u_92:NextNumber(p103, p104)
			local v_u_106 = v_u_98(p100, p101)
			task.delay(v_u_92:NextNumber(0, p102), function()
				-- upvalues: (copy) v_u_106, (ref) v_u_92
				if v_u_106.Parent then
					v_u_106.PlaybackSpeed = (v_u_106:GetAttribute("Nada") or 1) * v_u_92:NextNumber(0.97, 1.03)
					v_u_106:Play()
				end
			end)
		end
	else
		return
	end
end
local function v_u_119(p108, p109, p110) -- name: tundukMakan
	-- upvalues: (copy) v_u_12
	local v111 = v_u_12.LAMA_MAKAN - p109
	local v112 = math.min(p109, v111) / 0.5
	local v113 = math.clamp(v112, 0, 1)
	local v114 = v113 * v113 * (3 - v113 * 2)
	if p108.Dada then
		p108.Dada.Transform = p108.Dada.Transform * CFrame.Angles(v114 * 0.20943951023931956, 0, 0)
	end
	if p108.Kepala then
		local v115 = v_u_12.TUNDUK_MAKAN
		local v116 = math.rad(v115)
		local v117 = p110 * 10
		local v118 = v116 + math.sin(v117) * 0.08726646259971647
		p108.Kepala.Transform = p108.Kepala.Transform * CFrame.Angles(-v118 * v114, 0, 0)
	end
end
local function v_u_148(p120, p121, p122) -- name: perbaruiDomba
	-- upvalues: (copy) v_u_12, (copy) v_u_34, (copy) v_u_91, (copy) v_u_119, (copy) v_u_107
	local v123, v124, v125, v126, v127, v128 = v_u_12.Pose(p120, p121)
	local v129 = p122 - (p120.last or p122)
	local v130 = math.min(v129, 0.25)
	p120.last = p122
	if not p120.yawTampil then
		p120.yawTampil = v125
	end
	local v131 = (v125 - p120.yawTampil + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
	local v132 = p120.yawTampil
	local v133 = v130 * 8
	p120.yawTampil = v132 + v131 * math.min(1, v133)
	p120.part.CFrame = p120.K.cf * CFrame.new(v123, p120.K.tinggi + (p120.naikY or 0), v124) * CFrame.Angles(0, p120.yawTampil, 0)
	local v134, v135
	if v126 == "Biasa" then
		v134 = v_u_34[v127.clip]
		local v136 = (v128 - v127.mulai) * v127.rate
		if v127.balik then
			local v137 = v134.len - v136
			local v138 = v134.len
			v135 = math.clamp(v137, 0, v138)
		elseif v134.loop then
			v135 = v136 % v134.len
		else
			local v139 = v134.len
			v135 = math.clamp(v136, 0, v139)
		end
	elseif v126 == "KePalung" then
		v134 = v_u_34.Walk
		v135 = p121 * v_u_12.KECEPATAN_MAKAN / v_u_12.LANGKAH_KLIP % v134.len
	elseif v126 == "Pulang" and v127 then
		v134 = v_u_34.Walk
		v135 = p121 * v_u_12.KECEPATAN / v_u_12.LANGKAH_KLIP % v134.len
	else
		v134 = v_u_34.Idle
		v135 = p121 % v134.len
	end
	if p120.kB ~= v134 then
		local v140 = p120.kB
		local v141 = p120.tB
		p120.kA = v140
		p120.tA = v141
		p120.fade = p121
		p120.kB = v134
	end
	p120.tB = v135
	local v142
	if p120.kA and p120.fade then
		local v143 = (p121 - p120.fade) / v_u_12.PUDAR
		v142 = math.clamp(v143, 0, 1) or 1
	else
		v142 = 1
	end
	local v144 = v_u_91
	local v145 = p120.bones
	local v146
	if v142 < 1 then
		v146 = p120.kA or nil
	else
		v146 = nil
	end
	v144(v145, v146, p120.tA, v134, v135, v142, 1)
	if v126 == "Makan" then
		v_u_119(p120.bones, v127, p121)
	end
	if v126 == "KePalung" and p120.modeLalu ~= "KePalung" then
		v_u_107(p120, p120.part, p120.seed, 0.4, v_u_12.JEDA_DEKAT_MIN, v_u_12.JEDA_DEKAT_MAX)
	end
	p120.modeLalu = v126
	local v147 = v_u_12.Lapar(p120.rec, p121)
	if p120.lapar and p120.lapar.Enabled ~= v147 then
		p120.lapar.Enabled = v147
	end
end
local function v_u_151(p149) -- name: buatModel
	-- upvalues: (ref) v_u_27, (ref) v_u_22, (ref) v_u_26, (copy) v_u_68, (ref) v_u_24, (copy) v_u_107, (copy) v_u_12
	local v150 = (p149.rec.j == "N" and (v_u_27 and v_u_27:FindFirstChild("DombaNatal")) or v_u_22):Clone()
	v150.Name = "Domba_" .. p149.rec.i
	v150.Parent = v_u_26
	p149.model = v150
	p149.part = v150.PrimaryPart
	p149.naikY = (p149.part.Size.Y - v_u_22.PrimaryPart.Size.Y) / 2
	p149.bones = v_u_68(p149.part)
	p149.next = 0
	p149.lapar = v_u_24:Clone()
	p149.lapar.Parent = p149.part
	if workspace:GetServerTimeNow() - (p149.rec.t or 0) < 6 then
		v_u_107(p149, p149.part, p149.seed, 0, v_u_12.JEDA_DEKAT_MIN, v_u_12.JEDA_DEKAT_MAX)
	end
end
local function v_u_159(p152) -- name: sinkronDomba
	-- upvalues: (copy) v_u_12
	local v153 = {}
	for _, v154 in ipairs(p152.dataDomba) do
		if type(v154) ~= "table" or not v154.i then
			continue
		end
		v153[v154.i] = true
		local v155 = p152.domba[v154.i]
		if v155 then
			v155.rec = v154
		else
			local v156 = v_u_12.Siapkan(v154, p152.ukuran, p152.palungs)
			v156.K = p152
			p152.domba[v154.i] = v156
		end
	end
	for v157, v158 in pairs(p152.domba) do
		if v153[v157] then
			continue
		end
		if v158.model then
			v158.model:Destroy()
		end
		v158.model = nil
		v158.part = nil
		v158.bones = nil
		v158.lapar = nil
		v158.prompt = nil
		v158.kA = nil
		v158.tA = nil
		v158.kB = nil
		v158.tB = nil
		v158.fade = nil
		v158.yawTampil = nil
		v158.last = nil
		p152.domba[v157] = nil
	end
end
local function v_u_161() -- name: tutup
	-- upvalues: (ref) v_u_31, (copy) v_u_11, (ref) v_u_29, (ref) v_u_28
	if v_u_31 then
		local v160 = v_u_31
		v_u_31 = nil
		v_u_11.pop(v160, v_u_29, false, function()
			-- upvalues: (ref) v_u_31, (ref) v_u_29, (ref) v_u_28
			if v_u_31 then
				v_u_29.Visible = true
			else
				v_u_28.Enabled = false
			end
		end)
	end
end
local function v_u_170(p162, p163) -- name: isiViewport
	-- upvalues: (ref) v_u_22
	for _, v164 in ipairs(p162:GetChildren()) do
		if not (v164:IsA("Model") or v164:IsA("Camera")) then
			continue
		end
		v164:Destroy()
	end
	local v165 = (p163 or v_u_22):Clone()
	v165.Parent = p162
	local v166 = Instance.new("Camera")
	v166.FieldOfView = 40
	v166.Parent = p162
	p162.CurrentCamera = v166
	local v167, v168 = v165:GetBoundingBox()
	local v169 = v168.Magnitude / 2 / 0.36397023426620234 * 0.95
	v166.CFrame = CFrame.lookAt(v167.Position + (Vector3.new(0.5, 0.3, -1)).Unit * v169, v167.Position)
end
local function v_u_191() -- name: refreshToko
	-- upvalues: (copy) v_u_30, (copy) v_u_16, (copy) v_u_32, (copy) v_u_12, (ref) v_u_35, (copy) v_u_19
	local v171 = v_u_30.Toko.Content
	local v172 = v171.Cards.Card_Domba
	local v173 = v_u_16:GetAttribute("Ternak_Jumlah") or 0
	local v174 = v_u_16:GetAttribute("Ternak_Kandang")
	local v175
	if v174 and v174 ~= "" then
		v175 = v_u_32[v174] or nil
	else
		v175 = nil
	end
	local v176 = v175 ~= nil
	local v177 = v_u_12.TahapBeli(v173)
	v172.PunyaLbl.Text = "Dombamu " .. v173 .. " / " .. v_u_12.MAKS_DOMBA
	local v178 = v172.BeliBtn
	local v179
	if v176 then
		v179 = v177 ~= nil
	else
		v179 = v176
	end
	v178.Visible = v179
	v172.BarisKunci.Visible = v177 ~= nil
	v172.JumlahDapat.Visible = v177 ~= nil
	local v180 = v172.BeliBtn.IkonGold
	local v181
	if v177 == nil then
		v181 = false
	else
		v181 = v177.gold ~= nil
	end
	v180.Visible = v181
	if v177 then
		local v182 = v177.jumlah
		local v183 = v177.sampai - v173
		local v184 = math.min(v182, v183)
		v172.JumlahDapat.Text = "x" .. v184
		if v177.gold then
			v172.NamaLbl.Text = "Paket Combo"
			v172.BarisKunci.IkonKunci.Image = v_u_12.IKON_DOMBA
			v172.BarisKunci.Label.Text = "Dapat " .. v184 .. " Domba"
			v172.HargaLbl.Text = "Jadi " .. v173 + v184 .. " domba"
			v172.BeliBtn.Label.Text = v177.gold .. " Gold"
		else
			v172.NamaLbl.Text = "Domba"
			v172.BarisKunci.IkonKunci.Image = v_u_35
			v172.BarisKunci.Label.Text = v177.kunci .. " Kunci Emas"
			v172.HargaLbl.Text = v_u_12.Rp(v177.uang)
			v172.BeliBtn.Label.Text = "Beli"
		end
	else
		v172.NamaLbl.Text = "Domba Penuh"
		v172.HargaLbl.Text = "Semua slot terisi"
	end
	if v176 then
		if v177 then
			local v185 = v171.StatusLbl
			local v186 = v_u_19.Sub
			v185.Text = "Domba masuk hotbar. Pegang, bawa ke kandangmu, lalu tekan E."
			v185.TextColor3 = v186 or v_u_19.Red
		else
			local v187 = v171.StatusLbl
			local v188 = "Dombamu sudah maksimal, " .. v_u_12.MAKS_DOMBA .. " domba."
			local v189 = v_u_19.Green
			v187.Text = v188 or ""
			v187.TextColor3 = v189 or v_u_19.Red
		end
	else
		local v190 = v171.StatusLbl
		v190.Text = "Semua kandang di server ini sedang dipakai."
		v190.TextColor3 = v_u_19.Red
		return
	end
end
local function v_u_203() -- name: refreshNatal
	-- upvalues: (copy) v_u_30, (copy) v_u_12, (copy) v_u_16, (copy) v_u_19, (copy) v_u_32
	local v192 = v_u_30.Toko
	if v192 then
		v192 = v_u_30.Toko.Content.Cards:FindFirstChild("Card_DombaNatal")
	end
	if v192 then
		v192.Visible = v_u_12.NATAL_BUKA == true
		local v193 = v_u_16:GetAttribute("Ternak_Kado") or 0
		local v194 = v_u_16:GetAttribute("Ternak_NatalDibeli") or 0
		local v195 = v_u_12.NATAL_MAKS_BELI
		local v196 = v_u_12.NATAL_HARGA_KADO
		local v197 = v195 <= (v_u_16:GetAttribute("Ternak_JumlahNatal") or 0)
		local v198 = v195 <= v194
		v192.BarisKado.Label.Text = v196 .. " Kado"
		v192.PunyaLbl.Text = "Dibeli " .. v194 .. " / " .. v195
		v192.SaldoLbl.Text = "Kadomu: " .. v193
		v192.SaldoLbl.TextColor3 = v196 <= v193 and v_u_19.Sub or v_u_19.Red
		local v199 = v192.BeliBtn
		local v200 = false
		local v201 = v_u_16:GetAttribute("Ternak_Kandang")
		local v202
		if v201 and v201 ~= "" then
			v202 = v_u_32[v201] or nil
		else
			v202 = nil
		end
		if v202 ~= nil then
			v200 = not v198
			if v200 then
				v200 = not v197
			end
		end
		v199.Visible = v200
		v192.JumlahDapat.Visible = not v198
		if v198 then
			v192.HargaLbl.Text = "Sudah punya " .. v195 .. " ekor"
			return
		elseif v197 then
			v192.HargaLbl.Text = "Slot Natal penuh (" .. v195 .. ")"
		else
			v192.HargaLbl.Text = "Kumpulkan dari Kereta Santa"
		end
	else
		return
	end
end
function v_u_18.BukaToko(_) -- name: BukaToko
	-- upvalues: (copy) v_u_30, (copy) v_u_191, (copy) v_u_203, (ref) v_u_20, (copy) v_u_12, (copy) v_u_16, (copy) v_u_19, (ref) v_u_28, (ref) v_u_31, (copy) v_u_14, (copy) v_u_15, (copy) v_u_11, (ref) v_u_29
	if v_u_30.Toko then
		v_u_191()
		v_u_203()
		local v_u_204 = v_u_30.Toko.Content.Cards.Card_Domba
		v_u_20:Saldo():andThen(function(p205)
			-- upvalues: (ref) v_u_12, (ref) v_u_16, (copy) v_u_204, (ref) v_u_19
			if p205 then
				local v206 = v_u_12.TahapBeli(v_u_16:GetAttribute("Ternak_Jumlah") or 0)
				if v206 then
					if v206.gold then
						v_u_204.SaldoLbl.Text = "Punyamu: " .. p205.gold .. " gold"
						v_u_204.SaldoLbl.TextColor3 = p205.gold >= v206.gold and v_u_19.Sub or v_u_19.Red
					else
						v_u_204.SaldoLbl.Text = "Punyamu: " .. p205.kunci .. " kunci \226\128\162 " .. v_u_12.Rp(p205.uang)
						v_u_204.SaldoLbl.TextColor3 = p205.kunci >= v206.kunci and (p205.uang >= v206.uang and v_u_19.Sub) or v_u_19.Red
					end
				else
					v_u_204.SaldoLbl.Text = ""
					return
				end
			else
				return
			end
		end):catch(warn)
		local v207 = v_u_30.Toko
		if v_u_28 then
			if v_u_31 == v207 and v207.Visible then
				return
			end
			if v_u_31 then
				v_u_31.Visible = false
			end
			v_u_28.Enabled = true
			v_u_31 = v207
			if v_u_14 and v_u_15 then
				local v208 = v_u_15.play
				pcall(v208, "uiOpen")
			end
			v_u_11.pop(v207, v_u_29, true)
		end
	end
end
local function v_u_231() -- name: setupUI
	-- upvalues: (ref) v_u_29, (ref) v_u_28, (copy) v_u_30, (copy) v_u_161, (copy) v_u_11, (copy) v_u_170, (ref) v_u_35, (ref) v_u_33, (ref) v_u_20, (copy) v_u_14, (copy) v_u_15, (copy) v_u_191, (copy) v_u_12, (copy) v_u_16, (copy) v_u_19, (ref) v_u_27, (ref) v_u_22, (copy) v_u_203
	v_u_29 = v_u_28:WaitForChild("Backdrop")
	v_u_30.Toko = v_u_28:WaitForChild("PanelBeliDomba")
	v_u_28.Enabled = false
	v_u_29.Visible = false
	for _, v209 in pairs(v_u_30) do
		v209.Visible = false
		local v_u_210 = v209.Topbar.CloseBtn
		local v_u_211 = v_u_161
		v_u_210.Activated:Connect(function()
			-- upvalues: (ref) v_u_11, (copy) v_u_210, (copy) v_u_211
			v_u_11.bounce(v_u_210)
			v_u_211()
		end)
	end
	local v_u_212 = v_u_30.Toko.Content.Cards.Card_Domba
	v_u_170(v_u_212.Ikon)
	v_u_35 = v_u_212.BarisKunci.IkonKunci.Image
	local v_u_213 = v_u_212.BeliBtn
	local function v_u_221()
		-- upvalues: (ref) v_u_33, (copy) v_u_212, (ref) v_u_20, (ref) v_u_14, (ref) v_u_15, (ref) v_u_191, (ref) v_u_30, (ref) v_u_12, (ref) v_u_16, (ref) v_u_19
		if not v_u_33 then
			v_u_33 = true
			v_u_212.BeliBtn.Label.Text = "..."
			v_u_20:BeliDomba():andThen(function(p214)
				-- upvalues: (ref) v_u_33, (ref) v_u_14, (ref) v_u_15, (ref) v_u_191, (ref) v_u_30, (ref) v_u_20, (ref) v_u_12, (ref) v_u_16, (ref) v_u_19
				v_u_33 = false
				if p214 and (p214.ok and (v_u_14 and v_u_15)) then
					local v215 = v_u_15.play
					pcall(v215, "buybuilding")
				end
				v_u_191()
				local v_u_216 = v_u_30.Toko.Content.Cards.Card_Domba
				v_u_20:Saldo():andThen(function(p217)
					-- upvalues: (ref) v_u_12, (ref) v_u_16, (copy) v_u_216, (ref) v_u_19
					if p217 then
						local v218 = v_u_12.TahapBeli(v_u_16:GetAttribute("Ternak_Jumlah") or 0)
						if v218 then
							if v218.gold then
								v_u_216.SaldoLbl.Text = "Punyamu: " .. p217.gold .. " gold"
								v_u_216.SaldoLbl.TextColor3 = p217.gold >= v218.gold and v_u_19.Sub or v_u_19.Red
							else
								v_u_216.SaldoLbl.Text = "Punyamu: " .. p217.kunci .. " kunci \226\128\162 " .. v_u_12.Rp(p217.uang)
								v_u_216.SaldoLbl.TextColor3 = p217.kunci >= v218.kunci and (p217.uang >= v218.uang and v_u_19.Sub) or v_u_19.Red
							end
						else
							v_u_216.SaldoLbl.Text = ""
							return
						end
					else
						return
					end
				end):catch(warn)
				if not (p214 and p214.ok) then
					local v219 = v_u_30.Toko.Content.StatusLbl
					v219.Text = p214 and p214.msg or "Gagal membeli." or ""
					v219.TextColor3 = v_u_19.Red
				end
			end):catch(function(p220)
				-- upvalues: (ref) v_u_33, (ref) v_u_191
				v_u_33 = false
				v_u_191()
				warn("[TernakController] BeliDomba:", p220)
			end)
		end
	end
	v_u_213.Activated:Connect(function()
		-- upvalues: (ref) v_u_11, (copy) v_u_213, (copy) v_u_221
		v_u_11.bounce(v_u_213)
		v_u_221()
	end)
	local v_u_222 = v_u_30.Toko.Content.Cards:FindFirstChild("Card_DombaNatal")
	if v_u_222 then
		v_u_170(v_u_222.Ikon, v_u_27 and v_u_27:FindFirstChild("DombaNatal") or v_u_22)
		local v_u_223 = v_u_222.BeliBtn
		local function v_u_230()
			-- upvalues: (ref) v_u_33, (copy) v_u_222, (ref) v_u_20, (ref) v_u_14, (ref) v_u_15, (ref) v_u_191, (ref) v_u_203, (ref) v_u_30, (ref) v_u_19
			if not v_u_33 then
				v_u_33 = true
				v_u_222.BeliBtn.Label.Text = "..."
				v_u_20:BeliDombaNatal():andThen(function(p224)
					-- upvalues: (ref) v_u_33, (ref) v_u_222, (ref) v_u_14, (ref) v_u_15, (ref) v_u_191, (ref) v_u_203, (ref) v_u_30, (ref) v_u_19
					v_u_33 = false
					v_u_222.BeliBtn.Label.Text = "Beli"
					if p224 and (p224.ok and (v_u_14 and v_u_15)) then
						local v225 = v_u_15.play
						pcall(v225, "buybuilding")
					end
					v_u_191()
					v_u_203()
					if p224 and p224.ok then
						local v226 = v_u_30.Toko.Content.StatusLbl
						local v227 = v_u_19.Green
						v226.Text = "Domba Natal masuk hotbar. Pegang, bawa ke kandangmu, lalu tekan E."
						v226.TextColor3 = v227 or v_u_19.Red
					else
						local v228 = v_u_30.Toko.Content.StatusLbl
						v228.Text = p224 and p224.msg or "Gagal membeli." or ""
						v228.TextColor3 = v_u_19.Red
					end
				end):catch(function(p229)
					-- upvalues: (ref) v_u_33, (ref) v_u_222, (ref) v_u_203
					v_u_33 = false
					v_u_222.BeliBtn.Label.Text = "Beli"
					v_u_203()
					warn("[TernakController] BeliDombaNatal:", p229)
				end)
			end
		end
		v_u_223.Activated:Connect(function()
			-- upvalues: (ref) v_u_11, (copy) v_u_223, (copy) v_u_230
			v_u_11.bounce(v_u_223)
			v_u_230()
		end)
	end
end
local function v_u_235(p232) -- name: wadahSaya
	-- upvalues: (ref) v_u_26
	if p232.wadahKotoran then
		return p232.wadahKotoran
	end
	local v233 = Instance.new("Model")
	v233.Name = "KotoranSaya_" .. p232.name
	v233.Parent = v_u_26
	local v234 = Instance.new("Highlight")
	v234.Name = "Sorot"
	v234.Adornee = v233
	v234.FillColor = Color3.new(1, 1, 1)
	v234.FillTransparency = 0.8
	v234.OutlineColor = Color3.new(1, 1, 1)
	v234.OutlineTransparency = 0
	v234.DepthMode = Enum.HighlightDepthMode.Occluded
	v234.Parent = v233
	p232.wadahKotoran = v233
	return v233
end
local function v_u_242(p_u_236, p_u_237, p_u_238) -- name: munculkan
	-- upvalues: (copy) v_u_7
	local v_u_239 = Instance.new("NumberValue")
	v_u_239.Value = 0.05
	p_u_236:ScaleTo(p_u_238 * 0.05)
	p_u_236:PivotTo(p_u_237)
	v_u_239.Changed:Connect(function(p240)
		-- upvalues: (copy) p_u_236, (copy) p_u_238, (copy) p_u_237
		if p_u_236.Parent then
			p_u_236:ScaleTo(p_u_238 * math.max(p240, 0.05))
			p_u_236:PivotTo(p_u_237)
		end
	end)
	local v241 = v_u_7:Create(v_u_239, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		["Value"] = 1
	})
	v241.Completed:Once(function()
		-- upvalues: (copy) v_u_239
		v_u_239:Destroy()
	end)
	v241:Play()
end
local function v_u_257(p243, p244) -- name: buatKotoran
	-- upvalues: (ref) v_u_27, (ref) v_u_23, (copy) v_u_12, (copy) v_u_16, (copy) v_u_235, (ref) v_u_26, (ref) v_u_20, (copy) v_u_242
	local v245 = p244.e == 1
	local v246 = (v245 and (v_u_27 and v_u_27:FindFirstChild("KotoranKristal")) or v_u_23):Clone()
	local v247 = v_u_12.SKALA_KOTORAN * (0.9 + p244.i % 5 * 0.05)
	local v248 = p243.cf * CFrame.new(p244.x or 0, p243.ukuran.Y / 2, p244.z or 0)
	local v249 = CFrame.Angles
	local v250 = p244.r or 0
	local v251 = v248 * v249(0, math.rad(v250), 0)
	v246:ScaleTo(v247)
	v246:PivotTo(v251)
	local v252 = p243.ownerId == v_u_16.UserId
	v246.Parent = v252 and v_u_235(p243) or v_u_26
	local v253 = v246:FindFirstChildWhichIsA("BasePart", true)
	if v253 and v252 then
		local v_u_254 = Instance.new("ProximityPrompt")
		v_u_254.Name = "AmbilKotoran"
		v_u_254.Style = Enum.ProximityPromptStyle.Custom
		v_u_254.ActionText = "Ambil"
		v_u_254.ObjectText = v245 and "Kristal Es" or "Kotoran"
		v_u_254.KeyboardKeyCode = Enum.KeyCode.E
		v_u_254.HoldDuration = v_u_12.AMBIL_HOLD
		v_u_254.MaxActivationDistance = v_u_12.AMBIL_JARAK
		v_u_254.RequiresLineOfSight = false
		v_u_254.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
		v_u_254.Parent = v253
		local v_u_255 = p244.i
		v_u_254.Triggered:Connect(function()
			-- upvalues: (copy) v_u_254, (ref) v_u_20, (copy) v_u_255
			v_u_254.Enabled = false
			v_u_20:AmbilKotoran(v_u_255):andThen(function(p256)
				-- upvalues: (ref) v_u_254
				if not p256 and v_u_254.Parent then
					v_u_254.Enabled = true
				end
			end):catch(warn)
		end)
	end
	p243.kotoran[p244.i] = v246
	if workspace:GetServerTimeNow() - (p244.t or 0) < 3 then
		v_u_242(v246, v251, v247)
	end
end
local function v_u_263(p258) -- name: sinkronKotoran
	-- upvalues: (copy) v_u_257
	local v259 = {}
	if p258.dekat then
		for _, v260 in ipairs(p258.dataKotoran) do
			if type(v260) ~= "table" or not v260.i then
				continue
			end
			v259[v260.i] = true
			if p258.kotoran[v260.i] then
				continue
			end
			v_u_257(p258, v260)
		end
	end
	for v261, v262 in pairs(p258.kotoran) do
		if v259[v261] then
			continue
		end
		v262:Destroy()
		p258.kotoran[v261] = nil
	end
end
local function v_u_277(p264, p265) -- name: loncatKotoran
	-- upvalues: (ref) v_u_27, (ref) v_u_23, (ref) v_u_26, (copy) v_u_4, (copy) v_u_12, (copy) v_u_16
	local v_u_266 = (p265 and (v_u_27 and v_u_27:FindFirstChild("KotoranKristal")) or v_u_23):Clone()
	v_u_266.Parent = v_u_26
	local v_u_267 = p264 + Vector3.new(0, 0.4, 0)
	local v_u_268 = os.clock()
	local v_u_269 = nil
	v_u_269 = v_u_4.RenderStepped:Connect(function()
		-- upvalues: (copy) v_u_268, (ref) v_u_12, (ref) v_u_16, (copy) v_u_267, (copy) v_u_266, (ref) v_u_269
		local v270 = (os.clock() - v_u_268) / v_u_12.LONCAT_WAKTU
		local v271 = math.clamp(v270, 0, 1)
		local v272 = v_u_16.Character
		if v272 then
			v272 = v272:FindFirstChild("HumanoidRootPart")
		end
		local v273 = v_u_267:Lerp(v272 and v272.Position + Vector3.new(0, 0.5, 0) or v_u_267, v271)
		local v274 = v271 * 3.141592653589793
		local v275 = math.sin(v274) * 3
		local v276 = v273 + Vector3.new(0, v275, 0)
		v_u_266:PivotTo(CFrame.new(v276) * CFrame.Angles(v271 * 6, v271 * 9, 0))
		if v271 >= 1 then
			v_u_269:Disconnect()
			v_u_266:Destroy()
		end
	end)
end
local function v_u_283(p278, p279) -- name: siapkanPalung
	-- upvalues: (ref) v_u_26, (ref) v_u_25
	local v280 = p278.palungLokal[p279]
	if v280 and v280.titik.Parent then
		return v280
	end
	local v281 = {}
	local v282 = Instance.new("Part")
	v282.Name = "Palung_" .. p278.name .. "_" .. p279
	v282.Size = Vector3.new(0.2, 0.2, 0.2)
	v282.Transparency = 1
	v282.Anchored = true
	v282.CanCollide = false
	v282.CanQuery = false
	v282.CanTouch = false
	v282.CFrame = p278.cf * CFrame.new(p278.palungs[p279] + Vector3.new(0, 1.1, 0))
	v282.Parent = v_u_26
	v281.titik = v282
	if v_u_25 then
		v281.bar = v_u_25:Clone()
		v281.bar.Adornee = v282
		v281.bar.Parent = v282
	end
	p278.palungLokal[p279] = v281
	return v281
end
local function v_u_301(p284, p285, p286) -- name: renderPakan
	-- upvalues: (copy) v_u_12, (ref) v_u_26
	local v287 = p284.pakan[p285]
	local v288 = (tonumber(v287) or 0) * v_u_12.PAKAN_PER_PORSI
	local v289 = v288 / v_u_12.PAKAN_MAKS
	local v290 = math.clamp(v289, 0, 1)
	if p286.bar then
		p286.bar.Enabled = p284.ownerId ~= 0
		p286.bar.Teks.Text = "Pakan " .. v288 .. "/" .. v_u_12.PAKAN_MAKS
		p286.bar.Bar.Isi.Size = UDim2.fromScale(v290, 1)
	end
	if v288 <= 0 then
		if p286.rumput then
			p286.rumput:Destroy()
		end
		p286.rumput = nil
		p286.tinggi = nil
	else
		if not p286.rumput then
			local v291 = Instance.new("Part")
			v291.Name = "Rumput_" .. p284.name .. "_" .. p285
			v291.Anchored = true
			v291.CanCollide = false
			v291.CanQuery = false
			v291.CanTouch = false
			v291.CastShadow = false
			v291.Material = Enum.Material.Grass
			v291.Color = v_u_12.WARNA_RUMPUT
			v291.Parent = v_u_26
			p286.rumput = v291
		end
		local v292 = v_u_12.TINGGI_RUMPUT_MIN + (v_u_12.TINGGI_RUMPUT - v_u_12.TINGGI_RUMPUT_MIN) * v290
		if p286.tinggi ~= v292 then
			p286.tinggi = v292
			local v293 = p286.rumput
			local v294 = p284.ukuranPalung.X
			local v295 = p284.ukuranPalung.Z
			v293.Size = Vector3.new(v294, v292, v295)
			local v296 = p286.rumput
			local v297 = p284.cf
			local v298 = CFrame.new
			local v299 = p284.palungs[p285]
			local v300 = v292 / 2
			v296.CFrame = v297 * v298(v299 + Vector3.new(0, v300, 0))
		end
	end
end
local function v_u_314(p302, p_u_303, p304) -- name: promptPalung
	-- upvalues: (copy) v_u_16, (copy) v_u_12, (ref) v_u_20, (copy) v_u_14, (copy) v_u_15, (ref) v_u_21
	local v305 = p304.prompt
	if p302.ownerId == v_u_16.UserId then
		if not v305 then
			v305 = Instance.new("ProximityPrompt")
			v305.Name = "IsiPakanPrompt"
			v305.Style = Enum.ProximityPromptStyle.Custom
			v305.KeyboardKeyCode = Enum.KeyCode.E
			v305.HoldDuration = 0
			v305.MaxActivationDistance = v_u_12.ISI_JARAK - 2
			v305.RequiresLineOfSight = false
			v305.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
			v305.Parent = p304.titik
			v305.Triggered:Connect(function()
				-- upvalues: (ref) v_u_20, (copy) p_u_303, (ref) v_u_14, (ref) v_u_15, (ref) v_u_12, (ref) v_u_21
				v_u_20:IsiPakan(p_u_303):andThen(function(p306)
					-- upvalues: (ref) v_u_14, (ref) v_u_15, (ref) p_u_303, (ref) v_u_12, (ref) v_u_21
					if p306 and p306.ok then
						if v_u_14 and v_u_15 then
							local v307 = v_u_15.play
							pcall(v307, "placed")
						end
						local v308 = p306.jumlah .. " " .. p306.nama .. " masuk tempat makan " .. p_u_303 .. " (" .. p306.stok .. "/" .. v_u_12.PAKAN_MAKS .. ")."
						if v_u_21 and v_u_21.Notify then
							local v309 = v_u_21.Notify
							pcall(v309, "Kandang", v308, "success")
							return
						end
					else
						local v310 = p306 and p306.msg or "Gagal mengisi tempat makan."
						if v_u_21 and v_u_21.Notify then
							local v311 = v_u_21.Notify
							pcall(v311, "Kandang", v310, "fail")
						end
					end
				end):catch(warn)
			end)
			p304.prompt = v305
		end
		v305.Enabled = true
		local v312 = v_u_16.Character
		if v312 then
			v312 = v_u_16.Character:FindFirstChildOfClass("Tool")
		end
		if v312 then
			v312 = v312:GetAttribute("TanamPanen")
		end
		v305.ActionText = v312 and "Isi " .. v312 or "Isi Makanan"
		local v313 = p302.pakan[p_u_303]
		v305.ObjectText = "Tempat Makan " .. p_u_303 .. " \226\128\162 " .. (tonumber(v313) or 0) * v_u_12.PAKAN_PER_PORSI .. "/" .. v_u_12.PAKAN_MAKS
	elseif v305 then
		v305.Enabled = false
	end
end
local function v_u_318(p315) -- name: updatePalung
	-- upvalues: (copy) v_u_283, (copy) v_u_301, (copy) v_u_314
	for v316 = 1, #p315.palungs do
		local v317 = v_u_283(p315, v316)
		v_u_301(p315, v316, v317)
		v_u_314(p315, v316, v317)
	end
end
local function v_u_326(p_u_319) -- name: daftarKandang
	-- upvalues: (copy) v_u_32, (ref) v_u_22, (copy) v_u_17, (copy) v_u_12, (copy) v_u_40, (copy) v_u_159, (copy) v_u_263, (copy) v_u_318, (copy) v_u_30, (ref) v_u_31, (copy) v_u_191, (copy) v_u_203
	if p_u_319:IsA("Configuration") and not v_u_32[p_u_319.Name] then
		local v320 = p_u_319:GetAttribute("Ukuran")
		local v321 = p_u_319:GetAttribute("CF")
		if v320 and v321 then
			local v322 = {}
			while p_u_319:GetAttribute("Palung" .. #v322 + 1) do
				local v323 = #v322 + 1
				v322[v323] = p_u_319:GetAttribute("Palung" .. v323)
			end
			local v_u_324 = {
				["name"] = nil,
				["state"] = nil,
				["cf"] = nil,
				["ukuran"] = nil,
				["palungs"] = nil,
				["palungLokal"] = nil,
				["ukuranPalung"] = nil,
				["tinggi"] = nil,
				["label"] = nil,
				["ownerId"] = 0,
				["dataDomba"] = nil,
				["domba"] = nil,
				["dataKotoran"] = nil,
				["kotoran"] = nil,
				["pakan"] = nil,
				["dekat"] = nil,
				["name"] = p_u_319.Name,
				["state"] = p_u_319,
				["cf"] = v321,
				["ukuran"] = v320,
				["palungs"] = v322,
				["palungLokal"] = {},
				["ukuranPalung"] = p_u_319:GetAttribute("UkuranPalung") or Vector3.new(10, 0, 3),
				["tinggi"] = v320.Y / 2 + v_u_22.PrimaryPart.Size.Y / 2,
				["label"] = "Kandang " .. (string.match(p_u_319.Name, "%d+") or ""),
				["dataDomba"] = {},
				["domba"] = {},
				["dataKotoran"] = {},
				["kotoran"] = {},
				["pakan"] = {},
				["dekat"] = (v321.Position - v_u_17.CFrame.Position).Magnitude < v_u_12.RENDER_JARAK + 60
			}
			v_u_32[p_u_319.Name] = v_u_324
			local function v325() -- name: sync
				-- upvalues: (copy) v_u_324, (copy) p_u_319, (ref) v_u_40, (ref) v_u_159, (ref) v_u_263, (ref) v_u_318, (ref) v_u_30, (ref) v_u_31, (ref) v_u_191, (ref) v_u_203
				v_u_324.ownerId = p_u_319:GetAttribute("OwnerId") or 0
				v_u_324.dataDomba = v_u_40(p_u_319:GetAttribute("Domba"))
				v_u_324.dataKotoran = v_u_40(p_u_319:GetAttribute("Kotoran"))
				v_u_324.pakan = v_u_40(p_u_319:GetAttribute("Pakan"))
				v_u_159(v_u_324)
				v_u_263(v_u_324)
				v_u_318(v_u_324)
				if v_u_30.Toko and v_u_31 == v_u_30.Toko then
					v_u_191()
					v_u_203()
				end
			end
			p_u_319.AttributeChanged:Connect(v325)
			v325()
		end
	else
		return
	end
end
local v_u_327 = nil
local v_u_328 = Instance.new("Animation")
v_u_328.AnimationId = v_u_12.ANIM_GENDONG
local function v_u_335(p329) -- name: setAnimGendong
	-- upvalues: (ref) v_u_327, (copy) v_u_16, (copy) v_u_328
	if p329 == (v_u_327 ~= nil) then
		return
	elseif p329 then
		local v_u_330 = v_u_16.Character
		if v_u_330 then
			v_u_330 = v_u_16.Character:FindFirstChildOfClass("Humanoid")
		end
		if v_u_330 then
			v_u_330 = v_u_330:FindFirstChildOfClass("Animator")
		end
		if v_u_330 then
			local function v331()
				-- upvalues: (copy) v_u_330, (ref) v_u_328
				return v_u_330:LoadAnimation(v_u_328)
			end
			local v332, v333 = pcall(v331)
			if v332 and v333 then
				v333.Priority = Enum.AnimationPriority.Action
				v333.Looped = true
				v333:Play(0.15)
				v_u_327 = v333
			else
				warn("[TernakController] animasi gendong gagal dimuat:", v333)
			end
		else
			return
		end
	else
		local function v334()
			-- upvalues: (ref) v_u_327
			v_u_327:Stop(0.15)
		end
		pcall(v334)
		v_u_327 = nil
		return
	end
end
local function v_u_344() -- name: diDalamKandangSendiri
	-- upvalues: (copy) v_u_16, (copy) v_u_32
	local v336 = v_u_16:GetAttribute("Ternak_Kandang")
	local v337
	if v336 then
		v337 = v336 ~= "" and v_u_32[v336] or nil
	else
		v337 = nil
	end
	local v338 = v_u_16.Character
	if v338 then
		v338 = v338:FindFirstChild("HumanoidRootPart")
	end
	if not (v337 and v338) then
		return false
	end
	local v339 = v337.cf:PointToObjectSpace(v338.Position)
	local v340 = v339.X
	local v341
	if math.abs(v340) <= v337.ukuran.X / 2 then
		local v342 = v339.Z
		if math.abs(v342) <= v337.ukuran.Z / 2 then
			local v343 = v339.Y
			v341 = math.abs(v343) <= 20
		else
			v341 = false
		end
	else
		v341 = false
	end
	return v341
end
local function v_u_350() -- name: dekatGerbongSendiri
	-- upvalues: (copy) v_u_16
	local v345 = v_u_16.Character
	if v345 then
		v345 = v345:FindFirstChild("HumanoidRootPart")
	end
	local v346 = workspace:FindFirstChild("KendaraanTraktor")
	if not (v345 and v346) then
		return false
	end
	for _, v347 in ipairs(v346:GetChildren()) do
		if v347:GetAttribute("Pemilik") ~= v_u_16.UserId or (v347:GetAttribute("JumlahDomba") or 0) >= (v347:GetAttribute("MaksDomba") or 0) then
			continue
		end
		local v348 = v347:FindFirstChild("Akar")
		if v348 then
			v348 = v348:FindFirstChild("TitikDomba")
		end
		local v349
		if v348 then
			v349 = v348:FindFirstChildOfClass("ProximityPrompt")
		else
			v349 = v348
		end
		if not v349 or (v345.Position - v348.WorldPosition).Magnitude > v349.MaxActivationDistance + 1 then
			continue
		end
		return true
	end
	return false
end
local function v_u_358() -- name: jagaGendong
	-- upvalues: (copy) v_u_16, (copy) v_u_12, (copy) v_u_335, (ref) v_u_33, (ref) v_u_20, (ref) v_u_21, (copy) v_u_344, (copy) v_u_350
	local v351 = v_u_16.Character
	if v351 then
		v351 = v351:FindFirstChild(v_u_12.NAMA_GENDONG)
	end
	v_u_335(v351 ~= nil)
	if v351 then
		v351 = v351.PrimaryPart
	end
	if v351 then
		local v352 = v351:FindFirstChild("TaruhPrompt")
		if not v352 then
			v352 = Instance.new("ProximityPrompt")
			v352.Name = "TaruhPrompt"
			v352.ActionText = "Taruh Domba"
			v352.ObjectText = "Kandangmu"
			v352.KeyboardKeyCode = Enum.KeyCode.E
			v352.HoldDuration = 0
			v352.MaxActivationDistance = 12
			v352.RequiresLineOfSight = false
			v352.Style = Enum.ProximityPromptStyle.Custom
			v352.Parent = v351
			v352.Triggered:Connect(function()
				-- upvalues: (ref) v_u_33, (ref) v_u_20, (ref) v_u_21
				if not v_u_33 then
					v_u_33 = true
					v_u_20:TaruhDomba():andThen(function(p353)
						-- upvalues: (ref) v_u_33, (ref) v_u_21
						v_u_33 = false
						if not (p353 and p353.ok) then
							local v354 = p353 and p353.msg or "Gagal menaruh domba."
							if v_u_21 and v_u_21.Notify then
								local v355 = v_u_21.Notify
								pcall(v355, "Kandang", v354, "fail")
							end
						end
					end):catch(function(p356)
						-- upvalues: (ref) v_u_33
						v_u_33 = false
						warn("[TernakController] TaruhDomba:", p356)
					end)
				end
			end)
		end
		local v357 = v_u_344()
		if v357 then
			v357 = not v_u_350()
		end
		v352.Enabled = v357
	end
end
local v_u_359 = nil
local v_u_360 = nil
local function v_u_362() -- name: cariDisplay
	-- upvalues: (ref) v_u_360, (ref) v_u_359, (copy) v_u_68
	if not (v_u_360 and v_u_360.Parent) then
		v_u_360 = nil
		v_u_359 = nil
		local v361 = workspace:FindFirstChild("Beli domba")
		if v361 then
			v361 = v361:FindFirstChild("Dombadisplay")
		end
		if v361 then
			v361 = v361:FindFirstChild("Domba")
		end
		if v361 then
			v_u_360 = v361
			v_u_359 = v_u_68(v361)
		end
	end
end
local v_u_363 = setmetatable({}, {
	["__mode"] = "k"
})
local function v_u_377(p364, p365) -- name: animasiGendong
	-- upvalues: (copy) v_u_34, (copy) v_u_12, (copy) v_u_5, (copy) v_u_363, (copy) v_u_68, (copy) v_u_80
	local v366 = v_u_34.Idle
	local v367 = p364 % v_u_12.SENYUM_SIKLUS < v_u_12.SENYUM_LAMA
	local v368 = CFrame.new(v_u_34.Jump.b.Wajah_Senang[20].Position * v_u_12.SKALA_GENDONG)
	for _, v369 in ipairs(v_u_5:GetTagged(v_u_12.TAG_GENDONG)) do
		local v370 = v369.PrimaryPart
		if not v370 or (v370.Position - p365).Magnitude >= v_u_12.ANIM_JARAK then
			continue
		end
		local v371 = v_u_363[v369]
		if not v371 then
			v371 = v_u_68(v370)
			v_u_363[v369] = v371
		end
		local v372 = p364 % v366.len
		local v373 = v_u_12.SKALA_GENDONG
		for v374, v375 in pairs(v371) do
			local v376 = v_u_80(v366, v374, v372)
			if v373 ~= 1 then
				v376 = v376.Rotation + v376.Position * v373
			end
			v375.Transform = v376
		end
		if not v367 then
			break
		end
		if v371.Wajah_Senang then
			v371.Wajah_Senang.Transform = v368
		end
		if not v371.Wajah_Tidur then
			break
		end
		v371.Wajah_Tidur.Transform = CFrame.identity
	end
end
local v_u_378 = setmetatable({}, {
	["__mode"] = "k"
})
local function v_u_421(p379, p380, p381) -- name: animasiGerbong
	-- upvalues: (copy) v_u_34, (copy) v_u_12, (copy) v_u_5, (copy) v_u_378, (copy) v_u_68, (copy) v_u_80
	if p381 > 0 then
		local v382 = v_u_34.Idle
		local v383 = v_u_12.GOYANG_MAKS
		for _, v384 in ipairs(v_u_5:GetTagged(v_u_12.TAG_DOMBA_GERBONG)) do
			local v385 = v384.PrimaryPart
			local v386
			if v385 then
				v386 = v385:FindFirstChild("LasDomba")
			else
				v386 = v385
			end
			local v387
			if v386 then
				v387 = v386.Part0
			else
				v387 = v386
			end
			if not v387 or (v385.Position - p380).Magnitude >= v_u_12.ANIM_JARAK then
				continue
			end
			local v388 = v_u_378[v384]
			if not v388 then
				v388 = {
					["seed"] = nil,
					["skala"] = nil,
					["dasar"] = nil,
					["h"] = nil,
					["bones"] = nil,
					["p"] = 0,
					["vp"] = 0,
					["r"] = 0,
					["vr"] = 0,
					["y"] = 0,
					["vy"] = 0,
					["acc"] = Vector3.new(0, 0, 0),
					["seed"] = v384:GetAttribute("Seed") or 0,
					["skala"] = v384:GetAttribute("Skala") or v_u_12.SKALA_GERBONG,
					["dasar"] = v386:GetAttribute("C0Dasar") or v386.C0,
					["h"] = v385.Size.Y,
					["bones"] = v_u_68(v385)
				}
				v_u_378[v384] = v388
			end
			local v389 = v387.AssemblyLinearVelocity
			if v388.vLalu then
				local v390 = v387.CFrame:VectorToObjectSpace((v389 - v388.vLalu) / p381)
				local v391 = v388.acc
				local v392 = p381 * 12
				v388.acc = v391:Lerp(v390, (math.min(1, v392)))
			end
			v388.vLalu = v389
			local v393 = v388.p
			local v394 = v388.vp
			local v395 = -v388.acc.Z * v_u_12.GOYANG_CONDONG
			local v396 = -v383
			local v397 = v394 + ((math.clamp(v395, v396, v383) - v393) * v_u_12.GOYANG_PEGAS - v394 * v_u_12.GOYANG_REDAM) * p381
			v388.p = v393 + v397 * p381
			v388.vp = v397
			local v398 = v388.r
			local v399 = v388.vr
			local v400 = v388.acc.X * v_u_12.GOYANG_CONDONG
			local v401 = -v383
			local v402 = v399 + ((math.clamp(v400, v401, v383) - v398) * v_u_12.GOYANG_PEGAS - v399 * v_u_12.GOYANG_REDAM) * p381
			v388.r = v398 + v402 * p381
			v388.vr = v402
			local v403 = v388.y
			local v404 = v388.vy
			local v405 = -v388.acc.Y * 0.004
			local v406 = v404 + ((math.clamp(v405, -0.12, 0.12) * v388.h - v403) * v_u_12.GOYANG_PEGAS - v404 * v_u_12.GOYANG_REDAM) * p381
			v388.y = v403 + v406 * p381
			v388.vy = v406
			local v407 = p379 + v388.seed
			local v408 = v407 * 2.6
			local v409 = math.sin(v408) * 0.02 * v388.h
			local v410 = v407 * 0.55
			local v411 = math.sin(v410) * 0.10471975511965978
			local v412 = v407 * 1.7
			local v413 = math.sin(v412) * 0.04363323129985824
			local v414 = v388.h / 2
			v386.C0 = v388.dasar * CFrame.new(0, -v414, 0) * CFrame.Angles(v388.p, v411, v388.r + v413) * CFrame.new(0, v414 + v388.y + v409, 0)
			local v415 = v388.bones
			local v416 = v407 % v382.len
			local v417 = v388.skala
			for v418, v419 in pairs(v415) do
				local v420 = v_u_80(v382, v418, v416)
				if v417 ~= 1 then
					v420 = v420.Rotation + v420.Position * v417
				end
				v419.Transform = v420
			end
			if v407 % v_u_12.SENYUM_SIKLUS >= v_u_12.SENYUM_LAMA or not v388.bones.Wajah_Senang then
				break
			end
			v388.bones.Wajah_Senang.Transform = CFrame.new(v_u_34.Jump.b.Wajah_Senang[20].Position * v388.skala)
			if not v388.bones.Wajah_Tidur then
				break
			end
			v388.bones.Wajah_Tidur.Transform = CFrame.identity
		end
	end
end
local v_u_422 = setmetatable({}, {
	["__mode"] = "k"
})
local function v_u_429() -- name: suaraGendong
	-- upvalues: (copy) v_u_5, (copy) v_u_12, (copy) v_u_422, (copy) v_u_92, (copy) v_u_107
	for _, v423 in ipairs(v_u_5:GetTagged(v_u_12.TAG_GENDONG)) do
		local v424 = v423.PrimaryPart
		if not v424 then
			continue
		end
		local v425 = v_u_422[v423]
		if not v425 then
			v425 = {
				["seed"] = v_u_92:NextInteger(1, 1000000)
			}
			v_u_422[v423] = v425
		end
		v_u_107(v425, v424, v425.seed, 0, v_u_12.JEDA_GENDONG_MIN, v_u_12.JEDA_GENDONG_MAX)
	end
	for _, v426 in ipairs(v_u_5:GetTagged(v_u_12.TAG_DOMBA_GERBONG)) do
		local v427 = v426.PrimaryPart
		if not v427 then
			continue
		end
		local v428 = v_u_422[v426]
		if not v428 then
			v428 = {
				["seed"] = v_u_92:NextInteger(1, 1000000)
			}
			v_u_422[v426] = v428
		end
		v_u_107(v428, v427, v428.seed, 0.5, v_u_12.JEDA_DEKAT_MIN, v_u_12.JEDA_DEKAT_MAX)
	end
end
local v_u_430 = {}
local function v_u_442() -- name: suaraDekat
	-- upvalues: (copy) v_u_1, (copy) v_u_12, (copy) v_u_107, (copy) v_u_32, (ref) v_u_360, (copy) v_u_430
	local v_u_431 = {}
	for _, v432 in ipairs(v_u_1:GetPlayers()) do
		local v433 = v432.Character
		if v433 then
			v433 = v432.Character:FindFirstChild("HumanoidRootPart")
		end
		if not v433 then
			continue
		end
		v_u_431[#v_u_431 + 1] = v433.Position
	end
	local function v439(p434, p435, p436) -- name: periksa
		-- upvalues: (copy) v_u_431, (ref) v_u_12, (ref) v_u_107
		local v437 = false
		for _, v438 in ipairs(v_u_431) do
			if (v438 - p435.Position).Magnitude > v_u_12.JARAK_DEKAT then
				continue
			end
			v437 = true
		end
		if v437 and not p434.adaDekat then
			v_u_107(p434, p435, p436, 0.8, v_u_12.JEDA_DEKAT_MIN, v_u_12.JEDA_DEKAT_MAX)
		end
		p434.adaDekat = v437
	end
	for _, v440 in pairs(v_u_32) do
		for _, v441 in pairs(v440.domba) do
			if not v441.model then
				continue
			end
			v439(v441, v441.part, v441.seed)
		end
	end
	if v_u_360 and v_u_360.Parent then
		v439(v_u_430, v_u_360, 7)
	end
end
function v_u_18.GendongDariMenu(_, p443) -- name: GendongDariMenu
	-- upvalues: (ref) v_u_33, (ref) v_u_20, (ref) v_u_21
	if not v_u_33 and type(p443) == "string" then
		v_u_33 = true
		v_u_20:GendongDomba(p443):andThen(function(p444)
			-- upvalues: (ref) v_u_33, (ref) v_u_21
			v_u_33 = false
			if not (p444 and p444.ok) then
				local v445 = p444 and p444.msg or "Gagal menggendong domba."
				if v_u_21 and v_u_21.Notify then
					local v446 = v_u_21.Notify
					pcall(v446, "Kandang", v445, "fail")
				end
			end
		end):catch(function(p447)
			-- upvalues: (ref) v_u_33
			v_u_33 = false
			warn("[TernakController] GendongDomba:", p447)
		end)
	end
end
local function v_u_463(p448) -- name: dombaDiLayar
	-- upvalues: (copy) v_u_16, (copy) v_u_32, (copy) v_u_17
	local v449 = v_u_16:GetAttribute("Ternak_Kandang")
	local v450
	if v449 and v449 ~= "" then
		v450 = v_u_32[v449] or nil
	else
		v450 = nil
	end
	if not v450 then
		return nil
	end
	local v451 = v_u_17.ViewportSize.Y
	local v452 = v_u_17.FieldOfView
	local v453 = math.rad(v452) / 2
	local v454 = v451 / (math.tan(v453) * 2)
	local v455 = nil
	local v456 = nil
	for _, v457 in pairs(v450.domba) do
		local v458 = v457.part
		if not (v458 and v458.Parent) then
			continue
		end
		local v459, v460 = v_u_17:WorldToViewportPoint(v458.Position)
		if not v460 or v459.Z <= 0 then
			continue
		end
		local v461 = (Vector2.new(v459.X, v459.Y) - Vector2.new(p448.X, p448.Y)).Magnitude
		local v462 = v458.Size.Y * 0.55 / v459.Z * v454
		if v461 > math.max(28, v462) or v455 and v461 >= v455 then
			continue
		end
		v456 = v457
		v455 = v461
	end
	return v456
end
local function v_u_471(p464) -- name: bukaMenuDomba
	-- upvalues: (copy) v_u_16
	local v_u_465 = v_u_16:FindFirstChild("PlayerGui")
	if v_u_465 then
		v_u_465 = v_u_465:FindFirstChild("CharacterMenu")
	end
	if v_u_465 then
		v_u_465 = v_u_465:FindFirstChild("CharacterMenuController")
	end
	if v_u_465 then
		v_u_465 = v_u_465:FindFirstChild("CharacterMenuFunction")
	end
	if v_u_465 then
		local v_u_466 = p464.part
		local v_u_467 = p464.rec.i
		task.spawn(function()
			-- upvalues: (copy) v_u_465, (copy) v_u_466, (copy) v_u_467
			local function v468()
				-- upvalues: (ref) v_u_465, (ref) v_u_466, (ref) v_u_467
				v_u_465:Invoke("ShowDomba", v_u_466, v_u_467)
			end
			local v469, v470 = pcall(v468)
			if not v469 then
				warn("[TernakController] menu domba:", v470)
			end
		end)
	else
		warn("[TernakController] CharacterMenu tidak ditemukan")
	end
end
local v_u_472 = {
	["id"] = nil,
	["t"] = 0
}
local function v_u_481(p473, p474) -- name: klikLayar
	-- upvalues: (copy) v_u_463, (copy) v_u_472, (copy) v_u_16, (copy) v_u_12, (ref) v_u_21, (copy) v_u_471
	local v475 = v_u_463(p473)
	if v475 then
		p474 = v475
	elseif p474 then
		p474 = v_u_463(p474)
	end
	if p474 then
		local v476 = p474.rec.i
		local v477 = os.clock()
		if v_u_472.id == v476 and v477 - v_u_472.t <= 0.45 then
			v_u_472.id = nil
			local v478 = v_u_16.Character
			if v478 then
				v478 = v478:FindFirstChild("HumanoidRootPart")
			end
			if v478 and (v478.Position - p474.part.Position).Magnitude > v_u_12.GENDONG_JARAK + 6 then
				if v_u_21 and v_u_21.Notify then
					local v479 = v_u_21.Notify
					pcall(v479, "Kandang", "Dekati dombanya dulu.", "fail")
				end
			else
				v_u_471(p474)
			end
		else
			local v480 = v_u_472
			v_u_472.id = v476
			v480.t = v477
			return
		end
	else
		v_u_472.id = nil
		return
	end
end
function v_u_18.KnitStart(_) -- name: KnitStart
	-- upvalues: (ref) v_u_20, (copy) v_u_10, (ref) v_u_21, (copy) v_u_2, (ref) v_u_27, (ref) v_u_22, (ref) v_u_23, (ref) v_u_24, (ref) v_u_25, (copy) v_u_64, (ref) v_u_26, (ref) v_u_28, (copy) v_u_16, (copy) v_u_231, (copy) v_u_6, (copy) v_u_18, (copy) v_u_30, (ref) v_u_31, (copy) v_u_191, (copy) v_u_203, (copy) v_u_12, (copy) v_u_19, (ref) v_u_327, (copy) v_u_14, (copy) v_u_15, (copy) v_u_277, (copy) v_u_4, (copy) v_u_17, (copy) v_u_32, (copy) v_u_151, (copy) v_u_148, (copy) v_u_377, (copy) v_u_421, (ref) v_u_359, (ref) v_u_360, (copy) v_u_34, (copy) v_u_80, (copy) v_u_8, (copy) v_u_481, (copy) v_u_9, (copy) v_u_326, (copy) v_u_358, (copy) v_u_429, (copy) v_u_442, (copy) v_u_318, (copy) v_u_362, (copy) v_u_263
	v_u_20 = v_u_10.GetService("TernakService")
	local function v482()
		-- upvalues: (ref) v_u_21, (ref) v_u_10
		v_u_21 = v_u_10.GetController("NotifController")
	end
	pcall(v482)
	local v483 = v_u_2.NKSystem:WaitForChild("Assets"):WaitForChild("Ternak", 30)
	v_u_27 = v483
	v483 = v483
	if v483 then
		local v484 = v483:WaitForChild("Domba", 30)
	end
	v_u_22 = v484
	v483 = v483
	if v483 then
		local v485 = v483:WaitForChild("Kotoran", 30)
	end
	v_u_23 = v485
	v483 = v483
	local v486
	if v483 then
		v486 = v483:WaitForChild("LaparBillboard", 30)
	else
		v486 = v483
	end
	v_u_24 = v486
	local v487 = v483
	if v487 then
		v487 = v483:WaitForChild("StokPakan", 30)
	end
	v_u_25 = v487
	if v_u_22 and (v_u_23 and v_u_24) then
		v_u_64()
		v_u_26 = Instance.new("Folder")
		v_u_26.Name = "TernakLokal"
		v_u_26.Parent = workspace
		v_u_28 = v_u_16:WaitForChild("PlayerGui"):WaitForChild("TernakUI", 30)
		if v_u_28 then
			local v488 = v_u_231
			local v489, v490 = pcall(v488)
			if not v489 then
				warn("[TernakController] setupUI gagal:", v490)
				v_u_28 = nil
			end
		else
			warn("[TernakController] TernakUI tidak ditemukan di PlayerGui")
		end
		v_u_6.PromptTriggered:Connect(function(p491)
			-- upvalues: (ref) v_u_18
			if p491.Name == "BeliDombaPrompt" then
				v_u_18:BukaToko()
			end
		end)
		v_u_16.AttributeChanged:Connect(function(p492)
			-- upvalues: (ref) v_u_30, (ref) v_u_31, (ref) v_u_191, (ref) v_u_203, (ref) v_u_20, (ref) v_u_12, (ref) v_u_16, (ref) v_u_19
			if string.find(p492, "^Ternak_") then
				if v_u_30.Toko and v_u_31 == v_u_30.Toko then
					v_u_191()
					v_u_203()
					if p492 ~= "Ternak_Kado" then
						local v_u_493 = v_u_30.Toko.Content.Cards.Card_Domba
						v_u_20:Saldo():andThen(function(p494)
							-- upvalues: (ref) v_u_12, (ref) v_u_16, (copy) v_u_493, (ref) v_u_19
							if p494 then
								local v495 = v_u_12.TahapBeli(v_u_16:GetAttribute("Ternak_Jumlah") or 0)
								if v495 then
									if v495.gold then
										v_u_493.SaldoLbl.Text = "Punyamu: " .. p494.gold .. " gold"
										v_u_493.SaldoLbl.TextColor3 = p494.gold >= v495.gold and v_u_19.Sub or v_u_19.Red
									else
										v_u_493.SaldoLbl.Text = "Punyamu: " .. p494.kunci .. " kunci \226\128\162 " .. v_u_12.Rp(p494.uang)
										v_u_493.SaldoLbl.TextColor3 = p494.kunci >= v495.kunci and (p494.uang >= v495.uang and v_u_19.Sub) or v_u_19.Red
									end
								else
									v_u_493.SaldoLbl.Text = ""
									return
								end
							else
								return
							end
						end):catch(warn)
						return
					end
				end
			elseif p492 == "LB_Emas" and (v_u_30.Toko and v_u_31 == v_u_30.Toko) then
				local v_u_496 = v_u_30.Toko.Content.Cards.Card_Domba
				v_u_20:Saldo():andThen(function(p497)
					-- upvalues: (ref) v_u_12, (ref) v_u_16, (copy) v_u_496, (ref) v_u_19
					if p497 then
						local v498 = v_u_12.TahapBeli(v_u_16:GetAttribute("Ternak_Jumlah") or 0)
						if v498 then
							if v498.gold then
								v_u_496.SaldoLbl.Text = "Punyamu: " .. p497.gold .. " gold"
								v_u_496.SaldoLbl.TextColor3 = p497.gold >= v498.gold and v_u_19.Sub or v_u_19.Red
							else
								v_u_496.SaldoLbl.Text = "Punyamu: " .. p497.kunci .. " kunci \226\128\162 " .. v_u_12.Rp(p497.uang)
								v_u_496.SaldoLbl.TextColor3 = p497.kunci >= v498.kunci and (p497.uang >= v498.uang and v_u_19.Sub) or v_u_19.Red
							end
						else
							v_u_496.SaldoLbl.Text = ""
							return
						end
					else
						return
					end
				end):catch(warn)
			end
		end)
		v_u_16.CharacterAdded:Connect(function()
			-- upvalues: (ref) v_u_327
			v_u_327 = nil
		end)
		v_u_20.KotoranDiambil:Connect(function(p499, p500)
			-- upvalues: (ref) v_u_14, (ref) v_u_15, (ref) v_u_277
			if typeof(p499) == "Vector3" then
				if v_u_14 and v_u_15 then
					local v501 = v_u_15.play
					pcall(v501, "placed")
				end
				v_u_277(p499, p500 == true)
			end
		end)
		local v_u_502 = 0
		v_u_4.RenderStepped:Connect(function(p503)
			-- upvalues: (ref) v_u_17, (ref) v_u_12, (ref) v_u_32, (ref) v_u_151, (ref) v_u_148, (ref) v_u_377, (ref) v_u_421, (ref) v_u_502, (ref) v_u_359, (ref) v_u_360, (ref) v_u_34, (ref) v_u_80
			local v504 = workspace:GetServerTimeNow()
			local v505 = os.clock()
			local v506 = v_u_17.CFrame.Position
			local v507 = v_u_12.RENDER_JARAK
			for _, v508 in pairs(v_u_32) do
				for _, v509 in pairs(v508.domba) do
					local v510 = v508.cf.Position
					local v511 = v508.cf
					local v512 = v509.rx
					local v513 = v509.rz
					local v514 = (v510 + v511:VectorToWorldSpace((Vector3.new(v512, 0, v513))) - v506).Magnitude
					if v507 * 1.15 < v514 then
						if v509.model then
							if v509.model then
								v509.model:Destroy()
							end
							v509.model = nil
							v509.part = nil
							v509.bones = nil
							v509.lapar = nil
							v509.prompt = nil
							v509.kA = nil
							v509.tA = nil
							v509.kB = nil
							v509.tB = nil
							v509.fade = nil
							v509.yawTampil = nil
							v509.last = nil
						end
					elseif v514 <= v507 and not v509.model then
						v_u_151(v509)
					end
					if not v509.model or v509.next > v505 then
						continue
					end
					v509.next = v505 + (v514 <= v_u_12.ANIM_JARAK and 0 or 0.1)
					v_u_148(v509, v504, v505)
				end
			end
			v_u_377(v504, v506)
			v_u_421(v504, v506, (math.min(p503, 0.03333333333333333)))
			v_u_502 = v_u_502 + p503
			if v_u_502 >= 0.05 then
				v_u_502 = 0
				if v_u_359 and (v_u_360.Parent and (v_u_360.Position - v506).Magnitude < v_u_12.RENDER_JARAK) then
					local v515 = v_u_34.Idle
					local v516 = v_u_359
					local v517 = v504 % v515.len
					for v518, v519 in pairs(v516) do
						v519.Transform = v_u_80(v515, v518, v517)
					end
				end
			end
		end)
		v_u_8.InputBegan:Connect(function(p520, p521)
			-- upvalues: (ref) v_u_481, (ref) v_u_8
			if not p521 and p520.UserInputType == Enum.UserInputType.MouseButton1 then
				v_u_481(v_u_8:GetMouseLocation())
			end
		end)
		v_u_8.TouchTap:Connect(function(p522, p523)
			-- upvalues: (ref) v_u_481, (ref) v_u_9
			if not p523 and p522[1] then
				v_u_481(p522[1] + v_u_9:GetGuiInset(), p522[1])
			end
		end)
		task.spawn(function()
			-- upvalues: (ref) v_u_2, (ref) v_u_326
			local v524 = v_u_2:WaitForChild("TernakState", 120)
			if v524 then
				for _, v525 in ipairs(v524:GetChildren()) do
					v_u_326(v525)
				end
				v524.ChildAdded:Connect(v_u_326)
			else
				warn("[TernakController] TernakState tidak muncul")
			end
		end)
		task.spawn(function()
			-- upvalues: (ref) v_u_358, (ref) v_u_429, (ref) v_u_442, (ref) v_u_16, (ref) v_u_32, (ref) v_u_318, (ref) v_u_362, (ref) v_u_17, (ref) v_u_12, (ref) v_u_263
			local v526 = 0
			while true do
				task.wait(0.25)
				v_u_358()
				v_u_429()
				v_u_442()
				local v527 = v_u_16:GetAttribute("Ternak_Kandang")
				local v528
				if v527 and v527 ~= "" then
					v528 = v_u_32[v527] or nil
				else
					v528 = nil
				end
				if v528 then
					v_u_318(v528)
				end
				v526 = v526 + 1
				if v526 < 4 then
					continue
				end
				v_u_362()
				local v529 = v_u_17.CFrame.Position
				v526 = 0
				for _, v530 in pairs(v_u_32) do
					v_u_318(v530)
					local v531 = (v530.cf.Position - v529).Magnitude < v_u_12.RENDER_JARAK + 60
					if v531 == v530.dekat then
						continue
					end
					v530.dekat = v531
					v_u_263(v530)
				end
			end
		end)
	else
		warn("[TernakController] aset domba atau kotoran tidak ditemukan")
	end
end
return v_u_18

--- ReplicatedStorage.NKSystem.Config.TernakConfig ---
local v_u_71 = {
	["MAKS_DOMBA"] = 15,
	["MAKS_TOTAL"] = 18,
	["IKON_DOMBA"] = "rbxassetid://99078595153067",
	["TAHAP_BELI"] = {
		{
			["sampai"] = 3,
			["jumlah"] = 1,
			["uang"] = 1000000,
			["kunci"] = 5
		},
		{
			["sampai"] = 8,
			["jumlah"] = 5,
			["gold"] = 5
		},
		{
			["sampai"] = 15,
			["jumlah"] = 7,
			["gold"] = 10
		}
	},
	["NATAL_BUKA"] = true,
	["NATAL_HARGA_KADO"] = 500,
	["NATAL_MAKS_BELI"] = 3,
	["IKON_DOMBA_NATAL"] = "rbxassetid://80258709931608",
	["KRISTAL_PELUANG"] = 0.04,
	["KRISTAL_MILI"] = 500,
	["IKON_KRISTAL"] = "rbxassetid://129916921251183",
	["SKALA_GENDONG"] = 0.62,
	["OFFSET_GENDONG"] = CFrame.new(0, 0.1, -1.8),
	["ANIM_GENDONG"] = "rbxassetid://91502372776022",
	["NAMA_GENDONG"] = "DombaGendong",
	["TAG_GENDONG"] = "DombaGendong",
	["GENDONG_JARAK"] = 8,
	["SKALA_GERBONG"] = 0.55,
	["TAG_DOMBA_GERBONG"] = "DombaGerbong",
	["GOYANG_CONDONG"] = 0.012,
	["GOYANG_MAKS"] = 0.32,
	["GOYANG_PEGAS"] = 95,
	["GOYANG_REDAM"] = 6,
	["SENYUM_SIKLUS"] = 6,
	["SENYUM_LAMA"] = 2.2,
	["TEPI"] = 6,
	["JARAK_PALUNG"] = 10,
	["RADIUS_JELAJAH"] = 12,
	["SIKLUS"] = 26,
	["KECEPATAN"] = 1.4,
	["LANGKAH_KLIP"] = 1.18,
	["PUDAR"] = 0.25,
	["LAMA_LOMPAT"] = 1.5,
	["LAMA_DUDUK"] = 1,
	["SUARA"] = "rbxassetid://9113443034",
	["NADA_MIN"] = 0.88,
	["NADA_MAX"] = 1.18,
	["VOLUME_MIN"] = 0.55,
	["VOLUME_MAX"] = 0.85,
	["SUARA_JAUH"] = 70,
	["JARAK_DEKAT"] = 14,
	["JEDA_DEKAT_MIN"] = 8,
	["JEDA_DEKAT_MAX"] = 15,
	["JEDA_GENDONG_MIN"] = 7,
	["JEDA_GENDONG_MAX"] = 14,
	["PAKAN_PER_PORSI"] = 5,
	["PAKAN_MAKS"] = 100,
	["GUMPALAN"] = {
		["Wortel"] = 1,
		["Tomat"] = 2,
		["Cabai"] = 3
	},
	["KENYANG"] = 60,
	["PUP_AWAL"] = { 15, 25 },
	["JEDA_PUP"] = { 12, 18 },
	["LAMA_MAKAN"] = 6,
	["KECEPATAN_MAKAN"] = 2.8,
	["JARAK_MAKAN"] = 3.5,
	["ANTAR_MAKAN"] = 4.2,
	["TEMPAT_MAKAN"] = 3,
	["TUNDUK_MAKAN"] = 28,
	["JARAK_PUP"] = 2,
	["ACAK_PUP"] = 0.7,
	["KOTORAN_MAKS"] = 150,
	["MAKS_TAS"] = 2000,
	["ISI_JARAK"] = 14,
	["AMBIL_JARAK"] = 8,
	["AMBIL_HOLD"] = 0.2,
	["LONCAT_WAKTU"] = 0.45,
	["SKALA_KOTORAN"] = 1.25,
	["UKURAN_TANGAN"] = 1,
	["TINGGI_RUMPUT"] = 0.85,
	["TINGGI_RUMPUT_MIN"] = 0.15,
	["IKON_KOTORAN"] = "rbxassetid://105527528904718",
	["WARNA_RUMPUT"] = Color3.fromRGB(128, 190, 74),
	["RENDER_JARAK"] = 220,
	["ANIM_JARAK"] = 70,
	["TahapBeli"] = function(p1) -- name: TahapBeli
		-- upvalues: (copy) v_u_71
		for _, v2 in ipairs(v_u_71.TAHAP_BELI) do
			if p1 >= v2.sampai then
				continue
			end
			return v2
		end
		return nil
	end,
	["Jepit"] = function(p3, p4, p5, p6) -- name: Jepit
		-- upvalues: (copy) v_u_71
		local v7 = p5.X / 2 - v_u_71.TEPI
		local v8 = p5.Z / 2 - v_u_71.TEPI
		local v9 = -v7
		local v10 = math.clamp(p3, v9, v7)
		local v11 = -v8
		local v12 = math.clamp(p4, v11, v8)
		if p6 then
			for _, v13 in ipairs(typeof(p6) == "Vector3" and ({ p6 } or p6) or p6) do
				local v14 = v10 - v13.X
				local v15 = v12 - v13.Z
				local v16 = v14 * v14 + v15 * v15
				local v17 = math.sqrt(v16)
				if v17 >= v_u_71.JARAK_PALUNG then
					continue
				end
				if v17 < 0.01 then
					v14 = 1
					v17 = 1
					v15 = 0
				end
				local v18 = v13.X + v14 / v17 * v_u_71.JARAK_PALUNG
				local v19 = -v7
				v10 = math.clamp(v18, v19, v7)
				local v20 = v13.Z + v15 / v17 * v_u_71.JARAK_PALUNG
				local v21 = -v8
				v12 = math.clamp(v20, v21, v8)
			end
		end
		return v10, v12
	end,
	["Titik"] = function(p22, p23, p24, p25, p26, p27) -- name: Titik
		-- upvalues: (copy) v_u_71
		local v28 = Random.new((p22 * 131 + p23 * 7919 + 3) % 2147483647)
		local v29 = v28:NextNumber(0, 6.283185307179586)
		local v30 = v_u_71.RADIUS_JELAJAH
		local v31 = v28:NextNumber()
		local v32 = v30 * math.sqrt(v31)
		return v_u_71.Jepit(p24 + math.cos(v29) * v32, p25 + math.sin(v29) * v32, p26, p27)
	end,
	["Jadwal"] = function(p33, p34, p35) -- name: Jadwal
		-- upvalues: (copy) v_u_71
		local v36 = Random.new((p33 * 131 + p34 * 7919 + 17) % 2147483647)
		local v37 = v_u_71.SIKLUS
		local v38 = {}
		local v39 = 0
		local v40 = p35 / v_u_71.KECEPATAN
		local v41 = v37 - 2
		local v42 = math.min(v40, v41)
		local v43 = v_u_71.KECEPATAN / v_u_71.LANGKAH_KLIP
		if v42 > 0.01 then
			local v44 = {
				["clip"] = "Walk",
				["mulai"] = nil,
				["durasi"] = nil,
				["rate"] = nil,
				["balik"] = false,
				["mulai"] = v39,
				["durasi"] = v42,
				["rate"] = v43 or 1
			}
			v38[#v38 + 1] = v44
			v39 = v39 + v42
		end
		local v45 = v37 - v39
		local v46 = v36:NextNumber()
		if v46 < 0.4 or v45 < 6 then
			if v45 > 0.01 then
				local v47 = {
					["clip"] = "Idle",
					["mulai"] = nil,
					["durasi"] = nil,
					["rate"] = 1,
					["balik"] = false,
					["mulai"] = v39,
					["durasi"] = v45
				}
				v38[#v38 + 1] = v47
				v39 = v39 + v45
			end
		elseif v46 < 0.62 then
			local v48, v49, v50 = v36:NextNumber(0.5, 1.5)
			if v48 > 0.01 then
				v38[#v38 + 1] = {
					["clip"] = "Idle",
					["mulai"] = nil,
					["durasi"] = nil,
					["rate"] = nil,
					["balik"] = nil,
					["mulai"] = v39,
					["durasi"] = v48,
					["rate"] = v49 or 1,
					["balik"] = v50 == true
				}
				v39 = v39 + v48
			end
			local v51 = v_u_71.LAMA_LOMPAT
			if v51 > 0.01 then
				v38[#v38 + 1] = {
					["clip"] = "Jump",
					["mulai"] = nil,
					["durasi"] = nil,
					["rate"] = 1,
					["balik"] = false,
					["mulai"] = v39,
					["durasi"] = v51
				}
				v39 = v39 + v51
			end
			if v36:NextNumber() < 0.5 then
				v38[#v38 + 1] = {
					["clip"] = "Idle",
					["mulai"] = nil,
					["durasi"] = 0.4,
					["rate"] = 1,
					["balik"] = false,
					["mulai"] = v39
				}
				v39 = v39 + 0.4
				local v52 = v_u_71.LAMA_LOMPAT
				if v52 > 0.01 then
					local v53 = {
						["clip"] = "Jump",
						["mulai"] = nil,
						["durasi"] = nil,
						["rate"] = 1,
						["balik"] = false,
						["mulai"] = v39,
						["durasi"] = v52
					}
					v38[#v38 + 1] = v53
					v39 = v39 + v52
				end
			end
			local v54 = v37 - v39
			if v54 > 0.01 then
				local v55 = {
					["clip"] = "Idle",
					["mulai"] = nil,
					["durasi"] = nil,
					["rate"] = 1,
					["balik"] = false,
					["mulai"] = v39,
					["durasi"] = v54
				}
				v38[#v38 + 1] = v55
				v39 = v39 + v54
			end
		else
			local v56 = v_u_71.LAMA_DUDUK
			if v56 > 0.01 then
				local v57 = {
					["clip"] = "Sit",
					["mulai"] = nil,
					["durasi"] = nil,
					["rate"] = 1,
					["balik"] = false,
					["mulai"] = v39,
					["durasi"] = v56
				}
				v38[#v38 + 1] = v57
				v39 = v39 + v56
			end
			local v58 = v45 - v_u_71.LAMA_DUDUK * 2
			if v58 > 0.01 then
				v38[#v38 + 1] = {
					["clip"] = "Rest",
					["mulai"] = nil,
					["durasi"] = nil,
					["rate"] = 1,
					["balik"] = false,
					["mulai"] = v39,
					["durasi"] = v58
				}
				v39 = v39 + v58
			end
			local v59 = v_u_71.LAMA_DUDUK
			if v59 > 0.01 then
				v38[#v38 + 1] = {
					["clip"] = "Sit",
					["mulai"] = nil,
					["durasi"] = nil,
					["rate"] = 1,
					["balik"] = true,
					["mulai"] = v39,
					["durasi"] = v59
				}
				v39 = v39 + v59
			end
		end
		return v38
	end,
	["Siapkan"] = function(p60, p61, p62) -- name: Siapkan
		-- upvalues: (copy) v_u_71
		local v63 = p60.s
		local v64 = tonumber(v63) or 1
		local v65, v66 = v_u_71.Jepit(p60.x or 0, p60.z or 0, p61, p62)
		local v67 = v64 % 1000 / 1000 * v_u_71.SIKLUS
		local v68 = {
			["rec"] = nil,
			["seed"] = nil,
			["rx"] = nil,
			["rz"] = nil,
			["off"] = nil,
			["ukuran"] = nil,
			["palung"] = nil,
			["n0"] = nil,
			["yaw0"] = nil,
			["siklus"] = -1,
			["rec"] = p60,
			["seed"] = v64,
			["rx"] = v65,
			["rz"] = v66,
			["off"] = v67,
			["ukuran"] = p61,
			["palung"] = p62
		}
		local v69 = ((p60.t or 0) + v67) / v_u_71.SIKLUS
		v68.n0 = math.floor(v69)
		local v70 = v64 % 360
		v68.yaw0 = math.rad(v70)
		return v68
	end
}
local function v_u_83(p72, p73) -- name: yawSiklus
	-- upvalues: (copy) v_u_71, (copy) v_u_83
	if p73 <= p72.n0 then
		return p72.yaw0
	end
	local v74 = p73 - 1
	local v75, v76
	if v74 <= p72.n0 then
		v75 = p72.rx
		v76 = p72.rz
	else
		v75, v76 = v_u_71.Titik(p72.seed, v74, p72.rx, p72.rz, p72.ukuran, p72.palung)
	end
	local v77, v78
	if p73 <= p72.n0 then
		v77 = p72.rx
		v78 = p72.rz
	else
		v77, v78 = v_u_71.Titik(p72.seed, p73, p72.rx, p72.rz, p72.ukuran, p72.palung)
	end
	local v79 = v77 - v75
	local v80 = v78 - v76
	if v79 * v79 + v80 * v80 < 0.01 then
		return v_u_83(p72, p73 - 1)
	end
	local v81 = -v79
	local v82 = -v80
	return math.atan2(v81, v82)
end
local function v_u_97(p84, p85) -- name: hitungSiklus
	-- upvalues: (copy) v_u_71, (copy) v_u_83
	p84.siklus = p85
	local v86 = p85 - 1
	local v87, v88
	if v86 <= p84.n0 then
		v87 = p84.rx
		v88 = p84.rz
	else
		v87, v88 = v_u_71.Titik(p84.seed, v86, p84.rx, p84.rz, p84.ukuran, p84.palung)
	end
	p84.ax = v87
	p84.az = v88
	local v89, v90
	if p85 <= p84.n0 then
		v89 = p84.rx
		v90 = p84.rz
	else
		v89, v90 = v_u_71.Titik(p84.seed, p85, p84.rx, p84.rz, p84.ukuran, p84.palung)
	end
	p84.bx = v89
	p84.bz = v90
	p84.yawA = v_u_83(p84, p85 - 1)
	p84.yawB = v_u_83(p84, p85)
	local v91 = p84.bx - p84.ax
	local v92 = p84.bz - p84.az
	local v93 = v_u_71.Jadwal
	local v94 = p84.seed
	local v95 = v91 * v91 + v92 * v92
	p84.seg = v93(v94, p85, (math.sqrt(v95)))
	local v96 = p84.seg[1]
	p84.jalan = v96 and v96.clip == "Walk" and (v96.durasi or 0) or 0
end
local function v_u_114(p98, p99) -- name: hitungPulang
	-- upvalues: (copy) v_u_71
	if p98.plgKunci == p99.t0 then
		return p98.plg
	end
	local v100 = v_u_71.SIKLUS
	local v101 = (p99.t1 + p98.off) / v100
	local v102 = math.floor(v101)
	local v103 = nil
	for v104 = v102, v102 + 8 do
		local v105, v106
		if v104 <= p98.n0 then
			v105 = p98.rx
			v106 = p98.rz
		else
			v105, v106 = v_u_71.Titik(p98.seed, v104, p98.rx, p98.rz, p98.ukuran, p98.palung)
		end
		local v107 = v105 - p99.px
		local v108 = v106 - p99.pz
		local v109 = v107 * v107 + v108 * v108
		local v110 = math.sqrt(v109) / v_u_71.KECEPATAN
		local v111 = (v104 + 1) * v100 - p98.off
		if v111 - p99.t1 < v110 + 0.5 and v104 ~= v102 + 8 then
			continue
		end
		v103 = {
			["qx"] = v105,
			["qz"] = v106,
			["dx"] = v107,
			["dz"] = v108,
			["j"] = v110,
			["akhir"] = v111
		}
		local v112 = -v107
		local v113 = -v108
		v103.yaw = math.atan2(v112, v113)
	end
	p98.plgKunci = p99.t0
	p98.plg = v103
	return v103
end
function v_u_71.Pose(p115, p116) -- name: Pose
	-- upvalues: (copy) v_u_114, (copy) v_u_71, (copy) v_u_97
	local v117 = p115.rec.m
	local v118, v119
	if not v117 then
		v133 = v_u_71.SIKLUS
		v134 = p116 + p115.off
		v135 = v134 / v133
		v136 = math.floor(v135)
		if v136 ~= p115.siklus then
			v_u_97(p115, v136)
		end
		v137 = v134 - v136 * v133
		if p115.jalan > 0 then
			v118 = v137 / p115.jalan
			v119 = math.clamp(v118, 0, 1) or 1
		else
			v119 = 1
		end
		v138 = (p115.yawB - p115.yawA + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
		v139 = p115.yawA
		v140 = v137 / 0.7
		v141 = v139 + v138 * math.clamp(v140, 0, 1)
		v142 = p115.seg[#p115.seg]
		for v143, v144 in ipairs(p115.seg) do
			if v137 >= v144.mulai + v144.durasi then
				continue
			end
			v142 = v144
		end
		return p115.ax + (p115.bx - p115.ax) * v119, p115.az + (p115.bz - p115.az) * v119, v141, "Biasa", v142, v137
	end
	local v122 = v117.t0 + v117.j
	if p116 < v122 then
		local v123 = (p116 - v117.t0) / v117.j
		local v124 = math.clamp(v123, 0, 1)
		local v125 = v117.px - v117.ax
		local v126 = v117.pz - v117.az
		if v125 * v125 + v126 * v126 <= 0.01 then
			v129 = v117.y
			return v117.ax + v125 * v124, v117.az + v126 * v124, v129, "KePalung"
		end
		local v127 = -v125
		local v128 = -v126
		local v129 = math.atan2(v127, v128)
		if v129 then
			return v117.ax + v125 * v124, v117.az + v126 * v124, v129, "KePalung"
		end
		v129 = v117.y
		return v117.ax + v125 * v124, v117.az + v126 * v124, v129, "KePalung"
	end
	if p116 < v117.t1 then
		return v117.px, v117.pz, v117.y, "Makan", p116 - v122
	end
	local v130 = v_u_114(p115, v117)
	if p116 < v130.akhir then
		local v131
		if v130.j > 0 then
			local v132 = (p116 - v117.t1) / v130.j
			v131 = math.clamp(v132, 0, 1) or 1
		else
			v131 = 1
		end
		return v117.px + v130.dx * v131, v117.pz + v130.dz * v131, v130.yaw, "Pulang", v131 < 1
	end
	local v133 = v_u_71.SIKLUS
	local v134 = p116 + p115.off
	local v135 = v134 / v133
	local v136 = math.floor(v135)
	if v136 ~= p115.siklus then
		v_u_97(p115, v136)
	end
	local v137 = v134 - v136 * v133
	if p115.jalan > 0 then
		v118 = v137 / p115.jalan
		v119 = math.clamp(v118, 0, 1) or 1
	else
		v119 = 1
	end
	local v138 = (p115.yawB - p115.yawA + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
	local v139 = p115.yawA
	local v140 = v137 / 0.7
	local v141 = v139 + v138 * math.clamp(v140, 0, 1)
	local v142 = p115.seg[#p115.seg]
	for v143, v144 in ipairs(p115.seg) do
		if v137 >= v144.mulai + v144.durasi then
			continue
		end
		v142 = v144
	end
	return p115.ax + (p115.bx - p115.ax) * v119, p115.az + (p115.bz - p115.az) * v119, v141, "Biasa", v142, v137
end
function v_u_71.TitikMakan(p145, p146) -- name: TitikMakan
	-- upvalues: (copy) v_u_71
	local v147 = p145.Z > 0 and -1 or 1
	local v148 = p145.X + (p146 - 2) * v_u_71.ANTAR_MAKAN
	local v149 = p145.Z + v147 * v_u_71.JARAK_MAKAN
	if v147 > 0 then
		return v148, v149, 0
	else
		return v148, v149, 3.141592653589793
	end
end
function v_u_71.WaktuPup(p150, p151) -- name: WaktuPup
	-- upvalues: (copy) v_u_71
	return p150.t1 + (p150.pa or v_u_71.PUP_AWAL[1]) + (p151 - 1) * (p150.jp or v_u_71.JEDA_PUP[1])
end
function v_u_71.WaktuLapar(p152) -- name: WaktuLapar
	-- upvalues: (copy) v_u_71
	local v153 = p152.t1 + v_u_71.KENYANG
	local v154 = v_u_71.WaktuPup(p152, p152.n) + 3
	return math.max(v153, v154)
end
function v_u_71.Lapar(p155, p156) -- name: Lapar
	-- upvalues: (copy) v_u_71
	local v157 = p155.m
	return not v157 or v_u_71.WaktuLapar(v157) <= p156
end
function v_u_71.Rp(p158) -- name: Rp
	local v159 = math.floor(p158 or 0)
	return "Rp " .. tostring(v159):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
end
return v_u_71
