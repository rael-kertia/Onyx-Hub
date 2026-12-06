-- ONYX HOMEWORK EMPLOYMENT DIAGNOSTIC V4
-- Read-only. Tidak bergerak, tidak mengaktifkan Homework, dan tidak memicu remote.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local lines = {"=== HOMEWORK EMPLOYMENT DIAGNOSTIC V4 ==="}
local function add(s) lines[#lines+1] = tostring(s) end
local function attrs(obj, label)
    local ok, data = pcall(function() return obj:GetAttributes() end)
    if ok then
        for k,v in pairs(data) do add(label .. " ATTR " .. tostring(k) .. "=" .. tostring(v)) end
    end
end
local function relevant(s)
    s = tostring(s):lower()
    return s:find("bos",1,true) or s:find("kerja",1,true)
        or s:find("karyawan",1,true) or s:find("owner",1,true)
        or s:find("pegawai",1,true) or s:find("hire",1,true)
        or s:find("pekerja",1,true) or s:find("kosan",1,true)
        or s:find("majikan",1,true) or s:find("job",1,true)
end
add("LOCAL " .. LP.Name .. " USERID=" .. LP.UserId)
attrs(LP, "LOCALPLAYER")
for _, p in ipairs(Players:GetPlayers()) do
    add("PLAYER " .. p.Name .. " USERID=" .. p.UserId)
    attrs(p, "PLAYER "..p.Name)
end
local pg = LP:FindFirstChildOfClass("PlayerGui")
if pg then
    for _,o in ipairs(pg:GetDescendants()) do
        if relevant(o.Name) or o:IsA("StringValue") or o:IsA("IntValue") or o:IsA("BoolValue") then
            add("GUIOBJ "..o:GetFullName().." CLASS="..o.ClassName)
            attrs(o, "GUIOBJ "..o:GetFullName())
            pcall(function()
                if o:IsA("ValueBase") then add("GUIVALUE "..o:GetFullName().."="..tostring(o.Value)) end
                if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                    add("GUITEXT "..o:GetFullName().."="..tostring(o.Text))
                end
            end)
        end
    end
end
local folder = workspace:FindFirstChild("KosanSpawned")
for _,h in ipairs(folder and folder:GetChildren() or {}) do
    add("HOUSE "..h.Name.." OWNER="..tostring(h:GetAttribute("OwnerUserId")))
    attrs(h, "HOUSE "..h.Name)
end
for _,o in ipairs(RS:GetDescendants()) do
    if relevant(o.Name) then
        add("RSOBJ "..o:GetFullName().." CLASS="..o.ClassName)
        attrs(o, "RSOBJ "..o:GetFullName())
    end
end
add("=== END ===")
local report = table.concat(lines, "\n")
pcall(function() if setclipboard then setclipboard(report) end end)
pcall(function() warn(report) end)
print("Diagnostic V4 copied to clipboard.")
