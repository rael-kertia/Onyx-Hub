-- ONYX HOMEWORK DIAGNOSTIC
-- Test-only loader. Reports startup failures through clipboard and warn().

local function runHomeworkDiagnostic()
    
    local MAIN_URL = "https://raw.githubusercontent.com/rael-kertia/Onyx-Hub/diagnostic/homework-stage-trace/main.lua?diag=homework-stage-2"
    local mainSource = game:HttpGet(MAIN_URL)
    assert(type(mainSource) == "string" and #mainSource > 10000,
        "HOMEWORK DIAG: main.lua gagal diunduh")

    -- Tambahkan kode diagnostik ke dalam wrapperPatch, agar dijalankan
    -- saat patch core dibangun, bukan tersisip ke teks long-string.
    local wrapperEnd = "\n]==]\n\nresponse = response:sub"
    local wrapperEndAt = mainSource:find(wrapperEnd, 1, true)
    assert(wrapperEndAt, "HOMEWORK DIAG: akhir wrapperPatch tidak ditemukan")

    local diagnosticCode = [=[
patch = patch .. [====[
local function hwDiagReplace(oldText, newText, label)
    local first, last = source:find(oldText, 1, true)
    assert(first, "HOMEWORK DIAG: anchor tidak ditemukan: " .. label)
    source = source:sub(1, first - 1) .. newText .. source:sub(last + 1)
end

local function hwDiagInsertBefore(anchorText, insertText, label)
    local at = source:find(anchorText, 1, true)
    assert(at, "HOMEWORK DIAG: titik sisip tidak ditemukan: " .. label)
    source = source:sub(1, at - 1) .. insertText .. source:sub(at)
end

hwDiagInsertBefore("local function homeworkRun()",
    'local function hwDiagStage(stage)\n    env.ONYX_HOMEWORK_DIAG_STAGE = tostring(stage)\nend\n\n',
    "HOMEWORK RUN")
hwDiagReplace('local folder = W:FindFirstChild("KosanSpawned")',
    'hwDiagStage("SCAN KOSANSPAWNED")\n        local folder = W:FindFirstChild("KosanSpawned")', "SCAN FOLDER")
hwDiagReplace("if hwCarrying() then",
    'hwDiagStage("CEK MUATAN KERANJANG")\n        if hwCarrying() then', "CEK CARRY")
hwDiagReplace("local house = hwFindHouse()",
    'hwDiagStage("PILIH RUMAH")\n        local house = hwFindHouse()', "PILIH RUMAH")
hwDiagReplace("for _, p in ipairs(hwGet(house, 1)) do",
    'hwDiagStage("SCAN PROMPT BERSIHKAN")\n            for _, p in ipairs(hwGet(house, 1)) do', "SCAN CLEAN")
hwDiagReplace("if not hwUse(prompt) then",
    'hwDiagStage("AKTIVASI PROMPT BERSIHKAN")\n            if not hwUse(prompt) then', "USE CLEAN")
hwDiagReplace("if hwUse(nextBag) then",
    'hwDiagStage("AMBIL SAMPAH BATCH VIP")\n                    if hwUse(nextBag) then', "PICKUP VIP")
hwDiagReplace("if not hwUse(bags[1])",
    'hwDiagStage("AMBIL SAMPAH PERTAMA")\n                    if not hwUse(bags[1])', "PICKUP FIRST")
hwDiagReplace("local progress = hwProgress()",
    'hwDiagStage("CEK PROGRESS RUMAH")\n                        local progress = hwProgress()', "CHECK PROGRESS")
hwDiagReplace("if #hwGet(house, 1) > 0",
    'hwDiagStage("VALIDASI RUMAH SELESAI")\n        if #hwGet(house, 1) > 0', "VALIDATE HOUSE")
hwDiagReplace("return d.traceback(tostring(e), 2)",
    'return "HOMEWORK_STAGE=" .. tostring(env.ONYX_HOMEWORK_DIAG_STAGE) .. "\\n" .. d.traceback(tostring(e), 2)',
    "ERROR TRACEBACK")
]====]
]=]
    local patchedSource = mainSource:sub(1, wrapperEndAt - 1)
        .. diagnosticCode .. mainSource:sub(wrapperEndAt)

    local chunk, compileError = loadstring(patchedSource)
    assert(type(chunk) == "function",
        "HOMEWORK DIAG: loader gagal dikompilasi: " .. tostring(compileError))
    chunk()
    
end

local ok, err = xpcall(runHomeworkDiagnostic, function(e)
    local trace = tostring(e)
    if debug and debug.traceback then
        trace = debug.traceback(trace, 2)
    end
    return trace
end)

if not ok then
    local report = "ONYX HOMEWORK DIAG LOADER FAILED:\n" .. tostring(err)
    if setclipboard then pcall(setclipboard, report) end
    if warn then warn(report) else print(report) end
else
    local report = "ONYX HOMEWORK DIAG LOADER OK. Hub should be visible; wait for Homework error."
    if warn then warn(report) else print(report) end
end
