--// DRAGON HUB - UI ONLY
--// หน้าต่าง UI + ปุ่มเปิด/ปิดแบบแคปซูล (โลโก้ D สีแดง + ชื่อ DRAGONHUB)

local LOGO_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-potato/refs/heads/main/file_00000000a6049211a704ea35deee5948.png"
local LOGO_FILE = "DragonHub_logo.png"

-- โหลดรูปโลโก้ลงเครื่องครั้งแรก แล้วใช้ซ้ำ (ต้องมี writefile / getcustomasset ในตัวรัน)
local function getLogo()
    local ok, asset = pcall(function()
        if not (isfile and isfile(LOGO_FILE)) then
            writefile(LOGO_FILE, game:HttpGet(LOGO_URL))
        end
        local loader = getcustomasset or getsynasset
        return loader(LOGO_FILE)
    end)
    if ok and asset and asset ~= "" then
        return asset, true
    end
    return LOGO_URL, false
end

local logo, logoLoaded = getLogo()

local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
))()

-- สวิตช์ตอนเปิดให้เป็นสีแดง (แทนสีเขียวเดิม)
pcall(function()
    local red = Color3.fromRGB(255, 59, 59)
    WindUI.Themes.Dark.Toggle = red
    WindUI.Themes.Dark.Checkbox = red
end)

local Window = WindUI:CreateWindow({
    Title = "DRAGON HUB",
    Icon = logoLoaded and logo or "",
    IconSize = 40,
    Folder = "MyTestHub",
    Size = UDim2.fromOffset(680, 400),
    Theme = "Dark",
    Transparent = true,
})

-- ปุ่มเปิด/ปิดแบบแคปซูล (โลโก้ + ชื่อ + ไอคอนย่อ) ลากย้ายตำแหน่งได้
pcall(function()
    Window:EditOpenButton({
        Title = "DRAGONHUB",
        Icon = logo,
        CornerRadius = UDim.new(0, 16),
        StrokeThickness = 3,
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
        OnlyMobile = false,
        Enabled = true,
        Draggable = true,
    })
end)

-- แท็บว่าง
local MainTab = Window:Tab({
    Title = "หน้าหลัก",
    Icon = "house",
})

-- แท็บ การตั้งค่า (ใช้ไอคอนบ้าน) อยู่ใต้ หน้าหลัก ตอนนี้ยังเป็นแท็บว่าง
local SettingsTab = Window:Tab({
    Title = "การตั้งค่า",
    Icon = "house",
})

-- ===================== วิ่งเร็ว =====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- รันสคริปต์ซ้ำ: ตัดลูปเก่าทิ้ง กันซ้อนกัน
pcall(function()
    local g = getgenv and getgenv() or _G
    if g.DragonSpeedConn then g.DragonSpeedConn:Disconnect() end
end)

local Speed = { Enabled = false, Value = 50, Original = nil }

local function getHum()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function restoreSpeed()
    local hum = getHum()
    if hum and Speed.Original then hum.WalkSpeed = Speed.Original end
    Speed.Original = nil
end

-- ย้ำค่าความเร็วทุกเฟรม กันเกมรีเซ็ตกลับ
local conn = RunService.Heartbeat:Connect(function()
    if not Speed.Enabled then return end
    local hum = getHum()
    if not hum then return end
    if not Speed.Original and hum.WalkSpeed ~= Speed.Value then
        Speed.Original = hum.WalkSpeed
    end
    if hum.WalkSpeed ~= Speed.Value then hum.WalkSpeed = Speed.Value end
end)
pcall(function()
    local g = getgenv and getgenv() or _G
    g.DragonSpeedConn = conn
end)

LocalPlayer.CharacterAdded:Connect(function() Speed.Original = nil end)

-- ===================== บิน =====================
local UserInputService = game:GetService("UserInputService")

pcall(function()
    local g = getgenv and getgenv() or _G
    if g.DragonFlyConn then g.DragonFlyConn:Disconnect() end
    if g.DragonFlyStop then g.DragonFlyStop() end
end)

local Fly = { Enabled = false, Value = 50, BV = nil, BG = nil }

local function getChar()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart")
end

local function cleanFlyParts()
    if Fly.BV then pcall(function() Fly.BV:Destroy() end) Fly.BV = nil end
    if Fly.BG then pcall(function() Fly.BG:Destroy() end) Fly.BG = nil end
end

local function stopFly()
    cleanFlyParts()
    local hum, root = getChar()
    if hum then hum.PlatformStand = false end
    if root then root.AssemblyLinearVelocity = Vector3.zero end
end

