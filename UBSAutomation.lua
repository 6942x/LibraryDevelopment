local s = {}
s.s236 = function()
    return not s.s231 or s.s231.GlowEnabled()
end
s.s228 = {
    Seen = setmetatable({}, { __mode = "k" }),
    Excluded = setmetatable({}, { __mode = "k" }),
    Eligibility = setmetatable({}, { __mode = "k" }),
}
s.s2 = game:GetService("ReplicatedStorage")
s.s3 = "https://raw.githubusercontent.com/6942x/LibraryDevelopment/refs/heads/main/Testing.lua"

s.s4, s.s5 = pcall(function()
    return game:HttpGet(s.s3)
end)

if not s.s4 then
    error("[UBS Automation] Library download failed: " .. tostring(s.s5), 0)
end
s.s4 = nil

s.s6, s.s7 = loadstring(s.s5, "@GraphiteLibrary")
s.s5 = nil
if not s.s6 then
    error("[UBS Automation] Library compilation failed: " .. tostring(s.s7), 0)
end
s.s7 = nil

s.s8 = s.s6()
s.s6 = nil
assert(type(s.s8) == "table" and type(s.s8.CreateWindow) == "function", "Invalid Graphite library.")

s.s9 = { getfenv(), _G }
if type(getgenv) == "function" then
    local s1, s2 = pcall(getgenv)
    if s1 and type(s2) == "table" then
        table.insert(s.s9, s2)
    end
end

s.s10 = function(s3)
    for s4, s5 in ipairs(s.s9) do
        if type(s5[s3]) == "function" then
            return s5[s3]
        end
    end
end

s.s11 = s.s10("readfile")
s.s12 = s.s10("writefile")
s.s13 = s.s10("makefolder")
s.s14 = s.s10("isfolder")
s.s10 = nil

if s.s11 and s.s12 and s.s13 and s.s14 then
    s.s15 = {
        Read = function(s6)
            return s.s11(s6)
        end,
        Write = function(s7, s8)
            local s9 = s7:match("^(.*)/[^/]+$")
            local s10 = ""
            if s9 then
                for s11 in s9:gmatch("[^/]+") do
                    s10 = s10 == "" and s11 or s10 .. "/" .. s11
                    if not s.s14(s10) then
                        s.s13(s10)
                    end
                end
            end
            return s.s12(s7, s8)
        end,
    }
end

s.s16 = function(s12, s13, s14, s15, s16, s17)
    local s18 = "UBSAutomation/Accounts/" .. tostring(s15) .. "/" .. tostring(s16) .. ".json"
    local s19 = "UBSOperationalState_" .. tostring(s15) .. "_" .. tostring(s16)
    local function s20(s21)
        return type(s21) == "table"
            and s21.version == 2
            and s21.userId == s15
            and s21.placeId == s16
            and type(s21.autoFarm) == "boolean"
            and type(s21.areaKey) == "string"
            and type(s21.scope) == "string"
            and (s21.region == nil or type(s21.region) == "table")
            and (s21.path == nil or type(s21.path) == "table")
    end
    local s22 = s14[s19]
    if type(s22) == "table" and s22.Marker == "UBSOperationalStateV2" then
        if type(s22.Flush) == "function" then
            pcall(s22.Flush)
        end
    else
        s22 = nil
    end
    local s23 = s22 and s20(s22.State) and s22.State or nil
    local s24 = s22 and s22.JobId == s17 and s22.Folder or nil
    local s25, s26, s27 = s23, nil, false
    local s28 = false
    if s12 then
        for s29, s30 in ipairs({ s18, s18 .. ".bak" }) do
            local s31, s32 = pcall(s12.Read, s30)
            if s31 and type(s32) == "string" then
                local s33, s34 = false, nil
                if #s32 <= 65536 then
                    s33, s34 = pcall(s13.JSONDecode, s13, s32)
                end
                if s33 and s20(s34) then
                    s25 = s25 or s34
                    s26 = s32
                    s28 = s30 == s18
                    break
                end
                s27 = true
            end
        end
    end
    if s22 and type(s22.Dispose) == "function" then
        pcall(s22.Dispose)
    end
    local s35 = { Marker = "UBSOperationalStateV2", State = s25, Folder = s24, JobId = s17 }
    local s36 = pcall(function()
        s14[s19] = s35
    end)
    local s37 = { State = s25, Folder = s24, Session = s35, Available = s12 ~= nil, Corrupt = s27 and not s25 }
    function s37.Save(s38, s39, s40)
        if not s20(s38) or (s36 and s14[s19] ~= s35) then
            return false
        end
        if s37.Corrupt and not s40 then
            return false
        end
        s35.State, s35.Folder = s38, s39
        s37.State, s37.Folder = s38, s39
        if not s12 then
            return false
        end
        local s41, s42 = pcall(s13.JSONEncode, s13, s38)
        if not s41 or #s42 > 65536 then
            return false
        end
        if s42 == s26 and s28 then
            return true
        end
        if s26 then
            pcall(s12.Write, s18 .. ".bak", s26)
        end
        local s43, s44 = pcall(s12.Write, s18, s42)
        if s43 and s44 ~= false then
            s26 = s42
            s28 = true
            s37.Corrupt = false
            return true
        end
        return false
    end
    return s37
end

