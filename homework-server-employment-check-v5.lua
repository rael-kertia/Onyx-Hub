-- ONYX HOMEWORK SERVER EMPLOYMENT CHECK V5
-- Read-only RemoteFunction calls: GetMyBoss and GetBosses only.
-- Does NOT call RequestJob, QuitJob, or TeleportToOwner.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local lines = {"=== HOMEWORK SERVER EMPLOYMENT CHECK V5 ==="}
local function add(v) lines[#lines+1] = tostring(v) end
local root = RS:FindFirstChild("NKSystem")
local packages = root and root:FindFirstChild("Packages")
local knit = packages and packages:FindFirstChild("Knit")
local services = knit and knit:FindFirstChild("Services")
local service = services and services:FindFirstChild("KaryawanService")
local rf = service and service:FindFirstChild("RF")
local function dump(label, value, depth, seen)
    depth = depth or 0
    seen = seen or {}
    if depth > 5 then add(label.." = <MAX DEPTH>"); return end
    if type(value) ~= "table" then add(label.." = "..tostring(value)); return end
    if seen[value] then add(label.." = <CYCLE>"); return end
    seen[value] = true
    for k,v in pairs(value) do
        if type(v) == "table" then dump(label.."."..tostring(k), v, depth+1, seen)
        else add(label.."."..tostring(k).." = "..tostring(v)) end
    end
end
add("PLAYER "..LP.Name.." USERID="..LP.UserId)
add("ROLE="..tostring(LP:GetAttribute("KokosanRole")))
add("LOCAL_BOS_USERID="..tostring(LP:GetAttribute("BosUserId")))
for _, name in ipairs({"GetMyBoss","GetBosses"}) do
    local remote = rf and rf:FindFirstChild(name)
    add("REMOTE "..name.." EXISTS="..tostring(remote ~= nil).." CLASS="..tostring(remote and remote.ClassName))
    if remote and remote:IsA("RemoteFunction") then
        local ok, result = pcall(function() return remote:InvokeServer() end)
        add("CALL "..name.." OK="..tostring(ok))
        if ok then dump(name, result) else add(name.." ERROR="..tostring(result)) end
    end
end
add("=== END ===")
local report = table.concat(lines, "\n")
pcall(function() if setclipboard then setclipboard(report) end end)
pcall(function() warn(report) end)
print("Server employment check V5 copied. Read-only methods only.")