local flyConn = RunService.Heartbeat:Connect(function()
    if not Fly.Enabled then return end
    local hum, root = getChar()
    if not (hum and root) or hum.Health <= 0 then return end

    -- สร้างตัวขับเคลื่อน (สร้างใหม่เองถ้าตายแล้วเกิดใหม่)
    if not (Fly.BV and Fly.BV.Parent == root) then
        cleanFlyParts()
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Velocity = Vector3.zero
        bv.Parent = root
        Fly.BV = bv
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.P = 1e5
        bg.D = 1e3
        bg.CFrame = root.CFrame
        bg.Parent = root
        Fly.BG = bg
    end
    hum.PlatformStand = true

    local cam = workspace.CurrentCamera
    local look = cam.CFrame.LookVector
    local flatMag = Vector3.new(look.X, 0, look.Z).Magnitude
    local flatLook = flatMag > 0.001 and Vector3.new(look.X, 0, look.Z) / flatMag or Vector3.zero

    local md = hum.MoveDirection                       -- ทิศที่จอย/WASD ดันไป
    local vel = Vector3.zero
    if md.Magnitude > 0.01 then
        local fwd = md:Dot(flatLook)
        local pitch = look.Y / math.max(flatMag, 0.05) -- เงย/ก้มกล้อง
        local dir = md + Vector3.new(0, fwd * pitch, 0)
        if dir.Magnitude > 0 then
            vel = dir.Unit * Fly.Value * math.min(md.Magnitude, 1)
        end
    end

    local up = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then up += 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then up -= 1 end
    vel += Vector3.new(0, up * Fly.Value, 0)

    Fly.BV.Velocity = vel
    if flatMag > 0.001 then
        Fly.BG.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook)
    end
end)
pcall(function()
    local g = getgenv and getgenv() or _G
    g.DragonFlyConn = flyConn
    g.DragonFlyStop = stopFly
end)

LocalPlayer.CharacterAdded:Connect(function() Fly.BV, Fly.BG = nil, nil end)

-- ===================== หน้าหลัก แบ่ง 2 ฝั่ง =====================
-- ฝั่งซ้าย = วิ่งเร็ว / ฝั่งขวา = บิน (ถ้า WindUI รุ่นนี้ไม่มี Group จะเรียงแถวเดียวแทน)
local function showHelp(title, text)
    local ok = pcall(function()
        Window:Dialog({
            Icon = "circle-help",
            Title = title,
            Content = text,
            Buttons = { { Title = "เข้าใจแล้ว", Variant = "Primary", Callback = function() end } },
        })
    end)
    if not ok then
        pcall(function()
            WindUI:Notify({ Title = title, Content = text, Duration = 12 })
        end)
    end
end

local function newRow()
    local ok, g = pcall(function() return MainTab:Group({}) end)
    if ok and typeof(g) == "table" then return g, true end
    return MainTab, false
end

local function put(row, kind, cfg)
    local ok = pcall(function() row[kind](row, cfg) end)
    if not ok then pcall(function() MainTab[kind](MainTab, cfg) end) end
end

local function gap(row, isGroup)
    if isGroup then pcall(function() row:Space() end) end
end

local function parseSpeed(text)
    local n = tonumber(text)
    if n and n == n and n ~= math.huge and n >= 0 then return n end
end

local RUN_HELP = "วิ่งเร็ว คือการเพิ่มความเร็วเดินของตัวละครให้เร็วกว่าปกติ\n\n"
    .. "วิธีใช้\n"
    .. "1. พิมพ์ตัวเลขความเร็วในช่อง \"ความเร็ว\" แล้วกด Enter หรือแตะนอกช่อง\n"
    .. "2. เปิดสวิตช์ \"วิ่งเร็ว\" ตัวละครจะวิ่งเร็วตามตัวเลขที่ใส่\n"
    .. "3. ปิดสวิตช์ ความเร็วจะกลับเป็นค่าเดิมของตัวละคร\n\n"
    .. "ปกติเกมส่วนใหญ่เดินที่ความเร็ว 16 ใส่ตัวเลขได้ไม่จำกัด แต่ถ้าสูงมากตัวละครอาจควบคุมยากหรือหลุดแมพ"

local FLY_HELP = "บิน คือการทำให้ตัวละครลอยและบินไปในอากาศได้\n\n"
    .. "วิธีใช้\n"
    .. "1. พิมพ์ตัวเลขความเร็วในช่อง \"ความเร็วบิน\" แล้วกด Enter หรือแตะนอกช่อง\n"
    .. "2. เปิดสวิตช์ \"บิน\" แล้วดันจอยหรือกด WASD ตัวละครจะบินไปทางที่กล้องมอง\n"
    .. "3. เงยกล้องบินขึ้น ก้มกล้องบินลง ปล่อยจอยแล้วจะลอยนิ่งอยู่กับที่\n"
    .. "4. คอมใช้ Space ขึ้น และ Ctrl ลง บนมือถือกดปุ่มกระโดดเพื่อขึ้น\n"
    .. "5. ปิดสวิตช์ ตัวละครจะกลับมายืนปกติ"

