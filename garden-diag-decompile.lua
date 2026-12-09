-- ONYX GARDEN DIAG: DECOMPILE (opsional, baca-saja, tanpa hook)
-- Membaca kode CLIENT game (LocalScript/ModuleScript yang sudah ada di perangkatmu) untuk menemukan
-- cara game memanggil TanamService.BeliBibit dan TanamService.Tanam: urutan argumen persisnya.
-- Jalankan HANYA setelah tahap 3 dan 4 aman, dan hanya jika sudah disetujui.
--
-- Clipboard diisi "DIMULAI" lebih dulu; kalau ter-kick, tempel clipboard setelah rejoin.

local PATTERNS = {"BeliBibit", "UpgradeGundukan", "TanamService", ":Tanam(", ".Tanam:", "RF.Tanam"}
local MAX_SCRIPTS = 150
local MAX_HITS = 12

local player = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")

local out = {"ONYX GARDEN DECOMPILE | DIMULAI"}
local function copy()
    if type(setclipboard) == "function" then pcall(setclipboard, table.concat(out, "\n")) end
end
copy()

if type(decompile) ~= "function" then
    out[#out + 1] = "decompile tidak tersedia di executor ini"
    copy()
    warn("[ONYX GARDEN DECOMPILE] decompile tidak tersedia")
    return
end

local function path(inst)
    local ok, name = pcall(function() return inst:GetFullName() end)
    if ok then return name end
    return tostring(inst)
end

local function lineMatches(line)
    for _, p in ipairs(PATTERNS) do
        if string.find(line, p, 1, true) then return true end
    end
    return false
end

local containers = {player:FindFirstChild("PlayerGui"), player:FindFirstChild("PlayerScripts"), RS}
local scanned, hits = 0, 0

for _, container in ipairs(containers) do
    if container then
        for _, d in ipairs(container:GetDescendants()) do
            if scanned >= MAX_SCRIPTS or hits >= MAX_HITS then break end
            local cls = d.ClassName
            if cls == "LocalScript" or cls == "ModuleScript" then
                local full = path(d)
                -- Lewati pustaka bawaan (Knit/Packages): bukan logika game.
                if not string.find(full, ".Packages.", 1, true) then
                    scanned = scanned + 1
                    task.wait()
                    local ok, src = pcall(decompile, d)
                    if ok and type(src) == "string" then
                        local lines = {}
                        for line in string.gmatch(src, "([^\n]*)\n?") do lines[#lines + 1] = line end
                        local shown = 0
                        local printedHeader = false
                        for i, line in ipairs(lines) do
                            if shown < 30 and lineMatches(line) then
                                if not printedHeader then
                                    printedHeader = true
                                    hits = hits + 1
                                    out[#out + 1] = ""
                                    out[#out + 1] = "[" .. full .. "]"
                                end
                                for j = math.max(1, i - 3), math.min(#lines, i + 3) do
                                    shown = shown + 1
                                    out[#out + 1] = string.format("  %4d| %s", j, string.sub(lines[j], 1, 200))
                                end
                                out[#out + 1] = "  ----"
                            end
                        end
                    end
                end
            end
        end
    end
end

out[#out + 1] = ""
out[#out + 1] = "scripts diperiksa: " .. scanned .. "  script berisi pola: " .. hits
out[#out + 1] = "SELESAI"
copy()
warn("[ONYX GARDEN DECOMPILE] selesai, laporan ada di clipboard")
