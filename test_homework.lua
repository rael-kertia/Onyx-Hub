-- ONYX HOMEWORK DIAGNOSTIC
-- Test-only loader. Reports startup failures through clipboard and warn().

local function runHomeworkDiagnostic()
    
    local MAIN_URL = "https://raw.githubusercontent.com/rael-kertia/Onyx-Hub/diagnostic/homework-stage-trace/main.lua?diag=homework-stage-1"
    local mainSource = game:HttpGet(MAIN_URL)
    assert(type(mainSource) == "string" and #mainSource > 10000,
        "HOMEWORK DIAG: main.lua gagal diunduh")
    
    local anchor = 'source = onyxPatchOnce(\n    source,\n    "local function hwWaitCarry(value)"'
    assert(mainSource:find(anchor, 1, true),
        "HOMEWORK DIAG: anchor HOMEWORK BRIDGE tidak ditemukan")
    
    local diagnosticPatch = [=[
    patch = patch .. [====[
    -- HOMEWORK STAGE TRACE (TEST ONLY)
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
    
    hwDiagInsertBefore(
        "local function homeworkRun()",
        'local function hwDiagStage(stage)\n    env.ONYX_HOMEWORK_DIAG_STAGE = tostring(stage)\nend\n\n',
        "HOMEWORK RUN"
    )
    
    hwDiagReplace(
        "local folder = W:FindFirstChild(\"KosanSpawned\")",
        "hwDiagStage(\"SCAN KOSANSPAWNED\")\n        local folder = W:FindFirstChild(\"KosanSpawned\")",
        "SCAN FOLDER"
    )
    hwDiagReplace(
        "if hwCarrying() then",
        "hwDiagStage(\"CEK MUATAN KERANJANG\")\n        if hwCarrying() then",
        "CEK CARRY"
    )
    hwDiagReplace(
        "local house = hwFindHouse()",
        "hwDiagStage(\"PILIH RUMAH\")\n        local house = hwFindHouse()",
        "PILIH RUMAH"
    )
    hwDiagReplace(
        "for _, p in ipairs(hwGet(house, 1)) do",
        "hwDiagStage(\"SCAN PROMPT BERSIHKAN\")\n            for _, p in ipairs(hwGet(house, 1)) do",
        "SCAN CLEAN"
    )
    hwDiagReplace(
        "if not hwUse(prompt) then",
        "hwDiagStage(\"AKTIVASI PROMPT BERSIHKAN\")\n            if not hwUse(prompt) then",
        "USE CLEAN"
    )
    hwDiagReplace(
        "if hwUse(nextBag) then",
        "hwDiagStage(\"AMBIL SAMPAH BATCH VIP\")\n                    if hwUse(nextBag) then",
        "PICKUP VIP"
    )
    hwDiagReplace(
        'setStatus("MUATAN KERANJANG VIP - MEMBUANG")\n                if not hwDispose(disposalHouse) then',
        'setStatus("MUATAN KERANJANG VIP - MEMBUANG")\n                hwDiagStage("BUANG MUATAN VIP")\n                if not hwDispose(disposalHouse) then',
        "DISPOSE VIP"
    )
    hwDiagReplace(
        'setStatus("HOMEWORK: MEMBUANG "..batchCount.." SAMPAH")\n                    if not hwDispose(house) then',
        'setStatus("HOMEWORK: MEMBUANG "..batchCount.." SAMPAH")\n                    hwDiagStage("BUANG SAMPAH RUMAH")\n                    if not hwDispose(house) then',
        "DISPOSE HOUSE"
    )
    hwDiagReplace(
        "if not hwUse(bags[1])",
        "hwDiagStage(\"AMBIL SAMPAH PERTAMA\")\n                    if not hwUse(bags[1])",
        "PICKUP FIRST"
    )
    hwDiagReplace(
        "local progress = hwProgress()",
        "hwDiagStage(\"CEK PROGRESS RUMAH\")\n                        local progress = hwProgress()",
        "CHECK PROGRESS"
    )
    hwDiagReplace(
        "if #hwGet(house, 1) > 0",
        "hwDiagStage(\"VALIDASI RUMAH SELESAI\")\n        if #hwGet(house, 1) > 0",
        "VALIDATE HOUSE"
    )
    hwDiagReplace(
        "return d.traceback(tostring(e), 2)",
        'return "HOMEWORK_STAGE=" .. tostring(env.ONYX_HOMEWORK_DIAG_STAGE) .. "\\n" .. d.traceback(tostring(e), 2)',
        "ERROR TRACEBACK"
    )
    hwDiagReplace(
        "return tostring(e)\n            end)",
        'return "HOMEWORK_STAGE=" .. tostring(env.ONYX_HOMEWORK_DIAG_STAGE) .. "\\n" .. tostring(e)\n            end)',
        "ERROR FALLBACK"
    )
    ]====]
    ]=]
    
    local anchorAt = mainSource:find(anchor, 1, true)
    assert(anchorAt, "HOMEWORK DIAG: anchor HOMEWORK BRIDGE tidak ditemukan (literal)")

    local patchedSource = mainSource:sub(1, anchorAt - 1)
        .. diagnosticPatch .. "\n"
        .. mainSource:sub(anchorAt)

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