-- แถว 1: ปุ่ม ? คำอธิบาย
do
    local r, ig = newRow()
    put(r, "Button", {
        Title = "?  วิ่งเร็วคืออะไร", Desc = "กดเพื่ออ่านคำอธิบาย", Icon = "circle-help",
        Callback = function() showHelp("วิ่งเร็ว", RUN_HELP) end,
    })
    gap(r, ig)
    put(r, "Button", {
        Title = "?  บินคืออะไร", Desc = "กดเพื่ออ่านคำอธิบาย", Icon = "circle-help",
        Callback = function() showHelp("บิน", FLY_HELP) end,
    })
end

-- แถว 2: ช่องพิมพ์ความเร็ว
do
    local r, ig = newRow()
    put(r, "Input", {
        Title = "ความเร็ว", Desc = "พิมพ์ตัวเลขได้ไม่จำกัด", Value = "50", Type = "Input",
        Placeholder = "พิมพ์ตัวเลข",
        Callback = function(text)
            local n = parseSpeed(text)
            if n then Speed.Value = n end
        end,
    })
    gap(r, ig)
    put(r, "Input", {
        Title = "ความเร็วบิน", Desc = "พิมพ์ตัวเลขได้ไม่จำกัด", Value = "50", Type = "Input",
        Placeholder = "พิมพ์ตัวเลข",
        Callback = function(text)
            local n = parseSpeed(text)
            if n then Fly.Value = n end
        end,
    })
end

-- แถว 3: สวิตช์เปิด/ปิด
do
    local r, ig = newRow()
    put(r, "Toggle", {
        Title = "วิ่งเร็ว", Value = false,
        Callback = function(v)
            Speed.Enabled = v
            if v then
                local hum = getHum()
                if hum and not Speed.Original then Speed.Original = hum.WalkSpeed end
            else
                restoreSpeed()
            end
        end,
    })
    gap(r, ig)
    put(r, "Toggle", {
        Title = "บิน", Value = false,
        Callback = function(v)
            Fly.Enabled = v
            if not v then stopFly() end
        end,
    })
end

-- ===================== ล็อก UI (แท็บ การตั้งค่า) =====================
-- ล็อกตำแหน่งหน้าต่าง: ตอนล็อกอยู่ ลากหน้าต่างแล้วมันจะไม่ขยับ / ปิดล็อกก็ลากได้ตามปกติ
local lockConns = {}
pcall(function()
    local g = getgenv and getgenv() or _G
    if g.DragonLockConns then
        for _, c in ipairs(g.DragonLockConns) do pcall(function() c:Disconnect() end) end
    end
    g.DragonLockConns = lockConns        -- รันซ้ำแล้วตัดตัวเก่าทิ้ง กันซ้อนกัน
end)

local UILock = { Locked = false, Pos = nil }
local held = {}                          -- นิ้ว/เมาส์ที่กดค้างอยู่ตอนนี้

local function isPointer(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch
end

table.insert(lockConns, UserInputService.InputBegan:Connect(function(i)
    if isPointer(i) then held[i] = true end
end))
table.insert(lockConns, UserInputService.InputEnded:Connect(function(i)
    if isPointer(i) then held[i] = nil end
end))

-- หาเฟรมหน้าต่างหลักของ WindUI (ถ้ารุ่นนี้ไม่มีให้ ล็อกไม่ได้)
local function getMainFrame()
    local ok, f = pcall(function() return Window.UIElements.Main end)
    if ok and typeof(f) == "Instance" and f:IsA("GuiObject") then return f end
    return nil
end

-- ตอนล็อก: ถ้ากำลังกดค้างแล้วหน้าต่างถูกลากให้เลื่อน -> ดึงกลับตำแหน่งที่ล็อกไว้ทันที
-- (เช็กเฉพาะตอนกดค้างอยู่ ปุ่มขยายเต็มจอ/ปุ่มอื่นของหน้าต่างเลยยังใช้ได้ปกติ)
table.insert(lockConns, RunService.RenderStepped:Connect(function()
    if not UILock.Locked or not UILock.Pos or next(held) == nil then return end
    local f = getMainFrame()
    if f and f.Position ~= UILock.Pos then f.Position = UILock.Pos end
end))

local function setLocked(v)
    if v then
        local f = getMainFrame()
        if not f then
            UILock.Locked, UILock.Pos = false, nil
            pcall(function()
                WindUI:Notify({
                    Title = "ล็อก UI", Content = "WindUI รุ่นนี้ล็อกตำแหน่งไม่ได้", Duration = 5,
                })
            end)
            return
        end
        UILock.Pos = f.Position
        UILock.Locked = true
    else
        UILock.Locked, UILock.Pos = false, nil
    end
end

SettingsTab:Toggle({
    Title = "ล็อก UI", Desc = "ล็อกตำแหน่งหน้าต่าง ไม่ให้ลากย้าย", Value = false,
    Callback = function(v) setLocked(v) end,
})

pcall(function()
    Window:SelectTab(1)
end)