s.s17 = game:GetService("Players").LocalPlayer
s.s18 = game:GetService("HttpService")
s.s19 = s.s9[#s.s9]
s.s20 = s.s16(s.s15, s.s18, s.s19, s.s17.UserId, game.PlaceId, game.JobId)
s.s16, s.s18, s.s19 = nil, nil, nil
s.s21 = s.s20.State

if not s.s20.Folder then
    local s45 = workspace:FindFirstChild("UBSSelectedMesh")
    if s45 and s45:IsA("Highlight") and s45.Adornee and s45.Adornee:IsA("BasePart") then
        s.s22 = s45.Adornee
    end
end

s.s25 = true
s.s26 = s.s21 and s.s21.autoFarm or false
s.s27 = s.s21 and s.s21.path
s.s28 = 0
s.s29 = function(s46)
    if s.s25 or not s.s23 then
        return
    end
    local s47, s48 = s.s23()
    local s49 = s.s20.Save(s47, s48, s46)
    if s.s24 and not s.s24.destroyed then
        s.s24:QueueSave()
        if s46 and type(s.s24.FlushSettings) == "function" then
            s.s24:FlushSettings()
        end
        if not s49 and s.s20.Available and os.clock() >= s.s28 then
            s.s28 = os.clock() + 10
            s.s24:Notify({
                Kind = "Warning",
                Title = "UBS autosave",
                Text = "Could not save the latest farming state. It remains available for this session.",
            })
        end
    end
end

s.s30 = s.s8:CreateWindow({
    Title = "UBS Automation",
    Subtitle = "R14 | Lean tracking",
    Id = "GraphiteDamageQuest",
    SaveSettings = true,
    Notifications = { Position = "BottomRight" },
    AutoExecuteOnTeleport = true,
    TeleportScript = 'return assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/6942x/LibraryDevelopment/refs/heads/main/UBSAutomation.lua"), "@UBSAutomation"))()',
    SettingsFolder = "GraphiteUI",
    SettingsId = "GraphiteDamageQuest",
    SettingsStorage = s.s15,
    Mark = s.s8.Symbols.Target,
    OpenOnLoad = true,
    ToggleKeys = { Enum.KeyCode.RightShift, Enum.KeyCode.RightControl },
})
s.s1, s.s15 = nil, nil

s.s30:SetNotificationPosition("BottomRight")
s.s24 = s.s30
s.s20.Session.Dispose = function()
    if not s.s30.destroyed then
        s.s30:Destroy(true)
    end
end
s.s31 = s.s21
        and {
            ["ubs.mesh.area"] = s.s21.areaKey,
            ["ubs.mesh.anchor"] = s.s21.anchor,
            ["ubs.mesh.region"] = s.s21.region,
            ["ubs.mesh.target"] = s.s21.scope,
            ["ubs.mesh.autoClick"] = s.s21.autoFarm,
        }
    or nil
s.s21 = nil
if not s.s31 and s.s30.settingsStore then
    local s50, s51 = pcall(s.s30.settingsStore.Load, s.s30.settingsScope)
    if s50 and type(s51) == "table" and type(s51.values) == "table" then
        s.s31 = s51.values
    end
end
if s.s31 then
    for s52, s53 in ipairs({
        "ubs.mesh.area",
        "ubs.mesh.anchor",
        "ubs.mesh.region",
        "ubs.mesh.target",
        "ubs.mesh.autoClick",
    }) do
        s.s30.loadedValues[s53] = s.s31[s53]
    end
end
s.s31 = nil
s.s32 = s.s30.loadedValues["ubs.mesh.autoClick"] == true
s.s26 = s.s32

s.s33 = s.s30:AddTab("Auto Farm", s.s8.Symbols.Map)
s.s232 = s.s30:AddTab("Farm options", s.s8.Symbols.Sliders or s.s8.Symbols.Map)
s.s224 = s.s30:AddTab("Treasures", s.s8.Symbols.Box or s.s8.Symbols.Folder)
s.s34 = s.s30:AddTab("Quests", s.s8.Symbols.Target)
s.s225 = s.s30:AddTab("Camera", s.s8.Symbols.Camera or s.s8.Symbols.Map)
s.s35 = s.s34:AddSection("Auto Collect")
s.s34 = nil
s.s36 = false

s.s39 = 0

s.s40 = function()
    s.s36 = false
    local s54 = s.s37
    s.s37 = nil

    if s54 and s54 ~= coroutine.running() and coroutine.status(s54) ~= "dead" then
        task.cancel(s54)
    end
end

s.s38 = s.s35:Toggle("Auto Collect Damage Quest", false, function(s55)
    s.s40()
    if not s55 or s.s30.destroyed then
        return
    end

    s.s36 = true
    s.s37 = task.defer(function()
        local s56
        local s57 = 0

        while s.s36 and not s.s30.destroyed do
            local s58 = s.s39 - os.clock()
            if s58 > 0 then
                task.wait(s58)
            end

            if not s.s36 or s.s30.destroyed then
                return
            end

            if not s56 or not s56:IsDescendantOf(s.s2) then
                local s59 = s.s2:FindFirstChild("Net")
                s56 = s59 and s59:FindFirstChild("Progression.CollectQuest")
            end

            local s60 = false
            local s61 = "Progression.CollectQuest is unavailable."

            if s56 and s56:IsA("RemoteEvent") then
                s60, s61 = pcall(function()
                    s56:FireServer("Damage")
                end)
            end

            if s60 then
                s.s39 = os.clock() + 0.1
                if s57 >= 5 then
                    s.s30:Notify({ Kind = "Info", Title = "Damage quest", Text = "Collection requests resumed." })
                end
                s57 = 0
            else
                s56 = nil
                s57 = math.min(s57 + 1, 6)
                s.s39 = os.clock() + math.min(0.2 * 2 ^ (s57 - 1), 2)

                if s57 == 5 then
                    s.s30:Notify({
                        Kind = "Warning",
                        Title = "Damage quest",
                        Text = "Retrying automatically. " .. tostring(s61),
                    })
                end
            end
        end
    end)
end, { Description = "Fast collection with automatic retries and recovery.", SaveKey = "ubs.damage.autoCollect" })
s.s35, s.s38 = nil, nil

s.s30.gui.Destroying:Once(s.s40)
s.s8 = nil

s.s78 = game:GetService("UserInputService")
s.s79 = game:GetService("GuiService")
s.s80 = game:GetService("Players")
s.s81 = s.s33:AddSection("Area selection")
s.s82 = s.s81:Label("Detecting mesh folders...")
s.s83 = s.s33:AddSection("Automation")
s.s84 = s.s83:Label("Disabled")
s.s222 = (function()
    local s62 = {}
    local s63, s64, s65, s66
    local s67 = s.s84.Text
    local s68 = s67
    local s69 = -1
    local s70
    local s71 = false
    local function s72(s73)
        return s73:gsub("%d+%.?%d*", "#")
    end
    local function s74(s75)
        return s75 == "Disabled"
            or s75:sub(1, 6) == "Paused"
            or s75:sub(1, 10) == "Collecting"
            or s75:sub(1, 7) == "Stopped"
            or s75:sub(1, 7) == "Waiting"
            or s75:sub(1, 10) == "Recovering"
    end
    local s76
    local function s77(s78)
        if s70 or s71 then
            return
        end
        if s78 <= 0 then
            s70 = task.defer(function()
                s70 = nil
                s76()
            end)
        else
            s70 = task.delay(s78, function()
                s70 = nil
                s76()
            end)
        end
    end
    s76 = function()
        if s71 or not s63 or s63 == s67 then
            return
        end
        local s79 = os.clock()
        if s64 ~= s66 then
            s66, s65 = s64, s79
        end
        local s80 = 0
        if not s74(s63) then
            s80 = math.max(0, s69 + 0.3 - s79)
            if s64 ~= s68 then
                s80 = math.max(s80, s65 + 0.12 - s79)
            end
        end
        if s80 > 0.001 then
            s77(s80)
            return
        end
        s67, s68, s69 = s63, s64, s79
        if s.s84.Parent then
            s.s84.Text = s67
        end
    end
    function s62.Accept(s81)
        if s71 or type(s81) ~= "string" then
            return
        end
        s63, s64 = s81, s72(s81)
        if s74(s81) and s70 then
            task.cancel(s70)
            s70 = nil
        end
        s77(0)
    end
    function s62.Close()
        s71 = true
        if s70 then
            task.cancel(s70)
            s70 = nil
        end
    end
    s.s30.gui.Destroying:Once(s62.Close)
    return s62
end)()
s.s223 = s.s222.Accept

s.s226 = s.s33:AddSection("Target types")
s.s233 = s.s232:AddSection("Target strategy")
s.s85 = {}
s.s86 = {}
s.s87 = {}
s.s88 = setmetatable({}, { __mode = "k" })
s.s89 = {}
s.s90 = {}
s.s91 = setmetatable({}, { __mode = "k" })
s.s92 = setmetatable({}, { __mode = "k" })
s.s93 = {
    Vector3.zero,
    Vector3.new(0.25, 0, 0),
    Vector3.new(-0.25, 0, 0),
    Vector3.new(0, 0, 0.25),
    Vector3.new(0, 0, -0.25),
}

s.s94 = function(s82, s83, s84)
    local s85 = table.concat(s83, "\030")
    if s.s92[s82] ~= s85 then
        s.s92[s82] = s85
        s82.SetOptions(s83, s84)
    elseif s82.Get() ~= s84 then
        s82.Set(s84, true)
    end
end
s.s95 = function(s86)
    if type(s86) ~= "table" then
        return false
    end
    for s87, s88 in ipairs({ "x", "y", "z", "minX", "minY", "minZ", "maxX", "maxY", "maxZ" }) do
        if type(s86[s88]) ~= "number" or s86[s88] ~= s86[s88] or math.abs(s86[s88]) > 10000000 then
            return false
        end
    end
    return s86.minX <= s86.maxX and s86.minY <= s86.maxY and s86.minZ <= s86.maxZ
end

s.s96 = function(s89)
    local s90 = {}
    local s91 = s89
    while s91 and s91 ~= workspace and #s90 < 32 do
        local s92 = s91.Parent
        if not s92 then
            return
        end
        local s93 = 0
        for s94, s95 in ipairs(s92:GetChildren()) do
            if s95.ClassName == s91.ClassName and s95.Name == s91.Name then
                s93 += 1
            end
            if s95 == s91 then
                break
            end
        end
        table.insert(s90, 1, { class = s91.ClassName, name = s91.Name, index = s93 })
        s91 = s92
    end
    if s91 == workspace then
        return s90
    end
end

s.s97 = function(s96)
    if type(s96) ~= "table" or #s96 == 0 or #s96 > 32 then
        return
    end
    local s97 = workspace
    for s98, s99 in ipairs(s96) do
        if
            type(s99) ~= "table"
            or type(s99.class) ~= "string"
            or type(s99.name) ~= "string"
            or type(s99.index) ~= "number"
            or s99.index < 1
            or s99.index % 1 ~= 0
        then
            return
        end
        local s100, s101 = 0, nil
        for s102, s103 in ipairs(s97:GetChildren()) do
            if s103.ClassName == s99.class and s103.Name == s99.name then
                s100 += 1
                if s100 == s99.index then
                    s101 = s103
                    break
                end
            end
        end
        if not s101 then
            return
        end
        s97 = s101
    end
    if s97:IsA("Folder") then
        return s97
    end
end

s.s98 = function(s104, s105)
    if
        typeof(s104) ~= "Instance"
        or not s104:IsA("BasePart")
        or not s104:IsDescendantOf(workspace)
        or not s.s95(s105)
    then
        return
    end
    local s106 = s104.Position
    if
        s106.X < s105.minX - 2
        or s106.X > s105.maxX + 2
        or s106.Z < s105.minZ - 2
        or s106.Z > s105.maxZ + 2
        or s106.Y < s105.minY - 5
        or s106.Y > s105.maxY + 5
    then
        return
    end
    local s107
    local s108 = s104.Parent
    while s108 and s108 ~= workspace do
        if s108:IsA("Tool") or (s108:IsA("Model") and s108:FindFirstChildOfClass("Humanoid")) then
            return
        end
        if not s107 and s108:IsA("Folder") then
            s107 = s108
        end
        s108 = s108.Parent
    end
    if s108 == workspace then
        return s107
    end
end

s.s99 = type(s.s30.loadedValues) == "table" and s.s30.loadedValues or {}
s.s100 = s.s99["ubs.mesh.anchor"]
s.s101 = s.s99["ubs.mesh.region"]
if not s.s95(s.s101) then
    s.s101 = nil
end

if typeof(s.s20.Folder) == "Instance" and s.s20.Folder:IsA("Folder") and s.s20.Folder:IsDescendantOf(workspace) then
    s.s104 = s.s20.Folder
end
if not s.s104 then
    s.s104 = s.s98(s.s22, s.s101)
end
s.s22, s.s98 = nil, nil
s.s105 = s.s101

s.s111 = 0
s.s112 = 0
s.s113 = 0
s.s114 = setmetatable({}, { __mode = "k" })
s.s115 = type(s.s99["ubs.mesh.area"]) == "string" and s.s99["ubs.mesh.area"] or ""
s.s116 = type(s.s99["ubs.mesh.target"]) == "string" and s.s99["ubs.mesh.target"] or "All meshes in area"
if s.s116 == "Automatic" then
    s.s116 = "All meshes in area"
end

s.s123 = false
s.s124 = false

s.s126 = false
s.s127 = false

s.s137 = {}
s.s138 = Instance.new("Highlight")
s.s138.Name = "UBSSelectedMesh"
s.s138.FillColor = Color3.fromRGB(255, 167, 94)
s.s138.OutlineColor = s.s138.FillColor
s.s138.FillTransparency = 0.85
s.s138.DepthMode = Enum.HighlightDepthMode.Occluded
s.s138.Enabled = (s.s236() and false)
s.s138.Parent = workspace

s.s139 = function(s109)
    if not s109:IsDescendantOf(workspace) then
        return
    end
    local s110
    local s111 = s109.Parent
    while s111 and s111 ~= workspace do
        if s111:IsA("Tool") or (s111:IsA("Model") and s111:FindFirstChildOfClass("Humanoid")) then
            return
        end
        if not s110 and s111:IsA("Folder") then
            s110 = s111
        end
        s111 = s111.Parent
    end
    return s110
end

s.s140 = function(s112)
    if s112:IsA("MeshPart") then
        return s112
    end
    return s112:FindFirstChildOfClass("SpecialMesh")
end

s.s141 = function(s113)
    local s114, s115 = 5381, 52711
    for s116 = 1, #s113 do
        local s117 = string.byte(s113, s116)
        s114 = (s114 * 33 + s117) % 4294967296
        s115 = (s115 * 131 + s117) % 4294967296
    end
    return string.format("%08X%08X", s114, s115)
end

s.s142 = function(s118)
    local s119 = s.s85[s118]
    if s119 and s119.key then
        return s119.key
    end
    local s120 = s.s140(s118)
    if not s120 then
        return
    end
    local s121, s122 = s118.Position, s118.Size
    local s123 = s.s141(table.concat({
        s118.ClassName,
        tostring(s120.MeshId),
        string.format("%.1f,%.1f,%.1f", s121.X, s121.Y, s121.Z),
        string.format("%.1f,%.1f,%.1f", s122.X, s122.Y, s122.Z),
    }, "|"))
    if s119 then
        s119.key = s123
    end
    return s123
end

s.s143 = function()
    if s.s126 or s.s122 then
        return
    end
    s.s122 = task.delay(0.4, function()
        s.s122 = nil
        if not s.s126 then
            s.s120()
        end
    end)
end

s.s144 = function(s124)
    local s125 = s.s85[s124]
    if not s125 then
        return
    end
    for s126, s127 in ipairs(s125) do
        s127:Disconnect()
    end
    s.s85[s124] = nil
    s.s143()
end

s.s145 = function(s128)
    if s.s85[s128] or not s128:IsA("BasePart") or not s128:IsDescendantOf(workspace) then
        return
    end
    local function s129()
        local s130 = s.s85[s128]
        if s130 then
            s130.key = nil
        end
        s.s143()
    end
    local function s131(s132)
        if s132:IsA("SpecialMesh") then
            s129()
        end
    end
    local s133 = {
        s128.AncestryChanged:Connect(function()
            s.s228.Excluded[s128] = nil
            s.s143()
        end),
        s128.ChildAdded:Connect(s131),
        s128.ChildRemoved:Connect(s131),
        s128:GetPropertyChangedSignal("Size"):Connect(s129),
        s128:GetPropertyChangedSignal("Transparency"):Connect(s129),
        s128:GetPropertyChangedSignal("BrickColor"):Connect(s129),
    }
    s.s85[s128] = s133
    if s128:IsA("MeshPart") then
        table.insert(s133, s128:GetPropertyChangedSignal("MeshId"):Connect(s129))
    end
    s.s143()
end

s.s146 = function(s134)
    if s134:IsA("MeshPart") then
        s.s145(s134)
    elseif s134:IsA("SpecialMesh") then
        if not s.s86[s134] then
            s.s86[s134] = s134.AncestryChanged:Connect(function()
                local s135 = s134.Parent
                if s135 and s135:IsA("BasePart") then
                    s.s145(s135)
                end
                s.s143()
            end)
        end
        if s134.Parent and s134.Parent:IsA("BasePart") then
            s.s145(s134.Parent)
        end
    elseif s134:IsA("Humanoid") or s134:IsA("Tool") then
        table.clear(s.s228.Excluded)
        s.s143()
    end
end

s.s147 = function()
    if s.s116 == "All meshes in area" then
        return s.s136
    end
    return s.s89[s.s116]
end

s.s121 = function()
    local s136 = s.s87[s.s115]
    local s137 = { "All meshes in area" }
    s.s89 = {}
    if not s136 or not s136.meshKeys[s.s136] then
        s.s136 = nil
    end
    if s136 and #s136.parts > 0 then
        for s138, s139 in ipairs(s136.parts) do
            if not s.s114[s139] then
                s.s113 += 1
                s.s114[s139] = s.s113
            end
            local s140 = "Mesh " .. s136.meshKeys[s139]
            if s136.meshCounts[s136.meshKeys[s139]] > 1 then
                s140 = s140 .. " / " .. s.s114[s139]
            end
            s.s89[s140] = s139
            table.insert(s137, s140)
        end
        table.sort(s137, function(s141, s142)
            if s141 == "All meshes in area" then
                return s142 ~= s141
            end
            if s142 == "All meshes in area" then
                return false
            end
            return s141 < s142
        end)
        local s143 = s136.parts[1].Position
        if not (s.s217 and s.s217.Enabled) then
            local s144 = s136.code
                .. " | "
                .. #s136.parts
                .. " meshes | "
                .. string.format("%.1f, %.1f, %.1f", s143.X, s143.Y, s143.Z)
            if s.s82.Text ~= s144 then
                s.s82.Text = s144
            end
        end
    else
        if not (s.s217 and s.s217.Enabled) then
            local s145 = s.s115 == "" and "Select a mesh folder." or "Waiting for the saved mesh area."
            if s.s82.Text ~= s145 then
                s.s82.Text = s145
            end
        end
    end
    s.s94(s.s117, s.s90, s136 and s.s115 or "")
    s.s94(s.s118, s137, s.s116 == "All meshes in area" and "All meshes in area" or (s.s89[s.s116] and s.s116 or ""))
    s.s138.Adornee = s.s147() or (s136 and s136.parts[1])
    s.s138.Enabled = (s.s236() and (s.s138.Adornee ~= nil))
end

s.s219 = function(s146)
    s.s115 = s146
    local s147 = s.s87[s146]
    s.s103 = s147 and s147.folder
    s.s27 = nil
    s.s104, s.s105, s.s101 = s.s103, nil, nil
    if s.s109 then
        s.s109()
    end
    s.s100 = s147 and s147.keys[1]
    s.s116 = "All meshes in area"
    s.s121()
    if s.s108 then
        s.s108(nil, s147, true)
    end
    s.s30:QueueSave()
    s.s29(true)
end
s.s218 = s.s81:Dropdown("World", {}, "", function(s148)
    if s.s217 then
        s.s217.SetWorld(s148)
    end
end, { AllowEmpty = true, Placeholder = "Waiting for worlds" })

s.s117 = s.s81:Dropdown("Area", {}, "", function(s149)
    if s.s217 and s.s217.Enabled then
        s.s217.SelectArea(s149)
    else
        s.s219(s149)
    end
end, { AllowEmpty = true, Placeholder = "Select an area" })

s.s118 = s.s81:Dropdown("Mesh scope", { "All meshes in area" }, "All meshes in area", function(s150)
    s.s116 = s150
    s.s136 = nil
    s.s138.Adornee = s.s147()
    s.s138.Enabled = (s.s236() and (s.s138.Adornee ~= nil))
    s.s30:QueueSave()
    s.s29(true)
end, { AllowEmpty = true, Placeholder = "Waiting for mesh" })

s.s148 = function(s151)
    if s.s102 and s.s102.folder == s151.folder and s.s102.key == s151.key then
        return s.s102.value
    end
    local s152, s153
    local s154
    for s155, s156 in ipairs(s151.parts) do
        if s156:IsDescendantOf(s151.folder) then
            local s157 = s156.Position
            s152 = s152 and Vector3.new(math.min(s152.X, s157.X), math.min(s152.Y, s157.Y), math.min(s152.Z, s157.Z))
                or s157
            s153 = s153 and Vector3.new(math.max(s153.X, s157.X), math.max(s153.Y, s157.Y), math.max(s153.Z, s157.Z))
                or s157
            local s158 = s.s140(s156)
            s154 = s154 or (s158 and tostring(s158.MeshId))
        end
    end
    if not s152 then
        return
    end
    local s159 = (s152 + s153) * 0.5
    local s160 = {
        x = s159.X,
        y = s159.Y,
        z = s159.Z,
        radius = (s153 - s152).Magnitude * 0.5,
        meshId = s154,
        minX = s152.X,
        minY = s152.Y,
        minZ = s152.Z,
        maxX = s153.X,
        maxY = s153.Y,
        maxZ = s153.Z,
    }
    s.s102 = { folder = s151.folder, key = s151.key, value = s160 }
    return s160
end

s.s149 = function(s161, s162)
    if type(s162) ~= "table" then
        return true
    end
    for s163, s164 in ipairs({ "minX", "minY", "minZ", "maxX", "maxY", "maxZ" }) do
        if type(s162[s164]) ~= "number" or s162[s164] ~= s162[s164] or math.abs(s162[s164]) > 10000000 then
            return false
        end
    end
    return s161.X >= s162.minX - 2
        and s161.X <= s162.maxX + 2
        and s161.Z >= s162.minZ - 2
        and s161.Z <= s162.maxZ + 2
        and s161.Y >= s162.minY - 5
        and s161.Y <= s162.maxY + 5
end

s.s150 = RaycastParams.new()
s.s150.FilterType = Enum.RaycastFilterType.Exclude
s.s150.IgnoreWater = false

s.s154 = 0
s.s155 = setmetatable({}, { __mode = "k" })

s.s160, s.s161 = 0, 0

s.s164 = false

s.s166 = function(s165)
    if not s165:IsA("BasePart") then
        return false
    end
    local s166 = s165.Size
    return s165.Anchored and s166.X >= 12 and s166.Z >= 12 and s166.Y <= math.min(s166.X, s166.Z) * 0.25
end

s.s167 = function(s167)
    local s168 = s.s87[s.s115]
    if not s168 or s168.folder ~= s.s104 then
        return
    end
    local s169 = s.s80.LocalPlayer.Character
    if not s.s159 or s.s156 ~= s168.folder or s.s157 ~= s168.key or s.s158 ~= s169 then
        s.s159 = {}
        for s170, s171 in ipairs(s168.parts) do
            if not s.s166(s171) then
                table.insert(s.s159, s171)
            end
        end
        if s169 then
            table.insert(s.s159, s169)
        end
        s.s156, s.s157, s.s158 = s168.folder, s168.key, s169
    end
    s.s150.FilterDescendantsInstances = s.s159
    local s172 = s167 + Vector3.new(0, 1, 0)
    for s173 = 1, 8 do
        local s174 = workspace:Raycast(s172, Vector3.new(0, -512, 0), s.s150)
        if not s174 then
            return
        end
        if s174.Normal.Y >= 0.65 and (s174.Instance:IsA("Terrain") or s.s166(s174.Instance)) then
            return s174
        end
        s.s150:AddToFilter(s174.Instance)
    end
end

s.s168 = function(s175)
    if type(s175) ~= "table" or type(s175.material) ~= "string" or type(s175.kind) ~= "string" then
        return false
    end
    for s176, s177 in ipairs({ "x", "y", "z" }) do
        if type(s175[s177]) ~= "number" or s175[s177] ~= s175[s177] or math.abs(s175[s177]) > 10000000 then
            return false
        end
    end
    return true
end

s.s169 = function(s178, s179)
    if
        not s178
        or not s.s168(s179)
        or tostring(s178.Material) ~= s179.material
        or math.abs(s178.Position.Y - s179.y) > 4
    then
        return false
    end
    if s178.Instance:IsA("Terrain") then
        return s179.kind == "Terrain"
    end
    if s179.kind ~= "Part" or type(s179.color) ~= "table" then
        return false
    end
    local s180 = s178.Instance.Color
    for s181, s182 in ipairs({ s180.R, s180.G, s180.B }) do
        if type(s179.color[s181]) ~= "number" or math.abs(s182 - s179.color[s181]) > 0.04 then
            return false
        end
    end
    return true
end

s.s170 = function(s183, s184, s185)
    s.s151, s.s152 = s183.Instance, tostring(s183.Material)
    s.s154 += 1
    s.s153 = s185
        or {
            x = s184.X,
            y = s183.Position.Y,
            z = s184.Z,
            material = s.s152,
            kind = s183.Instance:IsA("Terrain") and "Terrain" or "Part",
        }
    if not s185 and s183.Instance:IsA("BasePart") then
        local s186 = s183.Instance.Color
        s.s153.color = { s186.R, s186.G, s186.B }
    end
    s.s161, s.s162, s.s163 = 0, nil, nil
    if type(s.s105) == "table" then
        s.s105.surface = s.s153
        s.s101 = s.s105
    end
    if not s185 and not s.s165 then
        s.s165 = task.defer(function()
            s.s165 = nil
            if not s.s126 then
                s.s29(true)
            end
        end)
    end
end

s.s109 = function()
    s.s151, s.s152, s.s153 = nil, nil, nil
    s.s154 += 1
    s.s159, s.s156, s.s157, s.s158 = nil, nil, nil, nil
    s.s160, s.s161 = 0, 0
    s.s162, s.s163 = nil, nil
    s.s164 = false
end

s.s108 = function(s187, s188, s189)
    s.s109()
    s188 = s188 or s.s87[s.s115]
    if not s188 or s188.folder ~= s.s104 then
        return false
    end
    if not s.s95(s.s105) and #s188.parts > 0 then
        s.s105 = s.s148(s188)
        s.s101 = s.s105
    end
    local s190 = s.s80.LocalPlayer.Character
    local s191
    if s.s110 then
        s191 = s.s110()
    else
        s191 = s190 and (s190:FindFirstChild("HumanoidRootPart") or s190.PrimaryPart)
    end
    if not s187 and s189 and s191 then
        local s192
        for s193, s194 in ipairs(s188.parts) do
            if s194.Transparency < 0.99 and not s.s166(s194) then
                local s195 = (s194.Position - s191.Position).Magnitude
                if not s192 or s195 < s192 then
                    s187, s192 = s194, s195
                end
            end
        end
    end
    local s196 = s187 and s187.Position or (s191 and s191.Position)
    if not s196 then
        return false
    end
    local s197 = s.s167(s196)
    if not s197 then
        return false
    end
    s.s170(s197, s196)
    return true
end

s.s171 = function()
    if s.s151 and s.s151:IsDescendantOf(workspace) then
        return true
    end
    if not s.s104 then
        return false
    end
    local s198 = os.clock()
    if s198 < s.s160 then
        return false
    end
    s.s160 = s198 + 0.5
    local s199 = type(s.s105) == "table" and s.s105.surface
    if s.s168(s199) then
        local s200 = Vector3.new(s199.x, s199.y + 3, s199.z)
        local s201 = s.s167(s200)
        if s.s169(s201, s199) then
            s.s170(s201, s200, s199)
            return true
        end
        return false
    end
    local s202 = s.s108(nil, s.s87[s.s115], false)
    if not s202 then
        s.s160 = s198 + 0.5
    end
    return s202
end

s.s172 = function(s203)
    if not s203 or s203.Instance ~= s.s151 then
        return false
    end
    if s.s151:IsA("Terrain") then
        return tostring(s203.Material) == s.s152
    end
    return true
end

s.s106 = function(s204)
    if s.s166(s204) or not s.s171() then
        return false
    end
    local s205, s206 = s204.Position, os.clock()
    local s207 = s.s155[s204]
    if s207 and s207.revision == s.s154 and s206 < s207.untilTime and (s205 - s207.position).Magnitude < 0.5 then
        return s207.allowed
    end
    local s208 = s.s172(s.s167(s205))
    s.s155[s204] = { revision = s.s154, position = s205, untilTime = s206 + 3, allowed = s208 }
    return s208
end

s.s107 = function()
    if not s.s104 then
        return true
    end
    local s209 = s.s80.LocalPlayer.Character
    local s210
    if s.s110 then
        s210 = s.s110()
    else
        s210 = s209 and (s209:FindFirstChild("HumanoidRootPart") or s209.PrimaryPart)
    end
    if not s210 then
        return true
    end
    if not s.s171() then
        return false, "Waiting to identify the selected area's floor..."
    end
    local s211, s212 = s210.Position, os.clock()
    if not s.s162 or s212 >= s.s161 or (s211 - s.s162).Magnitude >= 1.5 then
        s.s162, s.s161 = s211, s212 + 0.15
        s.s163 = s.s172(s.s167(s211))
    end
    if s.s163 then
        s.s164 = false
    elseif s.s127 and not s.s164 then
        s.s164 = true
        local s213 = s209:FindFirstChildOfClass("Humanoid")
        if s213 then
            s213:MoveTo(s210.Position)
        end
    end
    return s.s163, "Outside selected physical area. Return here or use Select on another box."
end

s.s30.gui.Destroying:Once(function()
    if s.s165 then
        task.cancel(s.s165)
        s.s165 = nil
    end
    table.clear(s.s155)
end)

s.s173 = function(s214)
    return s.s104 ~= nil
        and s214:IsDescendantOf(s.s104)
        and s214.Transparency < 0.99
        and (type(s.s105) == "table" and s.s105.surface ~= nil or s.s149(s214.Position, s.s105))
        and s.s106(s214)
end

s.s174 = function(s215, s216)
    if type(s216) ~= "table" or type(s216.meshId) ~= "string" then
        return
    end
    for s217, s218 in ipairs({ "x", "y", "z", "radius" }) do
        if type(s216[s218]) ~= "number" or s216[s218] ~= s216[s218] or math.abs(s216[s218]) > 10000000 then
            return
        end
    end
    if not s.s149(Vector3.new(s216.x or 0, s216.y or 0, s216.z or 0), s216) then
        return
    end
    local s219
    for s220, s221 in pairs(s215) do
        local s222 = s.s148(s221)
        if
            s222
            and s222.meshId == s216.meshId
            and s.s149(Vector3.new(s222.minX, s222.minY, s222.minZ), s216)
            and s.s149(Vector3.new(s222.maxX, s222.maxY, s222.maxZ), s216)
            and (Vector3.new(s222.x, s222.y, s222.z) - Vector3.new(s216.x, s216.y, s216.z)).Magnitude <= 6
        then
            if s219 then
                return
            end
            s219 = s220
        end
    end
    return s219
end

s.s120 = function()
    local s223 = {}
    for s224 in pairs(s.s85) do
        if not s224:IsDescendantOf(workspace) or not s.s140(s224) then
            s.s144(s224)
        else
            local s225 = s.s139(s224)
            if s225 then
                local s226 = s223[s225]
                if not s226 then
                    s226 = {
                        folder = s225,
                        parts = {},
                        keys = {},
                        meshKeys = {},
                        meshCounts = {},
                        code = "Folder",
                    }
                    s223[s225] = s226
                end
                local s227 = s.s142(s224)
                table.insert(s226.parts, s224)
                s226.maxRadius = math.max(s226.maxRadius or 0, s224.Size.Magnitude * 0.5)
                table.insert(s226.keys, s227)
                s226.meshKeys[s224] = s227
                s226.meshCounts[s227] = (s226.meshCounts[s227] or 0) + 1
                if not s.s114[s224] then
                    s.s113 += 1
                    s.s114[s224] = s.s113
                end
            end
        end
    end
    local s228, s229, s230 = {}, {}, {}
    for s231, s232 in pairs(s223) do
        table.sort(s232.keys)
        table.sort(s232.parts, function(s233, s234)
            local s235, s236 = s232.meshKeys[s233], s232.meshKeys[s234]
            return s235 == s236 and s.s114[s233] < s.s114[s234] or s235 < s236
        end)
        local s237 = table.concat(s232.keys, "|")
        local s238 = s.s91[s232.folder]
        if not s238 or s238.signature ~= s237 then
            s238 = { signature = s237, key = "Area " .. s.s141(s237) }
            s.s91[s232.folder] = s238
        end
        s232.key = s238.key
        s230[s232.key] = (s230[s232.key] or 0) + 1
    end
    local s239, s240 = nil, 0
    for s241, s242 in pairs(s223) do
        s242.ambiguous = s230[s242.key] > 1
        local s243 = s242.key .. (s242.ambiguous and " / " .. s242.code or "")
        s228[s243] = s242
        table.insert(s229, s243)
        if s.s100 and s242.meshCounts[s.s100] then
            s239 = s243
            s240 += 1
        end
        if s.s103 == s242.folder then
            s.s115 = s243
        end
    end
    s.s87 = s228
    if not s.s104 and s.s95(s.s105) and s.s27 then
        local s244 = s.s97(s.s27)
        local s245 = s244 and s223[s244]
        if s245 and #s245.parts > 0 then
            local s246 = 0
            for s247, s248 in ipairs(s245.parts) do
                if s.s149(s248.Position, s.s105) then
                    s246 += 1
                end
            end
            if s246 / #s245.parts >= 0.75 then
                s.s104, s.s103 = s244, s244
            end
        end
    end
    if s.s104 then
        local s249
        for s250, s251 in pairs(s.s87) do
            if s251.folder == s.s104 then
                s249 = s250
                break
            end
        end
        if s249 then
            s.s115 = s249
        elseif not s.s104:IsDescendantOf(workspace) then
            local s252 = s.s174(s.s87, s.s105)
            if s252 then
                s.s115 = s252
                s.s104 = s.s87[s252].folder
            end
        end
        if not s.s87[s.s115] or s.s87[s.s115].folder ~= s.s104 then
            local s253 = s.s115 ~= "" and s.s115 or "Selected area (waiting)"
            s.s115 = s253
            s.s87[s253] = {
                folder = s.s104,
                parts = {},
                keys = {},
                meshKeys = {},
                meshCounts = {},
                key = "waiting",
                code = "Selected area",
            }
            table.insert(s229, s253)
        end
        s.s103 = s.s104
    else
        local s254 = s.s87[s.s115]
        if not s254 and s240 == 1 then
            s.s115 = s239
            s254 = s.s87[s.s115]
        end
        if not s254 and s.s101 then
            s.s115 = s.s174(s.s87, s.s101) or s.s115
            s254 = s.s87[s.s115]
        end
        if s254 then
            s.s104, s.s103 = s254.folder, s254.folder
            s.s105 = s.s95(s.s105) and s.s105 or s.s148(s254)
            s.s101 = s.s105
            s.s100 = s.s100 or s254.keys[1]
        end
    end
    local s255 = s.s87[s.s115]
    if s255 and #s255.parts > 0 and not s.s105 then
        s.s105 = s.s148(s255)
        s.s101 = s.s105
    end
    table.sort(s229)
    s.s90 = s229
    s.s121()
end

s.s176 = function()
    s.s104, s.s103 = nil, nil
    if s.s175 then
        task.cancel(s.s175)
    end
    s.s175 = task.defer(function()
        s.s175 = nil
        if not s.s126 then
            s.s105 = s.s101
            if s.s109 then
                s.s109()
            end
            s.s120()
            s.s29(true)
        end
    end)
end

s.s177 = function(s256, s257, s258)
    if s.s30.settingsStore and type(s.s30.savedControls) == "table" then
        s.s30.savedControls[s256] = { Read = s257, Apply = s258 }
    end
end
s.s177("ubs.mesh.area", function()
    local s259 = s.s87[s.s115]
    return s259 and s259.ambiguous and "" or s.s115
end, function(s260)
    s.s115 = type(s260) == "string" and s260 or ""
    s.s176()
end)
s.s177("ubs.mesh.anchor", function()
    return s.s100
end, function(s261)
    s.s100 = type(s261) == "string" and s261 or nil
    s.s176()
end)
s.s177("ubs.mesh.region", function()
    local s262 = s.s87[s.s115]
    if not s.s105 and s262 and #s262.parts > 0 then
        s.s105 = s.s148(s262)
    end
    s.s101 = s.s105 or s.s101
    return s.s101
end, function(s263)
    s.s101, s.s105 = s263, s263
    s.s176()
end)
s.s177("ubs.mesh.target", function()
    return string.find(s.s116, " / ", 1, true) and "All meshes in area" or s.s116
end, function(s264)
    s.s116 = type(s264) == "string" and s264 ~= "Automatic" and s264 or "All meshes in area"
    s.s121()
end)

s.s23 = function()
    local s265 = s.s87[s.s115]
    local s266 = s.s104
    if s265 and s265.folder == s266 and #s265.parts > 0 and not s.s95(s.s105) then
        s.s105 = s.s148(s265)
        s.s101 = s.s105
    end
    if s266 and s266:IsDescendantOf(workspace) then
        s.s27 = s.s96(s266) or s.s27
    end
    return {
        version = 2,
        userId = s.s17.UserId,
        placeId = game.PlaceId,
        autoFarm = s.s26,
        areaKey = s.s115,
        anchor = s.s100,
        region = s.s95(s.s105) and s.s105 or s.s101,
        scope = s.s116,
        path = s.s27,
    },
        s266
end
s.s20.Session.Flush = function()
    s.s29(false)
end

s.s178 = function()
    s.s133 = nil
    local s267 = s.s130
    s.s130 = nil
    if s267 and s.s129 then
        pcall(s.s129.SendMouseButtonEvent, s.s129, s267.X, s267.Y, 0, false, game, 0)
    end
end

s.s179 = function()
    local s268 = s.s135
    s.s135 = nil
    if s268 and s268.camera.Parent then
        s268.camera.CameraType = s268.kind
        if s268.subject and s268.subject.Parent then
            s268.camera.CameraSubject = s268.subject
        end
    end
end

s.s180 = function()
    s.s134 = nil
    s.s179()
    s.s127 = false
    s.s178()
    local s269 = s.s128
    s.s128 = nil
    if s269 and s269 ~= coroutine.running() and coroutine.status(s269) ~= "dead" then
        task.cancel(s269)
    end
    s.s223("Disabled")
end

s.s181 = function(s270, s271, s272)
    if not s.s173(s270) or not s.s140(s270) or not (s.s217 and s.s217.Enabled or s.s139(s270)) then
        return
    end
    for s273, s274 in ipairs(s.s93) do
        local s275 = s270.CFrame:PointToWorldSpace(s274 * s270.Size)
        local s276, s277 = s271:WorldToViewportPoint(s275)
        if s277 and s276.Z > 0 then
            local s278 = false
            local s279 = s.s30.shell
            if s279 and s279.Visible and s.s30.gui.Enabled then
                local s280, s281 = s279.AbsolutePosition, s279.AbsoluteSize
                s278 = s276.X >= s280.X and s276.Y >= s280.Y and s276.X <= s280.X + s281.X and s276.Y <= s280.Y + s281.Y
            end
            local s282 = s.s80.LocalPlayer:FindFirstChildOfClass("PlayerGui")
            for s283, s284 in ipairs(s282 and s282:GetGuiObjectsAtPosition(s276.X, s276.Y) or {}) do
                if
                    (s284:IsA("ScrollingFrame") and s284.Active)
                    or s284:IsA("GuiButton")
                    or s284:IsA("TextBox")
                    or (s284:IsDescendantOf(s.s30.gui) and s284.BackgroundTransparency < 1)
                then
                    s278 = true
                    break
                end
            end
            if not s278 then
                local s285 = s271.CFrame.Position
                local s286 = s271:ViewportPointToRay(s276.X, s276.Y)
                local s287 = workspace:Raycast(s286.Origin, s286.Direction * ((s275 - s286.Origin).Magnitude + 2), s272)
                if s287 and s287.Instance == s270 then
                    return Vector2.new(s276.X, s276.Y)
                end
            end
        end
    end
end

s.s182 = function(s288, s289)
    local s290 = s288.CFrame:PointToObjectSpace(s289.Position)
    local s291 = s288.Size * 0.5
    local s292 = math.max(math.abs(s290.X) - s291.X, 0)
    local s293 = math.max(math.abs(s290.Y) - s291.Y, 0)
    local s294 = math.max(math.abs(s290.Z) - s291.Z, 0)
    return math.sqrt(s292 * s292 + s293 * s293 + s294 * s294)
end

s.s183 = function(s295, s296, s297, s298)
    local s299 = s.s80.LocalPlayer.Character
    local s300 = s299 and (s299:FindFirstChild("HumanoidRootPart") or s299.PrimaryPart)
    if not s300 or not s300:IsA("BasePart") or #s295.parts == 0 then
        return nil, nil, nil
    end
    local s301, s302 = s300.Position, os.clock()
    if not s298 or s298.folder ~= s295.folder or s298.revision ~= s295.key or s298.root ~= s300 then
        s298 = {
            folder = s295.folder,
            revision = s295.key,
            root = s300,
            origin = s301,
            visited = setmetatable({}, { __mode = "k" }),
            retry = setmetatable({}, { __mode = "k" }),
            index = 1,
            candidates = {},
            scanning = true,
        }
    end
    if (s301 - s298.origin).Magnitude >= 8 then
        s298.index, s298.candidates, s298.origin = 1, {}, s301
    end
    s298.scanning = true
    local s303 = s302 + 0.0015
    for s304 = 1, 128 do
        local s305 = s295.parts[s298.index]
        if not s305 then
            break
        end
        s298.index += 1
        if s.s173(s305) and s295.folder == s.s104 and (not s.s88[s305] or s.s88[s305] <= s302) then
            local s306 = s.s182(s305, s300)
            local s307 = s298.candidates
            local s308 = #s307 + 1
            while s308 > 1 and s306 < s307[s308 - 1].score do
                s308 -= 1
            end
            if s308 <= 8 then
                table.insert(s307, s308, { part = s305, score = s306 })
                if #s307 > 8 then
                    table.remove(s307)
                end
            end
        end
        if os.clock() >= s303 then
            break
        end
    end
    if s298.index <= #s295.parts then
        return nil, nil, s298
    end
    local s309, s310
    for s311, s312 in ipairs(s298.candidates) do
        if s.s173(s312.part) and s295.folder == s.s104 and (not s.s88[s312.part] or s.s88[s312.part] <= os.clock()) then
            local s313 = s.s182(s312.part, s300)
            if not s310 or s313 < s310 then
                s309, s310 = s312.part, s313
            end
        end
    end
    s298.index, s298.candidates, s298.origin, s298.scanning = 1, {}, s301, false
    return s309, nil, s298
end

s.s184 = function()
    local s314 = s.s78:GetFocusedTextBox()
    local s315 = s314
    while s315 do
        if s315:IsA("GuiObject") and not s315.Visible then
            return false
        end
        if s315:IsA("LayerCollector") and not s315.Enabled then
            return false
        end
        s315 = s315.Parent
    end
    return s314 ~= nil
end

s.s185 = function()
    if s.s217 and s.s217.Collecting then
        return "Collecting treasures | " .. s.s217.TreasureStatus
    end
    if s.s123 then
        return "Paused: choosing a new area"
    end
    if s.s79.MenuIsOpen then
        return "Paused: Roblox menu is open"
    end
    if s.s30.isOpen then
        return "Paused: minimize the interface to farm"
    end
    local s316, s317 = s.s107()
    if not s316 then
        return s317
    end
    if s.s184() then
        return "Paused: typing in a text box"
    end
end

s.s189 = 0
s.s190 = function()
    local s318 = s.s80.LocalPlayer.Character
    local s319 = os.clock()
    if s318 ~= s.s186 or s319 >= s.s189 or (s.s187 and not s.s187.Parent) then
        s.s186 = s318
        s.s189 = s319 + 0.2
        s.s187 = s318 and (s318:FindFirstChild("HumanoidRootPart") or s318.PrimaryPart)
        s.s188 = s318 and s318:FindFirstChildOfClass("Humanoid")
    end
    if not s.s187 or not s.s187:IsA("BasePart") or (s.s188 and s.s188.Health <= 0) then
        return
    end
    return s.s187, s.s188
end

s.s110 = s.s190

s.s191 = function(s320, s321, s322)
    if not s.s173(s320.part) then
        return "removed"
    end
    if not s322 then
        return "character"
    end
    if s322 ~= s320.root then
        return "respawn"
    end
    local s323 = s.s182(s320.part, s322)
    if s323 <= 4 then
        s320.arrived = s320.arrived or s321
        return "farming", s323
    end
    s320.arrived = nil
    if s323 < s320.best - 0.75 then
        s320.best, s320.progress = s323, s321
    end
    if s321 >= s320.deadline or s321 - s320.progress >= 12 then
        return "stuck", s323
    end
    return "walking", s323
end

s.s192 = s.s80.LocalPlayer:GetMouse()
s.s193 = 0
s.s194 = RaycastParams.new()
s.s194.FilterType = Enum.RaycastFilterType.Exclude
s.s195 = function(s324, s325)
    local s326 = s.s80.LocalPlayer.Character
    s.s194.FilterDescendantsInstances = s326 and { s326 } or {}
    local s327 = s324:ViewportPointToRay(s325.X, s325.Y)
    local s328 = workspace:Raycast(s327.Origin, s327.Direction * 10000, s.s194)
    return s328 and s328.Instance
end

s.s196 = function(s329, s330)
    local s331, s332 = os.clock(), workspace.CurrentCamera
    if not s.s173(s329) or not s332 or s331 < s.s111 or s.s195(s332, s330) ~= s329 then
        s.s178()
        return false
    end
    s.s136 = s329
    s.s138.Adornee, s.s138.Enabled = s329, (s.s236() and true)
    local s333, s334 = true, nil
    if s.s131 ~= s329 or not s.s132 or (s330 - s.s132).Magnitude > 0.75 then
        s.s178()
        s.s131 = s329
        s333, s334 = pcall(function()
            s.s129:SendMouseMoveEvent(s330.X, s330.Y, game)
        end)
        if s333 then
            s.s132 = s330
            s.s193 = s331 + 1 / 240
        end
    elseif s331 >= s.s193 then
        local s335 = s.s78:GetMouseLocation()
        local s336 = (s335 - s330).Magnitude <= 2 and s.s192.Target == s329 and s.s195(s332, s335) == s329
        if not s336 then
            s.s178()
            s.s132 = nil
            return false
        end
        if s.s133 ~= s329 then
            s333, s334 = pcall(s.s129.SendMouseButtonEvent, s.s129, s335.X, s335.Y, 0, true, game, 0)
            if s333 then
                s.s133, s.s130 = s329, s335
            end
        end
    end
    if not s333 then
        s.s178()
        s.s132 = nil
        s.s111 = s331 + 2
        s.s223("Mouse input unavailable. Retrying...")
        if s331 >= s.s112 then
            s.s112 = s331 + 10
            s.s30:Notify({ Kind = "Warning", Title = "Hold Click", Text = tostring(s334) })
        end
        return false
    end
    return s.s133 == s329
end

s.s197 = function(s337)
    for s338, s339 in pairs(s337:GetAttributes()) do
        local s340 = string.lower(s338):gsub("[%s_]", "")
        if (s340 == "health" or s340 == "hp" or s340 == "currenthealth") and type(s339) == "number" then
            return function()
                if s337.Parent then
                    return s337:GetAttribute(s338)
                end
            end
        end
    end
    local s341 = s337
    if s337.Parent and s337.Parent:IsA("Model") and s337.Parent.PrimaryPart == s337 then
        s341 = s337.Parent
    end
    local s342, s343
    for s344, s345 in ipairs(s341:GetDescendants()) do
        if s345:IsA("TextLabel") or s345:IsA("TextButton") then
            local s346 = s345.Text:gsub("<.->", "")
            local s347, s348 = s346:match("([%d,%.]+)%s*/%s*([%d,%.]+)")
            s347 = s347 and tonumber((s347:gsub(",", "")))
            s348 = s348 and tonumber((s348:gsub(",", "")))
            if s347 and s348 and s348 > 0 and s347 >= 0 and s347 <= s348 then
                local s349 = string.lower(s345.Name)
                local s350 = (s349:find("health", 1, true) or s349:find("hp", 1, true)) and 2 or 1
                if not s343 or s350 > s343 then
                    s342, s343 = s345, s350
                end
            end
        end
    end
    if s342 then
        return function()
            if not s342.Parent then
                return
            end
            local s351 = s342.Text:gsub("<.->", ""):match("([%d,%.]+)%s*/%s*[%d,%.]+")
            return s351 and tonumber((s351:gsub(",", "")))
        end
    end
end

s.s198 = function(s352, s353, s354)
    if not s352.watchAt then
        s352.watchAt, s352.moveAt, s352.moveDistance = s353, s353, s354
        s352.damageAt, s352.nextRearm = s353, s353 + 2
        s352.movePosition = s352.root.Position
        s352.goodAt, s352.recoveryCount = s353, 0
    end
    if s353 < s.s111 then
        s352.watchAt, s352.moveAt, s352.damageAt, s352.goodAt = s353, s353, s353, s353
        s352.recoveryCount, s352.nextRearm = 0, s353 + 2
        return "Mouse input unavailable. Retrying...", false
    end
    if s354 < s352.moveDistance - 0.5 or (s352.root.Position - s352.movePosition).Magnitude >= 0.75 then
        s352.moveAt, s352.moveDistance, s352.movePosition = s353, s354, s352.root.Position
        if s354 > 4 then
            s352.goodAt, s352.recoveryCount = s353, 0
        end
    end
    if s353 >= (s352.nextHealth or 0) then
        s352.nextHealth = s353 + 0.4
        if not s352.reader and s353 >= (s352.nextResolve or 0) then
            s352.nextResolve = s353 + 2
            s352.reader = s.s197(s352.part)
        end
        local s355 = s352.reader and s352.reader()
        if type(s355) == "number" and s355 == s355 and s355 >= 0 then
            if s352.health and s355 < s352.health then
                s352.damageAt = s353
                s352.hadDamage = true
                s352.goodAt, s352.recoveryCount = s353, 0
            end
            s352.health = s355
        elseif s352.reader then
            s352.reader = nil
            s352.health = nil
        end
    end
    local s356 = s352.hadDamage and s353 - s352.damageAt < 4
    local s357 = s354 > 4 and s353 - s352.moveAt >= 2.5 and not s356
    local s358 = s354 <= 4 and s352.health and s352.health > 0 and s353 - s352.damageAt >= 4
    local s359 = s354 <= 4 and not s352.health and s353 - s352.watchAt >= 5
    if s352.health == 0 then
        s352.zeroAt = s352.zeroAt or s353
        if s353 - s352.zeroAt >= 1.5 then
            return "Box defeated. Choosing the next target...", true
        end
        return "Box health is zero. Waiting for removal...", false
    end
    s352.zeroAt = nil
    local s360 = (not s352.clicked or s353 - s352.clicked > 0.3) and s353 - (s352.goodAt or s352.watchAt) >= 7
    if s360 or ((s352.recoveryCount or 0) >= 2 and s353 - s352.goodAt >= 12 and not s356) then
        return "Target blocked. Trying another box in this area...", true
    end
    if s353 >= s352.nextRearm and (s357 or s358 or s359) then
        s352.recoveryCount = (s352.recoveryCount or 0) + 1
        if s352.recoveryCount >= 3 then
            return "No progress after retries. Trying another box in this area...", true
        end
        s.s178()
        s.s131, s.s132 = nil, nil
        s352.rearmUntil = s353 + 0.12
        s352.nextRearm = s353 + 4
        s352.moveAt, s352.moveDistance = s353, s354
        if s.s135 then
            s.s135.nextPointer = 0
        end
        return "Re-engaging this box after no progress..."
    end
end

s.s199 = Instance.new("Highlight")
s.s199.Name = "UBSNextTarget"
s.s199.FillColor = Color3.fromRGB(75, 215, 255)
s.s199.OutlineColor = s.s199.FillColor
s.s199.FillTransparency = 0.6
s.s199.OutlineTransparency = 0.05
s.s199.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
s.s199.Enabled = (s.s236() and false)
s.s199.Parent = workspace

s.s200 = Instance.new("ScreenGui")
s.s200.Name = "UBSFarmStatus"
s.s200.ResetOnSpawn = false
s.s200.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
s.s200.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
s.s200.DisplayOrder = 100
s.s200.Enabled = false
s.s200.Parent = s.s80.LocalPlayer:FindFirstChildOfClass("PlayerGui") or s.s30.gui.Parent
s.s201 = Instance.new("Frame")
s.s201.AnchorPoint = Vector2.new(0.5, 0)
s.s201.Position = UDim2.new(0.5, 0, 0, 12)
s.s201.Size = UDim2.new(0.82, 0, 0, 58)
s.s201.BackgroundColor3 = Color3.fromRGB(18, 20, 24)
s.s201.BackgroundTransparency = 0.12
s.s201.BorderSizePixel = 0
s.s201.Active = false
s.s201.Parent = s.s200
s.s202 = Instance.new("UISizeConstraint")
s.s202.MaxSize = Vector2.new(500, 58)
s.s202.Parent = s.s201
s.s202 = nil
s.s203 = Instance.new("UICorner")
s.s203.CornerRadius = UDim.new(0, 9)
s.s203.Parent = s.s201
s.s203 = nil
s.s204 = Instance.new("UIStroke")
s.s204.Color = Color3.fromRGB(255, 167, 94)
s.s204.Transparency = 0.5
s.s204.Thickness = 1
s.s204.Parent = s.s201
s.s204 = nil
s.s205 = Instance.new("TextLabel")
s.s205.BackgroundTransparency = 1
s.s205.Position = UDim2.new(0, 10, 0, 5)
s.s205.Size = UDim2.new(1, -20, 0, 15)
s.s205.Font = Enum.Font.GothamMedium
s.s205.TextSize = 10
s.s205.TextColor3 = Color3.fromRGB(170, 178, 191)
s.s205.Text = "UBS AUTOMATION | R14"
s.s205.Active = false
s.s205.Parent = s.s201
s.s205 = nil
s.s206 = Instance.new("TextLabel")
s.s206.BackgroundTransparency = 1
s.s206.Position = UDim2.new(0, 10, 0, 22)
s.s206.Size = UDim2.new(1, -20, 0, 29)
s.s206.Font = Enum.Font.GothamMedium
s.s206.TextSize = 12
s.s206.TextWrapped = true
s.s206.TextColor3 = Color3.fromRGB(240, 242, 246)
s.s206.Text = "Waiting for farming..."
s.s206.Active = false
s.s206.Parent = s.s201
s.s201 = nil

s.s208 = 0

s.s209 = function()
    local s361 = (s.s127 or s.s217 and s.s217.Collecting) and not s.s126
    local s362 = s361 and not s.s30.isOpen
    if s.s200.Enabled ~= s362 then
        s.s200.Enabled = s362
    end
    if s.s200.Enabled and s.s206.Text ~= s.s84.Text then
        s.s206.Text = s.s84.Text
    end
    if not s.s236() then
        s.s138.Enabled = (s.s236() and false)
        s.s199.Enabled = (s.s236() and false)
        s.s207 = nil
        return
    end
    if s.s217 and s.s217.Collecting then
        s.s199.Enabled = (s.s236() and false)
        s.s199.Adornee = nil
        return
    end
    if not s361 then
        s.s199.Enabled = (s.s236() and false)
        s.s199.Adornee = nil
        s.s207 = nil
        return
    end
    if not s.s107() then
        s.s138.Adornee, s.s138.Enabled = nil, (s.s236() and false)
        s.s199.Adornee, s.s199.Enabled = nil, (s.s236() and false)
        return
    end
    local s363 = s.s134 and s.s134.part
    local s364 = s363 and s.s173(s363) and s363 or nil
    if s.s138.Adornee ~= s364 then
        s.s138.Adornee = s364
    end
    if s.s138.Enabled ~= (s364 ~= nil) then
        s.s138.Enabled = (s.s236() and (s364 ~= nil))
    end
    if s.s199.Adornee and (not s.s173(s.s199.Adornee) or s.s199.Adornee == s363) then
        s.s199.Adornee, s.s199.Enabled = nil, (s.s236() and false)
    end
    local s365 = s.s87[s.s115]
    local s366 = s.s190()
    local s367 = os.clock()
    if not s365 or s365.folder ~= s.s104 or not s366 then
        s.s199.Adornee, s.s199.Enabled = nil, (s.s236() and false)
        s.s207 = nil
        return
    end
    if s367 < s.s208 then
        return
    end
    if
        not s.s207
        or s.s207.folder ~= s365.folder
        or s.s207.key ~= s365.key
        or s.s207.current ~= s363
        or s.s207.root ~= s366
    then
        s.s207 = { folder = s365.folder, key = s365.key, current = s363, root = s366, index = 1 }
    end
    local s368 = s.s207
    local s369 = s367 + 0.001
    for s370 = 1, 32 do
        local s371 = s365.parts[s368.index]
        if not s371 then
            break
        end
        s368.index += 1
        if
            s371 ~= s363
            and s.s173(s371)
            and (not s.s88[s371] or s.s88[s371] <= s367)
            and (s.s116 == "All meshes in area" or s.s89[s.s116] == s371)
        then
            local s372 = s.s182(s371, s366)
            if not s368.distance or s372 < s368.distance then
                s368.best, s368.distance = s371, s372
            end
        end
        if os.clock() >= s369 then
            break
        end
    end
    if s368.index > #s365.parts then
        s.s199.Adornee = s368.best
        s.s199.Enabled = (s.s236() and (s368.best ~= nil))
        s.s207 = nil
        s.s208 = s367 + 0.4
    end
end

s.s30.gui.Destroying:Once(function()
    s.s200:Destroy()
    s.s199:Destroy()
end)

s.s210 = game:GetService("RunService")
s.s211 = "UBSAutomationCamera_" .. tostring(s.s80.LocalPlayer.UserId)
s.s212 = RaycastParams.new()
s.s212.FilterType = Enum.RaycastFilterType.Exclude
s.s213 = function(s373)
    local s374 = s.s134
    if not s374 or not s.s127 or s.s126 or s.s185() then
        s.s178()
        s.s179()
        return
    end
    local s375 = s.s190()
    local s376 = workspace.CurrentCamera
    if not s375 or not s376 or s374.folder ~= s.s104 or not s.s173(s374.part) then
        s.s178()
        s.s179()
        return
    end
    if not s.s135 or s.s135.camera ~= s376 then
        s.s179()
        local s377 = (s376.CFrame.Position - s375.Position).Magnitude
        s.s135 = {
            camera = s376,
            kind = s376.CameraType,
            subject = s376.CameraSubject,
            distance = math.clamp(s377, 10, 22),
            nextCollision = 0,
            nextPointer = 0,
        }
        s376.CameraType = Enum.CameraType.Scriptable
    end
    local s378 = s.s135
    local s379 = os.clock()
    if s374.lostAt and s379 - s374.lostAt >= 0.35 and s379 >= (s378.nextOrbit or 0) then
        s378.orbitIndex = ((s378.orbitIndex or 0) + 1) % 8
        s378.orbitAngle = ({ 0, 0.55, -0.55, 1.05, -1.05, 1.55, -1.55, 3.14 })[s378.orbitIndex + 1]
        s378.nextOrbit = s379 + 0.5
        s378.nextCollision = 0
    end
    local s380 = s374.part.Position - s375.Position
    local s381 = Vector3.new(s380.X, 0, s380.Z)
    if s381.Magnitude >= 6 then
        s378.direction = s381.Unit
    elseif s378.direction then
        s381 = s378.direction
    end
    if s381.Magnitude < 0.1 then
        local s382 = s375.CFrame.LookVector
        s381 = Vector3.new(s382.X, 0, s382.Z)
    end
    if s381.Magnitude < 0.1 then
        s381 = Vector3.new(0, 0, -1)
    end
    s378.direction = s381.Unit
    local s383 = s375.Position + Vector3.new(0, 3, 0)
    local s384 = s378.orbitAngle or 0
    local s385 = Vector3.new(-s381.Unit.Z, 0, s381.Unit.X)
    local s386 = s381.Unit * math.cos(s384) + s385 * math.sin(s384)
    local s387 = s375.Position - s386 * s378.distance + Vector3.new(0, 8, 0)
    if s.s221 then
        s387 = s.s221.CameraPosition(s374.part, s375, s378, s387)
    end
    local s388 = os.clock()
    s.s212.FilterDescendantsInstances = { s.s80.LocalPlayer.Character }
    if s388 >= s378.nextCollision then
        s378.nextCollision = s388 + 0.12
        local s389 = workspace:Raycast(s383, s387 - s383, s.s212)
        s378.wallDistance = s389 and math.max(1, (s389.Position - s383).Magnitude - 0.75) or nil
    end
    if s378.wallDistance then
        local s390 = s387 - s383
        s387 = s383 + s390.Unit * math.min(s390.Magnitude, s378.wallDistance)
    end
    local s391 = s374.part.Position
    if s378.target ~= s374.part then
        s378.target, s378.focusLocked, s378.stableAt = s374.part, false, nil
    end
    if (s387 - s391).Magnitude > 0.1 then
        local s392 = 1 - math.exp(-16 * math.min(s373, 0.1))
        if s378.focusLocked then
            local s393 = s376.CFrame.Position:Lerp(s387, s392)
            s376.CFrame = CFrame.lookAt(s393, s391)
        else
            s376.CFrame = s376.CFrame:Lerp(CFrame.lookAt(s387, s391), s392)
            local s394, s395 = s376:WorldToViewportPoint(s391)
            local s396 = s376.ViewportSize * 0.5
            if s395 and (Vector2.new(s394.X, s394.Y) - s396).Magnitude <= 8 then
                s378.stableAt = s378.stableAt or os.clock()
                if os.clock() - s378.stableAt >= 1 / 60 then
                    s378.focusLocked = true
                end
            else
                s378.stableAt = nil
            end
        end
    end
    if s.s133 == s374.part and s.s192.Target ~= s374.part then
        s.s178()
    end
    if s388 >= s378.nextPointer then
        s378.nextPointer = s388 + (s.s133 == s374.part and 0.05 or 0)
        local s397 = s.s181(s374.part, s376, s.s212)
        s374.point = s397
        if s374.rearmUntil and s388 < s374.rearmUntil then
            s.s178()
        elseif s397 then
            if s.s196(s374.part, s397) then
                s374.clicked, s374.lostAt, s374.blockReason = s388, nil, nil
            else
                s374.lostAt = s374.lostAt or s388
                s374.blockReason = "Re-aiming: waiting for cursor confirmation..."
            end
        else
            s.s178()
            s374.lostAt = s374.lostAt or s388
            s374.blockReason = "Re-aiming: the view of this box is blocked..."
        end
    end
end
s.s214 = 0
s.s215 = 0
s.s210:BindToRenderStep(s.s211, Enum.RenderPriority.Camera.Value + 1, function(s398)
    if os.clock() >= s.s215 then
        s.s215 = os.clock() + 0.2
        pcall(s.s209)
    end
    if not s.s127 and not s.s135 and not s.s130 then
        return
    end
    if os.clock() < s.s214 then
        return
    end
    local s399 = pcall(s.s213, s398)
    if not s399 then
        s.s178()
        s.s179()
        s.s214 = os.clock() + 0.5
        s.s223("Recovering camera. Farm remains enabled...")
    end
end)
s.s30.gui.Destroying:Once(function()
    s.s210:UnbindFromRenderStep(s.s211)
    s.s178()
    s.s179()
end)

s.s119 = s.s83:Toggle("Auto Farm", false, function(s400)
    if s.s25 then
        return
    end
    s.s26 = s400
    if s.s217 then
        s.s217.ShiftLock(s400)
    end
    if s400 and s.s123 then
        s.s216(false)
    end
    s.s29(true)
    s.s180()
    if not s400 or s.s126 then
        return
    end
    local s401, s402 = pcall(game.GetService, game, "VirtualInputManager")
    if not s401 or not s402 then
        s.s30:Notify({
            Kind = "Error",
            Title = "Auto Click",
            Text = "Mouse input is unavailable in this environment.",
        })
    end
    s.s129 = s401 and s402 or nil
    s.s127 = true
    s.s30:SetOpen(false)
    s.s128 = task.defer(function()
        local s403, s404, s405
        local s406 = RaycastParams.new()
        s406.FilterType = Enum.RaycastFilterType.Exclude
        while s.s127 and not s.s126 and not s.s30.destroyed do
            local s407 = 0.12
            local s408, s409 = pcall(function()
                if not s.s129 and os.clock() >= s.s111 then
                    local s410, s411 = pcall(game.GetService, game, "VirtualInputManager")
                    s.s129 = s410 and s411 or nil
                    s.s111 = os.clock() + 2
                end
                local s412, s413 = s.s87[s.s115], workspace.CurrentCamera
                local s414 = os.clock()
                if s.s217 then
                    s.s217.ShiftLock(s.s26)
                end
                local s415 = s.s185()
                if s415 then
                    s405 = s405 or s414
                    s.s178()
                    s.s179()
                    s.s223(s415)
                else
                    if s405 and s404 then
                        local s416 = s414 - s405
                        s404.deadline += s416
                        s404.progress += s416
                        s404.lastClick += s416
                        for s417, s418 in ipairs({
                            "watchAt",
                            "moveAt",
                            "damageAt",
                            "nextRearm",
                            "goodAt",
                            "lostAt",
                            "clicked",
                            "reachedAt",
                        }) do
                            if type(s404[s418]) == "number" then
                                s404[s418] += s416
                            end
                        end
                        if s404.arrived then
                            s404.arrived += s416
                        end
                    end
                    s405 = nil
                    local s419, s420 = s.s190()
                    if
                        s404
                        and (
                            not s412
                            or s404.folder ~= s.s104
                            or s404.folder ~= s412.folder
                            or s404 ~= s.s134
                            or s404.scope ~= s.s116
                            or not s.s173(s404.part)
                        )
                    then
                        s404, s403, s.s134 = nil, nil, nil
                        s.s178()
                        s.s179()
                    end
                    s406.FilterDescendantsInstances = s.s80.LocalPlayer.Character and { s.s80.LocalPlayer.Character }
                        or {}
                    if s404 then
                        local s421, s422 = s.s191(s404, s414, s419)
                        if s421 == "removed" then
                            if s403 then
                                s403.visited[s404.part] = true
                                s403.anchor = s419 and s419.Position or s403.anchor
                            end
                            s404, s.s134 = nil, nil
                            s.s178()
                            s407 = 0
                            s.s223("Box destroyed. Choosing the nearest target...")
                        elseif s421 == "respawn" then
                            s404, s403, s.s134 = nil, nil, nil
                            s.s178()
                            s.s179()
                            s407 = 0
                            s.s223("Character respawned. Replanning...")
                        elseif s421 == "character" then
                            s405 = s405 or s414
                            s.s178()
                            s.s179()
                            s.s223("Waiting for your character...")
                        elseif s421 == "stuck" then
                            s404.deadline, s404.progress = s414 + 30, s414
                            s404.point = nil
                            s.s178()
                            s.s179()
                            s.s223("Retrying the same nearest box...")
                        else
                            s407 = 0.035
                            s.s223(s.s230.Describe(s404, s421, s422))
                            local s423, s424 = s.s198(s404, s414, s422)
                            if s424 then
                                s407 = 0
                                s.s88[s404.part] = s414 + (s404.blockedCooldown or 20)
                                s404, s403, s.s134 = nil, nil, nil
                                s.s178()
                                s.s223(s423)
                            elseif s423 then
                                s.s223(s423)
                            else
                                s.s223(s.s230.Describe(s404, s421, s422))
                            end
                        end
                    elseif s412 and s412.folder == s.s104 and #s412.parts > 0 and s413 and s419 then
                        local s425, s426
                        if s.s116 == "All meshes in area" then
                            s425, s426, s403 = s.s183(s412, s413, s406, s403)
                        else
                            s425 = s.s89[s.s116]
                            if s425 and s.s173(s425) and (not s.s88[s425] or s.s88[s425] <= os.clock()) then
                                s426 = s.s181(s425, s413, s406)
                            end
                        end
                        if s425 and s.s173(s425) and (not s.s88[s425] or s.s88[s425] <= os.clock()) then
                            s407 = 0.035
                            local s427 = s.s182(s425, s419)
                            local s428 = s420 and s420.WalkSpeed or 16
                            s404 = {
                                part = s425,
                                folder = s412.folder,
                                scope = s.s116,
                                root = s419,
                                best = s427,
                                progress = s414,
                                lastClick = s414,
                                deadline = s414 + math.clamp(s427 / math.max(s428, 1) * 3 + 12, 20, 120),
                            }
                            s.s134 = s404
                            s.s223("Aiming at the nearest box...")
                        else
                            s407 = s403 and s403.scanning and 0 or 0.12
                            s.s223(
                                s403 and s403.scanning and "Evaluating eligible targets..."
                                    or "Waiting for boxes or target cooldowns in this area..."
                            )
                        end
                    else
                        s.s223(not s419 and "Waiting for your character..." or "Waiting for the saved area...")
                    end
                end
            end)
            if not s408 then
                s404, s403, s.s134 = nil, nil, nil
                s.s178()
                s.s179()
                s.s223("Recovering farm state. Retrying...")
                if os.clock() >= s.s112 then
                    s.s112 = os.clock() + 10
                    s.s30:Notify({ Kind = "Warning", Title = "Farm recovery", Text = tostring(s409) })
                end
            end
            task.wait(not s408 and 0.25 or s407)
        end
    end)
end, {
    SaveKey = "ubs.mesh.autoClick",
    Description = "Holds on the nearest box, follows it with the camera, and waits for it to disappear before choosing another.",
})

s.s216 = function(s429)
    s.s123 = false
    local s430 = s.s125
    s.s125 = nil
    if s430 and s430 ~= coroutine.running() and coroutine.status(s430) ~= "dead" then
        task.cancel(s430)
    end
    if s429 and s.s124 and not s.s126 and not s.s30.destroyed then
        s.s30:SetOpen(true)
    end
    s.s124 = false
end

s.s81:Button("Click to select part", "Select", function()
    if s.s123 then
        s.s216(true)
        s.s121()
        return
    end
    s.s123 = true
    s.s124 = s.s30.isOpen == true
    s.s178()
    s.s82.Text = "Click a mesh in the map. Press Escape to cancel."
    s.s30:SetOpen(false)
    s.s30:Notify({
        Kind = "Info",
        Title = "Select a mesh",
        Text = "Click or tap a mesh to select its area. Escape cancels. Selection expires in 30 seconds.",
    })
    s.s125 = task.delay(30, function()
        s.s125 = nil
        if s.s123 and not s.s126 then
            s.s216(true)
            s.s121()
            s.s30:Notify({ Kind = "Info", Title = "Selection", Text = "Mesh selection timed out." })
        end
    end)
end)

s.s220 = function(s431, s432)
    if not s.s123 or s.s126 or s.s30.destroyed then
        return
    end
    if s431.KeyCode == Enum.KeyCode.Escape then
        s.s216(true)
        s.s121()
        return
    end
    if s432 or s.s184() or s.s79.MenuIsOpen then
        return
    end
    if s431.UserInputType ~= Enum.UserInputType.MouseButton1 and s431.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    local s433 = workspace.CurrentCamera
    if not s433 then
        return
    end
    local s434 = s433:ScreenPointToRay(s431.Position.X, s431.Position.Y)
    local s435 = RaycastParams.new()
    s435.FilterType = Enum.RaycastFilterType.Exclude
    s435.FilterDescendantsInstances = s.s80.LocalPlayer.Character and { s.s80.LocalPlayer.Character } or {}
    s435.IgnoreWater = true
    local s436 = workspace:Raycast(s434.Origin, s434.Direction * 10000, s435)
    local s437 = s436 and s436.Instance
    local s438 = s437 and s437:IsA("BasePart") and s.s140(s437) and s.s139(s437)
    if not s438 then
        s.s30:Notify({ Kind = "Info", Title = "Selection", Text = "Choose a mesh inside a map folder." })
        return
    end
    s.s145(s437)
    s.s103 = s438
    s.s27 = nil
    s.s104, s.s105, s.s101 = s438, nil, nil
    s.s109()
    s.s100 = s.s142(s437)
    s.s120()
    for s439, s440 in pairs(s.s87) do
        if s440.folder == s438 then
            s.s115 = s439
            s.s116 = "All meshes in area"
            local s441 = s.s108(s437, s440, true)
            s.s216(true)
            s.s121()
            s.s30:QueueSave()
            s.s29(true)
            if s.s127 then
                s.s30:SetOpen(false)
            end
            s.s30:Notify({
                Kind = "Success",
                Title = "Area selected",
                Text = "Selected the mesh's folder: "
                    .. #s440.parts
                    .. (
                        s441 and " meshes. Farming is restricted to this floor."
                        or " meshes. Waiting for a clear floor check."
                    ),
            })
            return
        end
    end
end
table.insert(
    s.s137,
    s.s78.InputBegan:Connect(function(s442, s443)
        if s.s217 and s.s217.Enabled then
            s.s217.SelectClick(s442, s443)
        else
            s.s220(s442, s443)
        end
    end)
)

s.s83:Button("Focus selected mesh", "Look", function()
    local s444 = s.s87[s.s115]
    local s445 = s.s147() or (s444 and s444.parts[1])
    local s446 = workspace.CurrentCamera
    if s445 and s446 and (s445.Position - s446.CFrame.Position).Magnitude > 0.01 then
        s446.CFrame = CFrame.lookAt(s446.CFrame.Position, s445.Position)
    end
end)

table.insert(s.s137, workspace.DescendantAdded:Connect(s.s146))
table.insert(
    s.s137,
    workspace.DescendantRemoving:Connect(function(s447)
        if s.s85[s447] then
            s.s144(s447)
        end
        if s.s86[s447] then
            s.s86[s447]:Disconnect()
            s.s86[s447] = nil
        end
        if s447:IsA("SpecialMesh") or s447:IsA("Folder") or s447:IsA("Humanoid") then
            s.s143()
        end
    end)
)
s.s30.gui.Destroying:Once(function()
    s.s29(false)
    s.s126 = true
    if s.s175 then
        task.cancel(s.s175)
        s.s175 = nil
    end
    s.s216(false)
    s.s180()
    if s.s122 then
        task.cancel(s.s122)
        s.s122 = nil
    end
    for s448, s449 in ipairs(s.s137) do
        s449:Disconnect()
    end
    for s450 in pairs(s.s85) do
        s.s144(s450)
    end
    for s451, s452 in pairs(s.s86) do
        s452:Disconnect()
        s.s86[s451] = nil
    end
    s.s138:Destroy()
    table.clear(s.s87)
    table.clear(s.s89)
end)

s.s217 = (function()
    local s453 = {
        Groups = {},
        Worlds = {},
        Membership = setmetatable({}, { __mode = "k" }),
        FieldSet = setmetatable({}, { __mode = "k" }),
        Grid = {},
        Revision = 0,
        Collecting = false,
        TreasureStatus = "Ready",
        TreasureEpoch = 0,
        Collected = {},
        Strategies = { "Nearest", "Dense clusters", "Smaller boxes", "Larger boxes" },
    }
    local s454 = s.s20.State or {}
    for s455, s456 in pairs({
        ["ubs.farm.strategy"] = s454.strategy,
        ["ubs.farm.clusterRadius"] = s454.clusterRadius,
        ["ubs.farm.disableShiftLock"] = s454.disableShiftLock,
    }) do
        s.s30.loadedValues[s455] = s456
    end
    s453.World = type(s454.world) == "string" and s454.world or ""
    s453.Area = type(s454.area) == "string" and s454.area or ""
    s453.Strategy = table.find(s453.Strategies, s454.strategy) and s454.strategy or "Nearest"
    s453.ClusterRadius = math.clamp(tonumber(s454.clusterRadius) or 32, 10, 100)
    s453.DisableShiftLock = s454.disableShiftLock ~= false
    if type(s454.treasures) == "table" then
        for s457, s458 in pairs(s454.treasures) do
            if type(s457) == "string" and #s457 <= 512 and s458 == true then
                s453.Collected[s457] = true
            end
        end
    end
    local s459, s460, s461 = s.s120, s.s173, s.s107
    local s462, s463, s464 = s.s108, s.s109, s.s148
    local s465 = s.s23
    local s466
    local s467
    local s468 = 0
    local s469
    local s470 = false
    local s471
    local s472
    local s473 = {}
    local s474
    local function s475(s476, s477)
        local s478 = s476:Connect(s477)
        table.insert(s.s137, s478)
        return s478
    end
    local function s479(s480, s481)
        local function s482(s483)
            return string.lower(s483):gsub("%d+", function(s484)
                return string.format("%012d", tonumber(s484))
            end)
        end
        return s482(s480) < s482(s481)
    end
    local function s485(s486)
        return s486.Parent ~= nil and s486:IsDescendantOf(workspace) and s486.Transparency < 0.99
    end
    local function s487(s488, s489, s490)
        local s491 = s489.CFrame:PointToObjectSpace(s488)
        local s492 = s489.Size * 0.5
        if math.abs(s491.X) > s492.X or math.abs(s491.Z) > s492.Z then
            return nil
        end
        local s493 = s492.Y
        if s491.Y < -s492.Y - 3 or s491.Y > s493 + math.max(12, s490 or 0) then
            return nil
        end
        return math.abs(s491.Y - s493)
    end
    local function s494(s495, s496)
        return math.floor(s495 / 64) .. ":" .. math.floor(s496 / 64)
    end
    function s453.FindArea(s497)
        local s498, s499
        for s500, s501 in ipairs(s453.Grid[s494(s497.Position.X, s497.Position.Z)] or {}) do
            for s502, s503 in ipairs(s501.fields) do
                if s503.Parent then
                    local s504 = s487(s497.Position, s503, s497.Size.Magnitude * 0.5)
                    if s504 and (not s499 or s504 < s499) then
                        s498, s499 = s501, s504
                    end
                end
            end
        end
        return s498
    end
    local function s505(s506)
        if s453.FieldSet[s506] then
            return true
        end
        local s507 = s506.Parent
        while s507 and s507 ~= workspace do
            if s507:IsA("Tool") or s507:FindFirstChildOfClass("Humanoid") then
                return true
            end
            if s507 == s474 then
                return false
            end
            local s508 = string.lower(s507.Name)
            if s508 == "treasures" or s508 == "dungeons" or s508 == "pets" or s508 == "drops" then
                return true
            end
            s507 = s507.Parent
        end
        return false
    end
    local s509 = s505
    s505 = function(s510)
        if s.s229 and not s.s229.Classify(s510) then
            return true
        end
        if s453.FieldSet[s510] then
            return true
        end
        local s511 = s.s228.Excluded[s510]
        if s511 and s511.parent == s510.Parent then
            return s511.value
        end
        local s512 = s509(s510)
        s.s228.Excluded[s510] = { parent = s510.Parent, value = s512 }
        return s512
    end
    function s453.RefreshUI()
        local s513 = s.s87[s.s115]
        local s514, s515 = {}, {}
        for s516 in pairs(s453.Worlds) do
            table.insert(s514, s516)
        end
        table.sort(s514, s479)
        for s517, s518 in pairs(s453.Groups) do
            if s518.world == s453.World then
                table.insert(s515, s517)
            end
        end
        table.sort(s515, s479)
        s.s94(s.s218, s514, s453.World)
        s.s90 = s515
        if s453.Enabled then
            s.s94(s.s117, s515, s513 and s513.world == s453.World and s.s115 or "")
        end
    end
    function s453.SelectArea(s519, s520)
        local s521 = s453.Groups[s519]
        if not s521 then
            return
        end
        s.s178()
        s.s179()
        s.s134 = nil
        s453.World, s453.Area = s521.world, s521.name
        s.s115, s.s103, s.s104 = s519, s521.folder, s521.folder
        s.s100, s.s105, s.s101, s.s102, s.s27 = nil, nil, nil, nil, nil
        s.s116, s.s136 = "All meshes in area", nil
        s.s121()
        if not s520 then
            s.s29(true)
        end
    end
    function s453.SetWorld(s522)
        if not s453.Worlds[s522] then
            return
        end
        s453.World, s453.Area = s522, ""
        s.s115, s.s103, s.s104 = "", nil, nil
        s.s178()
        s.s179()
        s.s134 = nil
        s.s121()
        s.s29(true)
    end
    local function s523(s524)
        if
            s524
            and (
                s524:IsA("Folder")
                or s453.FieldSet[s524]
                or s524.Parent
                    and (s524.Parent == s474 or s524.Parent.Name == "Areas" or s524.Parent.Name == "Fields")
            )
        then
            s453.StructureDirty = true
        end
        if s471 or s.s126 then
            return
        end
        s471 = task.delay(0.15, function()
            s471 = nil
            if not s.s126 then
                s.s120()
            end
        end)
    end
    function s453.Refresh()
        local s525 = workspace:FindFirstChild("Worlds")
        if s525 ~= s474 then
            s453.StructureDirty = true
            for s526, s527 in ipairs(s473) do
                s527:Disconnect()
            end
            table.clear(s473)
            s474 = s525
            if s525 then
                table.insert(s473, s475(s525.DescendantAdded, s523))
                table.insert(s473, s475(s525.DescendantRemoving, s523))
            end
        end
        local s528, s529, s530
        if s525 and s453.Enabled and s453.StructureDirty == false then
            s528, s529, s530 = s453.Groups, s453.Worlds, s453.Grid
            for s531, s532 in pairs(s528) do
                table.clear(s532.parts)
                table.clear(s532.keys)
                table.clear(s532.meshKeys)
                table.clear(s532.meshCounts)
                table.clear(s532.buckets)
            end
        else
            s528, s529, s530 = {}, {}, {}
            s453.FieldSet = setmetatable({}, { __mode = "k" })
            if s525 then
                for s533, s534 in ipairs(s525:GetChildren()) do
                    local s535 = s534:FindFirstChild("Areas")
                    if s535 then
                        s529[s534.Name] = s534
                        for s536, s537 in ipairs(s535:GetChildren()) do
                            local s538 = s537:FindFirstChild("Fields")
                            local s539 = {}
                            if s538 then
                                if s538:IsA("BasePart") then
                                    table.insert(s539, s538)
                                end
                                for s540, s541 in ipairs(s538:GetDescendants()) do
                                    if s541:IsA("BasePart") then
                                        table.insert(s539, s541)
                                    end
                                end
                            else
                                for s542, s543 in ipairs(s537:GetChildren()) do
                                    if s543:IsA("BasePart") and string.lower(s543.Name):match("^field") then
                                        table.insert(s539, s543)
                                    end
                                end
                            end
                            if #s539 > 0 then
                                local s544 = s534.Name .. " / " .. s537.Name
                                local s545 = {
                                    folder = s537,
                                    world = s534.Name,
                                    name = s537.Name,
                                    fields = s539,
                                    parts = {},
                                    keys = {},
                                    meshKeys = {},
                                    meshCounts = {},
                                    code = s544,
                                    key = s544,
                                    buckets = {},
                                }
                                s528[s544] = s545
                                local s546 = {}
                                for s547, s548 in ipairs(s539) do
                                    s453.FieldSet[s548] = true
                                    local s549 = s548.Size * 0.5
                                    local s550, s551, s552 =
                                        s548.CFrame.RightVector, s548.CFrame.UpVector, s548.CFrame.LookVector
                                    local s553 = math.abs(s550.X) * s549.X
                                        + math.abs(s551.X) * s549.Y
                                        + math.abs(s552.X) * s549.Z
                                    local s554 = math.abs(s550.Z) * s549.X
                                        + math.abs(s551.Z) * s549.Y
                                        + math.abs(s552.Z) * s549.Z
                                    for s555 = math.floor((s548.Position.X - s553) / 64), math.floor((s548.Position.X + s553) / 64) do
                                        for s556 = math.floor((s548.Position.Z - s554) / 64), math.floor((s548.Position.Z + s554) / 64) do
                                            local s557 = s555 .. ":" .. s556
                                            if not s546[s557] then
                                                s546[s557] = true
                                                s530[s557] = s530[s557] or {}
                                                table.insert(s530[s557], s545)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    elseif s534:FindFirstChild("Treasures") then
                        s529[s534.Name] = s534
                    end
                end
            end
        end
        s453.StructureDirty = false
        s453.Groups, s453.Worlds, s453.Grid = s528, s529, s530
        s453.Enabled = s525 ~= nil
        if not s525 then
            s459()
            s453.RefreshUI()
            return
        end
        s453.Revision += 1
        s453.Membership = setmetatable({}, { __mode = "k" })
        for s558 in pairs(s.s85) do
            if s485(s558) and not s505(s558) then
                local s559 = s453.FindArea(s558)
                if s559 then
                    s453.Membership[s558] = s559.folder
                    s.s228.Seen[s558] = true
                    local s560 = s.s142(s558)
                    s559.meshKeys[s558] = s560
                    s559.meshCounts[s560] = (s559.meshCounts[s560] or 0) + 1
                    table.insert(s559.keys, s560)
                    table.insert(s559.parts, s558)
                    s559.maxRadius = math.max(s559.maxRadius or 0, s558.Size.Magnitude * 0.5)
                    local s561 = s494(s558.Position.X, s558.Position.Z)
                    s559.buckets[s561] = s559.buckets[s561] or {}
                    table.insert(s559.buckets[s561], s558)
                end
            end
        end
        for s562, s563 in pairs(s528) do
            local s564 = {}
            for s565, s566 in ipairs(s563.parts) do
                if not s.s114[s566] then
                    s.s113 += 1
                    s.s114[s566] = s.s113
                end
                table.insert(s564, s563.meshKeys[s566] .. "/" .. s.s114[s566])
            end
            table.sort(s564)
            table.sort(s563.parts, function(s567, s568)
                return s.s114[s567] < s.s114[s568]
            end)
            s563.key = s562 .. ":" .. s.s141(table.concat(s564, "|"))
        end
        s.s87 = s528
        if s453.World == "" then
            local s569 = s.s190()
            local s570 = s569 and s453.FindArea(s569)
            if s570 then
                s453.World, s453.Area = s570.world, s570.name
            end
            if s453.World == "" then
                local s571 = {}
                for s572 in pairs(s529) do
                    table.insert(s571, s572)
                end
                table.sort(s571, s479)
                s453.World = s571[1] or ""
            end
        end
        local s573 = s453.World .. " / " .. s453.Area
        if s528[s573] then
            s.s115, s.s103, s.s104 = s573, s528[s573].folder, s528[s573].folder
        else
            s.s115, s.s103, s.s104 = s573, nil, nil
        end
        s.s105, s.s101 = nil, nil
        s.s121()
    end
    s.s120 = s453.Refresh
    s.s173 = function(s574)
        if not s453.Enabled then
            return s460(s574)
        end
        if not s485(s574) or s453.Membership[s574] ~= s.s104 then
            return false
        end
        local s575 = s.s228.Eligibility[s574]
        if
            s575
            and s575.frame == s574.CFrame
            and s575.size == s574.Size
            and s575.revision == s453.Revision
            and s575.folder == s.s104
        then
            return s575.allowed
        end
        local s576 = s453.FindArea(s574)
        local s577 = s576 ~= nil and s576.folder == s.s104
        s.s228.Eligibility[s574] =
            { frame = s574.CFrame, size = s574.Size, revision = s453.Revision, folder = s.s104, allowed = s577 }
        return s577
    end
    s.s107 = function()
        if not s453.Enabled then
            return s461()
        end
        local s578 = s.s190()
        if not s578 then
            return false, "Waiting for your character..."
        end
        if not s.s104 then
            return false, "Select a world and area first."
        end
        return true
    end
    s.s108 = function(...)
        if not s453.Enabled then
            return s462(...)
        end
        return true
    end
    s.s109 = function(...)
        if not s453.Enabled then
            return s463(...)
        end
    end
    s.s148 = function(s579)
        if not s453.Enabled then
            return s464(s579)
        end
    end
    local s580 = s.s121
    s.s121 = function()
        local s581 = s.s87[s.s115]
        local s582 = (s581 and s581.key or s.s115) .. "|" .. s.s116 .. "|" .. s453.World
        if not s453.Enabled or s.s228.SelectionSignature ~= s582 then
            s580()
            s.s228.SelectionSignature, s.s228.SelectionPart = s582, s.s136
        end
        if s453.Enabled then
            s453.RefreshUI()
            local s583 = s.s87[s.s115]
            local s584 = s.s123 and "Click a mesh in the map. Press Escape to cancel."
                or s583 and string.format("%s | %d boxes | %d fields", s583.code, #s583.parts, #s583.fields)
                or "Select a world and an area. Saved areas resume when replicated."
            if s.s82.Text ~= s584 then
                s.s82.Text = s584
            end
        end
    end
    function s453.SelectClick(s585, s586)
        if not s.s123 or s.s126 or s.s30.destroyed then
            return
        end
        if s585.KeyCode == Enum.KeyCode.Escape then
            s.s216(true)
            s.s121()
            return
        end
        if s586 or s.s184() or s.s79.MenuIsOpen then
            return
        end
        if s585.UserInputType ~= Enum.UserInputType.MouseButton1 and s585.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local s587 = workspace.CurrentCamera
        if not s587 then
            return
        end
        local s588 = s587:ScreenPointToRay(s585.Position.X, s585.Position.Y)
        local s589 = RaycastParams.new()
        s589.FilterType = Enum.RaycastFilterType.Exclude
        s589.FilterDescendantsInstances = s.s17.Character and { s.s17.Character } or {}
        s589.IgnoreWater = true
        local s590 = workspace:Raycast(s588.Origin, s588.Direction * 10000, s589)
        local s591 = s590 and s590.Instance
        if not s591 or not s591:IsA("BasePart") or not s.s140(s591) or s505(s591) then
            return
        end
        s.s145(s591)
        s453.Refresh()
        local s592 = s453.FindArea(s591)
        if not s592 then
            s.s30:Notify({
                Kind = "Warning",
                Title = "Area selection",
                Text = "This mesh is outside the registered world fields.",
            })
            return
        end
        s453.SelectArea(s592.code, true)
        s.s136 = s591
        s.s138.Adornee, s.s138.Enabled = s591, (s.s236() and true)
        s.s216(true)
        s.s121()
        s.s29(true)
        if s.s127 then
            s.s30:SetOpen(false)
        end
        s.s30:Notify({
            Kind = "Success",
            Title = "Area selected",
            Text = s592.code .. " | " .. #s592.parts .. " boxes",
        })
    end
    local function s593(s594, s595)
        local s596 = 0
        local s597 = s453.ClusterRadius
        for s598 = math.floor((s595.Position.X - s597) / 64), math.floor((s595.Position.X + s597) / 64) do
            for s599 = math.floor((s595.Position.Z - s597) / 64), math.floor((s595.Position.Z + s597) / 64) do
                for s600, s601 in ipairs(s594.buckets[s598 .. ":" .. s599] or {}) do
                    if s485(s601) and (s601.Position - s595.Position).Magnitude <= s597 then
                        s596 += 1
                    end
                end
            end
        end
        return s596
    end
    local s602 = s.s183
    s.s183 = function(s603, s604, s605, s606)
        if not s453.Enabled then
            return s602(s603, s604, s605, s606)
        end
        local s607 = s.s190()
        if not s607 then
            return nil, nil, s606
        end
        local s608 = os.clock()
        if
            not s606
            or s606.revision ~= s603.key
            or s606.mode ~= s453.Strategy
            or s606.root ~= s607
            or (s606.origin - s607.Position).Magnitude > 8
        then
            s606 = {
                revision = s603.key,
                root = s607,
                origin = s607.Position,
                mode = s453.Strategy,
                index = 1,
                candidates = {},
                visited = setmetatable({}, { __mode = "k" }),
                scanning = true,
            }
        end
        local s609 = s608 + 0.0015
        for s610 = 1, 128 do
            local s611 = s603.parts[s606.index]
            if not s611 then
                break
            end
            s606.index += 1
            if s.s173(s611) and (not s.s88[s611] or s.s88[s611] <= s608) then
                local s612 = s.s182(s611, s607)
                local s613 = (s611.Size.X * s611.Size.Y * s611.Size.Z) ^ (1 / 3)
                local s614 = s612
                if s453.Strategy == "Smaller boxes" then
                    s614 += s613 * 2
                end
                if s453.Strategy == "Larger boxes" then
                    s614 /= 1 + math.min(s613, 80) * 0.08
                end
                if s453.Strategy == "Dense clusters" then
                    s614 = (s612 + 8) / math.sqrt(math.max(1, s593(s603, s611)))
                end
                local s615 = #s606.candidates + 1
                while s615 > 1 and s614 < s606.candidates[s615 - 1].score do
                    s615 -= 1
                end
                if s615 <= 16 then
                    table.insert(s606.candidates, s615, { part = s611, score = s614, distance = s612, size = s613 })
                    if #s606.candidates > 16 then
                        table.remove(s606.candidates)
                    end
                end
            end
            if os.clock() >= s609 then
                break
            end
        end
        if s606.index <= #s603.parts then
            return nil, nil, s606
        end
        if s.s221 then
            local s616, s617 = s.s221.Pick(s606.candidates, s604, s605, s606)
            if s617 then
                return nil, nil, s606
            end
            s606.index, s606.candidates, s606.origin, s606.scanning = 1, {}, s607.Position, false
            s606.probeIndex = nil
            s606.probeFallback = nil
            return s616, nil, s606
        end
        return nil, nil, s606
    end
    function s453.ShiftLock(s618)
        if not s618 or not s453.DisableShiftLock then
            if s466 and s469 then
                s470 = true
                pcall(function()
                    s466.ControlMode = s469
                end)
                s470 = false
                s469 = nil
            end
            return
        end
        if not s466 then
            local s619, s620 = pcall(function()
                return UserSettings():GetService("UserGameSettings")
            end)
            if s619 then
                s466 = s620
                s475(s620:GetPropertyChangedSignal("ControlMode"), function()
                    if not s470 and s.s26 and s453.DisableShiftLock then
                        s469 = s620.ControlMode
                        s453.ShiftLock(true)
                    end
                end)
            end
        end
        if s466 and s466.ControlMode ~= Enum.ControlMode.Classic then
            s469 = s469 or s466.ControlMode
            s470 = true
            pcall(function()
                s466.ControlMode = Enum.ControlMode.Classic
            end)
            s470 = false
        end
        if os.clock() >= s468 then
            s468 = os.clock() + 1
            if not s467 then
                local s621 = s.s17:FindFirstChild("PlayerScripts")
                local s622 = s621 and s621:FindFirstChild("PlayerModule")
                if s622 and s622:IsA("ModuleScript") then
                    local s623, s624 = pcall(require, s622)
                    if s623 and type(s624) == "table" and type(s624.GetCameras) == "function" then
                        local s625 = s624:GetCameras()
                        s467 = s625 and s625.activeMouseLockController
                    end
                end
            end
            if s467 and type(s467.GetIsMouseLocked) == "function" and type(s467.OnMouseLockToggled) == "function" then
                pcall(function()
                    if s467:GetIsMouseLocked() then
                        s467:OnMouseLockToggled()
                    end
                end)
            end
        end
        if s.s78.MouseBehavior == Enum.MouseBehavior.LockCenter then
            s.s78.MouseBehavior = Enum.MouseBehavior.Default
        end
    end
    s.s233:Dropdown("Farming strategy", s453.Strategies, s453.Strategy, function(s626)
        if table.find(s453.Strategies, s626) then
            s453.Strategy = s626
            s.s29(true)
        end
    end, {
        SaveKey = "ubs.farm.strategy",
        Description = "Uses box surface distance and physical size. Dense clusters weighs nearby box count, not assumed rewards.",
    })
    s.s83:Toggle("Disable Shift Lock", s453.DisableShiftLock, function(s627)
        s453.DisableShiftLock = s627
        s453.ShiftLock(s.s26)
        s.s29(true)
    end, {
        SaveKey = "ubs.farm.disableShiftLock",
        Description = "Releases Shift Lock during Auto Farm. Restores your control-mode setting when farming stops.",
    })
    local s628 = s.s224:AddSection("Collection")
    local s629 = s628:Label("Ready. Select a world, then start one collection pass.")
    local s630
    local function s631(s632)
        return s.s221.Collect(s632, s453, s629)
    end
    s630 = s628:Toggle("Collect treasures once", false, function(s633)
        s453.TreasureEpoch += 1
        local s634 = s453.TreasureEpoch
        s453.Collecting = s633
        if s633 and s.s123 then
            s.s216(false)
        end
        if s472 then
            task.cancel(s472)
            s472 = nil
        end
        if s.s221 then
            s.s221.StopTreasureMovement()
        end
        if not s633 then
            s453.TreasureStatus = "Stopped. Confirmed treasure progress is saved."
            s629.Text = s453.TreasureStatus
            return
        end
        s.s178()
        s.s179()
        s.s134 = nil
        s472 = task.defer(function()
            local s635, s636 = pcall(s631, s634)
            if s.s221 then
                s.s221.StopTreasureMovement()
            end
            if s634 ~= s453.TreasureEpoch or s.s126 then
                return
            end
            s472 = nil
            s453.Collecting = false
            if not s635 then
                s453.TreasureStatus = "Collection failed: " .. tostring(s636)
            end
            s629.Text = s453.TreasureStatus
            s630.Set(false, true)
            s.s30:Notify({ Kind = s635 and "Info" or "Warning", Title = "Treasures", Text = s453.TreasureStatus })
        end)
    end, {
        Description = "Visits visible or invisible treasure triggers once, then walks into them. Saves confirmed pickups and reports unconfirmed visits.",
    })
    s628:Button("Reset collected progress", "Reset", function()
        if s453.Collecting then
            s630.Set(false)
        end
        table.clear(s453.Collected)
        s.s29(true)
        s629.Text = "Saved treasure progress cleared."
    end)
    s.s23 = function()
        local s637, s638 = s465()
        s637.world, s637.area = s453.World, s453.Area
        s637.strategy, s637.clusterRadius = s453.Strategy, s453.ClusterRadius
        s637.disableShiftLock, s637.treasures = s453.DisableShiftLock, s453.Collected
        return s637, s638
    end
    s475(workspace.ChildAdded, function(s639)
        if s639.Name == "Worlds" then
            s523()
        end
    end)
    s475(workspace.ChildRemoved, function(s640)
        if s640 == s474 then
            s523()
        end
    end)
    s.s30.gui.Destroying:Once(function()
        s453.Collecting = false
        s453.TreasureEpoch += 1
        if s472 then
            task.cancel(s472)
        end
        if s471 then
            task.cancel(s471)
        end
        s453.ShiftLock(false)
    end)
    return s453
end)()

s.s221 = (function()
    local s641 = {}
    local s642 = s.s20.State or {}
    local s643 = { "Adaptive", "Overhead", "Behind player", "Side view" }
    local s644 = table.find(s643, s642.cameraMode) and s642.cameraMode or "Adaptive"
    local s645 = math.clamp(tonumber(s642.cameraHeight) or 28, 12, 65)
    local s646 = RaycastParams.new()
    s646.FilterType = Enum.RaycastFilterType.Exclude
    s646.IgnoreWater = true
    local s647 = {
        Vector3.new(0, 0, 0),
        Vector3.new(0, 0.43, 0),
        Vector3.new(0.43, 0.25, 0),
        Vector3.new(-0.43, 0.25, 0),
        Vector3.new(0, 0.25, 0.43),
        Vector3.new(0, 0.25, -0.43),
        Vector3.new(0.3, 0.43, 0.3),
        Vector3.new(-0.3, 0.43, -0.3),
    }
    s.s93 = s647
    local function s648()
        s646.FilterDescendantsInstances = s.s17.Character and { s.s17.Character } or {}
    end
    function s641.ClearFrom(s649, s650, s651, s652)
        if not s.s173(s649) then
            return false
        end
        for s653, s654 in ipairs(s647) do
            if s653 > (s652 or #s647) then
                break
            end
            local s655 = s649.CFrame:PointToWorldSpace(s654 * s649.Size)
            local s656 = s655 - s650
            if s656.Magnitude > 0.01 then
                local s657 = workspace:Raycast(s650, s656.Unit * (s656.Magnitude + 0.75), s651)
                if s657 and s657.Instance == s649 then
                    return true
                end
            end
        end
        return false
    end
    function s641.Positions(s658, s659, s660)
        local s661 = s658.Position - s659.Position
        local s662 = Vector3.new(s661.X, 0, s661.Z)
        if s662.Magnitude < 6 and s660 and s660.direction then
            s662 = s660.direction
        elseif s662.Magnitude < 0.1 then
            s662 = Vector3.new(s659.CFrame.LookVector.X, 0, s659.CFrame.LookVector.Z)
        end
        if s662.Magnitude < 0.1 then
            s662 = Vector3.new(0, 0, -1)
        end
        s662 = s662.Unit
        local s663 = Vector3.new(-s662.Z, 0, s662.X)
        local s664 = s660 and s660.distance or 18
        local s665 = s659.Position
        return {
            s665 - s662 * s664 + Vector3.new(0, math.max(8, s645 * 0.35), 0),
            s665 - s662 * 3 + Vector3.new(0, s645, 0),
            s665 + s663 * s664 + Vector3.new(0, s645 * 0.7, 0),
            s665 - s663 * s664 + Vector3.new(0, s645 * 0.7, 0),
            s665 - s662 * 5 + Vector3.new(0, s645 * 1.4, 0),
        }
    end
    local function s666(s667, s668, s669)
        local s670 = s668.Position + Vector3.new(0, 2, 0)
        local s671 = s667 - s670
        local s672 = workspace:Raycast(s670, s671, s669)
        if s672 and s671.Magnitude > 0.01 then
            return s670 + s671.Unit * math.max(1, (s672.Position - s670).Magnitude - 0.75)
        end
        return s667
    end
    function s641.CameraPosition(s673, s674, s675, s676)
        if
            s675.viewTarget == s673
            and s675.viewMode == s644
            and s675.viewHeight == s645
            and os.clock() < (s675.nextView or 0)
        then
            local s677 = s675.direction
            if not s677 or s677.Magnitude < 0.1 then
                local s678 = s673.Position - s674.Position
                s677 = Vector3.new(s678.X, 0, s678.Z)
                if s677.Magnitude < 0.1 then
                    s677 = Vector3.new(0, 0, -1)
                end
                s677 = s677.Unit
            end
            local s679 = s675.viewIndex or (s644 == "Overhead" and 2 or s644 == "Side view" and 3 or 1)
            local s680 = s675.distance or 18
            if s679 == 1 then
                return s674.Position - s677 * s680 + Vector3.new(0, math.max(8, s645 * 0.35), 0)
            end
            if s679 == 2 then
                return s674.Position - s677 * 3 + Vector3.new(0, s645, 0)
            end
            if s679 == 5 then
                return s674.Position - s677 * 5 + Vector3.new(0, s645 * 1.4, 0)
            end
            local s681 = Vector3.new(-s677.Z, 0, s677.X)
            return s674.Position + s681 * (s679 == 3 and s680 or -s680) + Vector3.new(0, s645 * 0.7, 0)
        end
        local s682 = s641.Positions(s673, s674, s675)
        local s683 = os.clock()
        if s675.viewTarget ~= s673 or s675.viewMode ~= s644 or s675.viewHeight ~= s645 then
            s675.viewTarget, s675.viewMode, s675.viewHeight = s673, s644, s645
            s675.viewIndex, s675.nextView = nil, 0
        end
        if s683 >= (s675.nextView or 0) then
            s675.nextView = s683 + 0.3
            s648()
            local s684 = s644 == "Overhead" and 2 or s644 == "Side view" and 3 or 1
            local s685 = { s684 }
            if s644 == "Adaptive" and s675.viewIndex then
                s685 = { s675.viewIndex, 2, 1, 3, 4, 5 }
            end
            for s686, s687 in ipairs({ 2, 1, 3, 4, 5 }) do
                if not table.find(s685, s687) then
                    table.insert(s685, s687)
                end
            end
            for s688, s689 in ipairs(s685) do
                local s690 = s666(s682[s689], s674, s646)
                if s641.ClearFrom(s673, s690, s646, 4) then
                    s675.viewIndex = s689
                    break
                end
            end
        end
        local s691 = s675.viewIndex or (s644 == "Overhead" and 2 or s644 == "Side view" and 3 or 1)
        return s682[s691] or s676
    end
    function s641.Pick(s692, s693, s694, s695)
        local s696 = s.s190()
        if not s696 then
            return nil, false
        end
        local s697 = s695.probeIndex or 1
        local s698 = os.clock() + 0.0015
        for s699 = 1, 4 do
            local s700 = s692[s697]
            if not s700 then
                break
            end
            s697 += 1
            if s.s173(s700.part) and (not s.s88[s700.part] or s.s88[s700.part] <= os.clock()) then
                if s.s181(s700.part, s693, s694) then
                    return s700.part, false
                end
                local s701 = not s695.probeFallback
                if s701 then
                    for s702, s703 in ipairs(s641.Positions(s700.part, s696)) do
                        local s704 = s666(s703, s696, s694)
                        if s641.ClearFrom(s700.part, s704, s694, 3) then
                            s695.probeFallback = s700.part
                            break
                        end
                    end
                end
                if s701 and s695.probeFallback ~= s700.part then
                    s.s88[s700.part] = os.clock() + 1
                end
            end
            if os.clock() >= s698 then
                break
            end
        end
        s695.probeIndex = s697
        if s697 <= #s692 then
            s695.scanning = true
            return nil, true
        end
        return s695.probeFallback, false
    end
    local s705, s706 = 1, nil
    function s641.VisibleAlternative(s707)
        local s708 = s.s87[s.s115]
        local s709 = workspace.CurrentCamera
        local s710 = s.s190()
        if not s708 or not s709 or not s710 then
            return
        end
        if s706 ~= s708.key then
            s706, s705 = s708.key, 1
        end
        s648()
        local s711, s712
        local s713 = os.clock() + 0.0015
        for s714 = 1, 20 do
            local s715 = s708.parts[s705]
            if not s715 then
                s705 = 1
                break
            end
            s705 += 1
            if s715 ~= s707 and s.s173(s715) and (not s.s88[s715] or s.s88[s715] <= os.clock()) then
                local s716 = s.s182(s715, s710)
                if (not s712 or s716 < s712) and s.s181(s715, s709, s646) then
                    s711, s712 = s715, s716
                end
            end
            if os.clock() >= s713 then
                break
            end
        end
        return s711
    end
    local s717 = s.s198
    s.s198 = function(s718, s719, s720)
        local s721, s722 = s717(s718, s719, s720)
        if s722 then
            return s721, s722
        end
        if s718.blockReason and s.s133 ~= s718.part and not (s718.hadDamage and s719 - s718.damageAt < 2) then
            s718.blockedSince = s718.blockedSince or s719
            if s719 - s718.blockedSince >= 0.55 and s719 >= (s718.nextAlternative or 0) then
                s718.nextAlternative = s719 + 0.15
                local s723 = s641.VisibleAlternative(s718.part)
                if s723 or s719 - s718.blockedSince >= 2.25 then
                    s718.blockedCooldown = s723 and 2 or 3
                    return s723 and "Blocked target. Switching to a visible box..."
                        or "No clear angle. Checking another box...",
                        true
                end
            end
        else
            s718.blockedSince = nil
        end
        return s721, s722
    end
    if s642.cameraMode then
        s.s30.loadedValues["ubs.camera.mode"] = s644
    end
    if s642.cameraHeight then
        s.s30.loadedValues["ubs.camera.height"] = s645
    end
    local s724 = s.s225:AddSection("View settings")
    s724:Dropdown("Camera mode", s643, s644, function(s725)
        if table.find(s643, s725) then
            s644 = s725
            s.s29(true)
        end
    end, {
        SaveKey = "ubs.camera.mode",
        Description = "Adaptive chooses a clear angle. Overhead, behind-player and side views keep your preferred angle when possible.",
    })
    s724:Slider("Camera height", 12, 65, 1, s645, function(s726)
        s645 = s726
        s.s29(true)
    end, { SaveKey = "ubs.camera.height" })
    local s727 = s.s23
    s.s23 = function()
        local s728, s729 = s727()
        s728.cameraMode, s728.cameraHeight = s644, s645
        return s728, s729
    end
    local function s730(s731)
        if s731:IsA("BasePart") then
            return s731
        end
        local s732, s733
        for s734, s735 in ipairs(s731:GetDescendants()) do
            if s735:IsA("BasePart") then
                local s736 = (s735.CanTouch and 4 or 0)
                    + (s735:FindFirstChildOfClass("TouchTransmitter") and 8 or 0)
                    + (s735.Transparency >= 0.99 and 2 or 0)
                if not s733 or s736 > s733 then
                    s732, s733 = s735, s736
                end
            end
        end
        return s732
    end
    function s641.TreasureList(s737, s738, s739)
        local s740, s741 = {}, {}
        for s742, s743 in ipairs(s737:GetDescendants()) do
            if string.lower(s743.Name) == "treasure" then
                local s744 = s743.Parent
                local s745 = false
                while s744 and s744 ~= s737 do
                    if string.lower(s744.Name) == "treasure" then
                        s745 = true
                        break
                    end
                    s744 = s744.Parent
                end
                local s746 = not s745 and s730(s743)
                if s746 and s746:IsDescendantOf(workspace) and not s741[s746] then
                    s741[s746] = true
                    local s747, s748 = {}, s743
                    while s748 and s748 ~= s737 do
                        table.insert(s747, 1, s748.Name)
                        s748 = s748.Parent
                    end
                    local s749 = s738
                        .. "/"
                        .. table.concat(s747, "/")
                        .. string.format("@%.2f,%.2f,%.2f", s746.Position.X, s746.Position.Y, s746.Position.Z)
                    if not s739[s749] then
                        table.insert(s740, { part = s746, object = s743, id = s749 })
                    end
                end
            end
        end
        return s740
    end
    local function s750(s751)
        return {
            transparency = s751.part.Transparency,
            touch = s751.part.CanTouch,
            parent = s751.object.Parent,
            collected = s751.object:GetAttribute("Collected"),
            claimed = s751.object:GetAttribute("Claimed"),
        }
    end
    function s641.Confirmed(s752, s753)
        if
            not s752.object:IsDescendantOf(workspace)
            or not s752.part:IsDescendantOf(s752.object) and s752.object ~= s752.part
        then
            return true
        end
        if s753.transparency < 0.99 and s752.part.Transparency >= 0.99 then
            return true
        end
        if s753.touch and not s752.part.CanTouch then
            return true
        end
        if s753.collected ~= true and s752.object:GetAttribute("Collected") == true then
            return true
        end
        if s753.claimed ~= true and s752.object:GetAttribute("Claimed") == true then
            return true
        end
        return false
    end
    local s754
    function s641.StopTreasureMovement()
        local s755 = s754
        s754 = nil
        if s755 and s755.Parent then
            s755:Move(Vector3.zero, false)
        end
    end
    function s641.Collect(s756, s757, s758)
        local function s759()
            return s757.Collecting and s756 == s757.TreasureEpoch and not s.s126 and not s.s30.destroyed
        end
        local function s760(s761)
            s757.TreasureStatus = s761
            s758.Text = s761
            s.s223(s761)
        end
        local s762 = s757.World
        local s763
        local s764 = os.clock() + 5
        repeat
            local s765 = workspace:FindFirstChild("Worlds")
            local s766 = s765 and s765:FindFirstChild(s762)
            s763 = s766 and s766:FindFirstChild("Treasures")
            if s763 or not s759() then
                break
            end
            s760("Waiting for the selected world's treasures...")
            task.wait(0.1)
        until os.clock() >= s764
        if not s759() then
            return
        end
        if not s763 then
            s760("No Treasures folder in " .. s762 .. ".")
            return
        end
        local s767 = s641.TreasureList(s763, s762, s757.Collected)
        if #s767 == 0 then
            s760("No new treasure triggers found in " .. s762 .. ". Reset progress to revisit saved pickups.")
            return
        end
        local s768, s769, s770 = 0, 0, 0
        while #s767 > 0 and s759() do
            if s757.World ~= s762 then
                s760("Stopped: selected world changed.")
                break
            end
            local s771, s772 = s.s190()
            if not s771 or not s772 then
                s760("Waiting for your character...")
                task.wait(0.1)
                continue
            end
            if s.s79.MenuIsOpen or s.s184() then
                task.wait(0.1)
                continue
            end
            local s773, s774
            for s775, s776 in ipairs(s767) do
                if s776.part:IsDescendantOf(workspace) then
                    local s777 = (s776.part.Position - s771.Position).Magnitude
                    if not s774 or s777 < s774 then
                        s773, s774 = s775, s777
                    end
                end
            end
            if not s773 then
                break
            end
            local s778 = table.remove(s767, s773)
            local s779 = s750(s778)
            s769 += 1
            s.s178()
            s.s179()
            s.s134 = nil
            s760(string.format("Treasure %d | %d remaining | %d confirmed", s769, #s767, s768))
            local s780 = s.s17.Character
            if not s780 then
                table.insert(s767, s778)
                task.wait(0.1)
                continue
            end
            local s781 = s778.part.CFrame:PointToObjectSpace(s771.Position)
            local s782 = s778.part.Size * 0.5
            local s783, s784 = 0, 0
            if math.abs(s781.X) / math.max(s782.X, 0.1) > math.abs(s781.Z) / math.max(s782.Z, 0.1) then
                s783 = (s781.X < 0 and -1 or 1) * (s782.X + s771.Size.X * 0.5 + 1)
            else
                s784 = (s781.Z < 0 and -1 or 1) * (s782.Z + s771.Size.Z * 0.5 + 1)
            end
            local s785 = -s782.Y + s771.Size.Y * 0.5 + s772.HipHeight + 0.25
            local s786 = s778.part.CFrame:PointToWorldSpace(Vector3.new(s783, s785, s784))
            local s787 = s780:GetPivot():ToObjectSpace(s771.CFrame)
            s780:PivotTo(CFrame.new(s786) * s787:Inverse())
            s771.AssemblyLinearVelocity = Vector3.zero
            task.wait(0.08)
            if not s759() or s757.World ~= s762 then
                break
            end
            s754 = s772
            s772:MoveTo(s778.part.Position)
            local s788 = os.clock()
                + math.clamp((s786 - s778.part.Position).Magnitude / math.max(4, s772.WalkSpeed) + 1.25, 1.5, 5)
            while s759() and s757.World == s762 and os.clock() < s788 do
                if s641.Confirmed(s778, s779) then
                    break
                end
                local s789 = s.s190()
                if s789 ~= s771 then
                    break
                end
                task.wait(0.05)
            end
            s641.StopTreasureMovement()
            if not s759() then
                return
            end
            if s641.Confirmed(s778, s779) then
                s757.Collected[s778.id] = true
                s768 += 1
                s.s29(true)
            else
                s770 += 1
            end
        end
        s641.StopTreasureMovement()
        if s759() then
            s760(string.format("Pass finished | %d confirmed | %d unconfirmed visits", s768, s770))
        end
    end
    s.s30.gui.Destroying:Once(s641.StopTreasureMovement)
    return s641
end)()

s.s227 = (function()
    local s790 = {}
    local s791 = { "Hold on box", "Click each box" }
    local s792 = s.s20.State or {}
    local s793 = table.find(s791, s792.clickMode) and s792.clickMode or "Hold on box"
    local s794, s795
    local s796
    local s797 = false
    local s798 = s.s196
    local function s799()
        if s796 then
            task.cancel(s796)
            s796 = nil
        end
    end
    local function s800(s801)
        local s802 = workspace.CurrentCamera
        if not s802 or s.s192.Target ~= s801 then
            return false
        end
        local s803 = s.s78:GetMouseLocation()
        return s.s195(s802, s803) == s801
    end
    local function s804(s805, s806, s807)
        if s797 or s794 ~= s805 or s795 ~= s806 or s.s130 ~= s807 then
            return
        end
        s.s178()
        if s.s134 == s806 and not s.s126 then
            s.s133 = s805
        end
    end
    s.s196 = function(s808, s809)
        if s797 or not s.s173(s808) or os.clock() < s.s111 then
            s.s178()
            return false
        end
        if s793 == "Hold on box" then
            if s.s130 and s.s133 == s808 and s800(s808) then
                return true
            end
            return s798(s808, s809)
        end
        local s810 = s.s134
        if not s810 or s810.part ~= s808 then
            s.s178()
            return false
        end
        if s794 == s808 and s795 == s810 then
            if s800(s808) then
                s.s133 = s808
                return true
            end
            s.s133 = s808
            return s798(s808, s809)
        end
        if s794 == s808 and s795 ~= s810 then
            s.s178()
        end
        local s811 = s798(s808, s809)
        if s811 and s.s130 then
            s799()
            s794, s795 = s808, s810
            local s812 = s.s130
            s796 = task.delay(0.04, function()
                s796 = nil
                s804(s808, s810, s812)
            end)
        end
        return s811
    end
    local s813 = s.s232:AddSection("Interaction")
    if s792.clickMode then
        s.s30.loadedValues["ubs.input.mode"] = s793
    end
    s813:Dropdown("Input mode", s791, s793, function(s814)
        if not table.find(s791, s814) then
            return
        end
        s793 = s814
        s799()
        s794, s795 = nil, nil
        s.s178()
        s.s131, s.s132 = nil, nil
        s.s29(true)
    end, {
        SaveKey = "ubs.input.mode",
        Description = "Click each box sends one click per target. Hold on box keeps the mouse down while the cursor safely covers that box. Both wait for the box to be destroyed.",
    })
    local s815 = s.s23
    s.s23 = function()
        local s816, s817 = s815()
        s816.clickMode = s793
        return s816, s817
    end
    function s790.InputState(s818, s819)
        if s.s130 and s.s133 == s818 and s800(s818) then
            return "Holding"
        end
        if s794 == s818 and s795 == s819 then
            return "Clicked"
        end
        return "Idle"
    end
    function s790.Close()
        s797 = true
        s799()
        s794, s795 = nil, nil
        s.s178()
    end
    s.s30.gui.Destroying:Once(s790.Close)
    return s790
end)()

s.s229 = (function()
    local s820 = {}
    local s821 = { "All", "Boxes", "Presents", "Metal presents" }
    local s822 = s.s20.State or {}
    local s823 = table.find(s821, s822.targetType) and s822.targetType or "All"
    local s824 = setmetatable({}, { __mode = "k" })
    local s825 = s.s226:Label("Waiting for the selected area's targets...")
    function s820.Classify(s826)
        local s827 = s.s140(s826)
        if not s827 then
            return nil
        end
        local s828 = tostring(s827.MeshId)
        local s829 = s824[s826]
        local s830 = s826.BrickColor.Name
        if s829 and s829.mesh == s827 and s829.id == s828 and s829.brick == s830 then
            return s829.kind
        end
        local s831 = s828:match("rbxassetid://(%d+)") or s828:match("[?&]id=(%d+)") or s828:match("^(%d+)$")
        local s832
        if s831 == "82078692423595" then
            s832 = "Boxes"
        elseif s831 == "86723949626804" then
            local s833 = s830:lower():gsub("[%s%p]", "")
            s832 = (
                s833 == "darkgreymetallic"
                or s833 == "darkgraymetallic"
                or s833 == "darkgreymetalic"
                or s833 == "darkgraymetalic"
            )
                    and "Metal presents"
                or "Presents"
        end
        s824[s826] = { mesh = s827, id = s828, brick = s830, kind = s832 }
        return s832
    end
    function s820.Matches(s834)
        local s835 = s820.Classify(s834)
        return s835 ~= nil and (s823 == "All" or s823 == s835)
    end
    function s820.RefreshCounts()
        local s836 = s.s87[s.s115]
        local s837, s838, s839 = 0, 0, 0
        if s836 then
            for s840, s841 in ipairs(s836.parts) do
                local s842 = s820.Classify(s841)
                if s842 == "Boxes" then
                    s837 += 1
                elseif s842 == "Presents" then
                    s838 += 1
                elseif s842 == "Metal presents" then
                    s839 += 1
                end
            end
        end
        local s843 = s836 and string.format("Boxes: %d | Presents: %d | Metal: %d", s837, s838, s839)
            or "Select an area to see its target types."
        if s825.Text ~= s843 then
            s825.Text = s843
        end
    end
    local s844 = s.s173
    s.s173 = function(s845)
        return s844(s845) and s820.Matches(s845)
    end
    local s846 = s.s183
    s.s183 = function(s847, s848, s849, s850)
        if s850 and s850.targetType ~= s823 then
            s850 = nil
        end
        local s851, s852, s853 = s846(s847, s848, s849, s850)
        if s853 then
            s853.targetType = s823
        end
        return s851, s852, s853
    end
    local s854 = s.s121
    s.s121 = function(...)
        s854(...)
        s820.RefreshCounts()
    end
    if s822.targetType then
        s.s30.loadedValues["ubs.farm.targets"] = s823
    end
    s.s226:Dropdown("Farm targets", s821, s823, function(s855)
        if not table.find(s821, s855) then
            return
        end
        s823 = s855
        local s856 = s.s134
        if s856 and not s820.Matches(s856.part) then
            s.s178()
            s.s179()
            s.s134 = nil
        end
        s.s207, s.s208 = nil, 0
        s.s29(true)
    end, {
        SaveKey = "ubs.farm.targets",
        Description = "All farms the two supplied mesh IDs. Presents selects regular presents. Metal presents selects presents with Dark grey metallic BrickColor.",
    })
    local s857 = s.s23
    s.s23 = function()
        local s858, s859 = s857()
        s858.targetType = s823
        return s858, s859
    end
    function s820.SelectedType()
        return s823
    end
    return s820
end)()

s.s230 = (function()
    local s860 = {}
    local s861 = s.s20.State or {}
    local s862 = { "Walk", "Teleport", "Tween" }
    local s863 = table.find(s862, s861.movementMethod) and s861.movementMethod or "Walk"
    local s864 = math.clamp(tonumber(s861.tweenSpeed) or 60, 5, 300)
    local s865 = math.clamp(tonumber(s861.approachDistance) or 2, 1, 3.5)
    local s866 = s861.skipSlowTargets ~= false
    local s867 = math.clamp(tonumber(s861.targetTimeLimit) or 5, 1, 120)
    local s868 = math.clamp(tonumber(s861.slowTargetCooldown) or 5, 1, 60)
    local s869, s870, s871
    local s872 = false
    local function s873(s874)
        return not s872 and not s.s126 and s.s127 and s874 == s.s134 and s.s173(s874.part) and not s.s185()
    end
    function s860.Stop()
        s869, s871 = nil, nil
        if s870 and s870.Parent then
            s870:Move(Vector3.zero, false)
        end
        s870 = nil
    end
    local function s875(s876, s877)
        local s878 = s876.CFrame:PointToObjectSpace(s877.Position)
        local s879 = s876.Size * 0.5
        local s880 = math.clamp(s878.X, -s879.X, s879.X)
        local s881 = math.clamp(s878.Z, -s879.Z, s879.Z)
        if math.abs(s878.X) / math.max(s879.X, 0.1) > math.abs(s878.Z) / math.max(s879.Z, 0.1) then
            s880 = (s878.X < 0 and -1 or 1) * (s879.X + s865)
        else
            s881 = (s878.Z < 0 and -1 or 1) * (s879.Z + s865)
        end
        local s882 = s876.CFrame:PointToWorldSpace(Vector3.new(s880, s878.Y, s881))
        return Vector3.new(s882.X, s877.Position.Y, s882.Z)
    end
    function s860.Move(s883, s884, s885, s886, s887)
        if not s886 or not s873(s883) then
            s860.Stop()
            return
        end
        if s869 ~= s883 then
            s860.Stop()
            s869, s870 = s883, s886
        end
        if s887 <= s865 + 0.5 then
            s860.Stop()
            return
        end
        local s888 = s875(s883.part, s885)
        if s863 == "Walk" then
            if s884 >= (s883.nextMove or 0) then
                s883.nextMove = s884 + 0.3
                s886:MoveTo(s888)
            end
        elseif s863 == "Teleport" then
            if not s883.didTeleport then
                local s889 = s.s17.Character
                if s889 then
                    s883.didTeleport = true
                    local s890 = s889:GetPivot():ToObjectSpace(s885.CFrame)
                    s889:PivotTo(CFrame.new(s888) * s885.CFrame.Rotation * s890:Inverse())
                    s885.AssemblyLinearVelocity = Vector3.zero
                end
            end
        else
            local s891 = s.s17.Character
            if s891 then
                s871 = {
                    target = s883,
                    root = s885,
                    character = s891,
                    goal = s888,
                    offset = s891:GetPivot():ToObjectSpace(s885.CFrame),
                    rotation = s885.CFrame.Rotation,
                }
            end
        end
    end
    local s892 = s.s210.Heartbeat:Connect(function(s893)
        if s869 and not s873(s869) then
            s860.Stop()
            return
        end
        if not s871 then
            return
        end
        local s894 = s871
        local s895 = s.s190()
        if s895 ~= s894.root or s894.character ~= s.s17.Character then
            s860.Stop()
            return
        end
        local s896 = s894.goal - s895.Position
        local s897 = s896.Magnitude
        if s897 < 0.1 then
            s860.Stop()
            return
        end
        local s898 = math.min(1, s864 * math.min(s893, 0.1) / s897)
        local s899 = s895.CFrame:Lerp(CFrame.new(s894.goal) * s894.rotation, s898)
        s894.character:PivotTo(s899 * s894.offset:Inverse())
        s895.AssemblyLinearVelocity = Vector3.zero
        if s898 >= 1 then
            s860.Stop()
        end
    end)
    local s900 = s.s191
    s.s191 = function(s901, s902, s903)
        local s904, s905 = s900(s901, s902, s903)
        if s904 == "farming" and s905 > s865 + 0.5 then
            s904 = "walking"
            s901.arrived = nil
        end
        if s904 == "walking" or s904 == "stuck" then
            local s906, s907 = s.s190()
            s860.Move(s901, s902, s903, s907, s905)
            s904, s905 = s900(s901, s902, s903)
            if s904 == "farming" and s905 > s865 + 0.5 then
                s904 = "walking"
                s901.arrived = nil
            end
        elseif s869 == s901 then
            s860.Stop()
        end
        if s904 == "farming" then
            s901.reachedAt = s901.reachedAt or s902
        end
        return s904, s905
    end
    local s908 = s.s198
    s.s198 = function(s909, s910, s911)
        local s912, s913 = s908(s909, s910, s911)
        if s913 then
            return s912, s913
        end
        if s911 <= s865 + 0.5 then
            s909.reachedAt = s909.reachedAt or s910
        end
        if s866 and s909.reachedAt and s909.health ~= 0 and s910 - s909.reachedAt >= s867 then
            s909.blockedCooldown = s868
            s860.Stop()
            return string.format("Target exceeded %.0fs after arrival. Choosing another...", s867), true
        end
        return s912, s913
    end
    function s860.Describe(s914, s915, s916)
        if s914.health == 0 then
            return "Box defeated. Waiting for removal..."
        end
        if s915 ~= "farming" then
            return string.format(
                "%s to selected box | %.0f studs",
                s863 == "Walk" and "Walking" or s863 == "Tween" and "Tweening" or "Moving",
                s916 or 0
            )
        end
        if s914.hadDamage and s914.damageAt and os.clock() - s914.damageAt < 1.5 then
            return "Damage confirmed on selected box..."
        end
        if s914.blockReason and s.s133 ~= s914.part then
            return s914.blockReason
        end
        local s917 = s.s227.InputState(s914.part, s914)
        if s917 == "Holding" then
            return "Mouse held on selected box. Waiting for damage..."
        end
        if s917 == "Clicked" then
            return "Click sent to selected box. Waiting for damage..."
        end
        return "No click confirmed. Aligning cursor on selected box..."
    end
    local s918 = s.s217.SelectArea
    s.s217.SelectArea = function(...)
        s860.Stop()
        return s918(...)
    end
    s.s217.SelectClick = function(s919, s920)
        if not s.s123 or s872 or s.s126 then
            return
        end
        if s919.KeyCode == Enum.KeyCode.Escape then
            s.s216(true)
            s.s121()
            return
        end
        if s.s79.MenuIsOpen or s.s184() then
            return
        end
        if s919.UserInputType ~= Enum.UserInputType.MouseButton1 and s919.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local s921 = workspace.CurrentCamera
        if not s921 then
            return
        end
        local s922 = s.s17:FindFirstChildOfClass("PlayerGui")
        for s923, s924 in ipairs(s922 and s922:GetGuiObjectsAtPosition(s919.Position.X, s919.Position.Y) or {}) do
            if s924.Visible and (s924:IsA("GuiButton") or s924:IsA("TextBox")) then
                return
            end
        end
        local s925 = RaycastParams.new()
        s925.FilterType = Enum.RaycastFilterType.Exclude
        local s926 = s.s17.Character and { s.s17.Character } or {}
        for s927 in pairs(s.s217.FieldSet) do
            table.insert(s926, s927)
        end
        s925.FilterDescendantsInstances = s926
        s925.IgnoreWater = true
        local s928 = s921:ScreenPointToRay(s919.Position.X, s919.Position.Y)
        local s929 = workspace:Raycast(s928.Origin, s928.Direction * 10000, s925)
        local s930 = s929 and s929.Instance
        if not s930 or not s930:IsA("BasePart") then
            return
        end
        local s931 = s929.Position and { Position = s929.Position, Size = Vector3.new(0.1, 0.1, 0.1) } or s930
        local s932 = s.s217.FindArea(s931) or s.s217.FindArea(s930)
        if not s932 then
            s.s217.Refresh()
            s932 = s.s217.FindArea(s931) or s.s217.FindArea(s930)
        end
        if not s932 then
            s.s30:Notify({
                Kind = "Warning",
                Title = "Select area",
                Text = "That object is outside the registered area fields. Choose a box or object inside the area.",
            })
            return
        end
        s.s216(false)
        s.s217.SelectArea(s932.code, true)
        s.s121()
        s.s136 = s930
        s.s138.Adornee, s.s138.Enabled = s930, (s.s236() and true)
        s.s29(true)
        if s.s26 then
            s.s30:SetOpen(false)
            if not s.s127 then
                s.s119.Set(false, true)
                s.s119.Set(true)
            end
            s.s223("Area selected. Resuming Auto Farm...")
        else
            s.s30:SetOpen(true)
        end
        s.s30:Notify({ Kind = "Success", Title = "Area selected", Text = s932.code })
    end
    local s933 = s.s180
    s.s180 = function(...)
        s860.Stop()
        return s933(...)
    end
    local s934 = s.s232:AddSection("Movement")
    local s935 = s.s232:AddSection("Target limits")
    for s936, s937 in pairs({
        ["ubs.move.method"] = s863,
        ["ubs.move.speed"] = s864,
        ["ubs.move.distance"] = s865,
        ["ubs.limit.enabled"] = s866,
        ["ubs.limit.seconds"] = s867,
        ["ubs.limit.cooldown"] = s868,
    }) do
        if s.s20.State then
            s.s30.loadedValues[s936] = s937
        end
    end
    s934:Dropdown("Movement method", s862, s863, function(s938)
        if not table.find(s862, s938) then
            return
        end
        s860.Stop()
        s863 = s938
        if s.s134 then
            s.s134.didTeleport, s.s134.nextMove = nil, nil
        end
        s.s29(true)
    end, {
        SaveKey = "ubs.move.method",
        Description = "Walk uses your current Humanoid WalkSpeed. Teleport moves once per target. Tween interpolates character movement at the configured studs per second.",
    })
    s934:Slider("Tween speed", 5, 300, 5, s864, function(s939)
        s864 = s939
        s.s29(true)
    end, { SaveKey = "ubs.move.speed" })
    s934:Slider("Approach distance", 1, 3.5, 0.5, s865, function(s940)
        s865 = s940
        s860.Stop()
        s.s29(true)
    end, { SaveKey = "ubs.move.distance" })
    s935:Toggle("Skip slow targets", s866, function(s941)
        s866 = s941
        s.s29(true)
    end, { SaveKey = "ubs.limit.enabled" })
    s935:Slider("Time after arrival", 1, 120, 1, s867, function(s942)
        s867 = s942
        s.s29(true)
    end, {
        SaveKey = "ubs.limit.seconds",
        Description = "Seconds allowed to defeat a box after reaching it. Pauses with Auto Farm. Default: 5 seconds.",
    })
    s935:Slider("Skipped target cooldown", 1, 60, 1, s868, function(s943)
        s868 = s943
        s.s29(true)
    end, { SaveKey = "ubs.limit.cooldown" })
    local s944 = s.s23
    s.s23 = function()
        local s945, s946 = s944()
        s945.movementMethod, s945.tweenSpeed, s945.approachDistance = s863, s864, s865
        s945.skipSlowTargets, s945.targetTimeLimit, s945.slowTargetCooldown = s866, s867, s868
        return s945, s946
    end
    s.s30.gui.Destroying:Once(function()
        s872 = true
        s892:Disconnect()
        s860.Stop()
    end)
    return s860
end)()

s.s231 = (function()
    local s947 = {}
    local s948 = s.s20.State or {}
    local s949 = s948.showClusterRadius == true
    local s950 = s948.glowBoxes ~= false
    function s947.GlowEnabled()
        return s950
    end
    local s951 = s948.preferRadiusTargets ~= false
    local s952 = math.clamp(tonumber(s948.radiusHighlights) or 64, 4, 2000)
    local s953 = math.clamp(math.floor((tonumber(s948.radarUpdateRate) or 60) + 0.5), 30, 120)
    local s954 = 0
    local s955, s956, s957
    local s958 = -1
    function s947.Advance(s959)
        s954 = math.min(s954 + math.max(s959, 0), 0.25)
        local s960 = 1 / s953
        if s954 + 1e-9 < s960 then
            return nil
        end
        local s961 = s954
        s954 = math.max(0, s954 - math.floor((s954 + 1e-9) / s960) * s960)
        return math.min(s961, 0.1)
    end
    local s962, s963, s964
    local s965, s966, s967, s968, s969
    local s970, s971 = 0, nil
    local s972, s973, s974 = -1, nil, 0
    local s975
    local s976 = 0
    local s977 = false
    local s978 = {}
    local s979 = RaycastParams.new()
    s979.FilterType = Enum.RaycastFilterType.Exclude
    s979.IgnoreWater = true
    local s980 = {}
    for s981 = 1, 64 do
        local s982 = (s981 - 1) / 64 * math.pi * 2
        s980[s981] = Vector3.new(math.cos(s982), 0, math.sin(s982))
    end
    function s947.InRadius(s983, s984, s985)
        local s986 = s983.CFrame:PointToObjectSpace(Vector3.new(s984.X, s983.Position.Y, s984.Z))
        local s987 = s983.Size * 0.5
        local s988 = math.max(0, math.abs(s986.X) - s987.X)
        local s989 = math.max(0, math.abs(s986.Z) - s987.Z)
        return s988 * s988 + s989 * s989 <= s985 * s985
    end
    local function s990()
        return s.s229.SelectedType()
    end
    local function s991(s992, s993)
        return s.s173(s992) and (not s.s88[s992] or s.s88[s992] <= s993)
    end
    local function s994(s995, s996, s997)
        if not s995.buckets then
            return { s995.parts }
        end
        local s998 = {}
        local s999 = s997 + (s995.maxRadius or 0)
        for s1000 = math.floor((s996.X - s999) / 64), math.floor((s996.X + s999) / 64) do
            for s1001 = math.floor((s996.Z - s999) / 64), math.floor((s996.Z + s999) / 64) do
                local s1002 = s995.buckets[s1000 .. ":" .. s1001]
                if s1002 then
                    table.insert(s998, s1002)
                end
            end
        end
        return s998
    end
    function s947.VisualEligible(s1003, s1004)
        if not s1003.Parent or not s1003:IsDescendantOf(workspace) or s1003.Transparency >= 0.99 then
            return false
        end
        if not s.s229.Classify(s1003) then
            return false
        end
        return math.abs(s1003.Position.Y - s1004.Y) <= s1003.Size.Y * 0.5 + 8
    end
    local function s1005(s1006, s1007, s1008, s1009)
        local s1010 = os.clock() + 0.001
        for s1011 = 1, s1009 or 128 do
            local s1012 = s1006.rows[s1006.row]
            if not s1012 then
                s1006.complete = true
                break
            end
            local s1013 = s1012[s1006.index]
            if not s1013 then
                s1006.row += 1
                s1006.index = 1
            else
                s1006.index += 1
                if not s1006.seen[s1013] then
                    s1006.seen[s1013] = true
                    local s1014
                    if s1006.radar then
                        s1014 = s947.VisualEligible(s1013, s1006.origin)
                    else
                        s1014 = s991(s1013, s1008)
                    end
                    if s1014 and s947.InRadius(s1013, s1006.origin, s1006.radius) then
                        table.insert(s1006.parts, s1013)
                    end
                end
            end
            if os.clock() >= s1010 then
                break
            end
        end
    end
    local function s1015(s1016, s1017, s1018)
        return {
            rows = s994(s1016, s1017, s1018),
            row = 1,
            index = 1,
            parts = {},
            seen = {},
            origin = s1017,
            radius = s1018,
        }
    end
    local s1019
    function s947.RadarRange(s1020, s1021)
        local s1022 = s.s217.ClusterRadius
        local s1023 = s.s217.Revision
        if
            not s1019
            or s1019.radius ~= s1022
            or s1019.revision ~= s1023
            or (s1019.origin - s1020.Position).Magnitude > math.max(1, s1022 * 0.1)
            or s1019.complete and s1021 - s1019.at >= 0.25
        then
            local s1024 = {}
            for s1025, s1026 in pairs(s.s217.Groups or s.s87) do
                for s1027, s1028 in ipairs(s994(s1026, s1020.Position, s1022)) do
                    table.insert(s1024, s1028)
                end
            end
            s1019 = {
                rows = s1024,
                row = 1,
                index = 1,
                parts = {},
                seen = {},
                origin = s1020.Position,
                radius = s1022,
                revision = s1023,
                at = s1021,
                radar = true,
            }
        end
        if not s1019.complete then
            s1005(s1019, nil, s1021)
        end
        return s1019
    end
    function s947.Range(s1029, s1030, s1031)
        local s1032 = s.s217.ClusterRadius
        local s1033 = s990()
        if
            not s962
            or s962.key ~= s1029.key
            or s962.filter ~= s1033
            or s962.radius ~= s1032
            or (s962.origin - s1030.Position).Magnitude > math.max(4, s1032 * 0.2)
            or s962.complete and s1031 - s962.at > 0.6
        then
            s962 = s1015(s1029, s1030.Position, s1032)
            s962.key, s962.filter, s962.at = s1029.key, s1033, s1031
        end
        if not s962.complete then
            s1005(s962, s1029, s1031)
        end
        return s962
    end
    local function s1034(s1035, s1036, s1037, s1038, s1039, s1040, s1041)
        local s1042 = s.s190()
        if not s1042 then
            return nil, nil, s1040
        end
        if
            not s1040
            or s1040.clusterKey ~= s1041
            or s1040.root ~= s1042
            or (s1040.origin - s1042.Position).Magnitude > 8
        then
            s1040 = {
                clusterKey = s1041,
                root = s1042,
                origin = s1042.Position,
                candidates = {},
                visited = setmetatable({}, { __mode = "k" }),
                scanning = true,
            }
            for s1043, s1044 in ipairs(s1035) do
                if s991(s1044, os.clock()) then
                    table.insert(s1040.candidates, { part = s1044, score = s.s182(s1044, s1042) })
                end
            end
            table.sort(s1040.candidates, function(s1045, s1046)
                return s1045.score < s1046.score
            end)
            while #s1040.candidates > 16 do
                table.remove(s1040.candidates)
            end
        end
        local s1047, s1048 = s.s221.Pick(s1040.candidates, s1038, s1039, s1040)
        s1040.scanning = s1048
        if not s1048 then
            s1040.probeIndex, s1040.probeFallback, s1040.clusterKey = nil, nil, nil
        end
        return s1047, nil, s1040
    end
    function s947.Dense(s1049, s1050, s1051, s1052, s1053)
        local s1054, s1055, s1056 = s.s217.ClusterRadius, s990(), os.clock()
        if s964 and (s964.folder ~= s1049.folder or s964.radius ~= s1054 or s964.filter ~= s1055) then
            s964 = nil
        end
        if s964 then
            if not s964.scan or s964.scan.key ~= s1049.key or s1056 - s964.scan.at > 0.5 then
                s964.scan = s1015(s1049, s964.point, s1054)
                s964.scan.key, s964.scan.at = s1049.key, s1056
            end
            if not s964.scan.complete then
                s1005(s964.scan, s1049, s1056)
            end
            if not s964.scan.complete then
                return nil, nil, { scanning = true }
            end
            local s1057 = {}
            for s1058, s1059 in ipairs(s964.scan.parts) do
                if s991(s1059, s1056) then
                    table.insert(s1057, s1059)
                end
            end
            if #s1057 > 0 then
                return s1034(s1057, s964.point, s1049, s1051, s1052, s1053, s1049.key .. ":focus:" .. s964.serial)
            end
            s964, s963 = nil, nil
        end
        if not s963 or s963.folder ~= s1049.folder or s963.radius ~= s1054 or s963.filter ~= s1055 then
            s963 = {
                folder = s1049.folder,
                radius = s1054,
                filter = s1055,
                candidates = table.clone(s1049.parts),
                index = 1,
                bestCount = 0,
            }
        end
        local s1060 = os.clock() + 0.0013
        for s1061 = 1, 8 do
            local s1062 = s963.candidates[s963.index]
            if not s1062 then
                local s1063 = s963.bestPoint
                if s1063 then
                    s964 = {
                        folder = s1049.folder,
                        radius = s1054,
                        filter = s1055,
                        point = s1063,
                        serial = tostring(s1056),
                    }
                    s963 = nil
                    return s947.Dense(s1049, s1050, s1051, s1052, nil)
                end
                s963 = nil
                return nil, nil, { scanning = false }
            end
            if not s991(s1062, s1056) then
                s963.index += 1
                s963.scan = nil
            else
                s963.scan = s963.scan or s1015(s1049, s1062.Position, s1054)
                s1005(s963.scan, s1049, s1056, 96)
                if s963.scan.complete then
                    local s1064, s1065 = #s963.scan.parts, s.s182(s1062, s1050)
                    if
                        s1064 > s963.bestCount
                        or s1064 == s963.bestCount and (not s963.bestDistance or s1065 < s963.bestDistance)
                    then
                        s963.bestCount, s963.bestDistance, s963.bestPoint = s1064, s1065, s1062.Position
                    end
                    s963.index += 1
                    s963.scan = nil
                end
            end
            if os.clock() >= s1060 then
                break
            end
        end
        return nil, nil, { scanning = true }
    end
    local s1066 = s.s183
    s.s183 = function(s1067, s1068, s1069, s1070)
        local s1071 = s.s190()
        if not s1071 or not s.s217.Enabled then
            return s1066(s1067, s1068, s1069, s1070)
        end
        if s.s217.Strategy == "Dense clusters" then
            return s947.Dense(s1067, s1071, s1068, s1069, s1070)
        end
        s963, s964 = nil, nil
        if s951 then
            local s1072 = s947.Range(s1067, s1071, os.clock())
            if not s1072.complete then
                return nil, nil, { scanning = true }
            end
            local s1073, s1074 = {}, {}
            for s1075, s1076 in ipairs(s1072.parts) do
                if s991(s1076, os.clock()) and s947.InRadius(s1076, s1071.Position, s1072.radius) then
                    table.insert(s1073, s1076)
                    table.insert(s1074, tostring(s.s114[s1076] or s1076))
                end
            end
            if #s1073 > 0 then
                table.sort(s1074)
                local s1077 = {
                    folder = s1067.folder,
                    key = s1067.key .. ":range:" .. table.concat(s1074, ","),
                    parts = s1073,
                    buckets = s1067.buckets,
                }
                if s1070 and s1070.clusterKey then
                    s1070 = nil
                end
                return s1066(s1077, s1068, s1069, s1070)
            end
        end
        if s1070 and (s1070.clusterKey or not s1070.revision) then
            s1070 = nil
        end
        return s1066(s1067, s1068, s1069, s1070)
    end
    local function s1078()
        if s966 then
            return
        end
        s966 = Instance.new("Folder")
        s966.Name = "UBSClusterPreview"
        s966.Parent = workspace
        s965 = Instance.new("Part")
        s965.Name = "Radius"
        s965.Size = Vector3.new(0.1, 0.1, 0.1)
        s965.Anchored = true
        s965.Transparency = 1
        s965.CanCollide, s965.CanTouch, s965.CanQuery = false, false, false
        s965.Parent = s966
        s967, s968, s969 = {}, {}, {}
        for s1079 = 1, #s980 do
            local s1080 = Instance.new("Attachment")
            s1080.Parent = s965
            s968[s1079] = s1080
        end
        for s1081 = 1, #s980 do
            local s1082 = Instance.new("Beam")
            s1082.Attachment0 = s968[s1081]
            s1082.Attachment1 = s968[s1081 % #s980 + 1]
            s1082.Width0, s1082.Width1 = 0.14, 0.14
            s1082.FaceCamera = true
            s1082.LightEmission = 1
            s1082.Segments = 1
            s1082.Parent = s965
            s967[s1081] = s1082
        end
        s979.FilterDescendantsInstances = { s966, s.s17.Character }
    end
    local s1083, s1084 = {}, {}
    local s1085, s1086, s1087 = 1, 0, 65
    local function s1088(s1089, s1090)
        if s1089.box then
            s1089.glow.Color3, s1089.glow.SurfaceColor3 = s1090, s1090
        else
            s1089.glow.FillColor, s1089.glow.OutlineColor = s1090, s1090
        end
    end
    local function s1091(s1092, s1093)
        if s1092.box then
            s1092.glow.Visible = s1093 > 0.005
            s1092.glow.Transparency = 1 - s1093 * 0.85
        else
            s1092.glow.Enabled = s1093 > 0.005
            s1092.glow.FillTransparency = 1 - s1093 * 0.22
            s1092.glow.OutlineTransparency = 1 - s1093 * 0.8
        end
    end
    local function s1094()
        local s1095 = os.clock() + 0.00075
        for s1096 = 1, 32 do
            if #s969 > s952 then
                local s1097 = table.remove(s969)
                if s1097.glow.Adornee then
                    s1084[s1097.glow.Adornee] = nil
                end
                s1097.glow:Destroy()
            elseif #s969 < math.min(s1086, s952) then
                local s1098 = #s969 >= 64
                local s1099 = Instance.new(s1098 and "SelectionBox" or "Highlight")
                s1099.Name = "NearbyTarget"
                if s1098 then
                    s1099.SurfaceTransparency = 1
                    s1099.LineThickness = 0.035
                    s1099.Transparency = 1
                    s1099.Visible = false
                else
                    s1099.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    s1099.FillTransparency, s1099.OutlineTransparency = 1, 1
                    s1099.Enabled = false
                end
                s1099.Parent = s966
                s969[#s969 + 1] = { glow = s1099, box = s1098, alpha = 0 }
            else
                break
            end
            if os.clock() >= s1095 then
                break
            end
        end
    end
    local function s1100(s1101, s1102, s1103, s1104, s1105, s1106)
        local s1107 = s969[s1101]
        if not s1107 then
            return
        end
        if s1101 <= s952 and not s1107.glow.Adornee then
            while s1083[s1085] and s1084[s1083[s1085]] do
                s1085 += 1
            end
            local s1108 = s1083[s1085]
            if s1108 then
                s1085 += 1
                s1107.glow.Adornee = s1108
                s1084[s1108] = s1107
                s1088(s1107, s1105)
                s1107.applied = nil
            end
        end
        local s1109 = s1107.glow.Adornee
        if s1109 and not s1109.Parent then
            s1084[s1109] = nil
            s1107.glow.Adornee = nil
            s1107.alpha, s1107.applied = 0, nil
            s1091(s1107, 0)
            return
        end
        local s1110 = s1104 and s1101 <= s952 and s1109 and s1109.Parent and s978[s1109]
        if s1110 then
            if
                s1107.checkedPart ~= s1109
                or not s1107.checkedAt
                or s1106 >= s1107.checkedAt
                or s1107.checkedRadius ~= s1103
                or not s1107.checkedRoot
                or (s1107.checkedRoot - s1102.Position).Magnitude >= 1
            then
                s1107.allowed = s947.VisualEligible(s1109, s1102.Position)
                    and s947.InRadius(s1109, s1102.Position, s1103)
                s1107.checkedPart, s1107.checkedAt, s1107.checkedRadius, s1107.checkedRoot =
                    s1109, s1106 + 0.1, s1103, s1102.Position
            end
            s1110 = s1107.allowed
        end
        local s1111 = 1 - math.exp(-18 * math.min(s1106 - (s1107.at or s1106 - 0.016), 0.25))
        s1107.at = s1106
        s1107.alpha += ((s1110 and 1 or 0) - s1107.alpha) * s1111
        if not s1107.applied or math.abs(s1107.applied - s1107.alpha) > 0.012 or not s1110 and s1107.alpha < 0.01 then
            s1091(s1107, s1107.alpha)
            s1107.applied = s1107.alpha
        end
        if not s1110 and s1107.alpha < 0.01 and s1109 then
            s1084[s1109] = nil
            s1107.glow.Adornee = nil
        end
    end
    local function s1112(s1113, s1114, s1115, s1116, s1117)
        s1094()
        for s1118 = 1, math.min(64, #s969) do
            s1100(s1118, s1113, s1114, s1115, s1116, s1117)
        end
        if s1087 > #s969 then
            s1087 = 65
        end
        for s1119 = 1, 64 do
            if s1087 > #s969 then
                s1087 = 65
                break
            end
            s1100(s1087, s1113, s1114, s1115, s1116, s1117)
            s1087 += 1
        end
    end

    local function s1120(s1121, s1122, s1123)
        local s1124 = {}
        for s1125, s1126 in ipairs(s1121.parts) do
            if
                s947.VisualEligible(s1126, s1122.Position)
                and s947.InRadius(s1126, s1122.Position, s.s217.ClusterRadius)
            then
                table.insert(s1124, { part = s1126, distance = s.s182(s1126, s1122) })
            end
        end
        table.sort(s1124, function(s1127, s1128)
            return s1127.distance < s1128.distance
        end)
        table.clear(s978)
        table.clear(s1083)
        for s1129 = 1, math.min(s952, #s1124) do
            local s1130 = s1124[s1129].part
            s978[s1130] = true
            s1083[s1129] = s1130
        end
        s1085 = 1
        s1086 = #s1083
    end
    local s1131 = s.s210.Heartbeat:Connect(function(s1132)
        if s977 then
            return
        end
        local s1133 = s947.Advance(s1132)
        if not s1133 then
            return
        end
        s1132 = s1133
        local s1134, s1135 = s.s190()
        local s1136 = s949 and s1134 ~= nil and not s.s126
        if s1136 then
            s1078()
        end
        if not s966 then
            return
        end
        local s1137 = 1 - math.exp(-18 * math.min(s1132, 0.1))
        s970 += ((s1136 and 1 or 0) - s970) * s1137
        if s970 < 0.005 and not s1136 then
            if s965.Parent then
                s965.Parent = nil
                for s1138, s1139 in ipairs(s969) do
                    s1091(s1139, 0)
                    s1139.alpha = 0
                    s1139.applied = nil
                end
            end
            return
        end
        if s965.Parent ~= s966 then
            s965.Parent = s966
        end
        local s1140 = os.clock()
        if s1134 then
            if s1140 >= s974 then
                s974 = s1140 + 0.2
                s979.FilterDescendantsInstances = { s966, s.s17.Character }
                local s1141 = workspace:Raycast(s1134.Position, Vector3.new(0, -15, 0), s979)
                s975 = s1141 and s1141.Position.Y + 0.14
                    or s1134.Position.Y - (s1135 and s1135.HipHeight or 2) - s1134.Size.Y * 0.5 + 0.14
            end
            s965.CFrame = CFrame.new(s1134.Position.X, s975 or s1134.Position.Y - 3, s1134.Position.Z)
        end
        local s1142 = s.s217.ClusterRadius
        local s1143 = s971 and s971 + (s1142 - s971) * s1137 or s1142
        if not s971 or s971 ~= s1142 then
            s971 = math.abs(s1142 - s1143) < 0.015 and s1142 or s1143
            for s1144, s1145 in ipairs(s968) do
                s1145.Position = s980[s1144] * s971
            end
        end
        local s1146 = s.s30.style and s.s30.style.theme.accent or Color3.fromRGB(255, 167, 94)
        if s1146 ~= s973 then
            s973 = s1146
            local s1147 = ColorSequence.new(s1146)
            for s1148, s1149 in ipairs(s967) do
                s1149.Color = s1147
            end
            for s1150, s1151 in ipairs(s969) do
                s1088(s1151, s1146)
            end
        end
        if math.abs(s970 - s972) > 0.015 then
            s972 = s970
            local s1152 = NumberSequence.new(1 - s970 * 0.9)
            for s1153, s1154 in ipairs(s967) do
                s1154.Transparency = s1152
            end
        end
        if s1136 and s950 then
            local s1155 = s947.RadarRange(s1134, s1140)
            if s1155.complete then
                if
                    s1140 - s958 >= 0.1
                    and (
                        s955 ~= s1155
                        or not s956
                        or (s956 - s1134.Position).Magnitude >= 0.25
                        or s957 ~= s952
                        or s1140 - s958 >= 0.25
                    )
                then
                    s1120(s1155, s1134, s1140)
                    s955, s956, s957, s958 = s1155, s1134.Position, s952, s1140
                end
                s976 = s1140 + 1 / s953
            end
        elseif not s1136 or not s950 then
            table.clear(s978)
        end
        if s950 then
            s1112(s1134, s1142, s1136, s1146, s1140)
        end
    end)
    local s1156 = s.s232:AddSection("Cluster preview")
    s1156:Slider("Radar update rate (Hz)", 30, 120, 1, s953, function(s1157)
        s953 = math.clamp(math.floor(s1157 + 0.5), 30, 120)
        s954, s976 = 0, 0
        s.s29(true)
    end, {
        SaveKey = "ubs.cluster.rate",
        Description = "Radar visual refresh cap. Actual updates are limited by your client frame rate. Target scans stay budgeted.",
    })
    s1156:Slider("Radius (studs)", 10, 100, 1, s.s217.ClusterRadius, function(s1158)
        s.s217.ClusterRadius = s1158
        s962, s963, s964, s1019 = nil, nil, nil, nil
        s976 = 0
        s.s29(true)
    end, {
        SaveKey = "ubs.farm.clusterRadius",
        Description = "Distance in studs from the player to the circle edge. The diameter is twice this value. Also controls dense-cluster size.",
    })
    for s1159, s1160 in pairs({
        ["ubs.cluster.show"] = s949,
        ["ubs.cluster.glow"] = s950,
        ["ubs.cluster.nearby"] = s951,
        ["ubs.cluster.highlights"] = s952,
        ["ubs.cluster.rate"] = s953,
    }) do
        if s.s20.State then
            s.s30.loadedValues[s1159] = s1160
        end
    end
    s1156:Toggle("Show cluster radius", s949, function(s1161)
        s949 = s1161
        s.s29(true)
    end, {
        SaveKey = "ubs.cluster.show",
        Description = "Shows the radius circle. Glow boxes separately controls radar outlines and farming target markers.",
    })
    s1156:Toggle("Glow boxes", s950, function(s1162)
        s950 = s1162
        s976 = 0
        if not s1162 then
            table.clear(s978)
            table.clear(s1083)
            table.clear(s1084)
            s1085, s1086 = 1, 0
            if s969 then
                for s1163, s1164 in ipairs(s969) do
                    s1091(s1164, 0)
                    s1164.glow.Adornee = nil
                    s1164.alpha, s1164.applied = 0, nil
                end
            end
            s.s138.Enabled, s.s199.Enabled = (s.s236() and false), (s.s236() and false)
        end
        s.s29(true)
    end, {
        SaveKey = "ubs.cluster.glow",
        Description = "Turn off all script box glows and outlines while keeping the radius circle visible. Farming and target selection continue normally.",
    })
    s1156:Toggle("Prefer targets in radius", s951, function(s1165)
        s951 = s1165
        s962 = nil
        s.s29(true)
    end, {
        SaveKey = "ubs.cluster.nearby",
        Description = "Other strategies choose eligible nearby targets first. Dense clusters evaluates the entire area and finishes a focused cluster before moving on.",
    })
    s1156:Slider("Maximum glowing boxes", 4, 2000, 1, s952, function(s1166)
        s952 = s1166
        s976 = 0
        s.s29(true)
    end, {
        SaveKey = "ubs.cluster.highlights",
        Description = "Up to 2,000 nearby boxes: a small native-glow pool plus lightweight bounds outlines. Creation and updates are staggered to reduce spikes. Higher limits can reduce FPS.",
    })
    local s1167 = s.s23
    s.s23 = function()
        local s1168, s1169 = s1167()
        s1168.showClusterRadius, s1168.preferRadiusTargets, s1168.radiusHighlights = s949, s951, s952
        s1168.radarUpdateRate = s953
        s1168.glowBoxes = s950
        return s1168, s1169
    end
    s.s30.gui.Destroying:Once(function()
        s977 = true
        s1131:Disconnect()
        if s966 then
            s966:Destroy()
        end
        s962, s963, s964, s1019 = nil, nil, nil, nil
        table.clear(s978)
    end)
    return s947
end)()

s.s234 = (function()
    local s1170 = {}
    local s1171, s1172
    local function s1173(s1174, s1175)
        return s.s173(s1174) and (not s.s88[s1174] or s.s88[s1174] <= s1175)
    end
    local function s1176(s1177, s1178)
        return math.floor(s1177.X / s1178), math.floor(s1177.Z / s1178)
    end
    local function s1179(s1180, s1181, s1182, s1183)
        local s1184 = {}
        local s1185, s1186 = s1176(s1181, s1183)
        local s1187 = math.ceil(s1182 / s1183) + 1
        for s1188 = s1185 - s1187, s1185 + s1187 do
            for s1189 = s1186 - s1187, s1186 + s1187 do
                local s1190 = s1180[s1188 .. ":" .. s1189]
                if s1190 then
                    table.insert(s1184, s1190)
                end
            end
        end
        return s1184
    end
    function s1170.Dense(s1191, s1192, s1193, s1194, s1195)
        local s1196, s1197, s1198 = s.s217.ClusterRadius, s.s229.SelectedType(), os.clock()
        if s1172 and (s1172.folder ~= s1191.folder or s1172.radius ~= s1196 or s1172.filter ~= s1197) then
            s1172 = nil
        end
        if s1172 then
            if
                not s1195
                or s1195.fastFocus ~= s1172
                or s1195.key ~= s1191.key
                or s1195.root ~= s1192
                or (s1195.origin - s1192.Position).Magnitude > 8
            then
                s1195 = {
                    fastFocus = s1172,
                    key = s1191.key,
                    root = s1192,
                    origin = s1192.Position,
                    parts = {},
                    index = 1,
                    candidates = {},
                    visited = setmetatable({}, { __mode = "k" }),
                    scanning = true,
                }
                if s1191.buckets then
                    local s1199 = s1196 + (s1191.maxRadius or 0)
                    for s1200 = math.floor((s1172.point.X - s1199) / 64), math.floor((s1172.point.X + s1199) / 64) do
                        for s1201 = math.floor((s1172.point.Z - s1199) / 64), math.floor((s1172.point.Z + s1199) / 64) do
                            for s1202, s1203 in ipairs(s1191.buckets[s1200 .. ":" .. s1201] or {}) do
                                table.insert(s1195.parts, s1203)
                            end
                        end
                    end
                else
                    s1195.parts = s1191.parts
                end
            end
            local s1204 = os.clock() + 0.001
            for s1205 = 1, 256 do
                local s1206 = s1195.parts[s1195.index]
                if not s1206 then
                    break
                end
                s1195.index += 1
                if s1173(s1206, s1198) and s.s231.InRadius(s1206, s1172.point, s1196) then
                    local s1207 = s.s182(s1206, s1192)
                    local s1208 = #s1195.candidates + 1
                    while s1208 > 1 and s1207 < s1195.candidates[s1208 - 1].score do
                        s1208 -= 1
                    end
                    if s1208 <= 16 then
                        table.insert(s1195.candidates, s1208, { part = s1206, score = s1207 })
                        if #s1195.candidates > 16 then
                            table.remove(s1195.candidates)
                        end
                    end
                end
                if os.clock() >= s1204 then
                    break
                end
            end
            if s1195.index <= #s1195.parts then
                return nil, nil, s1195
            end
            if #s1195.candidates > 0 then
                local s1209, s1210 = s.s221.Pick(s1195.candidates, s1193, s1194, s1195)
                s1195.scanning = s1210
                if not s1210 then
                    s1195.fastFocus = nil
                end
                return s1209, nil, s1195
            end
            s1172, s1171 = nil, nil
        end
        if not s1171 or s1171.folder ~= s1191.folder or s1171.radius ~= s1196 or s1171.filter ~= s1197 then
            s1171 = {
                folder = s1191.folder,
                radius = s1196,
                filter = s1197,
                size = math.max(8, s1196 * 0.5),
                parts = table.clone(s1191.parts),
                index = 1,
                cells = {},
                list = {},
                phase = "build",
                maxExtent = 0,
            }
        end
        local s1211 = os.clock() + 0.0013
        if s1171.phase == "build" then
            for s1212 = 1, 256 do
                local s1213 = s1171.parts[s1171.index]
                if not s1213 then
                    s1171.phase, s1171.index = "score", 1
                    break
                end
                s1171.index += 1
                if s1173(s1213, s1198) then
                    local s1214, s1215 = s1176(s1213.Position, s1171.size)
                    local s1216 = s1214 .. ":" .. s1215
                    local s1217 = s1171.cells[s1216]
                    if not s1217 then
                        s1217 = { x = s1214, z = s1215, parts = {}, sumX = 0, sumY = 0, sumZ = 0 }
                        s1171.cells[s1216] = s1217
                        table.insert(s1171.list, s1217)
                    end
                    table.insert(s1217.parts, s1213)
                    s1217.sumX += s1213.Position.X
                    s1217.sumY += s1213.Position.Y
                    s1217.sumZ += s1213.Position.Z
                    s1171.maxExtent = math.max(s1171.maxExtent, s1213.Size.Magnitude * 0.5)
                end
                if os.clock() >= s1211 then
                    break
                end
            end
            return nil, nil, { scanning = true }
        end
        if s1171.phase == "score" then
            s1171.best = s1171.best or {}
            for s1218 = 1, 64 do
                local s1219 = s1171.list[s1171.index]
                if not s1219 then
                    s1171.phase, s1171.index = "refine", 1
                    break
                end
                s1171.index += 1
                local s1220 = #s1219.parts
                local s1221 = Vector3.new(s1219.sumX / s1220, s1219.sumY / s1220, s1219.sumZ / s1220)
                local s1222 = 0
                for s1223, s1224 in ipairs(s1179(s1171.cells, s1221, s1196, s1171.size)) do
                    local s1225 = Vector3.new((s1224.x + 0.5) * s1171.size, s1221.Y, (s1224.z + 0.5) * s1171.size)
                    if (s1225 - s1221).Magnitude <= s1196 + s1171.size * 0.71 then
                        s1222 += #s1224.parts
                    end
                end
                local s1226 = (s1192.Position - s1221).Magnitude
                local s1227 = #s1171.best + 1
                while
                    s1227 > 1
                    and (
                        s1222 > s1171.best[s1227 - 1].score
                        or s1222 == s1171.best[s1227 - 1].score and s1226 < s1171.best[s1227 - 1].distance
                    )
                do
                    s1227 -= 1
                end
                if s1227 <= 4 then
                    table.insert(s1171.best, s1227, { point = s1221, score = s1222, distance = s1226 })
                    if #s1171.best > 4 then
                        table.remove(s1171.best)
                    end
                end
                if os.clock() >= s1211 then
                    break
                end
            end
            return nil, nil, { scanning = true }
        end
        for s1228 = 1, 256 do
            local s1229 = s1171.best[s1171.index]
            if not s1229 then
                local s1230 = s1171.bestPoint
                s1171 = nil
                if not s1230 then
                    return nil, nil, { scanning = false }
                end
                s1172 = { folder = s1191.folder, radius = s1196, filter = s1197, point = s1230 }
                return s1170.Dense(s1191, s1192, s1193, s1194, nil)
            end
            if not s1171.rows then
                s1171.rows = s1179(s1171.cells, s1229.point, s1196 + s1171.maxExtent, s1171.size)
                s1171.row, s1171.item, s1171.count = 1, 1, 0
            end
            local s1231 = s1171.rows[s1171.row]
            if not s1231 then
                if
                    not s1171.bestCount
                    or s1171.count > s1171.bestCount
                    or s1171.count == s1171.bestCount and s1229.distance < s1171.bestDistance
                then
                    s1171.bestCount, s1171.bestDistance, s1171.bestPoint = s1171.count, s1229.distance, s1229.point
                end
                s1171.index += 1
                s1171.rows = nil
            else
                local s1232 = s1231.parts[s1171.item]
                if not s1232 then
                    s1171.row += 1
                    s1171.item = 1
                else
                    s1171.item += 1
                    if s1173(s1232, s1198) and s.s231.InRadius(s1232, s1229.point, s1196) then
                        s1171.count += 1
                    end
                end
            end
            if os.clock() >= s1211 then
                break
            end
        end
        return nil, nil, { scanning = true }
    end
    s.s231.Dense = s1170.Dense
    s.s30.gui.Destroying:Once(function()
        s1171, s1172 = nil, nil
    end)
    return s1170
end)()

s.s235 = (function()
    local s1233 = {}
    local s1234 = s.s20.State or {}
    local s1235 = s1234.autoDetectArea == true
    local s1236, s1237, s1238 = 0, nil, 0
    local s1239 = s1235
    local s1240
    local s1241 = s.s81:Label("Standing area: waiting for your character...")
    local function s1242(s1243)
        if s1241.Text ~= s1243 then
            s1241.Text = s1243
        end
    end
    function s1233.Resolve(s1244, s1245)
        if not s1244 then
            return nil
        end
        local s1246 = s.s217.FindArea(s1244)
        if s1246 then
            return s1246
        end
        local s1247 = s1244.Position - Vector3.new(0, s1244.Size.Y * 0.5 + (s1245 and s1245.HipHeight or 2), 0)
        local s1248 = math.floor(s1247.X / 64) .. ":" .. math.floor(s1247.Z / 64)
        local s1249, s1250
        for s1251, s1252 in ipairs(s.s217.Grid[s1248] or {}) do
            for s1253, s1254 in ipairs(s1252.fields) do
                if s1254.Parent then
                    local s1255 = s1254.CFrame:PointToObjectSpace(s1247)
                    local s1256 = s1254.Size * 0.5
                    local s1257 = s1255.Y - s1256.Y
                    if
                        math.abs(s1255.X) <= s1256.X
                        and math.abs(s1255.Z) <= s1256.Z
                        and s1257 >= -2
                        and s1257 <= 128
                        and (not s1250 or s1257 < s1250)
                    then
                        s1249, s1250 = s1252, s1257
                    end
                end
            end
        end
        return s1249
    end
    function s1233.Detect(s1258, s1259)
        if s.s123 then
            s.s216(false)
        end
        local s1260, s1261 = s.s190()
        local s1262 = s1259 or s1233.Resolve(s1260, s1261)
        if not s1262 and not s1258 then
            s.s217.Refresh()
            s1262 = s1233.Resolve(s1260, s1261)
        end
        if not s1262 then
            s1242(
                s1260 and "Standing area: outside registered fields." or "Standing area: waiting for your character..."
            )
            if not s1258 then
                s.s30:Notify({
                    Kind = "Info",
                    Title = "Detect current area",
                    Text = "Stand inside an area's field, then try again. Your current farm selection was kept.",
                })
            end
            return false
        end
        s1242("Standing area: " .. s1262.code)
        if s.s104 ~= s1262.folder or s.s115 ~= s1262.code then
            s.s217.SelectArea(s1262.code, true)
        end
        s.s121()
        s.s29(true)
        if s.s26 then
            s.s30:SetOpen(false)
            if not s.s127 then
                s.s119.Set(false, true)
                s.s119.Set(true)
            end
            s.s223("Current area detected. Resuming Auto Farm...")
        end
        if not s1258 then
            s.s30:Notify({ Kind = "Success", Title = "Current area detected", Text = s1262.code })
        end
        return true
    end
    s.s81:Button("Detect current area", "Detect", function()
        s1233.Detect(false)
    end, { Description = "Selects the world and area under your character. No box click is required." })
    if s1234.autoDetectArea ~= nil then
        s.s30.loadedValues["ubs.area.autoDetect"] = s1235
    end
    s.s81:Toggle("Auto-detect current area", s1235, function(s1263)
        s1235, s1239, s1237 = s1263, s1263, nil
        if s1263 then
            s1233.Detect(true)
        end
        s.s29(true)
    end, {
        SaveKey = "ubs.area.autoDetect",
        Description = "Detects on startup and respawn, then follows your standing area while Auto Farm is idle. The farm area stays locked during automated travel. Detect current area can override it at any time.",
    })
    function s1233.Initialize()
        if not s1235 then
            return
        end
        local s1264, s1265 = s.s190()
        local s1266 = s1233.Resolve(s1264, s1265)
        if s1266 then
            s.s217.SelectArea(s1266.code, true)
            s1242("Standing area: " .. s1266.code)
            s1240, s1239 = s.s17.Character, false
        end
    end
    local s1267 = s.s210.Heartbeat:Connect(function()
        local s1268 = os.clock()
        if s1268 < s1236 or s.s126 or s.s30.destroyed then
            return
        end
        s1236 = s1268 + 0.35
        local s1269 = s.s17.Character
        if s1269 ~= s1240 then
            s1240 = s1269
            s1237 = nil
            s1239 = s1235
        end
        if s.s25 or s.s123 or s.s217.Collecting then
            return
        end
        local s1270, s1271 = s.s190()
        local s1272 = s1233.Resolve(s1270, s1271)
        s1242(
            s1272 and "Standing area: " .. s1272.code
                or s1270 and "Standing area: outside registered fields."
                or "Standing area: waiting for your character..."
        )
        if not s1235 or not s1272 or s1271 and s1271.FloorMaterial == Enum.Material.Air then
            s1237 = nil
            return
        end
        if not s1239 and s.s127 then
            s1237 = nil
            return
        end
        if s1237 ~= s1272.folder then
            s1237, s1238 = s1272.folder, s1268
            return
        end
        if s1268 - s1238 < 0.6 then
            return
        end
        if s1239 or s.s104 ~= s1272.folder then
            s1233.Detect(true, s1272)
        end
        s1239 = false
    end)
    local s1273 = s.s23
    s.s23 = function()
        local s1274, s1275 = s1273()
        s1274.autoDetectArea = s1235
        return s1274, s1275
    end
    s.s30.gui.Destroying:Once(function()
        s1267:Disconnect()
        s1237, s1240 = nil, nil
    end)
    return s1233
end)()

s.s237 = (function()
    local s1276 = {}
    local s1277 = s.s20.State or {}
    local s1278 = s1277.keepGameAutoHold == true
    local s1279 = s1277.excludeMetalTargets == true
    local s1280, s1281
    local s1282, s1283, s1284
    local s1285, s1286, s1287, s1288 = 0, 0, 0, 0
    local s1289, s1290 = nil, 0
    local s1291 = 0
    local s1292 = false
    local s1293 = s.s83:Label("Game Auto Hold: waiting for the game UI...")
    local function s1294(s1295)
        if s1293.Text ~= s1295 then
            s1293.Text = s1295
        end
    end
    local function s1296(s1297)
        s1294("Game Auto Hold: keyboard input unavailable.")
        if os.clock() >= s1291 then
            s1291 = os.clock() + 10
            s.s30:Notify({ Kind = "Warning", Title = "Game Auto Hold", Text = tostring(s1297) })
        end
    end
    local function s1298()
        if s1284 then
            task.cancel(s1284)
            s1284 = nil
        end
        if s1283 and s1282 then
            local s1299, s1300 = pcall(s1282.SendKeyEvent, s1282, false, Enum.KeyCode.T, false, game)
            if s1299 then
                s1283 = false
            else
                s1296(s1300)
                s1285 = os.clock() + 0.2
            end
        end
    end
    local function s1301()
        local s1302 = s.s17:FindFirstChildOfClass("PlayerGui")
        for s1303, s1304 in ipairs({
            "MainScreen",
            "SelectionGroup",
            "BottomHUD",
            "Buttons",
            "AutoAttackButton",
            "Label",
        }) do
            s1302 = s1302 and s1302:FindFirstChild(s1304)
        end
        if s1302 and (s1302:IsA("TextLabel") or s1302:IsA("TextButton") or s1302:IsA("TextBox")) then
            return s1302
        end
    end
    local function s1305()
        if not s1280 then
            return "missing"
        end
        local s1306 = s1280.Text:gsub("<[^>]->", ""):lower():gsub("%s+", "")
        if s1306 == "stop" then
            return "enabled"
        end
        if s1306 == "autohold" then
            return "disabled"
        end
        return "unknown"
    end
    local function s1307(s1308)
        if s1280 == s1308 then
            return
        end
        if s1281 then
            s1281:Disconnect()
            s1281 = nil
        end
        s1280, s1289, s1290, s1287 = s1308, nil, 0, 0
        if s1280 then
            s1281 = s1280:GetPropertyChangedSignal("Text"):Connect(function()
                s1286 = 0
            end)
        end
    end
    function s1276.Tick(s1309)
        if s1292 then
            return
        end
        if s1283 then
            if s1309 >= s1285 then
                s1298()
            end
            return
        end
        if s1309 < s1286 then
            return
        end
        s1286 = s1309 + 0.25
        if not s1280 or not s1280.Parent or s1309 >= s1288 then
            s1288 = s1309 + 1
            s1307(s1301())
        end
        local s1310 = s.s17:FindFirstChildOfClass("PlayerGui")
        if s1280 and (not s1310 or not s1280:IsDescendantOf(s1310)) then
            s1307(s1301())
        end
        local s1311 = s1305()
        if s1311 ~= s1289 then
            s1289, s1290 = s1311, s1309
        end
        if not s1278 then
            s1294(
                s1311 == "enabled" and "Game Auto Hold: enabled | maintenance off."
                    or "Game Auto Hold: maintenance off."
            )
            return
        end
        if s1311 == "enabled" then
            s1294("Game Auto Hold: enabled.")
            return
        end
        if s1311 == "missing" then
            s1294("Game Auto Hold: waiting for the game UI...")
            return
        end
        if s1311 == "unknown" then
            s1294("Game Auto Hold: waiting for Stop or Auto Hold text...")
            return
        end
        if s1309 < s1287 then
            s1294("Game Auto Hold: waiting for the game to confirm...")
            return
        end
        if s.s25 or s.s79.MenuIsOpen or s.s78:GetFocusedTextBox() then
            s1294("Game Auto Hold: waiting for keyboard focus...")
            return
        end
        if s1309 - s1290 < 0.15 then
            s1286 = s1309 + 0.15
            return
        end
        if s1305() ~= "disabled" then
            return
        end
        if not s1282 then
            local s1312, s1313 = pcall(game.GetService, game, "VirtualInputManager")
            if not s1312 or not s1313 then
                s1287 = s1309 + 3
                s1296(s1313)
                return
            end
            s1282 = s1313
        end
        local s1314, s1315 = pcall(s1282.SendKeyEvent, s1282, true, Enum.KeyCode.T, false, game)
        if not s1314 then
            s1287 = s1309 + 3
            s1296(s1315)
            return
        end
        s1283, s1285, s1287 = true, s1309 + 0.04, s1309 + 2
        s1294("Game Auto Hold: T sent; waiting for Stop...")
        s1284 = task.delay(0.04, function()
            s1284 = nil
            s1298()
        end)
    end
    local function s1316(s1317)
        local s1318 = s.s229.Classify(s1317)
        if s1318 == "Metal presents" then
            return true
        end
        if s1318 ~= "Boxes" then
            return false
        end
        local s1319 = s1317.BrickColor.Name:lower():gsub("[%s%p]", "")
        return s1319 == "darkgreymetallic"
            or s1319 == "darkgraymetallic"
            or s1319 == "darkgreymetalic"
            or s1319 == "darkgraymetalic"
    end
    s1276.IsMetal = s1316
    local s1320 = s.s229.Matches
    s.s229.Matches = function(s1321)
        return s1320(s1321) and not (s1279 and s1316(s1321))
    end
    local s1322 = s.s229.SelectedType
    s.s229.SelectedType = function()
        return s1322() .. (s1279 and ":no-metal" or "")
    end
    for s1323, s1324 in pairs({ ["ubs.game.autoHold"] = s1278, ["ubs.farm.excludeMetal"] = s1279 }) do
        if s.s20.State then
            s.s30.loadedValues[s1323] = s1324
        end
    end
    s.s83:Toggle("Keep Auto Hold enabled", s1278, function(s1325)
        s1278 = s1325
        s1286 = 0
        if not s1325 then
            s1298()
        end
        s.s29(true)
    end, {
        SaveKey = "ubs.game.autoHold",
        Description = "Checks the game's AutoAttackButton.Label. Sends one T press only when it reads Auto Hold; Stop confirms enabled. Restores this behavior on rejoin. Turning this off stops maintenance without toggling the game's mode off.",
    })
    s.s226:Toggle("Exclude metal targets", s1279, function(s1326)
        s1279 = s1326
        local s1327 = s.s134
        if s1326 and s1327 and s1316(s1327.part) then
            s.s178()
            s.s179()
            s.s230.Stop()
            s.s134 = nil
        end
        s.s199.Enabled, s.s199.Adornee = false, nil
        s.s207, s.s208 = nil, 0
        s.s29(true)
    end, {
        SaveKey = "ubs.farm.excludeMetal",
        Description = "Skips metal presents and Dark grey metallic boxes even when Farm targets is All or Boxes. Radar visuals remain independent.",
    })
    local s1328 = s.s210.Heartbeat:Connect(function()
        s1276.Tick(os.clock())
    end)
    local s1329 = s.s23
    s.s23 = function()
        local s1330, s1331 = s1329()
        s1330.keepGameAutoHold, s1330.excludeMetalTargets = s1278, s1279
        return s1330, s1331
    end
    s.s30.gui.Destroying:Once(function()
        s1292 = true
        s1328:Disconnect()
        if s1281 then
            s1281:Disconnect()
        end
        s1298()
        s1280, s1282 = nil, nil
    end)
    return s1276
end)()

s.s238 = (function()
    local s1332 = {}
    local s1333 = setmetatable({}, { __mode = "k" })
    local s1334 = setmetatable({}, { __mode = "k" })
    local s1335, s1336, s1337 = {}, 1, 0
    local s1338 = false
    local s1339 = s.s145
    local function s1340(s1341)
        local s1342 = s1333[s1341]
        if not s1342 then
            return
        end
        s1333[s1341] = nil
        for s1343, s1344 in ipairs(s1342.connections) do
            s1344:Disconnect()
        end
    end
    function s1332.Track(s1345)
        if s1338 or not s1345:IsA("BasePart") or not s1345:IsDescendantOf(workspace) then
            return
        end
        if s.s229.Classify(s1345) then
            s1340(s1345)
            s1339(s1345)
            return
        end
        local s1346 = s.s140(s1345)
        if not s1346 then
            return
        end
        local s1347 = s1333[s1345]
        if s1347 and s1347.mesh == s1346 then
            return
        end
        s1340(s1345)
        local s1348 = { mesh = s1346, connections = {} }
        s1333[s1345] = s1348
        table.insert(
            s1348.connections,
            s1346:GetPropertyChangedSignal("MeshId"):Connect(function()
                s1332.Track(s1345)
            end)
        )
        table.insert(
            s1348.connections,
            s1345.Destroying:Connect(function()
                s1340(s1345)
            end)
        )
    end
    s.s145 = s1332.Track
    function s1332.Maintain(s1349)
        if s1338 or s1349 < s1337 or s.s126 then
            return
        end
        s1337 = s1349 + 0.05
        if s1336 > #s1335 then
            table.clear(s1335)
            for s1350 in pairs(s.s85) do
                table.insert(s1335, s1350)
            end
            s1336 = 1
        end
        local s1351 = os.clock() + 0.0005
        for s1352 = 1, 128 do
            local s1353 = s1335[s1336]
            if not s1353 then
                break
            end
            s1336 += 1
            if s.s85[s1353] and s1353.Parent then
                local s1354 = s1353.Position
                local s1355, s1356 = math.floor(s1354.X / 64), math.floor(s1354.Z / 64)
                local s1357 = s1334[s1353]
                if not s1357 then
                    s1334[s1353] = { point = s1354, x = s1355, z = s1356, folder = s.s217.Membership[s1353] }
                elseif (s1354 - s1357.point).Magnitude >= 2 then
                    local s1358 = s.s217.FindArea(s1353)
                    local s1359 = s1358 and s1358.folder
                    if s1357.x ~= s1355 or s1357.z ~= s1356 or s1357.folder ~= s1359 then
                        s.s85[s1353].key = nil
                        s.s143()
                    end
                    s1357.point, s1357.x, s1357.z, s1357.folder = s1354, s1355, s1356, s1359
                end
            end
            if os.clock() >= s1351 then
                break
            end
        end
    end
    local s1360 = s.s210.Heartbeat:Connect(function()
        s1332.Maintain(os.clock())
    end)
    s.s30.gui.Destroying:Once(function()
        s1338 = true
        s1360:Disconnect()
        for s1361 in pairs(s1333) do
            s1340(s1361)
        end
        table.clear(s1334)
        table.clear(s1335)
    end)
    return s1332
end)()

s.s77 = workspace:GetDescendants()
for s1362, s1363 in ipairs(s.s77) do
    s.s146(s1363)
end
s.s77, s.s146 = nil, nil

if s.s122 then
    task.cancel(s.s122)
    s.s122 = nil
end
s.s120()
s.s235.Initialize()

if not s.s30.restoredTabSelected then
    s.s30:Select(s.s33, true)
end
s.s33 = nil

if not s.s30.settingsStore then
    s.s30:Notify({
        Kind = "Warning",
        Title = "Configuration",
        Text = "Persistent saving is unavailable. This environment must provide file storage and the current Graphite library.",
    })
end

if s.s30.settingsStore then
    s.s177("ubs.session.initialized", function()
        return true
    end, function() end)
    if s.s99["ubs.session.initialized"] ~= true and type(s.s30.SetAutoExecuteOnTeleport) == "function" then
        s.s30:SetAutoExecuteOnTeleport(true)
    end
    s.s30:QueueSave()
end
s.s99, s.s177 = nil, nil

task.defer(function()
    if s.s126 or s.s30.destroyed then
        return
    end
    s.s25 = false
    s.s26 = s.s32
    s.s119.Set(false, true)
    if s.s32 then
        s.s119.Set(true)
    end
    s.s29(false)
end)

return s.s30
