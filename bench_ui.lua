--[[
    Bench UI v3 — Roblox client script
    launcher -> mobile GUI (6 tabs)
    combat: camera / silent / hybrid aim
    render: ESP 2D+3D, target FX, sky styles, jump / walk / orbit effects
    cosmetic: 3D preview + energy china hat / wings / crown
    music: local mp3 library + draggable music hub
    gui: fonts, colors, border, image background, settings backup
    exec: paste into executor, run.
]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")

local execEnv = (getgenv and getgenv()) or _G

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait(0.1)
    LocalPlayer = Players.LocalPlayer
end

local FONTS = {
    { name = "Minecraft",   font = Enum.Font.Arcade },
    { name = "Gotham",      font = Enum.Font.Gotham },
    { name = "Gotham Bold", font = Enum.Font.GothamBold },
    { name = "Gotham Black",font = Enum.Font.GothamBlack },
    { name = "Cartoon",     font = Enum.Font.Cartoon },
    { name = "Sci-Fi",      font = Enum.Font.SciFi },
    { name = "Fantasy",     font = Enum.Font.Fantasy },
    { name = "Code",        font = Enum.Font.Code },
    { name = "Antique",     font = Enum.Font.Antique },
    { name = "Highway",     font = Enum.Font.Highway },
    { name = "Bodoni",      font = Enum.Font.Bodoni },
    { name = "Garamond",    font = Enum.Font.Garamond },
    { name = "Source Sans", font = Enum.Font.SourceSans },
}

local Config = {
    aim = {
        enabled = false,
        mode = 1,
        teamCheck = true,
        wallCheck = false,
        fov = 220,
        smooth = 6,
        part = 1,
        predict = 0,
        autoFire = false,
        hitboxScale = 100,
        predictionType = 1,
    },
    esp = {
        box2d = true,
        style = 3,
        box3d = false,
        name = true,
        health = true,
        distance = true,
        tracer = false,
        targetHighlight = true,
        reticle = true,
        rainbow = false,
        color = Color3.fromRGB(0, 170, 255),
        targetColor = Color3.fromRGB(255, 64, 64),
        targetSpin = 90,
    },
    sky = {
        enabled = false,
        type = 1,
        speed = 40,
        colorA = Color3.fromRGB(40, 255, 180),
        colorB = Color3.fromRGB(120, 90, 255),
        rainbow = false,
        light = 1,
    },
    jump = {
        enabled = true,
        color = Color3.fromRGB(0, 200, 255),
        rainbow = false,
        ring = true,
        ringTime = 3,
        ringSize = 5,
    },
    walk = {
        enabled = false,
        mode = 1,
        power = 1,
        width = 1,
        brightness = 1.5,
        rate = 1,
        length = 1,
        color = Color3.fromRGB(255, 120, 30),
        rainbow = false,
        customColor = false,
    },
    orbit = {
        enabled = false,
        kind = 1,
        count = 8,
        radius = 3.5,
        size = 1,
        persistent = false,
        color = Color3.fromRGB(255, 220, 80),
        rainbow = false,
        stormIntensity = 1,
        stormAngle = 0,
        windDirection = 0,
    },
    crosshair = {
        enabled = false,
        imageId = "",
        size = 46,
        rotation = 0,
        spin = 0,
        color = Color3.fromRGB(0, 255, 200),
        rainbow = true,
        transparency = 0,
    },
    cosmetic = {
        selected = 1,
        hold = 1,
        hat = {
            enabled = false,
            color = Color3.fromRGB(80, 200, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 0,
        },
        halo = {
            enabled = false,
            color = Color3.fromRGB(220, 220, 240),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 30,
        },
        wizard = {
            enabled = false,
            color = Color3.fromRGB(175, 95, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 0,
        },
        wings = {
            enabled = false,
            color = Color3.fromRGB(190, 90, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 45,
            flap = 1,
        },
        dragonwings = {
            enabled = false,
            color = Color3.fromRGB(255, 45, 70),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 60,
            flap = 1.35,
        },
        crown = {
            enabled = false,
            color = Color3.fromRGB(170, 120, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 20,
        },
        dragon = {
            enabled = false,
            color = Color3.fromRGB(180, 80, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 70,
            mode = 2,
            distance = 3.2,
            height = 0.8,
            fireTrail = false,
        },
        firedragon = {
            enabled = false,
            color = Color3.fromRGB(255, 95, 25),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 70,
            mode = 2,
            distance = 3.2,
            height = 0.8,
            fireTrail = true,
        },
        orb = {
            enabled = false,
            color = Color3.fromRGB(255, 0, 255),
            x = 0, y = -2.6, z = 0,
            scale = 1,
            spin = 40,
        },
        cape = {
            enabled = false,
            color = Color3.fromRGB(100, 150, 255),
            color2 = Color3.fromRGB(200, 230, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 0,
        },
        starCrown = {
            enabled = false,
            color = Color3.fromRGB(255, 220, 80),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 60,
        },
        energyOrb = {
            enabled = false,
            color = Color3.fromRGB(100, 150, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 90,
            count = 6,
        },
        constellationAura = {
            enabled = false,
            color = Color3.fromRGB(255, 255, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 12,
        },
        neonHalo = {
            enabled = false,
            color = Color3.fromRGB(0, 255, 200),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 90,
        },
        trident = {
            enabled = false,
            color = Color3.fromRGB(60, 180, 255),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 0,
        },
        thorhammer = {
            enabled = false,
            color = Color3.fromRGB(255, 200, 60),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 0,
        },
        scythe = {
            enabled = false,
            color = Color3.fromRGB(140, 255, 120),
            x = 0, y = 0, z = 0,
            scale = 1,
            spin = 0,
        },
    },
    yt = {
        hub = false,
        hubX = 0.62,
        hubY = 0.68,
        volume = 60,
        index = 1,
        tracks = {},
        autoPlay = false,
        loop = false,
        startTime = 0,
    },
    gui = {
        font = 1,
        accent = Color3.fromRGB(0, 170, 255),
        bg = Color3.fromRGB(18, 19, 23),
        border = Color3.fromRGB(44, 47, 55),
        borderWidth = 1,
        corner = 16,
        transparency = 0,
        imageId = "",
        imageTransparency = 0.85,
        scale = 1,
    },
    mist = {
        enabled = false,
        density = 0.1,
        color = Color3.fromRGB(100, 100, 150),
    },
    misc = {
        thirdPerson = false,
        noclip = false,
        fovOverrides = { default = 70 },
        godMode = false,
        infiniteAmmo = false,
        antiAimDetect = false,
        moonPhase = 0,
        timeScale = 1,
        rainbowSpeed = 1,
        showFPS = false,
    },
}

local AIM_MODES = { "Camera", "Silent", "Hybrid", "Swipe" }
local AIM_PARTS = { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso" }
local ESP_STYLES = { "Box", "Corners", "Box + Corners", "Gradient" }
local SKY_NAMES = { "Aurora", "Sunset", "Galaxy", "Storm", "Nebula", "Void" }
local WALK_MODES = { "Fire", "Rainbow", "Lightning", "Frost", "Void", "Custom" }
local ORBIT_KINDS = { "Sparkles", "Lanterns", "Fireflies", "Storm", "Wind", "Snow", "Sky Orbs" }

local Theme = {}
local function syncTheme()
    Theme.accent = Config.gui.accent
    Theme.bg = Config.gui.bg
    Theme.bg2 = Config.gui.bg:Lerp(Color3.new(1, 1, 1), 0.08)
    Theme.text = Color3.fromRGB(228, 231, 238)
    Theme.muted = Color3.fromRGB(132, 139, 152)
    Theme.stroke = Config.gui.border
end
syncTheme()

local EDGES = {
    {1,2},{1,3},{1,5},{2,4},{2,6},{3,4},{3,7},{4,8},{5,6},{5,7},{6,8},{7,8},
}

local connections = {}
local function track(conn)
    connections[#connections + 1] = conn
    return conn
end

local function new(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function corner(inst, radius, themed)
    local c = new("UICorner", {
        CornerRadius = UDim.new(0, radius or Config.gui.corner),
    }, inst)
    if themed then
        c:SetAttribute("themedCorner", true)
    end
    return c
end

local function stroke(inst, color, thickness, themed)
    local s = new("UIStroke", {
        Color = color or Theme.stroke,
        Thickness = thickness or Config.gui.borderWidth,
    }, inst)
    if themed then
        s:SetAttribute("themedStroke", true)
    end
    return s
end

local function parentGui()
    local ok, hui = pcall(function()
        return gethui and gethui() or nil
    end)
    if ok and hui then
        return hui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function viewport()
    local cam = workspace.CurrentCamera
    if cam then
        return cam.ViewportSize
    end
    return Vector2.new(1280, 720)
end

--// themed property registry
local themed = {}
local function tint(inst, prop, key)
    themed[#themed + 1] = { inst = inst, prop = prop, key = key }
    inst[prop] = Theme[key]
    return inst
end

--// wipe a previous run
if getgenv and getgenv().BenchUnload then
    pcall(getgenv().BenchUnload)
    getgenv().BenchUnload = nil
end
pcall(function()
    for _, name in ipairs({ "BenchUI", "BenchESP", "BenchMusic" }) do
        local old = LocalPlayer.PlayerGui:FindFirstChild(name)
        if old then
            old:Destroy()
        end
    end
    if type(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and hui and hui ~= LocalPlayer.PlayerGui then
            for _, name in ipairs({ "BenchUI", "BenchESP", "BenchMusic" }) do
                local old = hui:FindFirstChild(name)
                if old then
                    old:Destroy()
                end
            end
        end
    end
    local oldFx = workspace:FindFirstChild("BenchFX")
    if oldFx then
        oldFx:Destroy()
    end
    for _, sound in ipairs(SoundService:GetChildren()) do
        if sound:IsA("Sound") and sound.Name == "BenchMusicSound" then
            sound:Destroy()
        end
    end
end)

local vp = viewport()
local unload
local applyTheme

--// cross-block references
local musicGui = nil
local musicHub = nil
local hubSound = nil
local benchAlive = true
local cosmeticRefresh = function() end
local ytRefreshPlaylist = function() end
local ytUpdateHub = function() end
local applyHubPos = function() end
local updateCosmetics = function() end
local ui = {}

--// settings backup
local SETTINGS_PATH = "BenchUI_settings.json"

local function toData(v)
    local t = typeof(v)
    if t == "Color3" then
        return { __t = "Color3", r = v.R, g = v.G, b = v.B }
    elseif t == "table" then
        local out = {}
        for k, val in pairs(v) do
            local c = toData(val)
            if c ~= nil then
                out[k] = c
            end
        end
        return out
    elseif t == "number" or t == "string" or t == "boolean" then
        return v
    end
    return nil
end

local function fromData(v)
    if type(v) ~= "table" then
        return v
    end
    if v.__t == "Color3" then
        return Color3.new(tonumber(v.r) or 0, tonumber(v.g) or 0, tonumber(v.b) or 0)
    end
    local out = {}
    for k, val in pairs(v) do
        if k ~= "__t" then
            out[k] = fromData(val)
        end
    end
    return out
end

local function isArray(t)
    if type(t) ~= "table" then
        return false
    end
    local n = 0
    for k in pairs(t) do
        if type(k) ~= "number" then
            return false
        end
        n = n + 1
    end
    return n == #t
end

local function mergeSettings(dst, src)
    for k, v in pairs(src) do
        if k ~= "savedAt" then
            if type(v) == "table" and type(dst[k]) == "table" then
                if isArray(v) then
                    local arr = {}
                    for i, item in ipairs(v) do
                        arr[i] = item
                    end
                    dst[k] = arr
                else
                    mergeSettings(dst[k], v)
                end
            else
                dst[k] = v
            end
        end
    end
end

local function copyToClipboard(text)
    local fn = execEnv.setclipboard or execEnv.toclipboard
    if type(fn) ~= "function" and type(setclipboard) == "function" then
        fn = setclipboard
    end
    if type(fn) ~= "function" and syn and type(syn.setclipboard) == "function" then
        fn = syn.setclipboard
    end
    if type(fn) == "function" then
        pcall(fn, text)
        return true
    end
    return false
end

local function saveSettings()
    local ok, encoded = pcall(function()
        local data = toData(Config)
        data.savedAt = os.time()
        return HttpService:JSONEncode(data)
    end)
    if not ok then
        return nil
    end
    if getgenv then
        pcall(function()
            getgenv().BenchUISettings = encoded
        end)
    end
    local wf = execEnv.writefile
    if type(wf) ~= "function" and type(writefile) == "function" then
        wf = writefile
    end
    if type(wf) == "function" then
        pcall(wf, SETTINGS_PATH, encoded)
    end
    return encoded
end
local function applySettingsData(data)
    if type(data) ~= "table" then
        return false
    end
    local decoded = fromData(data)
    for _, key in ipairs({
        "gui", "aim", "esp", "sky", "jump", "walk", "orbit", "crosshair",
        "cosmetic", "yt",
    }) do
        if decoded[key] ~= nil and type(decoded[key]) ~= "table" then
            return false
        end
    end
    if decoded.yt and decoded.yt.tracks ~= nil
        and type(decoded.yt.tracks) ~= "table" then
        return false
    end
    if decoded.cosmetic then
        for _, key in ipairs({
            "hat", "halo", "wizard", "wings", "dragonwings", "crown", "dragon",
            "firedragon", "orb", "cape", "starCrown", "energyOrb",
        "constellationAura", "neonHalo", "trident", "thorhammer", "scythe",
        }) do
            if decoded.cosmetic[key] ~= nil
                and type(decoded.cosmetic[key]) ~= "table" then
                return false
            end
        end
    end
    mergeSettings(Config, decoded)
    if type(decoded.yt) == "table" and type(decoded.yt.tracks) == "table" then
        local arr = {}
        for _, item in ipairs(decoded.yt.tracks) do
            if type(item) == "table" then
                arr[#arr + 1] = item
            end
        end
        Config.yt.tracks = arr
    end

    Config.gui.font = math.clamp(tonumber(Config.gui.font) or 1, 1, #FONTS)
    Config.gui.borderWidth = math.clamp(tonumber(Config.gui.borderWidth) or 1, 0, 6)
    Config.gui.corner = math.clamp(tonumber(Config.gui.corner) or 16, 0, 30)
    Config.gui.transparency = math.clamp(tonumber(Config.gui.transparency) or 0, 0, 1)
    Config.gui.imageTransparency = math.clamp(
        tonumber(Config.gui.imageTransparency) or 0.85,
        0,
        1
    )
    Config.gui.imageId = tostring(Config.gui.imageId or "")
    Config.gui.scale = math.clamp(tonumber(Config.gui.scale) or 1, 0.55, 1.1)

    local function keepColor(value, fallback)
        if typeof(value) == "Color3" then
            return value
        end
        return fallback
    end
    Config.gui.accent = keepColor(Config.gui.accent, Color3.fromRGB(0, 170, 255))
    Config.gui.bg = keepColor(Config.gui.bg, Color3.fromRGB(18, 19, 23))
    Config.gui.border = keepColor(Config.gui.border, Color3.fromRGB(44, 47, 55))
    Config.esp.color = keepColor(Config.esp.color, Color3.fromRGB(0, 170, 255))
    Config.esp.targetColor = keepColor(Config.esp.targetColor, Color3.fromRGB(255, 64, 64))
    Config.sky.colorA = keepColor(Config.sky.colorA, Color3.fromRGB(80, 255, 190))
    Config.sky.colorB = keepColor(Config.sky.colorB, Color3.fromRGB(130, 90, 255))
    Config.jump.color = keepColor(Config.jump.color, Color3.fromRGB(255, 220, 80))
    Config.walk.color = keepColor(Config.walk.color, Color3.fromRGB(255, 120, 60))
    Config.orbit.color = keepColor(Config.orbit.color, Color3.fromRGB(255, 220, 80))
    Config.crosshair.color = keepColor(Config.crosshair.color, Color3.fromRGB(0, 255, 200))

    Config.cosmetic.selected = math.floor(math.clamp(tonumber(Config.cosmetic.selected) or 1, 1, 17))
    Config.aim.mode = math.floor(math.clamp(tonumber(Config.aim.mode) or 1, 1, #AIM_MODES))
    Config.aim.part = math.floor(math.clamp(tonumber(Config.aim.part) or 1, 1, #AIM_PARTS))
    Config.aim.fov = math.clamp(tonumber(Config.aim.fov) or 220, 80, 600)
    Config.aim.smooth = math.clamp(tonumber(Config.aim.smooth) or 6, 1, 20)
    Config.aim.predict = math.clamp(tonumber(Config.aim.predict) or 0, 0, 30)
    Config.aim.hitboxScale = math.clamp(tonumber(Config.aim.hitboxScale) or 1, 1, 3)
    Config.aim.predictionType = math.clamp(tonumber(Config.aim.predictionType) or 1, 1, 3)
    Config.esp.style = math.floor(math.clamp(tonumber(Config.esp.style) or 1, 1, #ESP_STYLES))
    Config.esp.targetSpin = math.clamp(tonumber(Config.esp.targetSpin) or 90, 0, 720)
    Config.sky.type = math.floor(math.clamp(tonumber(Config.sky.type) or 1, 1, #SKY_NAMES))
    Config.sky.speed = math.clamp(tonumber(Config.sky.speed) or 40, 0, 100)
    Config.sky.light = math.clamp(tonumber(Config.sky.light) or 1, 0.5, 2)
    Config.walk.mode = math.floor(math.clamp(tonumber(Config.walk.mode) or 1, 1, #WALK_MODES))
    Config.walk.power = math.clamp(tonumber(Config.walk.power) or 1, 1, 3)
    Config.walk.width = math.clamp(tonumber(Config.walk.width) or 1, 0.4, 3)
    Config.walk.brightness = math.clamp(tonumber(Config.walk.brightness) or 1.5, 0.4, 3)
    Config.walk.rate = math.clamp(tonumber(Config.walk.rate) or 1, 0.2, 3)
    Config.walk.length = math.clamp(tonumber(Config.walk.length) or 1, 0.4, 3)
    Config.mist.enabled = Config.mist.enabled == true
    Config.mist.density = math.clamp(tonumber(Config.mist.density) or 0.1, 0, 1)
    Config.mist.color = keepColor(Config.mist.color, Color3.fromRGB(100, 100, 150))
    Config.orbit.kind = math.floor(math.clamp(tonumber(Config.orbit.kind) or 1, 1, #ORBIT_KINDS))
    Config.orbit.stormIntensity = math.clamp(tonumber(Config.orbit.stormIntensity) or 1, 1, 5)
    Config.orbit.stormAngle = math.clamp(tonumber(Config.orbit.stormAngle) or 0, 0, 360)
    Config.orbit.windDirection = math.clamp(tonumber(Config.orbit.windDirection) or 0, 0, 360)
    Config.orbit.count = math.clamp(tonumber(Config.orbit.count) or 8, 1, 10)
    Config.orbit.radius = math.clamp(tonumber(Config.orbit.radius) or 3.5, 2, 80)
    Config.orbit.size = math.clamp(tonumber(Config.orbit.size) or 1, 1, 3)
    Config.orbit.persistent = Config.orbit.persistent == true
    Config.jump.ringTime = math.clamp(tonumber(Config.jump.ringTime) or 3, 0.5, 10)
    Config.jump.ringSize = math.clamp(tonumber(Config.jump.ringSize) or 5, 2, 16)
    Config.cosmetic.hold = math.floor(math.clamp(tonumber(Config.cosmetic.hold) or 1, 1, 3))
    Config.crosshair.enabled = Config.crosshair.enabled == true
    Config.crosshair.imageId = tostring(Config.crosshair.imageId or "")
    Config.crosshair.size = math.clamp(tonumber(Config.crosshair.size) or 46, 8, 300)
    Config.crosshair.rotation = math.clamp(tonumber(Config.crosshair.rotation) or 0, -360, 360)
    Config.crosshair.spin = math.clamp(tonumber(Config.crosshair.spin) or 0, 0, 720)
    Config.crosshair.rainbow = Config.crosshair.rainbow == true
    Config.crosshair.transparency = math.clamp(tonumber(Config.crosshair.transparency) or 0, 0, 1)
    Config.yt.volume = math.clamp(tonumber(Config.yt.volume) or 60, 0, 200)
    Config.yt.hubX = math.clamp(tonumber(Config.yt.hubX) or 0.62, 0, 1)
    Config.yt.hubY = math.clamp(tonumber(Config.yt.hubY) or 0.68, 0, 1)
    Config.misc.showFPS = Config.misc.showFPS == true
    Config.misc.antiAimDetect = Config.misc.antiAimDetect == true
    Config.misc.fogEnabled = Config.misc.fogEnabled == true
    Config.misc.godMode = Config.misc.godMode == true
    Config.misc.infiniteAmmo = Config.misc.infiniteAmmo == true
    Config.misc.moonPhase = math.clamp(tonumber(Config.misc.moonPhase) or 0, 0, 7)
    Config.misc.timeScale = math.clamp(tonumber(Config.misc.timeScale) or 1, 0.1, 4)
    Config.misc.rainbowSpeed = math.clamp(tonumber(Config.misc.rainbowSpeed) or 1, 0.1, 4)
    Config.aspectRatio = math.clamp(tonumber(Config.aspectRatio) or 1.77, 1, 3)

    for _, key in ipairs({
        "hat", "halo", "wizard", "wings", "dragonwings", "crown", "dragon",
        "firedragon", "orb", "cape", "starCrown", "energyOrb",
        "constellationAura", "neonHalo", "trident", "thorhammer", "scythe",
    }) do
        local c = Config.cosmetic[key]
        if type(c) == "table" then
            c.x = math.clamp(tonumber(c.x) or 0, -8, 8)
            c.y = math.clamp(tonumber(c.y) or 0, -8, 8)
            c.z = math.clamp(tonumber(c.z) or 0, -8, 8)
            c.scale = math.clamp(tonumber(c.scale) or 1, 0.5, 8)
            c.spin = math.clamp(tonumber(c.spin) or 0, 0, 360)
            c.flap = math.clamp(tonumber(c.flap) or 1, 0, 3)
            c.mode = math.floor(math.clamp(tonumber(c.mode) or 2, 1, 2))
            c.distance = math.clamp(tonumber(c.distance) or 3.2, 1.2, 10)
            c.height = math.clamp(tonumber(c.height) or 0.8, -1, 6)
            c.fireTrail = c.fireTrail ~= false
            c.enabled = c.enabled == true
            if typeof(c.color) ~= "Color3" then
                c.color = Color3.fromRGB(120, 180, 255)
            end
            if c.color2 ~= nil and typeof(c.color2) ~= "Color3" then
                c.color2 = Color3.fromRGB(200, 230, 255)
            end
        end
    end

    if type(Config.yt.tracks) ~= "table" then
        Config.yt.tracks = {}
    end
    Config.yt.hub = Config.yt.hub == true
    local cleanTracks = {}
    for _, item in ipairs(Config.yt.tracks) do
        if type(item) == "table" then
            cleanTracks[#cleanTracks + 1] = {
                id = tostring(item.id or ""),
                path = tostring(item.path or ""),
                kind = tostring(item.kind or ""),
                title = tostring(item.title or "Untitled"),
                artist = tostring(item.artist or ""),
                lyrics = tostring(item.lyrics or ""),
            }
        end
    end
    Config.yt.tracks = cleanTracks
    if #Config.yt.tracks == 0 then
        Config.yt.index = 1
    else
        Config.yt.index = math.floor(math.clamp(Config.yt.index, 1, #Config.yt.tracks))
    end

    if applyTheme then
        pcall(applyTheme)
    end
    if cosmeticRefresh then
        pcall(cosmeticRefresh)
    end
    if ui.renderCosControls then
        pcall(ui.renderCosControls)
    end
    if ytRefreshPlaylist then
        pcall(ytRefreshPlaylist)
    end
    if musicHub then
        musicHub.Visible = Config.yt.hub
        if Config.yt.hub and applyHubPos then
            pcall(applyHubPos)
        end
    end
    if hubSound then
        hubSound.Volume = Config.yt.volume / 100
        local song = Config.yt.tracks[Config.yt.index]
        local id = ""
        if song then
            if ui.trackAsset then
                id = ui.trackAsset(song)
            elseif ui.audioId then
                id = ui.audioId(song.id)
            end
        end
        if hubSound.SoundId ~= id then
            pcall(function()
                hubSound:Stop()
            end)
            hubSound.SoundId = id
            hubSound.TimePosition = 0
        end
    end
    if ytUpdateHub then
        pcall(ytUpdateHub)
    end
    saveSettings()
    return true
end


local function loadSettings()
    local rawList = {}
    local rf = execEnv.readfile
    if type(rf) ~= "function" and type(readfile) == "function" then
        rf = readfile
    end
    local isf = execEnv.isfile
    if type(isf) ~= "function" and type(isfile) == "function" then
        isf = isfile
    end
    if type(rf) == "function" then
        local exists = true
        if type(isf) == "function" then
            local ok, res = pcall(isf, SETTINGS_PATH)
            exists = ok and res
        end
        if exists then
            local ok, raw = pcall(rf, SETTINGS_PATH)
            if ok and type(raw) == "string" then
                rawList[#rawList + 1] = raw
            end
        end
    end
    if getgenv then
        local ok, raw = pcall(function()
            return getgenv().BenchUISettings
        end)
        if ok and type(raw) == "string" then
            rawList[#rawList + 1] = raw
        end
    end

    local best, bestTime = nil, -1
    for _, raw in ipairs(rawList) do
        local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok and type(data) == "table" then
            local stamp = tonumber(data.savedAt) or 0
            if stamp >= bestTime then
                best, bestTime = data, stamp
            end
        end
    end
    if best then
        pcall(applySettingsData, best)
    end
end

loadSettings()
syncTheme()

--// gui roots
local gui = new("ScreenGui", {
    Name = "BenchUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 60,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui())

local espGui = new("ScreenGui", {
    Name = "BenchESP",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 50,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui())

--// custom crosshair (center screen)
do
local function initCrosshair()
local crossGui = new("ScreenGui", {
    Name = "BenchCrosshair",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 90,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui())

local crossRoot = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(46, 46),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 5,
}, crossGui)

local crossImage = new("ImageLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Image = "",
    ImageColor3 = Config.crosshair.color,
    ImageTransparency = Config.crosshair.transparency,
    ScaleType = Enum.ScaleType.Fit,
    Visible = false,
    ZIndex = 6,
}, crossRoot)

local crossFallback = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 6,
}, crossRoot)

local crossArms = {}
local function crossArm(px, py, sx, sy)
    local arm = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(px, py),
        Size = UDim2.fromScale(sx, sy),
        BackgroundColor3 = Config.crosshair.color,
        BackgroundTransparency = Config.crosshair.transparency,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, crossFallback)
    crossArms[#crossArms + 1] = arm
    return arm
end
crossArm(0.5, 0.26, 0.035, 0.24)
crossArm(0.5, 0.74, 0.035, 0.24)
crossArm(0.26, 0.5, 0.24, 0.035)
crossArm(0.74, 0.5, 0.24, 0.035)
local crossDot = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.075, 0.075),
    BackgroundColor3 = Config.crosshair.color,
    BackgroundTransparency = Config.crosshair.transparency,
    BorderSizePixel = 0,
    ZIndex = 7,
}, crossFallback)
corner(crossDot, 4)

local function normalizeCrosshairId(value)
    local raw = string.gsub(tostring(value or ""), "%s", "")
    if raw == "" then
        return ""
    end
    raw = string.gsub(raw, "rbxassetid://", "")
    raw = string.gsub(raw, "rbxassetid:", "")
    if string.match(raw, "^%d+$") then
        return "rbxassetid://" .. raw
    end
    if string.match(raw, "^rbxasset://") or string.match(raw, "^https?://") then
        return raw
    end
    return "rbxassetid://" .. raw
end

local function updateCrosshair()
    local cfg = Config.crosshair
    crossRoot.Visible = cfg.enabled == true
    if not cfg.enabled then
        return
    end
    local size = math.clamp(tonumber(cfg.size) or 46, 8, 300)
    crossRoot.Size = UDim2.fromOffset(size, size)
    crossRoot.Rotation = (tonumber(cfg.rotation) or 0)
        + (tick() * (tonumber(cfg.spin) or 0)) % 360
    local col = cfg.color
    if cfg.rainbow then
        col = Color3.fromHSV(
            (tick() * 0.22 * (Config.misc.rainbowSpeed or 1)) % 1,
            0.88,
            1
        )
    end
    local id = normalizeCrosshairId(cfg.imageId)
    crossImage.Image = id
    crossImage.Visible = id ~= ""
    crossFallback.Visible = id == ""
    crossImage.ImageColor3 = col
    crossImage.ImageTransparency = math.clamp(cfg.transparency or 0, 0, 1)
    for _, arm in ipairs(crossArms) do
        arm.BackgroundColor3 = col
        arm.BackgroundTransparency = math.clamp(cfg.transparency or 0, 0, 1)
    end
    crossDot.BackgroundColor3 = col
    crossDot.BackgroundTransparency = math.clamp(cfg.transparency or 0, 0, 1)
end
    ui.updateCrosshair = updateCrosshair
    ui.crossGui = crossGui
end
initCrosshair()
end

--// launcher icon
local icon = new("TextButton", {
    Name = "Launcher",
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.fromOffset(math.max(8, math.floor(vp.X - 68)), math.floor(vp.Y * 0.18)),
    BackgroundColor3 = Theme.bg2,
    AutoButtonColor = false,
    Text = "",
    BorderSizePixel = 0,
    ZIndex = 30,
}, gui)
corner(icon, 18)
stroke(icon, Theme.accent, 1.5)
tint(icon, "BackgroundColor3", "bg2")
new("UIGradient", {
    Color = ColorSequence.new(Theme.accent, Theme.accent:Lerp(Color3.new(1, 1, 1), 0.35)),
    Rotation = 135,
}, icon)

local glyph = new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = FONTS[Config.gui.font].font,
    TextSize = 24,
    TextColor3 = Color3.new(1, 1, 1),
    Text = "K",
    ZIndex = 31,
}, icon)
new("UIStroke", { Color = Theme.bg, Thickness = 2, Transparency = 0.4 }, glyph)

--// panel
local panelW = math.clamp(math.floor(vp.X * 0.96), 292, 480)
local panelH = math.clamp(math.floor(vp.Y * 0.88), 320, 640)

local panel = new("Frame", {
    Name = "Panel",
    Size = UDim2.fromOffset(panelW, panelH),
    Position = UDim2.fromOffset(
        math.floor((vp.X - panelW) / 2),
        math.floor((vp.Y - panelH) / 2)
    ),
    BackgroundColor3 = Theme.bg,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 20,
    ClipsDescendants = true,
}, gui)
corner(panel, Config.gui.corner, true)
stroke(panel, Theme.stroke, Config.gui.borderWidth, true)
local panelScale = new("UIScale", { Scale = Config.gui.scale or 1 }, panel)

local panelImage = new("ImageLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Image = "",
    ImageTransparency = 1,
    ScaleType = Enum.ScaleType.Crop,
    ZIndex = 21,
}, panel)
corner(panelImage, Config.gui.corner, true)

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.bg2,
    BorderSizePixel = 0,
    ZIndex = 22,
}, panel)
new("UIGradient", {
    Color = ColorSequence.new(Theme.accent, Theme.bg2),
    Rotation = 20,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.25),
        NumberSequenceKeypoint.new(1, 1),
    }),
}, header)

local title = new("TextLabel", {
    Position = UDim2.fromOffset(18, 10),
    Size = UDim2.new(1, -90, 0, 20),
    BackgroundTransparency = 1,
    Font = FONTS[Config.gui.font].font,
    TextSize = 17,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "BENCH",
    ZIndex = 23,
}, header)
tint(title, "TextColor3", "text")

local subtitle = new("TextLabel", {
    Position = UDim2.fromOffset(18, 31),
    Size = UDim2.new(1, -90, 0, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "aim · esp · sky · cosmetic · music",
    ZIndex = 23,
}, header)
tint(subtitle, "TextColor3", "muted")

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -44, 0, 12),
    BackgroundColor3 = Theme.bg2,
    AutoButtonColor = false,
    Text = "×",
    TextColor3 = Theme.muted,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
    ZIndex = 24,
}, header)
corner(closeBtn, 11)
tint(closeBtn, "TextColor3", "muted")

-- nut phong to / thu nho panel (van vua mobile)
do
    local expandBtn = new("TextButton", {
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.new(1, -82, 0, 12),
        BackgroundColor3 = Theme.bg2,
        AutoButtonColor = false,
        Text = "MAX",
        TextColor3 = Theme.muted,
        TextSize = 8,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        ZIndex = 24,
    }, header)
    corner(expandBtn, 11)
    local expandedUI = false
    local basePanelSize = panel.Size
    local basePanelPos = panel.Position
    track(expandBtn.Activated:Connect(function()
        expandedUI = not expandedUI
        if expandedUI then
            panel.Size = UDim2.fromOffset(
                math.floor(vp.X * 0.99),
                math.floor(vp.Y * 0.97)
            )
            panel.Position = UDim2.fromOffset(
                math.floor(vp.X * 0.005),
                math.floor(vp.Y * 0.015)
            )
            expandBtn.Text = "MIN"
        else
            panel.Size = basePanelSize
            panel.Position = basePanelPos
            expandBtn.Text = "MAX"
        end
    end))
end

local tabsRow = new("Frame", {
    Position = UDim2.fromOffset(10, 64),
    Size = UDim2.new(1, -20, 0, 34),
    BackgroundColor3 = Theme.bg2,
    BorderSizePixel = 0,
    ZIndex = 22,
}, panel)
corner(tabsRow, 11)
tint(tabsRow, "BackgroundColor3", "bg2")
new("UIPadding", {
    PaddingLeft = UDim.new(0, 3),
    PaddingRight = UDim.new(0, 3),
    PaddingTop = UDim.new(0, 3),
    PaddingBottom = UDim.new(0, 3),
}, tabsRow)

local content = new("Frame", {
    Position = UDim2.fromOffset(10, 104),
    Size = UDim2.new(1, -20, 1, -114),
    BackgroundTransparency = 1,
    ZIndex = 22,
}, panel)

--// layout helpers
local orderCounters = setmetatable({}, { __mode = "k" })

local function addOrder(parent, child)
    local n = (orderCounters[parent] or 0) + 1
    orderCounters[parent] = n
    child.LayoutOrder = n
    return child
end

local function section(parent, text)
    return addOrder(parent, new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Theme.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.upper(text),
    }, parent))
end

local function note(parent, text, height)
    local label = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, height or 44),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = Enum.Font.SourceSans,
        TextSize = 11,
        TextColor3 = Theme.muted,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Text = text,
    }, parent)
    label:SetAttribute("noFontTheme", true)
    return addOrder(parent, label)
end

local function toggleRow(parent, label, default, onChange)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)

    new("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, row)

    local trackBtn = new("TextButton", {
        Size = UDim2.new(0, 40, 0, 22),
        Position = UDim2.new(1, -40, 0.5, -11),
        BackgroundColor3 = Theme.bg2,
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
    }, row)
    corner(trackBtn, 11)
    tint(trackBtn, "BackgroundColor3", "bg2")

    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(160, 166, 178),
        BorderSizePixel = 0,
    }, trackBtn)
    corner(knob, 8)

    local state = default

    local function render(animate)
        local goal = state
            and UDim2.new(1, -19, 0.5, -8)
            or UDim2.new(0, 3, 0.5, -8)
        trackBtn.BackgroundColor3 = state and Theme.accent or Theme.bg2
        knob.BackgroundColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(160, 166, 178)
        if animate then
            TweenService:Create(knob, TweenInfo.new(0.12), { Position = goal }):Play()
        else
            knob.Position = goal
        end
    end
    render(false)

    track(trackBtn.Activated:Connect(function()
        state = not state
        render(true)
        if onChange then
            onChange(state)
        end
    end))

    return addOrder(parent, row)
end

local function sliderRow(parent, label, min, max, default, suffix, onChange)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)

    new("TextLabel", {
        Size = UDim2.new(1, -70, 0, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, row)

    local valueLabel = new("TextLabel", {
        Position = UDim2.new(1, -70, 0, 0),
        Size = UDim2.new(0, 70, 0, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.accent,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    tint(valueLabel, "TextColor3", "accent")

    local bar = new("Frame", {
        Position = UDim2.new(0, 0, 0, 28),
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = Theme.bg2,
        BorderSizePixel = 0,
    }, row)
    corner(bar, 5)
    tint(bar, "BackgroundColor3", "bg2")

    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 5)
    tint(fill, "BackgroundColor3", "accent")

    local hit = new("TextButton", {
        Position = UDim2.new(0, 0, 0, 16),
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        Text = "",
        BorderSizePixel = 0,
    }, row)

    local value = default

    local function render()
        local a = (value - min) / math.max(max - min, 0.0001)
        fill.Size = UDim2.new(math.clamp(a, 0, 1), 0, 1, 0)
        valueLabel.Text = string.format("%d%s", math.floor(value + 0.5), suffix or "")
    end

    local dragging = false
    local function apply(input)
        local ax = bar.AbsolutePosition.X
        local aw = math.max(bar.AbsoluteSize.X, 1)
        local a = math.clamp((input.Position.X - ax) / aw, 0, 1)
        value = math.floor(min + (max - min) * a + 0.5)
        render()
        if onChange then
            onChange(value)
        end
    end

    track(hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            apply(input)
        end
    end))
    track(UIS.InputChanged:Connect(function(input)
        if dragging
            and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            apply(input)
        end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    render()
    return addOrder(parent, row)
end

local function cycleRow(parent, label, options, defaultIndex, onChange)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)

    new("TextLabel", {
        Size = UDim2.new(1, -140, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, row)

    local btn = new("TextButton", {
        Size = UDim2.new(0, 130, 0, 28),
        Position = UDim2.new(1, -130, 0.5, -14),
        BackgroundColor3 = Theme.bg2,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.text,
        BorderSizePixel = 0,
        Text = options[defaultIndex] or options[1],
    }, row)
    corner(btn, 8)
    tint(btn, "BackgroundColor3", "bg2")

    local index = defaultIndex
    track(btn.Activated:Connect(function()
        index = index % #options + 1
        btn.Text = options[index]
        if onChange then
            onChange(index)
        end
    end))

    return addOrder(parent, row)
end

local function buttonRow(parent, label, color, onClick)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = color or Theme.bg2,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.text,
        BorderSizePixel = 0,
        Text = label,
    }, parent)
    corner(btn, 10)
    track(btn.Activated:Connect(function()
        if onClick then
            onClick()
        end
    end))
    return addOrder(parent, btn)
end

local function textInputRow(parent, label, placeholder, default, onCommit)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)

    new("TextLabel", {
        Size = UDim2.new(1, -150, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, row)

    local box = new("TextBox", {
        Size = UDim2.new(0, 140, 0, 28),
        Position = UDim2.new(1, -140, 0.5, -14),
        BackgroundColor3 = Theme.bg2,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Theme.text,
        PlaceholderText = placeholder or "",
        PlaceholderColor3 = Theme.muted,
        Text = default or "",
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
    }, row)
    corner(box, 8)
    tint(box, "BackgroundColor3", "bg2")

    track(box.FocusLost:Connect(function()
        if onCommit then
            onCommit(box.Text)
        end
    end))

    return addOrder(parent, row)
end

--// color popup
local colorSwatches = {}
local colorState = {
    target = nil,
    field = nil,
    h = 0,
    s = 1,
    v = 1,
    onChange = nil,
    swatch = nil,
}

local popup = new("Frame", {
    Size = UDim2.fromOffset(272, 356),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Theme.bg,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 120,
}, gui)
corner(popup, 14)
stroke(popup, Theme.stroke, 1)
tint(popup, "BackgroundColor3", "bg")

local popTitle = new("TextLabel", {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.new(1, -28, 0, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 12,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "COLOR",
    ZIndex = 121,
}, popup)

local preview = new("Frame", {
    Position = UDim2.fromOffset(14, 36),
    Size = UDim2.fromOffset(84, 30),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    ZIndex = 121,
}, popup)
corner(preview, 8)
stroke(preview, Theme.stroke, 1)

local hexLabel = new("TextLabel", {
    Position = UDim2.fromOffset(106, 36),
    Size = UDim2.new(1, -120, 0, 30),
    BackgroundTransparency = 1,
    Font = Enum.Font.Code,
    TextSize = 12,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "#FFFFFF",
    ZIndex = 121,
}, popup)

local function makeBar(y, labelText)
    new("TextLabel", {
        Position = UDim2.fromOffset(14, y),
        Size = UDim2.new(1, -28, 0, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = labelText,
        ZIndex = 121,
    }, popup)

    local bar = new("Frame", {
        Position = UDim2.fromOffset(14, y + 16),
        Size = UDim2.new(1, -28, 0, 16),
        BackgroundColor3 = Theme.bg2,
        BorderSizePixel = 0,
        ZIndex = 121,
    }, popup)
    corner(bar, 8)

    local grad = new("UIGradient", { Rotation = 0 }, bar)
    local handle = new("Frame", {
        Position = UDim2.new(0, -2, 0.5, -12),
        Size = UDim2.fromOffset(4, 24),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 122,
    }, bar)
    corner(handle, 2)

    return bar, handle, grad
end

local hueBar, hueHandle, hueGrad = makeBar(76, "HUE")
local satBar, satHandle, satGrad = makeBar(116, "SATURATION")
local valBar, valHandle, valGrad = makeBar(156, "BRIGHTNESS")

hueGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 1, 1)),
    ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
    ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
    ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 1, 1)),
    ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
    ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
    ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1.00, 1, 1)),
})

local function refreshPicker()
    local col = Color3.fromHSV(colorState.h, colorState.s, colorState.v)
    preview.BackgroundColor3 = col
    hexLabel.Text = string.format(
        "#%02X%02X%02X",
        math.floor(col.R * 255 + 0.5),
        math.floor(col.G * 255 + 0.5),
        math.floor(col.B * 255 + 0.5)
    )
    hueHandle.Position = UDim2.new(colorState.h, -2, 0.5, -12)
    satHandle.Position = UDim2.new(colorState.s, -2, 0.5, -12)
    valHandle.Position = UDim2.new(colorState.v, -2, 0.5, -12)
    satGrad.Color = ColorSequence.new(
        Color3.fromHSV(colorState.h, 0, colorState.v),
        Color3.fromHSV(colorState.h, 1, colorState.v)
    )
    valGrad.Color = ColorSequence.new(
        Color3.new(0, 0, 0),
        Color3.fromHSV(colorState.h, colorState.s, 1)
    )
end

local function commitPicker()
    if not colorState.target then
        return
    end
    local col = Color3.fromHSV(colorState.h, colorState.s, colorState.v)
    colorState.target[colorState.field] = col
    if colorState.swatch then
        colorState.swatch.BackgroundColor3 = col
    end
    if colorState.onChange then
        colorState.onChange(col)
    end
    refreshPicker()
end

local function attachBar(bar, onAlpha)
    local dragging = false
    local function apply(input)
        local a = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1),
            0,
            1
        )
        onAlpha(a)
    end
    track(bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            apply(input)
        end
    end))
    track(UIS.InputChanged:Connect(function(input)
        if dragging
            and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            apply(input)
        end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

attachBar(hueBar, function(a)
    colorState.h = a
    commitPicker()
end)
attachBar(satBar, function(a)
    colorState.s = a
    commitPicker()
end)
attachBar(valBar, function(a)
    colorState.v = a
    commitPicker()
end)

new("TextLabel", {
    Position = UDim2.fromOffset(14, 192),
    Size = UDim2.new(1, -28, 0, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "PRESETS",
    ZIndex = 121,
}, popup)

local PRESET_COLORS = {
    Color3.fromRGB(255, 64, 64), Color3.fromRGB(255, 140, 40), Color3.fromRGB(255, 220, 60),
    Color3.fromRGB(120, 255, 90), Color3.fromRGB(40, 255, 170), Color3.fromRGB(0, 220, 255),
    Color3.fromRGB(0, 140, 255), Color3.fromRGB(90, 110, 255), Color3.fromRGB(170, 90, 255),
    Color3.fromRGB(255, 90, 210), Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 205, 215),
    Color3.fromRGB(140, 145, 155), Color3.fromRGB(90, 95, 105), Color3.fromRGB(50, 52, 60),
    Color3.fromRGB(20, 20, 24), Color3.fromRGB(0, 255, 200), Color3.fromRGB(180, 255, 0),
    Color3.fromRGB(255, 200, 0), Color3.fromRGB(255, 90, 0), Color3.fromRGB(200, 0, 60),
    Color3.fromRGB(120, 0, 200), Color3.fromRGB(0, 80, 200), Color3.fromRGB(0, 200, 120),
}

for i, col in ipairs(PRESET_COLORS) do
    local idx = i - 1
    local cx = idx % 6
    local cy = math.floor(idx / 6)
    local btn = new("TextButton", {
        Position = UDim2.fromOffset(14 + cx * 40, 212 + cy * 24),
        Size = UDim2.fromOffset(36, 20),
        BackgroundColor3 = col,
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
        ZIndex = 121,
    }, popup)
    corner(btn, 5)
    track(btn.Activated:Connect(function()
        local h, s, v = Color3.toHSV(col)
        colorState.h, colorState.s, colorState.v = h, s, v
        commitPicker()
    end))
end

local popDone = new("TextButton", {
    Position = UDim2.fromOffset(14, 312),
    Size = UDim2.new(1, -28, 0, 32),
    BackgroundColor3 = Theme.accent,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Color3.new(1, 1, 1),
    Text = "DONE",
    BorderSizePixel = 0,
    ZIndex = 121,
}, popup)
corner(popDone, 9)
tint(popDone, "BackgroundColor3", "accent")

track(popDone.Activated:Connect(function()
    popup.Visible = false
end))

local function openColorPicker(target, field, swatch, onChange)
    local h, s, v = Color3.toHSV(target[field])
    colorState.target = target
    colorState.field = field
    colorState.swatch = swatch
    colorState.onChange = onChange
    colorState.h, colorState.s, colorState.v = h, s, v
    refreshPicker()
    popup.Visible = true
end

local function colorPicker(parent, label, target, field, onChange)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)

    new("TextLabel", {
        Size = UDim2.new(1, -72, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, row)

    local swatch = new("TextButton", {
        Size = UDim2.new(0, 56, 0, 24),
        Position = UDim2.new(1, -56, 0.5, -12),
        BackgroundColor3 = target[field],
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
    }, row)
    corner(swatch, 7)
    stroke(swatch, Theme.stroke, 1)

    colorSwatches[#colorSwatches + 1] = {
        swatch = swatch,
        target = target,
        field = field,
    }

    track(swatch.Activated:Connect(function()
        openColorPicker(target, field, swatch, onChange)
    end))

    return addOrder(parent, row)
end

--// collapsible group
local function collapsible(parent, title, open)
    local wrap = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    new("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, wrap)

    local head = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Theme.bg2,
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
    }, wrap)
    corner(head, 9)
    tint(head, "BackgroundColor3", "bg2")

    new("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Theme.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.upper(title),
    }, head)

    local arrow = new("TextLabel", {
        Position = UDim2.new(1, -32, 0, 0),
        Size = UDim2.fromOffset(24, 32),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = Theme.muted,
        Text = open and "▾" or "▸",
    }, head)

    local body = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = open,
    }, wrap)
    new("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, body)

    track(head.Activated:Connect(function()
        body.Visible = not body.Visible
        arrow.Text = body.Visible and "▾" or "▸"
    end))

    addOrder(parent, wrap)
    return body
end


--// tabs
local DANGER = Color3.fromRGB(220, 70, 70)

local tabDefs = {
    { key = "info",     label = "INFO" },
    { key = "combat",   label = "COMBAT" },
    { key = "render",   label = "RENDER" },
    { key = "aura",     label = "AURA" },
    { key = "cosmetic", label = "COSMETIC" },
    { key = "music",    label = "MUSIC" },
    { key = "gui",      label = "GUI" },
}

local tabButtons = {}
local pages = {}
local activeTab = "info"

local function makePage()
    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.muted,
        ScrollBarImageTransparency = 0.4,
        Visible = false,
        ZIndex = 22,
    }, content)
    new("UIPadding", {
        PaddingRight = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 12),
    }, page)
    new("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    return page
end

local function selectTab(key)
    activeTab = key
    local viewKey = key
    for name, btn in pairs(tabButtons) do
        local active = name == key
        btn.BackgroundColor3 = active and Theme.accent or Theme.bg2
        btn.TextColor3 = active and Color3.new(1, 1, 1) or Theme.muted
        if pages[name] then
            pages[name].Visible = (name == viewKey)
        end
    end
end

local tabW = 1 / #tabDefs
for i, def in ipairs(tabDefs) do
    local btn = new("TextButton", {
        Size = UDim2.new(tabW, -2, 1, 0),
        Position = UDim2.new((i - 1) * tabW, 0, 0, 0),
        BackgroundColor3 = Theme.bg2,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Theme.muted,
        Text = def.label,
        BorderSizePixel = 0,
        ZIndex = 23,
    }, tabsRow)
    corner(btn, 9)
    tabButtons[def.key] = btn
    pages[def.key] = makePage()
    track(btn.Activated:Connect(function()
        selectTab(def.key)
    end))
end


--// INFO page
addOrder(pages.info, new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 17,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "BENCH v3",
}, pages.info))

note(pages.info,
    "Script client cho Roblox. Kéo icon để di chuyển, chạm để mở bảng.\n\n"
    .. "COMBAT — aim camera / silent / hybrid, FOV, smooth, prediction.\n"
    .. "RENDER — ESP 2D + 3D, target FX, sky styles, jump / walk / orbit fx.\n"
    .. "COSMETIC — mô hình 3D, china hat / wings / crown năng lượng.\n"
    .. "MUSIC — thư viện MP3 local + music hub, không cần mạng.\n"
    .. "GUI — font (có Minecraft), màu nâng cao, viền, ảnh nền, backup settings.", 120)

note(pages.info,
    "Silent aim cần executor có hookmetamethod. Không có thì tự chạy camera aim.\n"
    .. "ESP 3D đọc Model:GetBoundingBox mỗi frame.", 44)

buttonRow(pages.info, "UNLOAD", Color3.fromRGB(58, 26, 30), function()
    if unload then
        unload()
    end
end)

note(pages.info, "v3.0 · mobile build · no key", 16)

--// COMBAT page
section(pages.combat, "aimbot")
toggleRow(pages.combat, "Enable aim", Config.aim.enabled, function(v)
    Config.aim.enabled = v
end)
toggleRow(pages.combat, "Auto fire", Config.aim.autoFire, function(v)
    Config.aim.autoFire = v
end)
cycleRow(pages.combat, "Aim mode", AIM_MODES, Config.aim.mode, function(i)
    Config.aim.mode = i
end)
sliderRow(pages.combat, "Hitbox scale", 50, 200, Config.aim.hitboxScale or 100, "%", function(v)
    Config.aim.hitboxScale = v
end)
toggleRow(pages.combat, "Team check", Config.aim.teamCheck, function(v)
    Config.aim.teamCheck = v
end)
toggleRow(pages.combat, "Wall check", Config.aim.wallCheck, function(v)
    Config.aim.wallCheck = v
end)
sliderRow(pages.combat, "FOV", 80, 600, Config.aim.fov, "px", function(v)
    Config.aim.fov = v
end)
sliderRow(pages.combat, "Smooth", 1, 30, Config.aim.smooth, "", function(v)
    Config.aim.smooth = v
end)
cycleRow(pages.combat, "Prediction type", { "Standard", "Lag compensated", "Multi-step" }, Config.aim.predictionType or 1, function(i)
    Config.aim.predictionType = i
end)
sliderRow(pages.combat, "Prediction", 0, 30, Config.aim.predict, "%", function(v)
    Config.aim.predict = v
end)
cycleRow(pages.combat, "Target part", AIM_PARTS, Config.aim.part, function(i)
    Config.aim.part = i
end)

note(pages.combat,
    "Camera — xoay camera vào mục tiêu. Silent — hook Mouse.Hit/Target/UnitRay, không xoay camera. "
    .. "Hybrid — silent + camera nhẹ. Smooth 1 = bám cứng, 20 = mượt. Legit — bám nhẹ, không có animation lật.", 58)
note(pages.combat,
    "Prediction Type: 1=Tốc độ dự đoán, 2=Lag compensation, 3=Tiên thuật.", 58)
note(pages.combat,
    "FOV Override: Giá trị FOV tùy chỉnh (50-120). Mặc định 70.", 58)

--// RENDER page
local visualRatioGroup = collapsible(pages.render, "visual ratio", true)
toggleRow(visualRatioGroup, "4:3 aspect", false, function(v)
    if v then
        if not _G.BenchAspectBars then
            _G.BenchAspectBars = true
            local barL = new("Frame", {
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.fromScale(0, 0),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                ZIndex = 100,
            }, espGui)
            local barR = new("Frame", {
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.fromScale(0.5, 0),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                ZIndex = 100,
            }, espGui)
            local function applyBars()
                if not _G.BenchAspectBars then
                    return
                end
                local vp = viewport()
                local targetAspect = 4 / 3
                local currentAspect = vp.X / math.max(vp.Y, 1)
                if currentAspect > targetAspect then
                    local barWidth = (vp.X - vp.Y * targetAspect) / 2
                    barL.Size = UDim2.fromOffset(barWidth, vp.Y)
                    barL.Position = UDim2.fromOffset(0, 0)
                    barR.Size = UDim2.fromOffset(barWidth, vp.Y)
                    barR.Position = UDim2.fromOffset(vp.X - barWidth, 0)
                elseif currentAspect < targetAspect then
                    local barHeight = (vp.Y - vp.X / targetAspect) / 2
                    barL.Size = UDim2.fromOffset(vp.X, barHeight)
                    barL.Position = UDim2.fromOffset(0, 0)
                    barR.Size = UDim2.fromOffset(vp.X, barHeight)
                    barR.Position = UDim2.fromOffset(0, vp.Y - barHeight)
                else
                    barL.Size = UDim2.fromOffset(0, 0)
                    barR.Size = UDim2.fromOffset(0, 0)
                end
            end
            applyBars()
            _G.BenchAspectL = barL
            _G.BenchAspectR = barR
            local cam = workspace.CurrentCamera
            if cam then
                if _G.BenchAspectConn then
                    _G.BenchAspectConn:Disconnect()
                end
                _G.BenchAspectConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyBars)
                track(_G.BenchAspectConn)
            end
        end
    else
        if _G.BenchAspectL then
            _G.BenchAspectL:Destroy()
            _G.BenchAspectL = nil
        end
        if _G.BenchAspectR then
            _G.BenchAspectR:Destroy()
            _G.BenchAspectR = nil
        end
        if _G.BenchAspectConn then
            _G.BenchAspectConn:Disconnect()
            _G.BenchAspectConn = nil
        end
        _G.BenchAspectBars = false
    end
end)
note(visualRatioGroup,
    "Chuyển màn hình sang tỷ lệ 4:3 bằng thanh đen: màn ngang thêm hai bên, "
    .. "màn dọc thêm trên/dưới. Dùng Panel scale bên tab GUI để thu nhỏ menu.", 44)

local espGroup = collapsible(pages.render, "esp", true)
toggleRow(espGroup, "2D box", Config.esp.box2d, function(v)
    Config.esp.box2d = v
end)
cycleRow(espGroup, "2D style", ESP_STYLES, Config.esp.style, function(i)
    Config.esp.style = i
end)
toggleRow(espGroup, "3D box", Config.esp.box3d, function(v)
    Config.esp.box3d = v
end)
toggleRow(espGroup, "Name", Config.esp.name, function(v)
    Config.esp.name = v
end)
toggleRow(espGroup, "Health bar", Config.esp.health, function(v)
    Config.esp.health = v
end)
toggleRow(espGroup, "Distance", Config.esp.distance, function(v)
    Config.esp.distance = v
end)
toggleRow(espGroup, "Tracer", Config.esp.tracer, function(v)
    Config.esp.tracer = v
end)
toggleRow(espGroup, "Rainbow esp", Config.esp.rainbow, function(v)
    Config.esp.rainbow = v
end)
colorPicker(espGroup, "ESP color", Config.esp, "color")

local targetGroup = collapsible(pages.render, "target fx", true)
toggleRow(targetGroup, "Highlight", Config.esp.targetHighlight, function(v)
    Config.esp.targetHighlight = v
end)
toggleRow(targetGroup, "Reticle", Config.esp.reticle, function(v)
    Config.esp.reticle = v
end)
sliderRow(targetGroup, "Reticle spin", 0, 720, Config.esp.targetSpin, " deg/s", function(v)
    Config.esp.targetSpin = v
end)
colorPicker(targetGroup, "Target color", Config.esp, "targetColor")

local skyGroup = collapsible(pages.render, "sky shader", true)
toggleRow(skyGroup, "Sky shader", Config.sky.enabled, function(v)
    Config.sky.enabled = v
end)
cycleRow(skyGroup, "Sky style", SKY_NAMES, Config.sky.type, function(i)
    Config.sky.type = i
end)
toggleRow(skyGroup, "Rainbow sky", Config.sky.rainbow, function(v)
    Config.sky.rainbow = v
end)
sliderRow(skyGroup, "Sky speed", 0, 100, Config.sky.speed, "", function(v)
    Config.sky.speed = v
end)
sliderRow(skyGroup, "Sky light", 50, 200, math.floor(Config.sky.light * 100), "%", function(v)
    Config.sky.light = v / 100
end)
colorPicker(skyGroup, "Aurora A", Config.sky, "colorA")
colorPicker(skyGroup, "Aurora B", Config.sky, "colorB")

local jumpGroup = collapsible(pages.render, "jump fx", false)
toggleRow(jumpGroup, "Jump fx", Config.jump.enabled, function(v)
    Config.jump.enabled = v
end)
toggleRow(jumpGroup, "Ground ring", Config.jump.ring, function(v)
    Config.jump.ring = v
end)
sliderRow(jumpGroup, "Ring size", 2, 16, Config.jump.ringSize, " stud", function(v)
    Config.jump.ringSize = v
end)
sliderRow(jumpGroup, "Ring time", 1, 10, Config.jump.ringTime, " s", function(v)
    Config.jump.ringTime = v
end)
toggleRow(jumpGroup, "Rainbow jump", Config.jump.rainbow, function(v)
    Config.jump.rainbow = v
end)
colorPicker(jumpGroup, "Jump color", Config.jump, "color")

local walkGroup = collapsible(pages.render, "walk fx", false)
toggleRow(walkGroup, "Walk trail", Config.walk.enabled, function(v)
    Config.walk.enabled = v
end)
cycleRow(walkGroup, "Walk style", WALK_MODES, Config.walk.mode, function(i)
    Config.walk.mode = i
end)
sliderRow(walkGroup, "Walk power", 1, 3, Config.walk.power, "", function(v)
    Config.walk.power = v
end)
sliderRow(walkGroup, "Trail width", 0.4, 3, Config.walk.width, "x", function(v)
    Config.walk.width = v
end)
sliderRow(walkGroup, "Brightness", 0.4, 3, Config.walk.brightness, "x", function(v)
    Config.walk.brightness = v
end)
sliderRow(walkGroup, "Particle rate", 0.2, 3, Config.walk.rate, "x", function(v)
    Config.walk.rate = v
end)
sliderRow(walkGroup, "Trail length", 0.4, 3, Config.walk.length, "x", function(v)
    Config.walk.length = v
end)
sliderRow(walkGroup, "Custom color R", 0, 255, Config.walk.customColor and Config.walk.customColor.R or 255, "", function(v)
    if not Config.walk.customColor then Config.walk.customColor = Color3.new(0,0,0) end
    Config.walk.customColor = Color3.new(v, Config.walk.customColor.G, Config.walk.customColor.B)
end)
sliderRow(walkGroup, "Trail length", 0.4, 3, Config.walk.length, "x", function(v)
    Config.walk.length = v
end)
note(walkGroup,
    "Fire có lửa thật phía sau, Lightning có tia sét thật phía sau. "
    .. "Tăng Brightness / Width / Rate nếu muốn rõ hơn.", 30)
note(walkGroup,
    "Lightning: Tia sét sẽ spawn ngẫu nhiên phía sau nhân vật. "
    .. "Tăng Rate để có nhiều tia hơn.", 30)
note(walkGroup,
    "Color override: Toggle màu walk tùy chỉnh. Màu mặc định là cam cam vàng.", 30)
toggleRow(walkGroup, "Rainbow walk", Config.walk.rainbow, function(v)
    Config.walk.rainbow = v
end)
colorPicker(walkGroup, "Custom color", Config.walk, "color")

local orbitGroup = collapsible(pages.render, "orbit fx", false)
toggleRow(orbitGroup, "Orbit fx", Config.orbit.enabled, function(v)
    Config.orbit.enabled = v
end)
cycleRow(orbitGroup, "Orbit style", ORBIT_KINDS, Config.orbit.kind, function(i)
    -- Storm kind adds angle randomization
    Config.orbit.kind = i
end)
sliderRow(orbitGroup, "Orbit rate", 1, 10, Config.orbit.count, "", function(v)
    Config.orbit.count = v
end)
sliderRow(orbitGroup, "Mist density", 0, 1, Config.mist.density, "", function(v)
    Config.mist.density = v
end)
sliderRow(orbitGroup, "Storm angle", 0, 360, math.floor(Config.orbit.stormAngle), "°", function(v)
    Config.orbit.stormAngle = v
end)
sliderRow(orbitGroup, "Wind direction", 0, 360, math.floor(Config.orbit.windDirection or 0), "°", function(v)
    Config.orbit.windDirection = v
end)
sliderRow(orbitGroup, "Storm intensity", 1, 5, Config.orbit.stormIntensity, "", function(v)
    Config.orbit.stormIntensity = v
end)
sliderRow(orbitGroup, "Orbit radius", 2, 80, math.floor(Config.orbit.radius), "", function(v)
    Config.orbit.radius = v
end)
sliderRow(orbitGroup, "Orbit size", 1, 3, Config.orbit.size, "", function(v)
    Config.orbit.size = v
end)
toggleRow(orbitGroup, "Stay forever", Config.orbit.persistent, function(v)
    Config.orbit.persistent = v
end)
note(orbitGroup,
    "Bán kính càng xa thì càng nhiều hạt xuất hiện. "
    .. "Stay forever giữ chúng bay quanh nhân vật mãi mãi.", 30)
note(orbitGroup,
    "Storm intensity: Mức mạnh của phong bão orbital. 1 = nhẹ, 5 = cực mạnh.", 30)
note(orbitGroup,
    "Wind direction: Hướng gió ảnh hưởng orbit. 0° = phải, 180° = trái.", 30)
note(orbitGroup,
    "Storm angle: Góc xoay của hạt orbit. 0° = vòng tròn đều, 360° = Xoáy hỗn loạn.", 30)
note(orbitGroup,
    "Mist: Toggle bên tab Sky để bật sương mù màu. "..
    "Dung lượng thấp, chỉ ảnh hưởng Lighting.FogEnd.", 30)
toggleRow(orbitGroup, "Rainbow orbit", Config.orbit.rainbow, function(v)
    Config.orbit.rainbow = v
end)
colorPicker(orbitGroup, "Orbit color", Config.orbit, "color")


--// aimbot advanced settings
section(pages.combat, "aimbot advanced")
toggleRow(pages.combat, "Auto fire", Config.aim.autoFire, function(v)
    Config.aim.autoFire = v
end)
cycleRow(pages.combat, "Hitbox scale", { "Normal", "Large", "Tiny" }, Config.aim.hitboxScale or 1, function(i)
    Config.aim.hitboxScale = i
end)
cycleRow(pages.combat, "Prediction type", { "Standard", "Lag compensated", "Multi-step" }, Config.aim.predictionType or 1, function(i)
    Config.aim.predictionType = i
end)

--// cosmetic + music ui
do
local ytPlay, ytTogglePlay, ytNext, ytPrev, ytSeek
local ytAddTrack, ytDeleteTrack
local refreshMusicLibrary
local trackAsset
local MUSIC_FOLDER = "BenchUI_Music"

--// cosmetic page
local COSMETIC_DEFS = {
    { key = "hat", label = "China Hat", desc = "Wide flat cone", cat = "head" },
    { key = "halo", label = "Frost Halo", desc = "Layered ice ring + snowflakes", cat = "head" },
    { key = "wizard", label = "Wizard Hat", desc = "Tall purple star", cat = "head" },
    { key = "wings", label = "Energy Wings", desc = "Big neon blades", cat = "wing" },
    { key = "dragonwings", label = "Dragon Wings", desc = "Bones, claws + membrane", cat = "wing" },
    { key = "crown", label = "Energy Crown", desc = "Five spikes", cat = "head" },
    { key = "dragon", label = "Neon Dragon", desc = "Animated flying pet", cat = "pet" },
    { key = "firedragon", label = "Fire Dragon", desc = "Fire trail when moving", cat = "pet" },
    { key = "orb", label = "Orb Vortex", desc = "Toroidal magenta vortex", cat = "aura" },
    { key = "cape", label = "Energy Cape", desc = "Flowing particle cape", cat = "wing" },
    { key = "starCrown", label = "Star Crown", desc = "Crown with orbiting stars", cat = "head" },
    { key = "energyOrb", label = "Energy Orbs", desc = "Floating orbs around body", cat = "aura" },
    { key = "constellationAura", label = "Constellation Aura", desc = "Star map around body", cat = "aura" },
    { key = "neonHalo", label = "Neon Halo", desc = "Glowing neon ring", cat = "head" },
    { key = "trident", label = "Energy Trident", desc = "Three-prong spear", cat = "hand" },
    { key = "thorhammer", label = "Thor Hammer", desc = "Lightning mallet", cat = "hand" },
    { key = "scythe", label = "Energy Scythe", desc = "Curved blade", cat = "hand" },
}
ui.cosDefs = COSMETIC_DEFS
local cosCards = {}
local cosControls
local cosPreview
local cosPreviewCam
local renderCosControls

section(pages.cosmetic, "cosmetic studio")

local cosTop = new("Frame", {
    Size = UDim2.new(1, 0, 0, 278),
    BackgroundColor3 = Theme.bg2,
    BorderSizePixel = 0,
}, pages.cosmetic)
corner(cosTop, 12)
tint(cosTop, "BackgroundColor3", "bg2")
addOrder(pages.cosmetic, cosTop)

-- studio backdrop sang mau (truoc day nen den kho nhin)
local cosBackdrop = new("Frame", {
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.new(0.52, -12, 1, -16),
    BackgroundColor3 = Color3.fromRGB(84, 94, 122),
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, cosTop)
corner(cosBackdrop, 12)
new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(112, 124, 158)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(72, 82, 110)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(46, 54, 76)),
    }),
    Rotation = 90,
}, cosBackdrop)

cosPreview = new("ViewportFrame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Ambient = Color3.fromRGB(208, 208, 230),
    LightColor = Color3.fromRGB(255, 252, 246),
    LightDirection = Vector3.new(-1, -0.45, -0.85),
    Active = true,
}, cosBackdrop)
cosPreviewCam = new("Camera", { FieldOfView = 56 }, cosPreview)
cosPreview.CurrentCamera = cosPreviewCam

new("TextLabel", {
    Position = UDim2.fromOffset(10, 7),
    Size = UDim2.fromOffset(90, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = Color3.fromRGB(238, 242, 255),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "3D PREVIEW",
    ZIndex = 2,
}, cosBackdrop)
new("TextLabel", {
    Position = UDim2.fromOffset(10, 21),
    Size = UDim2.new(1, -70, 0, 12),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 8,
    TextColor3 = Color3.fromRGB(206, 214, 236),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "drag to rotate",
    ZIndex = 2,
}, cosBackdrop)

local previewName = new("TextLabel", {
    Position = UDim2.new(0, 10, 1, -24),
    Size = UDim2.new(1, -20, 0, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Color3.fromRGB(245, 248, 255),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "",
    ZIndex = 2,
}, cosBackdrop)

ui.cosPreviewOnly = false
ui.cosItemOnly = false
local previewOnlyBtn = new("TextButton", {
    Position = UDim2.new(1, -56, 0, 6),
    Size = UDim2.fromOffset(48, 18),
    BackgroundColor3 = Color3.fromRGB(26, 32, 46),
    BackgroundTransparency = 0.2,
    AutoButtonColor = false,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    TextSize = 8,
    TextColor3 = Color3.fromRGB(228, 234, 250),
    Text = "ALL",
    ZIndex = 3,
}, cosBackdrop)
corner(previewOnlyBtn, 7)
track(previewOnlyBtn.Activated:Connect(function()
    ui.cosPreviewOnly = not ui.cosPreviewOnly
    previewOnlyBtn.Text = ui.cosPreviewOnly and "1 ITEM" or "ALL"
    previewOnlyBtn.BackgroundColor3 = ui.cosPreviewOnly
        and Theme.accent
        or Color3.fromRGB(26, 32, 46)
end))

local previewBodyBtn = new("TextButton", {
    Position = UDim2.new(1, -56, 0, 27),
    Size = UDim2.fromOffset(48, 16),
    BackgroundColor3 = Color3.fromRGB(26, 32, 46),
    BackgroundTransparency = 0.2,
    AutoButtonColor = false,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    TextSize = 8,
    TextColor3 = Color3.fromRGB(228, 234, 250),
    Text = "BODY",
    ZIndex = 3,
}, cosBackdrop)
corner(previewBodyBtn, 7)
local function refreshPreviewBodyBtn()
    previewBodyBtn.Text = ui.cosItemOnly and "ITEM" or "BODY"
    previewBodyBtn.BackgroundColor3 = ui.cosItemOnly
        and Theme.accent
        or Color3.fromRGB(26, 32, 46)
end
track(previewBodyBtn.Activated:Connect(function()
    ui.cosItemOnly = not ui.cosItemOnly
    refreshPreviewBodyBtn()
end))
ui.refreshPreviewBodyBtn = refreshPreviewBodyBtn

local HOLD_MODES = { "Forward", "Side", "Up" }
local PET_MODES = { "Orbit", "Follow" }
local COS_CATS = {
    { key = "head", label = "HAT" },
    { key = "wing", label = "WING" },
    { key = "hand", label = "HAND" },
    { key = "pet", label = "PET" },
    { key = "aura", label = "AURA" },
}
local cosCat = "head"
local cosCatBtns = {}
local refreshCosThumbs
local cosTabs = new("Frame", {
    Position = UDim2.new(0.52, 4, 0, 8),
    Size = UDim2.new(0.48, -12, 0, 22),
    BackgroundTransparency = 1,
}, cosTop)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 3),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, cosTabs)

local cosList = new("ScrollingFrame", {
    Position = UDim2.new(0.52, 4, 0, 34),
    Size = UDim2.new(0.48, -12, 1, -42),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Theme.muted,
    ScrollBarImageTransparency = 0.4,
}, cosTop)
new("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, cosList)

local function refreshCosCards()
    local sel = COSMETIC_DEFS[Config.cosmetic.selected]
    if sel and previewName then
        local scfg = Config.cosmetic[sel.key]
        previewName.Text = sel.label .. (scfg.enabled and "  -  ON" or "  -  OFF")
    end
    for i, def in ipairs(COSMETIC_DEFS) do
        local card = cosCards[i]
        if card then
            local cfg = Config.cosmetic[def.key]
            local selected = Config.cosmetic.selected == i
            card.btn.Visible = def.cat == cosCat
            card.btn.BackgroundColor3 = selected and Theme.accent or Theme.bg
            card.btn.BackgroundTransparency = selected and 0.12 or 0.32
            card.strip.BackgroundColor3 = cfg.color
            card.name.TextColor3 = selected and Color3.new(1, 1, 1) or Theme.text
            card.status.Text = cfg.enabled and "ON" or "OFF"
            card.status.TextColor3 = cfg.enabled
                and Color3.fromRGB(90, 230, 150)
                or Theme.muted
        end
    end
end

local function thumbBounds(card, cm)
    local minV = Vector3.new(math.huge, math.huge, math.huge)
    local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
    for _, item in ipairs(cm.parts) do
        local pos = item.offset.Position
        local h = item.size * 0.5
        minV = Vector3.new(
            math.min(minV.X, pos.X - h.X),
            math.min(minV.Y, pos.Y - h.Y),
            math.min(minV.Z, pos.Z - h.Z)
        )
        maxV = Vector3.new(
            math.max(maxV.X, pos.X + h.X),
            math.max(maxV.Y, pos.Y + h.Y),
            math.max(maxV.Z, pos.Z + h.Z)
        )
    end
    if minV.X > maxV.X then
        return
    end
    local ext = maxV - minV
    local maxDim = math.max(ext.X, ext.Y, ext.Z)
    card.thumbCenter = (minV + maxV) * 0.5
    card.thumbRadius = math.max(maxDim * 1.25 + 0.5, 2.2)
end

refreshCosThumbs = function(force)
    for i, def in ipairs(COSMETIC_DEFS) do
        local card = cosCards[i]
        if card then
            local visible = def.cat == cosCat
            if card.thumbModel and (force or not visible) then
                card.thumbWorld:ClearAllChildren()
                card.thumbModel = nil
            end
            if visible and not card.thumbModel and ui.thumbBuilder then
                local ok, cm = pcall(ui.thumbBuilder, def.key, card.thumbWorld)
                if ok and cm then
                    card.thumbModel = cm
                    local drop = {}
                    for _, d in ipairs(card.thumbWorld:GetDescendants()) do
                        if d:IsA("ParticleEmitter")
                            or d:IsA("Sparkles")
                            or d:IsA("Highlight")
                            or d:IsA("Trail")
                            or d:IsA("Beam")
                            or d:IsA("PointLight") then
                            drop[#drop + 1] = d
                        end
                    end
                    for _, d in ipairs(drop) do
                        d:Destroy()
                    end
                    thumbBounds(card, cm)
                end
            end
        end
    end
end

for i, def in ipairs(COSMETIC_DEFS) do
    local cfg = Config.cosmetic[def.key]
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = Theme.bg,
        BackgroundTransparency = 0.32,
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
        LayoutOrder = i,
    }, cosList)
    corner(btn, 10)
    local strip = new("Frame", {
        Position = UDim2.fromOffset(5, 5),
        Size = UDim2.fromOffset(3, 36),
        BackgroundColor3 = cfg.color,
        BorderSizePixel = 0,
    }, btn)
    corner(strip, 2)

    local thumb = new("ViewportFrame", {
        Position = UDim2.fromOffset(11, 5),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = Color3.fromRGB(44, 52, 72),
        BackgroundTransparency = 0,
        Ambient = Color3.fromRGB(196, 196, 220),
        LightColor = Color3.fromRGB(255, 255, 255),
        LightDirection = Vector3.new(-1, -0.6, -0.9),
    }, btn)
    corner(thumb, 8)
    local thumbWorld = new("WorldModel", { Name = "ThumbWorld" }, thumb)
    local thumbCam = new("Camera", { FieldOfView = 45 }, thumb)
    thumb.CurrentCamera = thumbCam

    local name = new("TextLabel", {
        Position = UDim2.fromOffset(51, 5),
        Size = UDim2.new(1, -92, 0, 15),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = def.label,
    }, btn)
    local desc = new("TextLabel", {
        Position = UDim2.fromOffset(51, 21),
        Size = UDim2.new(1, -92, 0, 13),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 8,
        TextColor3 = Theme.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = def.desc,
    }, btn)
    local status = new("TextLabel", {
        Position = UDim2.new(1, -40, 0, 15),
        Size = UDim2.fromOffset(34, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = Theme.muted,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = cfg.enabled and "ON" or "OFF",
    }, btn)
    cosCards[i] = {
        btn = btn,
        strip = strip,
        name = name,
        status = status,
        thumb = thumb,
        thumbWorld = thumbWorld,
        thumbCam = thumbCam,
        thumbModel = nil,
    }
    track(btn.Activated:Connect(function()
        Config.cosmetic.selected = i
        refreshCosCards()
        renderCosControls()
    end))
end

local function setCosCat(key)
    cosCat = key
    if ui.refreshPreviewBodyBtn then
        ui.cosItemOnly = (key == "hand")
        ui.refreshPreviewBodyBtn()
    end
    for _, item in ipairs(cosCatBtns) do
        local active = item.key == key
        item.btn.BackgroundColor3 = active and Theme.accent or Theme.bg
        item.btn.BackgroundTransparency = active and 0.1 or 0.45
        item.btn.TextColor3 = active and Color3.new(1, 1, 1) or Theme.muted
    end
    local cur = COSMETIC_DEFS[Config.cosmetic.selected]
    if not cur or cur.cat ~= key then
        for i, def in ipairs(COSMETIC_DEFS) do
            if def.cat == key then
                Config.cosmetic.selected = i
                break
            end
        end
        renderCosControls()
    end
    refreshCosCards()
    refreshCosThumbs()
end

for i, cat in ipairs(COS_CATS) do
    local b = new("TextButton", {
        Size = UDim2.new(0.25, -3, 1, 0),
        BackgroundColor3 = Theme.bg,
        BackgroundTransparency = 0.45,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Theme.muted,
        Text = cat.label,
        LayoutOrder = i,
    }, cosTabs)
    corner(b, 7)
    cosCatBtns[i] = { btn = b, key = cat.key }
    track(b.Activated:Connect(function()
        setCosCat(cat.key)
    end))
end

ui.tickThumbs = function(t)
    for i, def in ipairs(COSMETIC_DEFS) do
        local card = cosCards[i]
        if card and card.thumbModel and card.thumbCenter then
            local a = t * 0.6 + i * 0.7
            local r = card.thumbRadius or 3
            card.thumbCam.CFrame = CFrame.lookAt(
                card.thumbCenter
                    + Vector3.new(math.cos(a) * r, r * 0.42, math.sin(a) * r),
                card.thumbCenter
            )
        end
    end
end

cosControls = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, pages.cosmetic)
addOrder(pages.cosmetic, cosControls)
new("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, cosControls)

-- Expanded cosmetic controls
renderCosControls = function()
    local def = COSMETIC_DEFS[Config.cosmetic.selected]
    if not def then
        return
    end
    local cfg = Config.cosmetic[def.key]
    if not cfg then
        return
    end
    for _, child in ipairs(cosControls:GetChildren()) do
        if not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
    section(cosControls, def.label)
    toggleRow(cosControls, "Equip", cfg.enabled, function(v)
        cfg.enabled = v
        cosmeticRefresh()
        refreshCosCards()
    end)
    colorPicker(cosControls, "Color", cfg, "color", function()
        cosmeticRefresh()
        refreshCosCards()
        refreshCosThumbs(true)
    end)
    sliderRow(cosControls, "Size", 0.4, 8, cfg.scale, "x", function(v)
        cfg.scale = v
        cosmeticRefresh()
    end)
    sliderRow(cosControls, "Pos X", -5, 5, cfg.x, " stud", function(v)
        cfg.x = v
    end)
    sliderRow(cosControls, "Pos Y", -3, 5, cfg.y, " stud", function(v)
        cfg.y = v
    end)
    sliderRow(cosControls, "Pos Z", -5, 5, cfg.z, " stud", function(v)
        cfg.z = v
    end)

    if def.cat == "hand" then
        cycleRow(cosControls, "Hold style", HOLD_MODES, Config.cosmetic.hold, function(i)
            Config.cosmetic.hold = i
        end)
        note(cosControls,
            "Forward = nam ngang chi ra truoc, Side = nam ngang quay ra ngoai, "
            .. "Up = dung. Dung Pos X / Y / Z va Size de canh chinh.", 34)
    elseif def.cat == "wing" then
        sliderRow(cosControls, "Flap speed", 0, 360, cfg.spin, " deg/s", function(v)
            cfg.spin = v
        end)
        sliderRow(cosControls, "Flap amount", 0, 3, cfg.flap or 1, "x", function(v)
            cfg.flap = v
        end)
        note(cosControls,
            "Canh rong co xuong, mong canh, vuot va dao dong theo tung dot. "
            .. "Flap amount cang cao canh dap cang manh.", 32)
    elseif def.cat == "pet" then
        cycleRow(cosControls, "Pet mode", PET_MODES, cfg.mode or 2, function(i)
            cfg.mode = i
        end)
        sliderRow(cosControls, "Follow distance", 1.5, 8, cfg.distance or 3.2, " stud", function(v)
            cfg.distance = v
        end)
        sliderRow(cosControls, "Hover height", -1, 5, cfg.height or 0.8, " stud", function(v)
            cfg.height = v
        end)
        sliderRow(cosControls, "Orbit / flap speed", 0, 240, cfg.spin or 70, " deg/s", function(v)
            cfg.spin = v
        end)
        if def.key == "firedragon" then
            toggleRow(cosControls, "Fire trail", cfg.fireTrail ~= false, function(v)
                cfg.fireTrail = v
            end)
        end
        note(cosControls,
            "Orbit = bay vong quanh chu. Follow = bam theo sau lung, co do tre, "
            .. "nghieng nguoi khi doi huong. Pet khong dinh vao nguoi va khong "
            .. "bay len troi khi chu nhay.", 46)
    else
        sliderRow(cosControls, "Spin", 0, 360, cfg.spin, " deg/s", function(v)
            cfg.spin = v
        end)
        note(cosControls,
            "Chon mon ben tren, bat Equip roi chinh vi tri / mau / scale. "
            .. "Keo o 3D preview de xoay.", 30)
    end

    buttonRow(cosControls, "RESET TRANSFORM", Color3.fromRGB(34, 38, 50), function()
        cfg.x, cfg.y, cfg.z = 0, 0, 0
        cfg.scale = 1
        cfg.spin = def.cat == "pet" and 70 or (def.cat == "wing" and 60 or 30)
        cfg.flap = 1
        cfg.mode = 2
        cfg.distance = 3.2
        cfg.height = 0.8
        cosmeticRefresh()
        renderCosControls()
    end)
end

refreshCosCards()
renderCosControls()
local savedDef = COSMETIC_DEFS[Config.cosmetic.selected]
setCosCat(savedDef and savedDef.cat or "head")

--// music hub
musicGui = new("ScreenGui", {
    Name = "BenchMusic",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 65,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parentGui())

local hubW, hubH = 318, 128
musicHub = new("Frame", {
    Size = UDim2.fromOffset(hubW, hubH),
    Position = UDim2.fromScale(Config.yt.hubX, Config.yt.hubY),
    BackgroundColor3 = Theme.bg,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Visible = Config.yt.hub,
    ZIndex = 10,
}, musicGui)
corner(musicHub, 14)
stroke(musicHub, Theme.stroke, 1)
tint(musicHub, "BackgroundColor3", "bg")
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(118, 70, 220), Theme.bg),
    Rotation = 25,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(1, 0.68),
    }),
}, musicHub)

local hubArt = new("Frame", {
    Position = UDim2.fromOffset(10, 10),
    Size = UDim2.fromOffset(74, 74),
    BackgroundColor3 = Color3.fromRGB(118, 70, 220),
    BorderSizePixel = 0,
    ZIndex = 11,
}, musicHub)
corner(hubArt, 10)
local hubArtGrad = new("UIGradient", {
    Color = ColorSequence.new(
        Color3.fromRGB(150, 95, 250),
        Color3.fromRGB(78, 38, 160)
    ),
    Rotation = 45,
}, hubArt)
local hubArtLabel = new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 11,
    TextColor3 = Color3.new(1, 1, 1),
    Text = "MUSIC",
    ZIndex = 12,
}, hubArt)

local hubNow = new("TextLabel", {
    Position = UDim2.fromOffset(94, 9),
    Size = UDim2.new(1, -104, 0, 12),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 8,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "NOW PLAYING",
}, musicHub)

local hubTitle = new("TextLabel", {
    Position = UDim2.fromOffset(94, 21),
    Size = UDim2.new(1, -104, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.SourceSansBold,
    TextSize = 14,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "Chưa có nhạc",
}, musicHub)
hubTitle:SetAttribute("noFontTheme", true)

local hubArtist = new("TextLabel", {
    Position = UDim2.fromOffset(94, 39),
    Size = UDim2.new(1, -104, 0, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.SourceSans,
    TextSize = 10,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "Thêm file MP3 ở tab MUSIC",
}, musicHub)
hubArtist:SetAttribute("noFontTheme", true)

local hubPrev = new("TextButton", {
    Position = UDim2.fromOffset(94, 58),
    Size = UDim2.fromOffset(30, 24),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Theme.muted,
    Text = "◀◀",
    AutoButtonColor = false,
}, musicHub)
tint(hubPrev, "TextColor3", "muted")

local hubPlay = new("TextButton", {
    Position = UDim2.fromOffset(128, 58),
    Size = UDim2.fromOffset(34, 24),
    BackgroundColor3 = Color3.fromRGB(118, 70, 220),
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Color3.new(1, 1, 1),
    Text = "▶",
    AutoButtonColor = false,
    BorderSizePixel = 0,
}, musicHub)
corner(hubPlay, 8)

local hubNext = new("TextButton", {
    Position = UDim2.fromOffset(166, 58),
    Size = UDim2.fromOffset(30, 24),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Theme.muted,
    Text = "▶▶",
    AutoButtonColor = false,
}, musicHub)
tint(hubNext, "TextColor3", "muted")

local hubTime = new("TextLabel", {
    Position = UDim2.new(1, -120, 0, 60),
    Size = UDim2.fromOffset(52, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.Code,
    TextSize = 9,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Right,
    Text = "0:00",
}, musicHub)
tint(hubTime, "TextColor3", "muted")

local hubTotal = new("TextLabel", {
    Position = UDim2.new(1, -62, 0, 60),
    Size = UDim2.fromOffset(52, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.Code,
    TextSize = 9,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Right,
    Text = "0:00",
}, musicHub)
tint(hubTotal, "TextColor3", "muted")

local hubBar = new("TextButton", {
    Position = UDim2.fromOffset(94, 84),
    Size = UDim2.new(1, -104, 0, 6),
    BackgroundColor3 = Theme.bg2,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, musicHub)
corner(hubBar, 3)
tint(hubBar, "BackgroundColor3", "bg2")
local hubFill = new("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(80, 220, 140),
    BorderSizePixel = 0,
}, hubBar)
corner(hubFill, 3)

local hubLyric1 = new("TextLabel", {
    Position = UDim2.fromOffset(94, 95),
    Size = UDim2.new(1, -104, 0, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.SourceSansSemibold,
    TextSize = 11,
    TextColor3 = Color3.fromRGB(80, 220, 140),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "",
}, musicHub)
hubLyric1:SetAttribute("noFontTheme", true)

local hubLyric2 = new("TextLabel", {
    Position = UDim2.fromOffset(94, 109),
    Size = UDim2.new(1, -104, 0, 13),
    BackgroundTransparency = 1,
    Font = Enum.Font.SourceSans,
    TextSize = 10,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "",
}, musicHub)
hubLyric2:SetAttribute("noFontTheme", true)

local hubDrag = new("TextButton", {
    Size = UDim2.new(1, 0, 0, 24),
    BackgroundTransparency = 1,
    AutoButtonColor = false,
    Text = "",
    BorderSizePixel = 0,
    ZIndex = 20,
}, musicHub)

applyHubPos = function()
    local v = viewport()
    local x = math.clamp((Config.yt.hubX or 0.62) * v.X, 0, math.max(0, v.X - hubW))
    local y = math.clamp((Config.yt.hubY or 0.68) * v.Y, 0, math.max(0, v.Y - hubH))
    musicHub.Position = UDim2.fromOffset(x, y)
end
if Config.yt.hub then
    applyHubPos()
end

local hubDragging = false
local hubStartInput = nil
local hubStartPos = nil
track(hubDrag.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        hubDragging = true
        hubStartInput = input.Position
        hubStartPos = musicHub.AbsolutePosition
    end
end))
track(UIS.InputChanged:Connect(function(input)
    if not hubDragging then
        return
    end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - hubStartInput
        musicHub.Position = UDim2.fromOffset(
            hubStartPos.X + d.X,
            hubStartPos.Y + d.Y
        )
    end
end))
track(UIS.InputEnded:Connect(function(input)
    if not hubDragging then
        return
    end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        hubDragging = false
        local v = viewport()
        local x = math.clamp(musicHub.AbsolutePosition.X, 0, math.max(0, v.X - hubW))
        local y = math.clamp(musicHub.AbsolutePosition.Y, 0, math.max(0, v.Y - hubH))
        musicHub.Position = UDim2.fromOffset(x, y)
        Config.yt.hubX = x / math.max(v.X, 1)
        Config.yt.hubY = y / math.max(v.Y, 1)
    end
end))

track(hubPrev.Activated:Connect(function()
    if ytPrev then
        ytPrev()
    end
end))
track(hubPlay.Activated:Connect(function()
    if ytTogglePlay then
        ytTogglePlay()
    end
end))
track(hubNext.Activated:Connect(function()
    if ytNext then
        ytNext()
    end
end))
track(hubBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        local a = math.clamp(
            (input.Position.X - hubBar.AbsolutePosition.X)
                / math.max(hubBar.AbsoluteSize.X, 1),
            0,
            1
        )
        if ytSeek then
            ytSeek(a)
        end
    end
end))

local toastLabel = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -24),
    Size = UDim2.fromOffset(286, 30),
    BackgroundColor3 = Theme.bg,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    Font = Enum.Font.SourceSansSemibold,
    TextSize = 11,
    TextColor3 = Theme.text,
    TextWrapped = true,
    Text = "",
    Visible = false,
    ZIndex = 30,
}, musicGui)
corner(toastLabel, 10)
stroke(toastLabel, Theme.stroke, 1)
tint(toastLabel, "BackgroundColor3", "bg")
tint(toastLabel, "TextColor3", "text")
toastLabel:SetAttribute("noFontTheme", true)

local toastToken = 0
local function toast(text)
    if not benchAlive or not toastLabel or not toastLabel.Parent then
        return
    end
    toastToken = toastToken + 1
    local my = toastToken
    toastLabel.Text = text
    toastLabel.Visible = true
    task.delay(2.6, function()
        if toastToken == my then
            toastLabel.Visible = false
        end
    end)
end

--// music page
section(pages.music, "local music")
note(pages.music,
    "Script tạo folder BenchUI_Music trong thư mục executor. Thả file .mp3 / .ogg / .wav "
    .. "vào đó, bấm REFRESH LOCAL FILES để nạp vào playlist. Executor cần hỗ trợ "
    .. "getcustomasset để phát file local; nếu không, dùng audio ID Roblox bên dưới.", 64)

local ytFolderLabel = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.SourceSans,
    TextSize = 10,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Folder: " .. MUSIC_FOLDER,
}, pages.music)
addOrder(pages.music, ytFolderLabel)
ytFolderLabel:SetAttribute("noFontTheme", true)

local ytLibStatus = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.SourceSans,
    TextSize = 10,
    TextColor3 = Theme.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Chưa quét folder.",
}, pages.music)
addOrder(pages.music, ytLibStatus)
ytLibStatus:SetAttribute("noFontTheme", true)

buttonRow(pages.music, "REFRESH LOCAL FILES", Theme.accent, function()
    if refreshMusicLibrary then
        refreshMusicLibrary()
    end
end)

buttonRow(pages.music, "OPEN MUSIC FOLDER", Theme.bg2, function()
    local fn = execEnv.openfolder or execEnv.openFolder
    if type(fn) == "function" then
        local ok = pcall(fn, MUSIC_FOLDER)
        if ok then
            toast("Đã mở folder " .. MUSIC_FOLDER)
            return
        end
    end
    if copyToClipboard(MUSIC_FOLDER) then
        toast("Đã copy đường dẫn folder — dán vào file manager.")
    else
        toast("Folder: " .. MUSIC_FOLDER)
    end
end)

buttonRow(pages.music, "COPY FOLDER PATH", Theme.bg2, function()
    if copyToClipboard(MUSIC_FOLDER) then
        toast("Đã copy: " .. MUSIC_FOLDER)
    else
        toast("Folder: " .. MUSIC_FOLDER)
    end
end)

local ytHubGroup = collapsible(pages.music, "music hub", true)
toggleRow(ytHubGroup, "Music hub", Config.yt.hub, function(v)
    Config.yt.hub = v
    if musicHub then
        musicHub.Visible = v
        if v then
            applyHubPos()
        end
    end
end)
sliderRow(ytHubGroup, "Volume", 0, 100, Config.yt.volume, "%", function(v)
    Config.yt.volume = v
    if hubSound then
        hubSound.Volume = v / 100
    end
end)
buttonRow(ytHubGroup, "RESET HUB POSITION", Theme.bg2, function()
    Config.yt.hubX = 0.62
    Config.yt.hubY = 0.68
    if musicHub and Config.yt.hub then
        applyHubPos()
    end
end)
note(ytHubGroup,
    "Kéo HUB nhạc để đổi vị trí. File MP3 local phát trực tiếp; lyric LRC chỉ dùng cho track audio ID.", 30)

local ytListGroup = collapsible(pages.music, "playlist", true)
local ytList = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, ytListGroup)
addOrder(ytListGroup, ytList)
new("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, ytList)

ytRefreshPlaylist = function()
    for _, child in ipairs(ytList:GetChildren()) do
        if not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
    if #Config.yt.tracks == 0 then
        local empty = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundTransparency = 1,
            Font = Enum.Font.SourceSans,
            TextSize = 10,
            TextColor3 = Theme.muted,
            Text = "Chưa có track — bấm REFRESH LOCAL FILES hoặc thêm bên dưới.",
        }, ytList)
        empty:SetAttribute("noFontTheme", true)
        return
    end
    for i, song in ipairs(Config.yt.tracks) do
        local active = Config.yt.index == i
        local row = new("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = active and Theme.accent or Theme.bg2,
            BackgroundTransparency = active and 0.25 or 0.45,
            BorderSizePixel = 0,
            LayoutOrder = i,
        }, ytList)
        corner(row, 8)
        local play = new("TextButton", {
            Size = UDim2.new(1, -30, 1, 0),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            BorderSizePixel = 0,
        }, row)
        local name = new("TextLabel", {
            Position = UDim2.fromOffset(8, 1),
            Size = UDim2.new(1, -16, 0, 16),
            BackgroundTransparency = 1,
            Font = Enum.Font.SourceSansSemibold,
            TextSize = 11,
            TextColor3 = Theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = song.title or "Untitled",
        }, play)
        name:SetAttribute("noFontTheme", true)
        local meta = new("TextLabel", {
            Position = UDim2.fromOffset(8, 16),
            Size = UDim2.new(1, -16, 0, 14),
            BackgroundTransparency = 1,
            Font = Enum.Font.SourceSans,
            TextSize = 9,
            TextColor3 = Theme.muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = (song.artist or "?")
                .. ((song.path or "") ~= ""
                    and " · local file"
                    or ((song.id and song.id ~= "") and " · audio" or " · chưa có audio")),
        }, play)
        meta:SetAttribute("noFontTheme", true)
        track(play.Activated:Connect(function()
            if ytPlay then
                ytPlay(i)
            end
        end))
        local del = new("TextButton", {
            Position = UDim2.new(1, -28, 0, 4),
            Size = UDim2.fromOffset(24, 26),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = Theme.muted,
            Text = "×",
            AutoButtonColor = false,
        }, row)
        track(del.Activated:Connect(function()
            if ytDeleteTrack then
                ytDeleteTrack(i)
            end
        end))
    end
end
ytRefreshPlaylist()

local ytAddGroup = collapsible(pages.music, "add audio id", false)
local function ytField(placeholder, height)
    local box = new("TextBox", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = Theme.bg2,
        Font = Enum.Font.SourceSans,
        TextSize = 11,
        TextColor3 = Theme.text,
        PlaceholderText = placeholder,
        PlaceholderColor3 = Theme.muted,
        Text = "",
        TextWrapped = true,
        MultiLine = height > 36,
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
    }, ytAddGroup)
    corner(box, 8)
    tint(box, "BackgroundColor3", "bg2")
    tint(box, "TextColor3", "text")
    box:SetAttribute("noFontTheme", true)
    addOrder(ytAddGroup, box)
    return box
end

local ytAddId = ytField("Audio id (rbxassetid / số)", 32)
local ytAddTitle = ytField("Tên bài", 32)
local ytAddArtist = ytField("Ca sĩ", 32)
local ytAddLyrics = ytField("Lyric (LRC: [00:12.00] câu hát)", 64)
buttonRow(ytAddGroup, "ADD TO QUEUE", Theme.bg2, function()
    if ytAddTrack then
        ytAddTrack({
            id = ytAddId.Text,
            title = ytAddTitle.Text,
            artist = ytAddArtist.Text,
            lyrics = ytAddLyrics.Text,
        })
        ytAddId.Text = ""
        ytAddTitle.Text = ""
        ytAddArtist.Text = ""
        ytAddLyrics.Text = ""
    end
end)
note(ytAddGroup,
    "Cách 2: dán audio ID Roblox (bài bạn có quyền dùng). File .mp3/.ogg/.wav "
    .. "đặt trong BenchUI_Music sẽ được nạp tự động.", 44)



--// music controls
local function fmtTime(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function normalizeAudioId(raw)
    local text = tostring(raw or "")
    text = text:gsub("%s", "")
    if text == "" then
        return ""
    end
    text = text:gsub("rbxassetid://", "")
    text = text:gsub("rbxassetid:", "")
    local digits = text:match("(%d+)")
    if digits then
        return "rbxassetid://" .. digits
    end
    return ""
end

local function currentSong()
    return Config.yt.tracks[Config.yt.index]
end

local lyricCache = { index = -1, text = "", lines = {} }

local function parseLyrics(text)
    local lines = {}
    for raw in tostring(text or ""):gmatch("[^\r\n]+") do
        local mm, ss, frac, body = raw:match("^%s*%[(%d+):(%d+)%.?(%d*)%]%s*(.*)$")
        if mm then
            local t = tonumber(mm) * 60 + tonumber(ss)
            if frac and frac ~= "" then
                t = t + (tonumber("0." .. frac) or 0)
            end
            lines[#lines + 1] = { t = t, text = body }
        else
            local clean = raw:gsub("^%s+", ""):gsub("%s+$", "")
            if clean ~= "" then
                lines[#lines + 1] = { t = nil, text = clean }
            end
        end
    end
    local last = 0
    for _, line in ipairs(lines) do
        if line.t then
            last = line.t
        else
            line.t = last + 6
            last = line.t
        end
    end
    table.sort(lines, function(a, b)
        return a.t < b.t
    end)
    return lines
end

ytUpdateHub = function()
    if not benchAlive then
        return
    end
    local song = currentSong()
    hubTitle.Text = (song and song.title ~= "" and song.title) or "Chưa có nhạc"
    hubArtist.Text = (song and song.artist ~= "" and song.artist) or "Thêm file MP3 ở tab MUSIC"

    local length = 0
    local pos = 0
    if hubSound then
        length = hubSound.TimeLength or 0
        pos = hubSound.TimePosition or 0
    end
    hubTime.Text = fmtTime(pos)
    hubTotal.Text = fmtTime(length)
    local alpha = 0
    if length > 0 then
        alpha = math.clamp(pos / length, 0, 1)
    end
    hubFill.Size = UDim2.new(alpha, 0, 1, 0)
    hubPlay.Text = (hubSound and hubSound.IsPlaying) and "II" or "▶"

    local lyrics = song and song.lyrics or ""
    if lyricCache.index ~= Config.yt.index or lyricCache.text ~= lyrics then
        lyricCache.index = Config.yt.index
        lyricCache.text = lyrics
        lyricCache.lines = parseLyrics(lyrics)
    end

    local cur, nxt
    for i, line in ipairs(lyricCache.lines) do
        if line.t <= pos + 0.05 then
            cur = line
            nxt = lyricCache.lines[i + 1]
        else
            break
        end
    end
    if not cur then
        cur = lyricCache.lines[1]
        nxt = lyricCache.lines[2]
    end
    if cur then
        hubLyric1.Text = cur.text
        hubLyric2.Text = nxt and nxt.text or ""
    elseif song then
        if (song.path or "") ~= "" then
            hubLyric1.Text = "Local MP3 • " .. tostring(song.title or "")
            hubLyric2.Text = "Không cần mạng"
        else
            hubLyric1.Text = "Chưa có lyric — dán LRC ở tab MUSIC."
            hubLyric2.Text = ""
        end
    else
        hubLyric1.Text = ""
        hubLyric2.Text = ""
    end
end

ytPlay = function(i)
    if not benchAlive then
        return
    end
    local n = #Config.yt.tracks
    if n == 0 then
        toast("Playlist trống — thêm track trước.")
        return
    end
    i = math.clamp(tonumber(i) or 1, 1, n)
    Config.yt.index = i
    local song = Config.yt.tracks[i]
    local id = trackAsset and trackAsset(song) or normalizeAudioId(song.id)
    if hubSound then
        pcall(function()
            hubSound:Stop()
        end)
        if id ~= "" then
            hubSound.SoundId = id
            hubSound.Volume = Config.yt.volume / 100
            pcall(function()
                hubSound:Play()
            end)
        else
            hubSound.SoundId = ""
        end
    end
    task.spawn(function()
        ytRefreshPlaylist()
    end)
    ytUpdateHub()
    if id == "" then
        if (song.path or "") ~= "" then
            toast("Không đọc được file MP3 — executor thiếu getcustomasset.")
        else
            toast("Track chưa có audio ID — HUB chỉ hiện lyric.")
        end
    end
    saveSettings()
end

ytTogglePlay = function()
    if not benchAlive then
        return
    end
    local song = currentSong()
    if not song then
        toast("Playlist trống — thêm file hoặc audio ID trước.")
        return
    end
    local id = trackAsset and trackAsset(song) or normalizeAudioId(song.id)
    if id == "" then
        if (song.path or "") ~= "" then
            toast("Không đọc được file MP3 — executor thiếu getcustomasset.")
        else
            toast("Chưa có audio ID Roblox cho track này.")
        end
        return
    end
    if not hubSound then
        return
    end
    if hubSound.SoundId ~= id then
        hubSound.SoundId = id
        hubSound.TimePosition = 0
    end
    if hubSound.IsPlaying then
        hubSound:Pause()
    else
        if hubSound.TimeLength > 0 and hubSound.TimePosition >= hubSound.TimeLength - 0.05 then
            hubSound.TimePosition = 0
        end
        pcall(function()
            hubSound:Play()
        end)
    end
    ytUpdateHub()
end

ytNext = function()
    if not benchAlive then
        return
    end
    local n = #Config.yt.tracks
    if n == 0 then
        return
    end
    ytPlay((Config.yt.index % n) + 1)
end

ytPrev = function()
    if not benchAlive then
        return
    end
    local n = #Config.yt.tracks
    if n == 0 then
        return
    end
    ytPlay(((Config.yt.index - 2) % n) + 1)
end

ytSeek = function(alpha)
    if not benchAlive then
        return
    end
    if not hubSound or hubSound.TimeLength <= 0 then
        toast("Chưa có audio để tua.")
        return
    end
    hubSound.TimePosition = math.clamp(alpha, 0, 1) * hubSound.TimeLength
    ytUpdateHub()
end

ytAddTrack = function(t)
    if not benchAlive or type(t) ~= "table" then
        return
    end
    local title = tostring(t.title or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if title == "" then
        title = "Untitled"
    end
    local wasEmpty = #Config.yt.tracks == 0
    Config.yt.tracks[#Config.yt.tracks + 1] = {
        id = normalizeAudioId(t.id),
        path = "",
        kind = "id",
        title = title,
        artist = tostring(t.artist or ""),
        lyrics = tostring(t.lyrics or ""),
    }
    if wasEmpty then
        Config.yt.index = 1
    end
    ytRefreshPlaylist()
    ytUpdateHub()
    toast("Đã thêm: " .. title)
    saveSettings()
end

ytDeleteTrack = function(i)
    if not benchAlive or not Config.yt.tracks[i] then
        return
    end
    local wasCurrent = Config.yt.index == i
    if i < Config.yt.index then
        Config.yt.index = Config.yt.index - 1
    end
    table.remove(Config.yt.tracks, i)
    if #Config.yt.tracks == 0 then
        Config.yt.index = 1
    elseif Config.yt.index > #Config.yt.tracks then
        Config.yt.index = #Config.yt.tracks
    end
    if wasCurrent and hubSound then
        pcall(function()
            hubSound:Stop()
        end)
        hubSound.SoundId = ""
    end
    ytRefreshPlaylist()
    ytUpdateHub()
    saveSettings()
end

local function ensureMusicFolder()
    local make = execEnv.makefolder or makefolder
    if type(make) == "function" then
        pcall(make, MUSIC_FOLDER)
    end
    local wf = execEnv.writefile or writefile
    if type(wf) == "function" then
        pcall(wf, MUSIC_FOLDER .. "/README.txt",
            "Thả file .mp3 / .ogg / .wav vào folder này.\n"
            .. "Mở tab MUSIC trong Bench UI và bấm REFRESH LOCAL FILES.\n")
    end
end

local function scanMusicFiles()
    local list = execEnv.listfiles or listfiles
    if type(list) ~= "function" then
        return nil
    end
    local ok, files = pcall(list, MUSIC_FOLDER)
    if not ok or type(files) ~= "table" then
        return {}
    end
    local out = {}
    for _, raw in ipairs(files) do
        local path = tostring(raw)
        local lower = string.lower(path)
        if lower:match("%.mp3$") or lower:match("%.ogg$") or lower:match("%.wav$") then
            local name = path:match("([^/\\]+)$") or path
            local title = name:gsub("%.[^%.]+$", "")
            out[#out + 1] = { path = path, title = title }
        end
    end
    table.sort(out, function(a, b)
        return string.lower(a.title) < string.lower(b.title)
    end)
    return out
end

local function fileAsset(path)
    local fn = execEnv.getcustomasset or execEnv.getsynasset
        or execEnv.get_custom_asset
    if type(fn) ~= "function" then
        fn = getcustomasset or getsynasset
    end
    if type(fn) == "function" then
        local ok, asset = pcall(fn, path)
        if ok and type(asset) == "string" and asset ~= "" then
            return asset
        end
    end
    return nil
end

trackAsset = function(song)
    if type(song) ~= "table" then
        return ""
    end
    if (song.path or "") ~= "" then
        return fileAsset(song.path) or ""
    end
    return normalizeAudioId(song.id)
end

refreshMusicLibrary = function(silent)
    ensureMusicFolder()
    local files = scanMusicFiles()
    if not files then
        if ytLibStatus then
            ytLibStatus.Text = "Executor không hỗ trợ listfiles — dùng audio ID bên dưới."
        end
        if not silent then
            toast("Executor không hỗ trợ listfiles.")
        end
        return
    end

    local oldSong = Config.yt.tracks[Config.yt.index]
    local oldPath = oldSong and (oldSong.path or "") or ""
    local oldId = oldSong and (oldSong.id or "") or ""
    local oldTitle = oldSong and (oldSong.title or "") or ""

    local manual = {}
    for _, t in ipairs(Config.yt.tracks) do
        if (t.path or "") == "" then
            manual[#manual + 1] = t
        end
    end

    local tracks = {}
    for _, f in ipairs(files) do
        tracks[#tracks + 1] = {
            id = "",
            path = f.path,
            kind = "file",
            title = f.title,
            artist = "local file",
            lyrics = "",
        }
    end
    for _, t in ipairs(manual) do
        tracks[#tracks + 1] = t
    end
    Config.yt.tracks = tracks

    local found = false
    for i, t in ipairs(tracks) do
        if oldPath ~= "" and t.path == oldPath then
            Config.yt.index = i
            found = true
            break
        elseif oldPath == "" and oldId ~= "" and t.id == oldId then
            Config.yt.index = i
            found = true
            break
        elseif oldPath == "" and oldId == "" and oldTitle ~= ""
            and t.title == oldTitle then
            Config.yt.index = i
            found = true
            break
        end
    end
    if not found then
        Config.yt.index = 1
        if hubSound then
            pcall(function()
                hubSound:Stop()
            end)
            hubSound.SoundId = ""
        end
    end

    ytRefreshPlaylist()
    ytUpdateHub()
    if ytLibStatus then
        ytLibStatus.Text = string.format(
            "%d file local · %d track tổng · %s",
            #files,
            #tracks,
            MUSIC_FOLDER
        )
    end
    if not silent then
        if #files == 0 then
            toast("Không thấy file .mp3/.ogg/.wav trong " .. MUSIC_FOLDER)
        else
            toast("Đã nạp " .. #files .. " file local.")
        end
    end
    saveSettings()
end

ensureMusicFolder()
refreshMusicLibrary(true)

ytUpdateHub()

ui.cosPreview = cosPreview
ui.cosPreviewCam = cosPreviewCam
ui.audioId = normalizeAudioId
ui.trackAsset = trackAsset
ui.refreshMusicLibrary = refreshMusicLibrary
ui.musicFolder = MUSIC_FOLDER
ui.refreshCosCards = refreshCosCards
ui.refreshCosThumbs = refreshCosThumbs
ui.renderCosControls = renderCosControls
ui.hubArtGrad = hubArtGrad
ui.ytNext = ytNext
ui.ytTogglePlay = ytTogglePlay
ui.toast = toast
end

--// GUI page
section(pages.gui, "custom gui")
cycleRow(pages.gui, "Font", (function()
    local names = {}
    for i, f in ipairs(FONTS) do
        names[i] = f.name
    end
    return names
end)(), Config.gui.font, function(i)
    Config.gui.font = i
    applyTheme()
end)

local presetRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, pages.gui)
addOrder(pages.gui, presetRow)

local PRESETS = {
    { accent = Color3.fromRGB(0, 170, 255), bg = Color3.fromRGB(18, 19, 23), border = Color3.fromRGB(44, 47, 55) },
    { accent = Color3.fromRGB(168, 96, 255), bg = Color3.fromRGB(20, 16, 30), border = Color3.fromRGB(58, 44, 78) },
    { accent = Color3.fromRGB(255, 72, 96),  bg = Color3.fromRGB(24, 14, 18), border = Color3.fromRGB(70, 36, 44) },
    { accent = Color3.fromRGB(64, 230, 140), bg = Color3.fromRGB(12, 22, 18), border = Color3.fromRGB(36, 62, 50) },
    { accent = Color3.fromRGB(235, 235, 245), bg = Color3.fromRGB(14, 14, 16), border = Color3.fromRGB(60, 60, 68) },
}

for i, preset in ipairs(PRESETS) do
    local btn = new("TextButton", {
        Size = UDim2.new(0.2, -6, 1, 0),
        Position = UDim2.new((i - 1) * 0.2, 0, 0, 0),
        BackgroundColor3 = preset.accent,
        AutoButtonColor = false,
        Text = "",
        BorderSizePixel = 0,
    }, presetRow)
    corner(btn, 8)
    track(btn.Activated:Connect(function()
        Config.gui.accent = preset.accent
        Config.gui.bg = preset.bg
        Config.gui.border = preset.border
        applyTheme()
    end))
end

colorPicker(pages.gui, "Accent", Config.gui, "accent", function()
    applyTheme()
end)
colorPicker(pages.gui, "Background", Config.gui, "bg", function()
    applyTheme()
end)
colorPicker(pages.gui, "Border color", Config.gui, "border", function()
    applyTheme()
end)

sliderRow(pages.gui, "Border width", 0, 6, Config.gui.borderWidth, "px", function(v)
    Config.gui.borderWidth = v
    applyTheme()
end)
sliderRow(pages.gui, "Corner", 0, 30, Config.gui.corner, "px", function(v)
    Config.gui.corner = v
    applyTheme()
end)
sliderRow(pages.gui, "Panel opacity", 0, 100, math.floor((1 - Config.gui.transparency) * 100), "%", function(v)
    Config.gui.transparency = 1 - v / 100
    applyTheme()
end)
sliderRow(pages.gui, "Panel scale", 55, 110, math.floor((Config.gui.scale or 1) * 100), "%", function(v)
    Config.gui.scale = v / 100
    panelScale.Scale = Config.gui.scale
end)
note(pages.gui,
    "Panel scale thu nhỏ / phóng to toàn bộ menu. Visual ratio 4:3 thêm "
    .. "thanh đen để hạ màn hình về đúng tỷ lệ.", 28)

cycleRow(pages.gui, "Fog enabled", { "Off", "On" }, Config.misc.fogEnabled and 2 or 1, function(v)
    Config.misc.fogEnabled = v == 2
end)
cycleRow(pages.gui, "Third Person", { "Off", "On" }, Config.misc.thirdPerson and 2 or 1, function(v)
    Config.misc.thirdPerson = v == 2
end)
cycleRow(pages.gui, "God mode", { "Off", "On" }, Config.misc.godMode and 2 or 1, function(v)
    Config.misc.godMode = v == 2
end)
cycleRow(pages.gui, "Infinite ammo", { "Off", "On" }, Config.misc.infiniteAmmo and 2 or 1, function(v)
    Config.misc.infiniteAmmo = v == 2
end)
cycleRow(pages.gui, "Anti-Aim Detect", { "Off", "On" }, Config.misc.antiAimDetect and 2 or 1, function(v)
    end)
toggleRow(pages.gui, "NoClip", Config.misc.noclip, function(v)
    Config.misc.noclip = v
end)
sliderRow(pages.gui, "FOV Override", 50, 120, math.clamp(Config.misc.fovOverrides.default or 70, 50, 120), "", function(v)
    Config.misc.fovOverrides.default = v
end)
textInputRow(pages.gui, "Image id", "rbxassetid", Config.gui.imageId, function(text)
    Config.gui.imageId = text
    applyTheme()
end)
sliderRow(pages.gui, "Image fade", 0, 100, math.floor((1 - Config.gui.imageTransparency) * 100), "%", function(v)
    Config.gui.imageTransparency = 1 - v / 100
    applyTheme()
end)

section(pages.gui, "custom crosshair")
toggleRow(pages.gui, "Crosshair", Config.crosshair.enabled, function(v)
    Config.crosshair.enabled = v
    ui.updateCrosshair()
end)
textInputRow(pages.gui, "Image id", "rbxassetid or id", Config.crosshair.imageId, function(text)
    Config.crosshair.imageId = text
    ui.updateCrosshair()
end)
sliderRow(pages.gui, "Size", 8, 300, Config.crosshair.size, "px", function(v)
    Config.crosshair.size = v
    ui.updateCrosshair()
end)
sliderRow(pages.gui, "Rotation", 0, 360, math.floor(Config.crosshair.rotation % 360), "°", function(v)
    Config.crosshair.rotation = v
    ui.updateCrosshair()
end)
sliderRow(pages.gui, "Spin", 0, 720, Config.crosshair.spin, " deg/s", function(v)
    Config.crosshair.spin = v
    ui.updateCrosshair()
end)
toggleRow(pages.gui, "Rainbow", Config.crosshair.rainbow, function(v)
    Config.crosshair.rainbow = v
    ui.updateCrosshair()
end)
colorPicker(pages.gui, "Crosshair color", Config.crosshair, "color", function()
    ui.updateCrosshair()
end)
sliderRow(pages.gui, "Opacity", 0, 100, math.floor((1 - Config.crosshair.transparency) * 100), "%", function(v)
    Config.crosshair.transparency = 1 - v / 100
    ui.updateCrosshair()
end)
note(pages.gui,
    "Dan ID anh Roblox (chi so hoac rbxassetid://...) de thay tam ngam. "
    .. "Neu bo trong se dung tam ngam 4 canh mac dinh. Size / Rotation / "
    .. "Spin / Rainbow deu chinh truc tiep tren man hinh.", 44)

buttonRow(pages.gui, "RESET GUI", Color3.fromRGB(40, 32, 20), function()
    Config.gui.font = 1
    Config.gui.accent = Color3.fromRGB(0, 170, 255)
    Config.gui.bg = Color3.fromRGB(18, 19, 23)
    Config.gui.border = Color3.fromRGB(44, 47, 55)
    Config.gui.borderWidth = 1
    Config.gui.corner = 16
    Config.gui.transparency = 0
    Config.gui.imageId = ""
    Config.gui.imageTransparency = 0.85
    Config.gui.scale = 1
    panelScale.Scale = 1
    Config.yt.volume = 60
    Config.yt.autoPlay = false
    Config.yt.loop = false
    Config.yt.startTime = 0
    if hubSound then
        hubSound.Volume = 0.6
    end
    applyTheme()
end)

local backupGroup = collapsible(pages.gui, "settings backup", false)
note(backupGroup,
    "Tự động lưu mỗi 5 giây và khi unload. File BenchUI_settings.json nằm trong "
    .. "thư mục executor; nếu executor không có writefile thì lưu vào getgenv(). "
    .. "Bấm EXPORT rồi copy JSON để backup thủ công. Sau khi IMPORT, chạy lại "
    .. "script để đồng bộ toàn bộ slider / toggle.", 58)
note(pages.gui,
    "Misc: Third Person xoay camera sau nhân, NoClip vô hình qua vật. "
    .. "FOV Override thay đổi perspective. Volume max 200 ở tab MUSIC.", 58)
note(pages.gui,
    "Fog: Bật/tắt sương mù không gian. God mode: Chế độ vô敵. Infinite ammo: Tấn công vô hạn.", 58)
note(pages.gui,
    "FPS: Hien thi frame rate. Moon phase: Hien thi thoi gian tu nhien. " ..
    "Rainbow speed: Toc do xoay cua cac chat rainbow.", 58)
note(pages.gui,
    "Anti-Aim Detect: Phát hiện và chống Anti-Aim bot. Đã bật sẽ làm mục tiêu khó boc hơn.", 58)

local backupBox = new("TextBox", {
    Size = UDim2.new(1, 0, 0, 92),
    BackgroundColor3 = Theme.bg2,
    Font = Enum.Font.Code,
    TextSize = 9,
    TextColor3 = Theme.text,
    PlaceholderText = "Dán JSON settings vào đây rồi bấm IMPORT...",
    PlaceholderColor3 = Theme.muted,
    Text = "",
    TextWrapped = true,
    MultiLine = true,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, backupGroup)
corner(backupBox, 8)
tint(backupBox, "BackgroundColor3", "bg2")
tint(backupBox, "TextColor3", "text")
backupBox:SetAttribute("noFontTheme", true)
addOrder(backupGroup, backupBox)

buttonRow(backupGroup, "EXPORT TO BOX + COPY", Theme.bg2, function()
    local encoded = saveSettings()
    if encoded then
        backupBox.Text = encoded
        if copyToClipboard(encoded) then
            if ui.toast then
                ui.toast("Đã export và copy settings.")
            end
        elseif ui.toast then
            ui.toast("Đã export — copy từ ô JSON.")
        end
    elseif ui.toast then
        ui.toast("Không encode được settings.")
    end
end)

buttonRow(backupGroup, "IMPORT FROM BOX", Theme.bg2, function()
    local raw = backupBox.Text
    if raw == "" then
        if ui.toast then
            ui.toast("Ô JSON đang trống.")
        end
        return
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if ok and type(data) == "table" then
        local okApply, applied = pcall(applySettingsData, data)
        if okApply and applied then
            if ui.toast then
                ui.toast("Đã khôi phục settings.")
            end
        elseif ui.toast then
            ui.toast("Settings không hợp lệ.")
        end
    elseif ui.toast then
        ui.toast("JSON không hợp lệ.")
    end
end)

buttonRow(backupGroup, "COPY CURRENT SETTINGS", Theme.bg2, function()
    local encoded = saveSettings()
    if encoded and copyToClipboard(encoded) then
        if ui.toast then
            ui.toast("Đã copy settings.")
        end
    elseif ui.toast then
        ui.toast("Executor không hỗ trợ clipboard — dùng EXPORT.")
    end
end)


--// theme application
applyTheme = function()
    syncTheme()

    for _, entry in ipairs(themed) do
        local inst = entry.inst
        if inst and inst.Parent then
            pcall(function()
                inst[entry.prop] = Theme[entry.key]
            end)
        end
    end

    panel.BackgroundColor3 = Theme.bg
    panel.BackgroundTransparency = Config.gui.transparency

    for _, d in ipairs(gui:GetDescendants()) do
        if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox"))
            and not d:GetAttribute("noFontTheme") then
            pcall(function()
                d.Font = FONTS[Config.gui.font].font
            end)
        end
    end

    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("UICorner") and d:GetAttribute("themedCorner") then
            d.CornerRadius = UDim.new(0, Config.gui.corner)
        end
        if d:IsA("UIStroke") and d:GetAttribute("themedStroke") then
            d.Color = Theme.stroke
            d.Thickness = Config.gui.borderWidth
        end
    end

    local grad = header:FindFirstChildOfClass("UIGradient")
    if grad then
        grad.Color = ColorSequence.new(Theme.accent, Theme.bg2)
    end
    local iconGrad = icon:FindFirstChildOfClass("UIGradient")
    if iconGrad then
        iconGrad.Color = ColorSequence.new(Theme.accent, Theme.accent:Lerp(Color3.new(1, 1, 1), 0.35))
    end

    local id = string.gsub(Config.gui.imageId or "", "%s", "")
    id = string.gsub(id, "rbxassetid://", "")
    id = string.gsub(id, "rbxassetid:", "")
    if id ~= "" then
        panelImage.Image = "rbxassetid://" .. id
        panelImage.ImageTransparency = Config.gui.imageTransparency
    else
        panelImage.Image = ""
        panelImage.ImageTransparency = 1
    end

    for _, entry in ipairs(colorSwatches) do
        if entry.swatch and entry.swatch.Parent then
            entry.swatch.BackgroundColor3 = entry.target[entry.field]
        end
    end

    if musicHub then
        local musicGrad = musicHub:FindFirstChildOfClass("UIGradient")
        if musicGrad then
            musicGrad.Color = ColorSequence.new(
                Color3.fromRGB(118, 70, 220),
                Theme.bg
            )
        end
    end
    if ui.hubArtGrad then
        ui.hubArtGrad.Color = ColorSequence.new(
            Color3.fromRGB(150, 95, 250),
            Color3.fromRGB(78, 38, 160)
        )
    end
    if ui.refreshCosCards then
        pcall(ui.refreshCosCards)
    end
    if ytRefreshPlaylist then
        pcall(ytRefreshPlaylist)
    end

    selectTab(activeTab)
end

--// panel behaviour
local function setPanel(open)
    if open then
        panel.Visible = true
        panelScale.Scale = (Config.gui.scale or 1) * 0.88
        TweenService:Create(
            panelScale,
            TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Scale = Config.gui.scale or 1 }
        ):Play()
    else
        panel.Visible = false
    end
end

local function clampToScreen(frame)
    local pos = frame.Position
    local size = frame.AbsoluteSize
    local s = viewport()
    frame.Position = UDim2.fromOffset(
        math.clamp(pos.X.Offset, 0, math.max(0, s.X - size.X)),
        math.clamp(pos.Y.Offset, 0, math.max(0, s.Y - size.Y))
    )
end

local function draggable(frame, handle, onTap)
    local dragging, startInput, startPos, moved = false, nil, nil, 0

    track(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = frame.Position
            moved = 0
        end
    end))

    track(UIS.InputChanged:Connect(function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - startInput
            moved = math.max(moved, delta.Magnitude)
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))

    track(UIS.InputEnded:Connect(function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            clampToScreen(frame)
            if onTap and moved < 8 then
                onTap()
            end
        end
    end))
end

draggable(icon, icon, function()
    setPanel(not panel.Visible)
end)
draggable(panel, header)

track(closeBtn.Activated:Connect(function()
    setPanel(false)
end))

selectTab("info")
applyTheme()
setPanel(false)

--// esp
local espCache = {}
local currentTarget = nil

local function rainbowColor(base, speed, offset)
    if not Config.esp.rainbow then
        return base
    end
    local h = (tick() * (speed or 0.15) + (offset or 0)) % 1
    return Color3.fromHSV(h, 0.85, 1)
end

local function setLine(line, a, b, thickness)
    local dx, dy = b.X - a.X, b.Y - a.Y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 2 then
        line.Visible = false
        return
    end
    line.Visible = true
    line.Position = UDim2.fromOffset((a.X + b.X) * 0.5, (a.Y + b.Y) * 0.5)
    line.Size = UDim2.fromOffset(len, thickness or 2.0)
    line.Rotation = math.deg(math.atan2(dy, dx))
end

local CORNER_DEFS = {
    { cx = 0, cy = 0 }, { cx = 1, cy = 0 },
    { cx = 0, cy = 1 }, { cx = 1, cy = 1 },
}

local function createEsp(player)
    if player == LocalPlayer or espCache[player] then
        return
    end

    local holder = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
    }, espGui)

    local box = new("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
    }, holder)
    local boxStroke = new("UIStroke", { Color = Config.esp.color, Thickness = 1.5 }, box)
    local boxGrad = new("UIGradient", {
        Color = ColorSequence.new(Config.esp.color, Config.esp.targetColor),
        Rotation = 90,
        Enabled = false,
    }, boxStroke)

    local corners = {}
    for _, def in ipairs(CORNER_DEFS) do
        for k = 1, 2 do
            corners[#corners + 1] = {
                frame = new("Frame", {
                    BackgroundColor3 = Config.esp.color,
                    BorderSizePixel = 0,
                    Visible = false,
                }, holder),
                cx = def.cx,
                cy = def.cy,
                horizontal = (k == 1),
            }
        end
    end

    local headDot = new("Frame", {
        Size = UDim2.fromOffset(4, 4),
        BackgroundColor3 = Config.esp.color,
        BorderSizePixel = 0,
        Visible = false,
    }, holder)
    corner(headDot, 2)

    local tracer = new("Frame", {
        BackgroundColor3 = Config.esp.color,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Visible = false,
    }, holder)

    local nameLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.text,
        TextStrokeTransparency = 0.35,
        AnchorPoint = Vector2.new(0.5, 1),
        Size = UDim2.fromOffset(240, 14),
        Visible = false,
    }, holder)

    local distLabel = new("TextLabel", {
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.muted,
        TextStrokeTransparency = 0.5,
        AnchorPoint = Vector2.new(0.5, 0),
        Size = UDim2.fromOffset(240, 14),
        Visible = false,
    }, holder)

    local healthBg = new("Frame", {
        BackgroundColor3 = Color3.fromRGB(10, 11, 14),
        BorderSizePixel = 0,
        Visible = false,
    }, holder)
    corner(healthBg, 2)

    local healthFill = new("Frame", {
        BackgroundColor3 = Color3.fromRGB(80, 220, 120),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
    }, healthBg)
    corner(healthFill, 2)

    local lines = {}
    for i = 1, 12 do
        lines[i] = new("Frame", {
            BackgroundColor3 = Config.esp.color,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Visible = false,
        }, holder)
        lines[i].Stroke = new("UIStroke", {
            Color = Config.esp.color,
            Thickness = 1,
            Transparency = 0.45,
        }, lines[i])
    end

    espCache[player] = {
        holder = holder,
        box = box,
        boxStroke = boxStroke,
        boxGrad = boxGrad,
        corners = corners,
        headDot = headDot,
        tracer = tracer,
        name = nameLabel,
        dist = distLabel,
        healthBg = healthBg,
        healthFill = healthFill,
        lines = lines,
        offset = (player.UserId % 100) / 100,
    }
end

local function hideLines(ui)
    for i = 1, 12 do
        ui.lines[i].Visible = false
    end
end

local function updateEsp()
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local screen = cam.ViewportSize

    for player, ui in pairs(espCache) do
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        local alive = char ~= nil
            and hum ~= nil
            and hum.Health > 0
            and root ~= nil
            and head ~= nil

        if not alive then
            ui.holder.Visible = false
        else
            local top = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
            local bottom = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.6, 0))
            local h = bottom.Y - top.Y

            if top.Z <= 0 or bottom.Z <= 0 or h < 8 then
                ui.holder.Visible = false
            else
                ui.holder.Visible = true

                local col = rainbowColor(Config.esp.color, 0.15, ui.offset)
                local w = h * 0.52
                local cx = (top.X + bottom.X) * 0.5
                local left = cx - w * 0.5
                local right = left + w
                local boxTop = top.Y
                local boxBottom = top.Y + h
                local style = Config.esp.style

                local showBox = Config.esp.box2d and (style == 1 or style == 3 or style == 4)
                ui.box.Visible = showBox
                if showBox then
                    ui.box.Position = UDim2.fromOffset(left, boxTop)
                    ui.box.Size = UDim2.fromOffset(w, h)
                    ui.boxStroke.Color = col
                    ui.boxStroke.Thickness = style == 4 and 2 or 1.5
                    ui.boxGrad.Enabled = style == 4
                    ui.boxGrad.Color = ColorSequence.new(
                        col,
                        rainbowColor(Config.esp.targetColor, 0.15, ui.offset + 0.5)
                    )
                end

                local showCorners = Config.esp.box2d and (style == 2 or style == 3)
                if showCorners then
                    local len = math.clamp(w * 0.24, 6, 18)
                    for _, c in ipairs(ui.corners) do
                        local f = c.frame
                        f.Visible = true
                        f.BackgroundColor3 = col
                        if c.horizontal then
                            f.Size = UDim2.fromOffset(len, 2)
                            f.Position = UDim2.fromOffset(
                                c.cx == 0 and left or right - len,
                                c.cy == 0 and boxTop or boxBottom - 2
                            )
                        else
                            f.Size = UDim2.fromOffset(2, len)
                            f.Position = UDim2.fromOffset(
                                c.cx == 0 and left or right - 2,
                                c.cy == 0 and boxTop or boxBottom - len
                            )
                        end
                    end
                else
                    for _, c in ipairs(ui.corners) do
                        c.frame.Visible = false
                    end
                end

                ui.headDot.Visible = Config.esp.box2d
                if Config.esp.box2d then
                    ui.headDot.Position = UDim2.fromOffset(cx - 2, top.Y - 5)
                    ui.headDot.BackgroundColor3 = col
                end

                ui.tracer.Visible = Config.esp.tracer
                if Config.esp.tracer then
                    local a = Vector2.new(screen.X * 0.5, screen.Y)
                    local b = Vector2.new(cx, boxBottom)
                    local dx, dy = b.X - a.X, b.Y - a.Y
                    local len = math.sqrt(dx * dx + dy * dy)
                    if len > 2 then
                        ui.tracer.Position = UDim2.fromOffset((a.X + b.X) * 0.5, (a.Y + b.Y) * 0.5)
                        ui.tracer.Size = UDim2.fromOffset(len, 1)
                        ui.tracer.Rotation = math.deg(math.atan2(dy, dx))
                        ui.tracer.BackgroundColor3 = col
                    else
                        ui.tracer.Visible = false
                    end
                end

                ui.name.Visible = Config.esp.name
                ui.name.Text = player.Name
                ui.name.Position = UDim2.fromOffset(cx, boxTop - 3)
                ui.name.TextColor3 = col

                local dist = (cam.CFrame.Position - root.Position).Magnitude
                ui.dist.Visible = Config.esp.distance
                ui.dist.Text = string.format("%d m", math.floor(dist + 0.5))
                ui.dist.Position = UDim2.fromOffset(cx, boxBottom + 3)
                ui.dist.TextColor3 = Theme.muted

                local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                ui.healthBg.Visible = Config.esp.health
                ui.healthBg.Position = UDim2.fromOffset(left - 6, boxTop)
                ui.healthBg.Size = UDim2.fromOffset(3, h)
                ui.healthFill.Size = UDim2.new(1, 0, hp, 0)
                ui.healthFill.Position = UDim2.new(0, 0, 1 - hp, 0)
                ui.healthFill.BackgroundColor3 =
                    Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(80, 220, 120), hp)

                if Config.esp.box3d then
                    local ok, bcf, bsize = pcall(char.GetBoundingBox, char)
                    if ok and bcf and bsize then
                        local pts = {}
                        local depth = {}
                        local valid = true
                        for i = 1, 8 do
                            local sx = (i % 2 == 0) and 0.5 or -0.5
                            local sy = (math.floor(i / 2) % 2 == 0) and 0.5 or -0.5
                            local sz = (math.floor(i / 4) % 2 == 0) and 0.5 or -0.5
                            local world = bcf * Vector3.new(
                                bsize.X * sx, bsize.Y * sy, bsize.Z * sz
                            )
                            local sp = cam:WorldToViewportPoint(world)
                            if sp.Z <= 0 then
                                valid = false
                                break
                            end
                            pts[i] = Vector2.new(sp.X, sp.Y)
                            depth[i] = sp.Z
                        end
                        if valid then
                            local dark = Color3.fromRGB(6, 8, 14)
                            for idx, edge in ipairs(EDGES) do
                                local line = ui.lines[idx]
                                local d = (depth[edge[1]] + depth[edge[2]]) * 0.5
                                local far = math.clamp((d - 14) / 150, 0, 1)
                                line.BackgroundColor3 = col:Lerp(dark, far * 0.6)
                                line.BackgroundTransparency = far * 0.45
                                if line.Stroke then
                                    line.Stroke.Color = col:Lerp(dark, far * 0.4)
                                    line.Stroke.Transparency = 0.3 + far * 0.5
                                end
                                setLine(
                                    line,
                                    pts[edge[1]],
                                    pts[edge[2]],
                                    2.6 - far * 1.3
                                )
                            end
                        else
                            hideLines(ui)
                        end
                    else
                        hideLines(ui)
                    end
                else
                    hideLines(ui)
                end
            end
        end
    end
end

--// target fx
local targetHighlight = new("Highlight", {
    FillColor = Config.esp.targetColor,
    OutlineColor = Color3.new(1, 1, 1),
    FillTransparency = 0.65,
    OutlineTransparency = 0,
    DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
    Enabled = false,
}, workspace)

local reticle = new("Frame", {
    Size = UDim2.fromOffset(52, 52),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
}, espGui)
local reticleScale = new("UIScale", { Scale = 1 }, reticle)

local function bracket(sx, sy)
    local hx = sx > 0 and 1 or 0
    local hy = sy > 0 and 1 or 0
    new("Frame", {
        Size = UDim2.fromOffset(14, 2),
        Position = UDim2.new(hx, sx > 0 and -14 or 0, hy, sy > 0 and -2 or 0),
        BackgroundColor3 = Config.esp.targetColor,
        BorderSizePixel = 0,
    }, reticle)
    new("Frame", {
        Size = UDim2.fromOffset(2, 14),
        Position = UDim2.new(hx, sx > 0 and -2 or 0, hy, sy > 0 and -14 or 0),
        BackgroundColor3 = Config.esp.targetColor,
        BorderSizePixel = 0,
    }, reticle)
end
bracket(-1, -1)
bracket(1, -1)
bracket(-1, 1)
bracket(1, 1)

local reticleDot = new("Frame", {
    Size = UDim2.fromOffset(3, 3),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
}, reticle)
corner(reticleDot, 2)

local reticleDots = {}
for i = 1, 3 do
    local dot = new("Frame", {
        Size = UDim2.fromOffset(4, 4),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(26, 26),
        BackgroundColor3 = Config.esp.targetColor,
        BorderSizePixel = 0,
    }, reticle)
    corner(dot, 2)
    reticleDots[i] = dot
end

local pulseRing = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(40, 40),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
}, espGui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, pulseRing)
local ringStroke = new("UIStroke", {
    Color = Config.esp.targetColor,
    Thickness = 2,
    Transparency = 0.3,
}, pulseRing)

local targetTag = new("TextLabel", {
    Size = UDim2.fromOffset(120, 14),
    AnchorPoint = Vector2.new(0.5, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 11,
    TextColor3 = Config.esp.targetColor,
    TextStrokeTransparency = 0.2,
    Text = "TARGET",
    Visible = false,
}, espGui)

local function updateTargetFx()
    local target = currentTarget
    local col = Config.esp.targetColor
    if target and target.Parent then
        if Config.esp.targetHighlight then
            targetHighlight.Adornee = target.Parent
            targetHighlight.Enabled = true
            targetHighlight.FillColor = col
            targetHighlight.FillTransparency = 0.55 + 0.2 * math.sin(tick() * 6)
            targetHighlight.OutlineColor = col:Lerp(Color3.new(1, 1, 1), 0.6)
        else
            targetHighlight.Enabled = false
        end

        local head = target.Parent:FindFirstChild("Head") or target
        local cam = workspace.CurrentCamera
        local sp = cam and cam:WorldToViewportPoint(head.Position) or Vector3.zero

        if Config.esp.reticle and sp.Z > 0 then
            reticle.Visible = true
            reticle.Position = UDim2.fromOffset(sp.X, sp.Y)
            local spin = Config.esp.targetSpin or 0
            reticle.Rotation = (tick() * spin) % 360
            for i, dot in ipairs(reticleDots) do
                local ang = tick() * spin * 1.7 + (i - 1) * (math.pi * 2 / 3)
                dot.Position = UDim2.fromOffset(
                    26 + math.cos(ang) * 21,
                    26 + math.sin(ang) * 21
                )
            end
            reticleScale.Scale = 0.92 + 0.1 * math.sin(tick() * 7)
            for _, child in ipairs(reticle:GetChildren()) do
                if child:IsA("Frame") then
                    child.BackgroundColor3 = col
                end
            end
        else
            reticle.Visible = false
        end

        local root = target.Parent:FindFirstChild("HumanoidRootPart")
        if root and sp.Z > 0 then
            local feet = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.8, 0))
            if feet.Z > 0 then
                pulseRing.Visible = true
                local pulse = 1 + 0.25 * math.sin(tick() * 5)
                local size = 46 * pulse
                pulseRing.Position = UDim2.fromOffset(feet.X, feet.Y)
                pulseRing.Size = UDim2.fromOffset(size, size * 0.4)
                ringStroke.Color = col
                ringStroke.Transparency = 0.2 + 0.3 * math.sin(tick() * 5)
            else
                pulseRing.Visible = false
            end
        else
            pulseRing.Visible = false
        end

        if Config.esp.reticle and sp.Z > 0 then
            targetTag.Visible = true
            targetTag.Position = UDim2.fromOffset(sp.X, sp.Y - 32)
            targetTag.TextColor3 = col
        else
            targetTag.Visible = false
        end
    else
        targetHighlight.Enabled = false
        reticle.Visible = false
        pulseRing.Visible = false
        targetTag.Visible = false
    end
end

--// aim
local mouse = LocalPlayer:GetMouse()
local silentTarget = nil
local silentReady = false
local silentOld = nil

local function installSilent()
    if silentReady then
        return true
    end
    if not (hookmetamethod and getrawmetatable) then
        return false
    end
    pcall(function()
        local old
        old = hookmetamethod(game, "__index", function(self, key)
            if self == mouse and silentTarget and silentTarget.Parent then
                if key == "Hit" then
                    return CFrame.new(silentTarget.Position)
                elseif key == "Target" then
                    return silentTarget
                elseif key == "UnitRay" then
                    local cam = workspace.CurrentCamera
                    local origin = cam.CFrame.Position
                    return Ray.new(origin, (silentTarget.Position - origin).Unit)
                elseif key == "Origin" then
                    return workspace.CurrentCamera.CFrame.Position
                end
            end
            return old(self, key)
        end)
        silentOld = old
        silentReady = true
    end)
    return silentReady
end

local function isBlocked(part, char)
    local cam = workspace.CurrentCamera
    if not cam then
        return false
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = {}
    if LocalPlayer.Character then
        filter[#filter + 1] = LocalPlayer.Character
    end
    if char then
        filter[#filter + 1] = char
    end
    params.FilterDescendantsInstances = filter
    local origin = cam.CFrame.Position
    return workspace:Raycast(origin, part.Position - origin, params) ~= nil
end

local function partOf(char)
    if not char then
        return nil
    end
    local name = AIM_PARTS[Config.aim.part] or "Head"
    local part = char:FindFirstChild(name)
    if part and part:IsA("BasePart") then
        return part
    end
    part = char:FindFirstChild("Head")
    if part and part:IsA("BasePart") then
        return part
    end
    return char:FindFirstChild("HumanoidRootPart")
end

local aimSwipeOffset = Vector2.zero
local aimSwipeActive = false
local aimSwipeLast = nil

local function findTarget()
    local cam = workspace.CurrentCamera
    if not cam then
        return nil
    end
    local swX, swY = 0, 0
    if Config.aim.mode == 4 then
        swX, swY = aimSwipeOffset.X, aimSwipeOffset.Y
    end
    local center = Vector2.new(
        cam.ViewportSize.X * 0.5 + swX,
        cam.ViewportSize.Y * 0.5 + swY
    )
    local best, bestDist = nil, Config.aim.fov * 0.5

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hum and hum.Health > 0 then
                local teamOk = true
                if Config.aim.teamCheck and plr.Team and LocalPlayer.Team then
                    teamOk = plr.Team ~= LocalPlayer.Team
                end
                if teamOk then
                    local part = partOf(char)
                    if part then
                        local sp = cam:WorldToViewportPoint(part.Position)
                        if sp.Z > 0 then
                            local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if d < bestDist
                                and (not Config.aim.wallCheck
                                or not isBlocked(part, char)) then
                                best, bestDist = part, d
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

if UIS then
    track(UIS.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            aimSwipeActive = true
            aimSwipeLast = input.Position
        end
    end))
    track(UIS.InputChanged:Connect(function(input)
        if not aimSwipeActive or not aimSwipeLast then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - aimSwipeLast
            aimSwipeLast = input.Position
            if Config.aim.enabled and Config.aim.mode == 4 then
                local vp = workspace.CurrentCamera
                    and workspace.CurrentCamera.ViewportSize
                    or Vector2.new(1280, 720)
                aimSwipeOffset = Vector2.new(
                    math.clamp(aimSwipeOffset.X + d.X, -vp.X * 0.42, vp.X * 0.42),
                    math.clamp(aimSwipeOffset.Y + d.Y, -vp.Y * 0.42, vp.Y * 0.42)
                )
            end
        end
    end))
    track(UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            aimSwipeActive = false
            aimSwipeLast = nil
        end
    end))
end

local function applyAim(part, factor)
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local pos = part.Position
    if Config.aim.predict > 0 then
        pos = pos + part.AssemblyLinearVelocity * (Config.aim.predict / 100)
    end
    local goal = CFrame.lookAt(cam.CFrame.Position, pos)
    local alpha = math.clamp(1 / math.max(Config.aim.smooth, 1), 0.03, 1) * (factor or 1)
    cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end

--// sky
local fxFolder = new("Folder", { Name = "BenchFX" }, workspace)
local skyState = nil
local auroraRays = {}
local stormTimer = 0

local SKY_STYLES = {
    {
        name = "Aurora",
        clock = 0, brightness = 2.6, fog = 15000, stars = 5000, bodies = true,
        ambient = Color3.fromRGB(58, 64, 90),
        outdoor = Color3.fromRGB(82, 94, 124),
        atmo = Color3.fromRGB(70, 100, 160),
        decay = Color3.fromRGB(45, 60, 105),
        density = 0.12,
        haze = 0.28,
        tint = Color3.fromRGB(220, 255, 248), saturation = 0.12, contrast = 0.03,
        rays = { count = 26, spread = 2600, top = 400, bottom = -320, width = 58, speed = 1.1 },
        bands = { count = 7, spread = 2200, top = 180, bottom = -140, width = 520, speed = 0.5 },
        lightning = false,
    },
    {
        name = "Sunset",
        clock = 17.4, brightness = 2.9, fog = 16000, stars = 500, bodies = true,
        ambient = Color3.fromRGB(132, 100, 95),
        outdoor = Color3.fromRGB(192, 145, 120),
        atmo = Color3.fromRGB(255, 175, 130),
        decay = Color3.fromRGB(160, 95, 95),
        density = 0.16,
        haze = 0.32,
        tint = Color3.fromRGB(255, 220, 195), saturation = 0.15, contrast = 0.05,
        colorA = Color3.fromRGB(255, 180, 95), colorB = Color3.fromRGB(255, 100, 150),
        rays = { count = 0, spread = 1, top = 0, bottom = 0, width = 0, speed = 0 },
        bands = { count = 8, spread = 2800, top = -100, bottom = -280, width = 600, speed = 0.3 },
        lightning = false,
    },
    {
        name = "Galaxy",
        clock = 0, brightness = 2.3, fog = 18000, stars = 6000, bodies = true,
        ambient = Color3.fromRGB(44, 50, 80),
        outdoor = Color3.fromRGB(62, 72, 112),
        atmo = Color3.fromRGB(50, 62, 118),
        decay = Color3.fromRGB(32, 40, 82),
        density = 0.08,
        haze = 0.14,
        tint = Color3.fromRGB(225, 230, 255), saturation = 0.08, contrast = 0.04,
        colorA = Color3.fromRGB(120, 180, 255), colorB = Color3.fromRGB(190, 120, 255),
        rays = { count = 0, spread = 1, top = 0, bottom = 0, width = 0, speed = 0 },
        bands = { count = 10, spread = 3200, top = 280, bottom = -240, width = 700, speed = 0.16 },
        lightning = false,
    },
    {
        name = "Storm",
        clock = 22, brightness = 2.2, fog = 12000, stars = 0,
        ambient = Color3.fromRGB(76, 82, 98),
        outdoor = Color3.fromRGB(96, 104, 122),
        atmo = Color3.fromRGB(72, 84, 108),
        decay = Color3.fromRGB(42, 50, 68),
        density = 0.22,
        haze = 0.38,
        tint = Color3.fromRGB(205, 215, 235), saturation = -0.1, contrast = 0.1,
        colorA = Color3.fromRGB(110, 120, 140), colorB = Color3.fromRGB(45, 52, 68),
        rays = { count = 0, spread = 1, top = 0, bottom = 0, width = 0, speed = 0 },
        bands = { count = 10, spread = 3400, top = 400, bottom = 80, width = 760, speed = 1.4 },
        lightning = true,
    },
    {
        name = "Nebula",
        clock = 0, brightness = 2.4, fog = 18000, stars = 5200, bodies = true,
        ambient = Color3.fromRGB(52, 42, 82),
        outdoor = Color3.fromRGB(72, 60, 112),
        atmo = Color3.fromRGB(90, 60, 152),
        decay = Color3.fromRGB(62, 42, 112),
        density = 0.10,
        haze = 0.18,
        tint = Color3.fromRGB(245, 220, 255), saturation = 0.18, contrast = 0.04,
        colorA = Color3.fromRGB(80, 255, 220), colorB = Color3.fromRGB(255, 80, 200),
        rays = { count = 0, spread = 1, top = 0, bottom = 0, width = 0, speed = 0 },
        bands = { count = 12, spread = 3000, top = 320, bottom = -280, width = 760, speed = 0.2 },
        lightning = false,
    },
    {
        name = "Void",
        clock = 0, brightness = 2.0, fog = 24000, stars = 6000, bodies = true,
        ambient = Color3.fromRGB(38, 42, 64),
        outdoor = Color3.fromRGB(50, 56, 84),
        atmo = Color3.fromRGB(14, 18, 34),
        decay = Color3.fromRGB(10, 12, 26),
        density = 0.04,
        haze = 0.05,
        tint = Color3.fromRGB(220, 225, 255), saturation = 0, contrast = 0.05,
        colorA = Color3.fromRGB(80, 120, 255), colorB = Color3.fromRGB(120, 60, 200),
        rays = { count = 0, spread = 1, top = 0, bottom = 0, width = 0, speed = 0 },
        bands = { count = 0, spread = 1, top = 0, bottom = 0, width = 0, speed = 0 },
        lightning = false,
    },
}

local function skyStyle()
    return SKY_STYLES[Config.sky.type] or SKY_STYLES[1]
end

local function makeAurora(style)
    for _, entry in ipairs(auroraRays) do
        if entry.p0 then
            entry.p0:Destroy()
        end
        if entry.p1 then
            entry.p1:Destroy()
        end
    end
    auroraRays = {}

    local function add(kind, index)
        local p0 = new("Part", {
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Transparency = 1,
            Size = Vector3.new(1, 1, 1),
        }, fxFolder)
        local p1 = new("Part", {
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Transparency = 1,
            Size = Vector3.new(1, 1, 1),
        }, fxFolder)
        local a0 = new("Attachment", {}, p0)
        local a1 = new("Attachment", {}, p1)
        local beam = new("Beam", {
            Attachment0 = a0,
            Attachment1 = a1,
            FaceCamera = true,
            Segments = 24,
            LightEmission = 1,
            LightInfluence = 0,
            Width0 = 80,
            Width1 = 120,
            CurveSize0 = 0,
            CurveSize1 = 0,
            Texture = "rbxasset://textures/particles/smoke_main.dds",
            TextureMode = Enum.TextureMode.Wrap,
            TextureLength = 24,
            TextureSpeed = 0.04,
            Color = ColorSequence.new(Config.sky.colorA, Config.sky.colorB),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.2, 0.45),
                NumberSequenceKeypoint.new(0.75, 0.55),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, p0)
        auroraRays[#auroraRays + 1] = {
            kind = kind,
            index = index,
            p0 = p0,
            p1 = p1,
            beam = beam,
            phase = math.random() * math.pi * 2,
            depth = (kind == "ray")
                and ((math.random() - 0.5) * 320)
                or ((math.random() - 0.5) * 120),
        }
    end

    for i = 1, style.rays.count do
        add("ray", i)
    end
    for i = 1, style.bands.count do
        add("band", i)
    end
end

function SKY_STYLES.galaxy(style)
    local ca = style.colorA or Config.sky.colorA
    local cb = style.colorB or Config.sky.colorB
    local deep = { galaxies = {} }
    local defs = {
        {
            dir = Vector3.new(0.22, 0.50, -0.84),
            dist = 4600, radius = 980, arms = 4, count = 110,
            tiltX = math.rad(-62), tiltZ = math.rad(16), spin = 0.018,
        },
        {
            dir = Vector3.new(-0.72, 0.42, 0.55),
            dist = 5200, radius = 720, arms = 3, count = 70,
            tiltX = math.rad(-50), tiltZ = math.rad(-28), spin = -0.024,
        },
        {
            dir = Vector3.new(0.62, 0.36, 0.70),
            dist = 5400, radius = 620, arms = 3, count = 60,
            tiltX = math.rad(-70), tiltZ = math.rad(38), spin = 0.03,
        },
    }

    for _, def in ipairs(defs) do
        local model = new("Model", { Name = "BenchGalaxy" }, fxFolder)
        local core = new("Part", {
            Name = "Core",
            Shape = Enum.PartType.Ball,
            Size = Vector3.new(def.radius * 0.16, def.radius * 0.16, def.radius * 0.16),
            Color = Color3.fromRGB(255, 248, 235),
            Material = Enum.Material.Neon,
            Transparency = 0.08,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
        }, model)
        core.CFrame = CFrame.new(0, 0, 0)

        for i = 1, def.count do
            local arm = (i - 1) % def.arms
            local u = (i / def.count) ^ 0.62
            local angle = u * 7.4 + arm * (math.pi * 2 / def.arms)
            local r = def.radius * (0.08 + u * 0.92)
            local y = (math.random() - 0.5) * def.radius * 0.055 * (1.05 - u * 0.5)
            local size = (12 + math.random() * 30) * (1.2 - u * 0.55)
            local col
            if u < 0.25 then
                col = Color3.fromRGB(255, 240, 220):Lerp(ca, 0.35 + math.random() * 0.3)
            else
                col = ca:Lerp(cb, math.random() * 0.85)
                if math.random() < 0.22 then
                    col = col:Lerp(Color3.fromRGB(255, 255, 255), 0.55)
                end
            end
            local part = new("Part", {
                Name = "Star",
                Shape = Enum.PartType.Ball,
                Size = Vector3.new(size, size, size),
                Color = col,
                Material = Enum.Material.Neon,
                Transparency = 0.12 + math.random() * 0.5,
                Anchored = true,
                CanCollide = false,
                CanQuery = false,
                CanTouch = false,
                CastShadow = false,
            }, model)
            part.CFrame = CFrame.new(math.cos(angle) * r, y, math.sin(angle) * r)
        end

        for i = 1, 14 do
            local angle = math.random() * math.pi * 2
            local r = def.radius * (0.2 + math.random() * 0.75)
            local size = def.radius * (0.22 + math.random() * 0.3)
            local part = new("Part", {
                Name = "Nebula",
                Shape = Enum.PartType.Ball,
                Size = Vector3.new(size, size * 0.35, size),
                Color = ca:Lerp(cb, math.random()),
                Material = Enum.Material.Neon,
                Transparency = 0.82 + math.random() * 0.12,
                Anchored = true,
                CanCollide = false,
                CanQuery = false,
                CanTouch = false,
                CastShadow = false,
            }, model)
            part.CFrame = CFrame.new(math.cos(angle) * r, 0, math.sin(angle) * r)
        end

        deep.galaxies[#deep.galaxies + 1] = {
            model = model,
            dir = def.dir.Unit,
            dist = def.dist,
            tiltX = def.tiltX,
            tiltZ = def.tiltZ,
            spin = math.random() * math.pi * 2,
            spinSpeed = def.spin,
        }
    end

    skyState.deep = deep
end

function SKY_STYLES.void(style)
    local model = new("Model", { Name = "BenchVoid" }, fxFolder)
    local ca = style.colorA or Color3.fromRGB(80, 120, 255)
    local cb = style.colorB or Color3.fromRGB(120, 60, 200)
    local radius = 560

    local hole = new("Part", {
        Name = "Horizon",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(radius, radius, radius),
        Color = Color3.fromRGB(2, 2, 5),
        Material = Enum.Material.SmoothPlastic,
        Transparency = 0,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, model)
    hole.CFrame = CFrame.new(0, 0, 0)

    local lens = new("Part", {
        Name = "Lens",
        Shape = Enum.PartType.Ball,
        Size = Vector3.new(radius * 1.18, radius * 1.18, radius * 1.18),
        Color = Color3.fromRGB(90, 60, 160),
        Material = Enum.Material.Neon,
        Transparency = 0.72,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, model)
    lens.CFrame = CFrame.new(0, 0, 0)

    for i = 1, 96 do
        local angle = (i / 96) * math.pi * 2
        local r = radius * (0.72 + math.random() * 0.55)
        local len = radius * (0.16 + math.random() * 0.22)
        local width = radius * (0.035 + math.random() * 0.06)
        local pos = Vector3.new(math.cos(angle) * r, (math.random() - 0.5) * 10, math.sin(angle) * r)
        local tangent = Vector3.new(-math.sin(angle), 0, math.cos(angle))
        local col = Color3.fromRGB(255, 190, 110):Lerp(cb, math.random() * 0.75)
        if math.random() < 0.18 then
            col = Color3.fromRGB(255, 255, 255)
        end
        local part = new("Part", {
            Name = "Disc",
            Size = Vector3.new(width, radius * 0.012, len),
            Color = col,
            Material = Enum.Material.Neon,
            Transparency = 0.05 + math.random() * 0.4,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
        }, model)
        part.CFrame = CFrame.lookAt(pos, pos + tangent)
    end

    for i = 1, 20 do
        local angle = math.random() * math.pi * 2
        local r = radius * (1.35 + math.random() * 0.4)
        local size = radius * (0.1 + math.random() * 0.18)
        local part = new("Part", {
            Name = "Halo",
            Shape = Enum.PartType.Ball,
            Size = Vector3.new(size, size * 0.25, size),
            Color = ca:Lerp(cb, math.random()),
            Material = Enum.Material.Neon,
            Transparency = 0.78 + math.random() * 0.16,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
        }, model)
        part.CFrame = CFrame.new(math.cos(angle) * r, 0, math.sin(angle) * r)
    end

    for i = 1, 8 do
        local dir = (i % 2 == 0) and 1 or -1
        local len = radius * (0.8 + math.random() * 0.6)
        local part = new("Part", {
            Name = "Jet",
            Size = Vector3.new(radius * 0.05, len, radius * 0.05),
            Color = ca:Lerp(Color3.fromRGB(255, 255, 255), 0.5),
            Material = Enum.Material.Neon,
            Transparency = 0.35 + math.random() * 0.35,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
        }, model)
        part.CFrame = CFrame.new(0, dir * (radius * 0.5 + len * 0.5), 0)
            * CFrame.Angles(0, math.random() * math.pi, 0)
    end

    skyState.deep = {
        void = {
            model = model,
            dir = Vector3.new(0.18, 0.45, -0.87).Unit,
            dist = 5200,
            tiltX = math.rad(-58),
            tiltZ = math.rad(12),
            spin = 0,
        },
    }
end

local function enableSky()
    if skyState then
        return
    end
    local style = skyStyle()
    local oldSky = Lighting:FindFirstChildOfClass("Sky")
    local oldAtmo = Lighting:FindFirstChildOfClass("Atmosphere")
    local oldCC = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
    skyState = {
        style = Config.sky.type,
        sky = oldSky,
        atmo = oldAtmo,
        cc = oldCC,
        clock = Lighting.ClockTime,
        ambient = Lighting.Ambient,
        outdoor = Lighting.OutdoorAmbient,
        brightness = Lighting.Brightness,
        fogEnd = Lighting.FogEnd,
    }
    if oldSky then
        oldSky.Parent = nil
    end
    if oldAtmo then
        oldAtmo.Parent = nil
    end
    if oldCC then
        oldCC.Parent = nil
    end

    skyState.newSky = new("Sky", {
        StarCount = math.clamp(style.stars or 0, 0, 3000),
        CelestialBodiesShown = style.bodies or false,
    }, Lighting)
    skyState.newAtmo = new("Atmosphere", {
        Density = style.density,
        Offset = 0.1,
        Glare = 0.2,
        Haze = style.haze or 0.9,
        Color = style.atmo,
        Decay = style.decay,
    }, Lighting)
    skyState.newCC = new("ColorCorrectionEffect", {
        TintColor = style.tint,
        Saturation = style.saturation,
        Contrast = style.contrast,
    }, Lighting)

    local light = Config.sky.light or 1
    local function scaled(c)
        return Color3.new(
            math.clamp(c.R * light, 0, 1),
            math.clamp(c.G * light, 0, 1),
            math.clamp(c.B * light, 0, 1)
        )
    end
    skyState.light = light
    Lighting.ClockTime = style.clock
    Lighting.Ambient = scaled(style.ambient)
    Lighting.OutdoorAmbient = scaled(style.outdoor)
    Lighting.Brightness = style.brightness * light
    local mistMult = Config.mist.enabled and Config.mist.density or 0
    Lighting.FogEnd = style.fog * (1 + mistMult * 0.5)

    makeAurora(style)
    if style.name == "Galaxy" then
        SKY_STYLES.galaxy(style)
    elseif style.name == "Void" then
        SKY_STYLES.void(style)
    end
end

local function disableSky()
    if not skyState then
        return
    end
    for _, entry in ipairs(auroraRays) do
        if entry.p0 then
            entry.p0:Destroy()
        end
        if entry.p1 then
            entry.p1:Destroy()
        end
    end
    auroraRays = {}
    if skyState.deep then
        if skyState.deep.galaxies then
            for _, g in ipairs(skyState.deep.galaxies) do
                if g.model then
                    g.model:Destroy()
                end
            end
        end
        if skyState.deep.void and skyState.deep.void.model then
            skyState.deep.void.model:Destroy()
        end
        skyState.deep = nil
    end
    if skyState.newSky then
        skyState.newSky:Destroy()
    end
    if skyState.newAtmo then
        skyState.newAtmo:Destroy()
    end
    if skyState.newCC then
        skyState.newCC:Destroy()
    end
    if skyState.sky then
        skyState.sky.Parent = Lighting
    end
    if skyState.atmo then
        skyState.atmo.Parent = Lighting
    end
    if skyState.cc then
        skyState.cc.Parent = Lighting
    end
    Lighting.ClockTime = skyState.clock
    Lighting.Ambient = skyState.ambient
    Lighting.OutdoorAmbient = skyState.outdoor
    Lighting.Brightness = skyState.brightness
    Lighting.FogEnd = skyState.fogEnd
    skyState = nil
end

-- mist variables removed

local function stormFlash()
    if not skyState then
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end
    local style = skyStyle()
    local origin = cam.CFrame.Position
        + cam.CFrame.LookVector * 900
        + Vector3.new(0, 500, 0)
    local right = cam.CFrame.RightVector
    local x = (math.random() - 0.5) * 1400
    local p0 = new("Part", {
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Transparency = 1,
        Size = Vector3.new(1, 1, 1),
    }, fxFolder)
    local p1 = new("Part", {
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Transparency = 1,
        Size = Vector3.new(1, 1, 1),
    }, fxFolder)
    p0.Position = origin + right * x
    p1.Position = origin + right * (x + (math.random() - 0.5) * 200)
        + Vector3.new(0, -900, 0)
    local a0 = new("Attachment", {}, p0)
    local a1 = new("Attachment", {}, p1)
    new("Beam", {
        Attachment0 = a0,
        Attachment1 = a1,
        FaceCamera = true,
        Segments = 10,
        LightEmission = 1,
        LightInfluence = 0,
        Width0 = 16,
        Width1 = 6,
        Color = ColorSequence.new(Color3.fromRGB(225, 235, 255)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.2, 0.05),
            NumberSequenceKeypoint.new(1, 0.85),
        }),
    }, p0)
    new("PointLight", {
        Brightness = 6,
        Range = 60,
        Color = Color3.fromRGB(200, 220, 255),
    }, p0)

    local baseBrightness = style.brightness * (Config.sky.light or 1)
    TweenService:Create(Lighting, TweenInfo.new(0.08), {
        Brightness = math.min(baseBrightness + 5, 9),
    }):Play()
    task.delay(0.12, function()
        if skyState then
            TweenService:Create(Lighting, TweenInfo.new(0.4), {
                Brightness = baseBrightness,
            }):Play()
        end
    end)
    task.delay(0.4, function()
        p0:Destroy()
        p1:Destroy()
    end)
end

local function updateAurora(dt)
    if not Config.sky.enabled then
        disableSky()
        return
    end
    if skyState and skyState.style ~= Config.sky.type then
        disableSky()
    end
    enableSky()

    local style = skyStyle()
    if skyState and skyState.light ~= Config.sky.light then
        skyState.light = Config.sky.light
        local mul = Config.sky.light or 1
        Lighting.Brightness = style.brightness * mul
        Lighting.Ambient = Color3.new(
            math.clamp(style.ambient.R * mul, 0, 1),
            math.clamp(style.ambient.G * mul, 0, 1),
            math.clamp(style.ambient.B * mul, 0, 1)
        )
        Lighting.OutdoorAmbient = Color3.new(
            math.clamp(style.outdoor.R * mul, 0, 1),
            math.clamp(style.outdoor.G * mul, 0, 1),
            math.clamp(style.outdoor.B * mul, 0, 1)
        )
    end
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end

    local t = tick() * (Config.sky.speed / 100 + 0.05)
    local origin = cam.CFrame.Position
        + cam.CFrame.LookVector * 1400
        + Vector3.new(0, 700, 0)
    local right = cam.CFrame.RightVector
    local look = cam.CFrame.LookVector

    local ca, cb
    if style.colorA and style.colorB then
        ca, cb = style.colorA, style.colorB
    else
        ca, cb = Config.sky.colorA, Config.sky.colorB
    end
    if Config.sky.rainbow then
        ca = Color3.fromHSV((t * 0.08) % 1, 0.85, 1)
        cb = Color3.fromHSV((t * 0.08 + 0.35) % 1, 0.85, 1)
    end

    for _, entry in ipairs(auroraRays) do
        local phase = entry.phase
        local beam = entry.beam

        if entry.kind == "ray" then
            local half = math.max(style.rays.count / 2, 1)
            local u = (entry.index - (style.rays.count + 1) / 2) / half
            local sway = math.sin(t * style.rays.speed + u * 5 + phase) * 180
            local height = style.rays.top + math.sin(t * 0.9 + entry.index) * 150
            entry.p0.Position = origin
                + right * (u * style.rays.spread + sway)
                + look * entry.depth
                + Vector3.new(0, height, 0)
            entry.p1.Position = origin
                + right * (u * style.rays.spread + sway * 0.55)
                + look * (entry.depth * 0.8)
                + Vector3.new(0, style.rays.bottom + math.cos(t * 0.8 + entry.index) * 90, 0)
            beam.Width0 = style.rays.width * (0.7 + 0.5 * math.sin(t * 1.1 + entry.index))
            beam.Width1 = beam.Width0 * 1.9
            beam.CurveSize0 = 24 + math.sin(t * 0.9 + phase) * 46
            beam.CurveSize1 = -18 + math.cos(t * 0.7 + phase) * 38
        else
            local half = math.max(style.bands.count / 2, 1)
            local u = (entry.index - (style.bands.count + 1) / 2) / half
            local sway = math.sin(t * style.bands.speed + u * 4 + phase) * 260
            entry.p0.Position = origin
                + right * (u * style.bands.spread + sway)
                + look * entry.depth
                + Vector3.new(0, style.bands.top + math.sin(t * 0.6 + phase) * 90, 0)
            entry.p1.Position = origin
                + right * (u * style.bands.spread + sway * 0.7 + 340)
                + look * (entry.depth * 0.6)
                + Vector3.new(0, style.bands.bottom + math.cos(t * 0.5 + phase) * 70, 0)
            beam.Width0 = style.bands.width * (0.8 + 0.3 * math.sin(t * 0.8 + entry.index))
            beam.Width1 = beam.Width0 * 1.45
            beam.CurveSize0 = 140 + math.sin(t * 0.62 + phase) * 220
            beam.CurveSize1 = -120 + math.cos(t * 0.48 + phase) * 180
            beam.TextureSpeed = 0.02 + (Config.sky.speed / 100) * 0.09
        end

        local fade = 0.42 + 0.22 * math.sin(t * 1.3 + phase)
        beam.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.15, math.clamp(fade + 0.15, 0, 1)),
            NumberSequenceKeypoint.new(0.7, math.clamp(fade, 0, 1)),
            NumberSequenceKeypoint.new(1, 1),
        })

        local c0, c1 = ca, cb
        if entry.kind == "ray" then
            local k = entry.index / math.max(style.rays.count, 1)
            c0 = ca:Lerp(cb, k * 0.6)
            c1 = cb:Lerp(ca, 0.35)
        end
        beam.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c0:Lerp(Color3.new(1, 1, 1), 0.35)),
            ColorSequenceKeypoint.new(0.45, c0),
            ColorSequenceKeypoint.new(1, c1),
        })
    end

    local deep = skyState and skyState.deep
    if deep then
        local camPos = cam.CFrame.Position
        if deep.galaxies then
            for _, g in ipairs(deep.galaxies) do
                if g.model and g.model.Parent then
                    local pos = camPos + g.dir * g.dist
                    g.spin = g.spin + (dt or 0.016) * g.spinSpeed
                    g.model:PivotTo(
                        CFrame.new(pos)
                            * CFrame.Angles(g.tiltX, 0, g.tiltZ)
                            * CFrame.Angles(0, g.spin, 0)
                    )
                end
            end
        end
        local void = deep.void
        if void and void.model and void.model.Parent then
            local pos = camPos + void.dir * void.dist
            void.spin = void.spin + (dt or 0.016) * 0.05
            void.model:PivotTo(
                CFrame.new(pos)
                    * CFrame.Angles(void.tiltX, 0, void.tiltZ)
                    * CFrame.Angles(0, void.spin, 0)
            )
        end
    end

    if style.lightning then
        stormTimer = stormTimer - (dt or 0.016)
        if stormTimer <= 0 then
            stormTimer = 2.5 + math.random() * 4.5
            stormFlash()
        end
    end
end

--// jump fx
local humConn = nil

local function shockwave(pos, color, startRadius, endRadius, duration)
    local segments = 24
    local parts = {}
    for i = 1, segments do
        local angle = (i / segments) * math.pi * 2
        parts[i] = {
            angle = angle,
            part = new("Part", {
                Anchored = true,
                CanCollide = false,
                CanQuery = false,
                CanTouch = false,
                CastShadow = false,
                Material = Enum.Material.Neon,
                Color = color,
                Size = Vector3.new(0.35, 0.12, 1.4),
                CFrame = CFrame.new(pos) * CFrame.Angles(0, angle, 0)
                    * CFrame.new(0, 0, startRadius),
                Transparency = 0.1,
            }, fxFolder),
        }
    end

    local start = tick()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not parts[1].part.Parent then
            conn:Disconnect()
            return
        end
        local a = math.clamp((tick() - start) / duration, 0, 1)
        local radius = startRadius + (endRadius - startRadius) * a
        local fade = 0.1 + 0.9 * a
        for _, entry in ipairs(parts) do
            entry.part.CFrame = CFrame.new(pos)
                * CFrame.Angles(0, entry.angle, 0)
                * CFrame.new(0, 0, radius)
            entry.part.Transparency = fade
            entry.part.Size = Vector3.new(
                0.35 * (1 - a),
                0.12,
                1.4 * (1 - a * 0.5)
            )
        end
        if a >= 1 then
            conn:Disconnect()
            for _, entry in ipairs(parts) do
                entry.part:Destroy()
            end
        end
    end)
end

local function jumpRing(pos, col, duration, radius)
    local segments = 32
    local model = new("Model", { Name = "BenchJumpRing" }, fxFolder)
    local items = {}
    local arc = (2 * math.pi * radius) / segments * 1.18
    for i = 1, segments do
        local angle = (i / segments) * math.pi * 2
        items[i] = {
            angle = angle,
            part = new("Part", {
                Anchored = true,
                CanCollide = false,
                CanQuery = false,
                CanTouch = false,
                CastShadow = false,
                Material = Enum.Material.Neon,
                Color = col,
                Size = Vector3.new(arc, 0.06, 0.16),
                CFrame = CFrame.new(pos + Vector3.new(0, 0.08, 0))
                    * CFrame.Angles(0, angle, 0)
                    * CFrame.new(0, 0, radius),
                Transparency = 0.12,
            }, model),
        }
    end
    new("PointLight", {
        Brightness = 2.2,
        Range = radius * 2.4,
        Color = col,
    }, new("Part", {
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Transparency = 1,
        Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.new(pos + Vector3.new(0, 0.3, 0)),
    }, model))

    local start = tick()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not model.Parent then
            conn:Disconnect()
            return
        end
        local age = tick() - start
        local a = math.clamp(age / duration, 0, 1)
        local pulse = 0.5 + 0.5 * math.sin(age * 6.2)
        local fade
        if a < 0.55 then
            fade = 0.08 + 0.14 * pulse
        else
            fade = 0.22 + ((a - 0.55) / 0.45) * 0.78
        end
        local grow = 1 + 0.16 * math.min(a / 0.22, 1)
        local base = CFrame.new(pos + Vector3.new(0, 0.08, 0))
            * CFrame.Angles(0, age * 0.4, 0)
        for _, item in ipairs(items) do
            item.part.CFrame = base
                * CFrame.Angles(0, item.angle, 0)
                * CFrame.new(0, 0, radius * grow)
            item.part.Transparency = math.clamp(fade, 0, 1)
            item.part.Size = Vector3.new(arc * grow, 0.06, 0.16)
        end
        if a >= 1 then
            conn:Disconnect()
            model:Destroy()
        end
    end)
end

local function jumpFx()
    if not Config.jump.enabled then
        return
    end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local col = Config.jump.rainbow
        and Color3.fromHSV((tick() * 0.6) % 1, 0.85, 1)
        or Config.jump.color
    local pos = root.Position - Vector3.new(0, 2.7, 0)

    if Config.jump.ring then
        jumpRing(pos, col, Config.jump.ringTime or 3, Config.jump.ringSize or 5)
    end

    shockwave(pos, col, 1.4, 14, 0.55)
    task.delay(0.07, function()
        if not fxFolder.Parent then
            return
        end
        shockwave(pos, col:Lerp(Color3.new(1, 1, 1), 0.5), 0.8, 9, 0.45)
    end)

    local column = new("Part", {
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = col,
        Shape = Enum.PartType.Cylinder,
        Size = Vector3.new(8, 2.6, 2.6),
        CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
            * CFrame.Angles(0, 0, math.rad(90)),
        Transparency = 0.45,
    }, fxFolder)
    TweenService:Create(
        column,
        TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = Vector3.new(18, 0.4, 0.4), Transparency = 1 }
    ):Play()
    task.delay(0.5, function()
        column:Destroy()
    end)

    local burst = new("Part", {
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Transparency = 1,
        Size = Vector3.new(1, 1, 1),
        CFrame = CFrame.new(pos + Vector3.new(0, 0.4, 0)),
    }, fxFolder)
    local emitter = new("ParticleEmitter", {
        Color = ColorSequence.new(col),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.9),
            NumberSequenceKeypoint.new(1, 0.1),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.45, 0.8),
        Speed = NumberRange.new(14, 24),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 0,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
    }, burst)
    emitter:Emit(40)
    task.delay(1.1, function()
        burst:Destroy()
    end)
end

local function hookCharacter(char)
    if humConn then
        humConn:Disconnect()
        humConn = nil
    end
    local hum = char and char:WaitForChild("Humanoid", 5)
    if hum then
        humConn = hum.Jumping:Connect(jumpFx)
    end
end

hookCharacter(LocalPlayer.Character)
track(LocalPlayer.CharacterAdded:Connect(hookCharacter))

--// walk fx
local walkTrail = nil
local walkGlow = nil
local walkLight = nil
local walkAttach0 = nil
local walkAttach1 = nil
local walkRootAttach = nil
local walkEmitters = {}
local walkAura = nil
local walkChar = nil
local walkExtra = {}

local WALK_STYLES = {
    {
        name = "Fire",
        colorA = Color3.fromRGB(255, 200, 80),
        colorB = Color3.fromRGB(255, 50, 0),
        trailTexture = "rbxasset://textures/particles/fire_main.dds",
        glowTexture = "rbxasset://textures/particles/smoke_main.dds",
        particleTexture = "rbxasset://textures/particles/fire_main.dds",
        lifetime = 0.85,
        width = 1.5,
        rate = 55,
        accelY = 8,
        speedMin = 2,
        speedMax = 6,
    },
    {
        name = "Rainbow",
        colorA = Color3.fromRGB(255, 80, 80),
        colorB = Color3.fromRGB(80, 160, 255),
        trailTexture = "rbxasset://textures/particles/sparkles_main.dds",
        glowTexture = "rbxasset://textures/particles/smoke_main.dds",
        particleTexture = "rbxasset://textures/particles/sparkles_main.dds",
        lifetime = 1,
        width = 1.8,
        rate = 65,
        accelY = 4,
        speedMin = 2,
        speedMax = 7,
    },
    {
        name = "Lightning",
        colorA = Color3.fromRGB(150, 240, 255),
        colorB = Color3.fromRGB(80, 120, 255),
        trailTexture = "rbxasset://textures/particles/sparkles_main.dds",
        glowTexture = "rbxasset://textures/particles/smoke_main.dds",
        particleTexture = "rbxasset://textures/particles/sparkles_main.dds",
        lifetime = 0.5,
        width = 1.1,
        rate = 80,
        accelY = 2,
        speedMin = 4,
        speedMax = 10,
    },
    {
        name = "Frost",
        colorA = Color3.fromRGB(220, 250, 255),
        colorB = Color3.fromRGB(120, 190, 255),
        trailTexture = "rbxasset://textures/particles/smoke_main.dds",
        glowTexture = "rbxasset://textures/particles/sparkles_main.dds",
        particleTexture = "rbxasset://textures/particles/sparkles_main.dds",
        lifetime = 1.15,
        width = 1.9,
        rate = 45,
        accelY = -2,
        speedMin = 1,
        speedMax = 4,
    },
    {
        name = "Void",
        colorA = Color3.fromRGB(190, 90, 255),
        colorB = Color3.fromRGB(60, 0, 120),
        trailTexture = "rbxasset://textures/particles/sparkles_main.dds",
        glowTexture = "rbxasset://textures/particles/smoke_main.dds",
        particleTexture = "rbxasset://textures/particles/sparkles_main.dds",
        lifetime = 1,
        width = 1.6,
        rate = 60,
        accelY = 3,
        speedMin = 1.5,
        speedMax = 5,
    },
    {
        name = "Custom",
        custom = true,
        colorA = Color3.fromRGB(255, 255, 255),
        colorB = Color3.fromRGB(120, 200, 255),
        trailTexture = "rbxasset://textures/particles/sparkles_main.dds",
        glowTexture = "rbxasset://textures/particles/smoke_main.dds",
        particleTexture = "rbxasset://textures/particles/sparkles_main.dds",
        lifetime = 1,
        width = 1.6,
        rate = 60,
        accelY = 4,
        speedMin = 2,
        speedMax = 6,
    },
}

local function walkStyle()
    return WALK_STYLES[Config.walk.mode] or WALK_STYLES[1]
end

local function clearWalkTrail()
    if walkTrail then
        walkTrail:Destroy()
        walkTrail = nil
    end
    if walkGlow then
        walkGlow:Destroy()
        walkGlow = nil
    end
    if walkLight then
        walkLight:Destroy()
        walkLight = nil
    end
    if walkAttach0 then
        walkAttach0:Destroy()
        walkAttach0 = nil
    end
    if walkAttach1 then
        walkAttach1:Destroy()
        walkAttach1 = nil
    end
    if walkRootAttach then
        walkRootAttach:Destroy()
        walkRootAttach = nil
    end
    if walkExtra.rear then
        walkExtra.rear:Destroy()
    end
    walkExtra = {}
    walkEmitters = {}
    walkAura = nil
    walkChar = nil
end

local function buildWalkTrail(char)
    clearWalkTrail()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    walkChar = char
    local style = walkStyle()

    walkAttach0 = new("Attachment", {
        Position = Vector3.new(0.7, -2.5, 0.85),
    }, root)
    walkAttach1 = new("Attachment", {
        Position = Vector3.new(-0.7, -2.5, 0.85),
    }, root)
    walkRootAttach = new("Attachment", {
        Position = Vector3.new(0, -0.4, 0),
    }, root)

    walkExtra = {}
    local rear = new("Attachment", {
        Position = Vector3.new(0, -1.35, 1.15),
    }, root)
    walkExtra.rear = rear
    walkExtra.rearFlame = new("ParticleEmitter", {
        Color = ColorSequence.new(style.colorA, style.colorB),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1.2),
            NumberSequenceKeypoint.new(1, 0.08),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.04),
            NumberSequenceKeypoint.new(0.6, 0.35),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.45, 0.95),
        Speed = NumberRange.new(2, 5),
        SpreadAngle = Vector2.new(32, 32),
        Acceleration = Vector3.new(0, 7, 0),
        Rate = 0,
        LightEmission = 1,
        Texture = style.particleTexture,
        Rotation = NumberRange.new(0, 360),
        RotSpeed = NumberRange.new(-180, 180),
        Enabled = false,
    }, rear)
    walkExtra.rearSparks = new("ParticleEmitter", {
        Color = ColorSequence.new(style.colorA, style.colorB),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.35),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.08),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.35, 0.7),
        Speed = NumberRange.new(4, 9),
        SpreadAngle = Vector2.new(42, 42),
        Acceleration = Vector3.new(0, 3, 0),
        Rate = 0,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Enabled = false,
    }, rear)
    walkExtra.rearLight = new("PointLight", {
        Brightness = 0,
        Range = 11,
        Color = style.colorA,
    }, rear)
    walkExtra.boltAcc = 0

    walkTrail = new("Trail", {
        Attachment0 = walkAttach0,
        Attachment1 = walkAttach1,
        Lifetime = style.lifetime,
        MinLength = 0.1,
        LightEmission = 1,
        LightInfluence = 0,
        FaceCamera = true,
        Texture = style.trailTexture,
        TextureMode = Enum.TextureMode.Stretch,
        WidthScale = NumberSequence.new({
            NumberSequenceKeypoint.new(0, style.width),
            NumberSequenceKeypoint.new(1, 0.12),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.02),
            NumberSequenceKeypoint.new(0.65, 0.28),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Color = ColorSequence.new(style.colorA, style.colorB),
        Enabled = false,
    }, root)

    walkGlow = new("Trail", {
        Attachment0 = walkAttach0,
        Attachment1 = walkAttach1,
        Lifetime = style.lifetime * 1.6,
        MinLength = 0.1,
        LightEmission = 0.7,
        LightInfluence = 0,
        FaceCamera = true,
        Texture = style.glowTexture,
        TextureMode = Enum.TextureMode.Stretch,
        WidthScale = NumberSequence.new({
            NumberSequenceKeypoint.new(0, style.width * 2.2),
            NumberSequenceKeypoint.new(1, 0.3),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.35),
            NumberSequenceKeypoint.new(0.7, 0.62),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Color = ColorSequence.new(style.colorA, style.colorB),
        Enabled = false,
    }, root)

    for i = 1, 2 do
        local att = (i == 1) and walkAttach0 or walkAttach1
        walkEmitters[i] = new("ParticleEmitter", {
            Color = ColorSequence.new(style.colorA, style.colorB),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.55),
                NumberSequenceKeypoint.new(1, 0.05),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.02),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(0.35, 0.75),
            Speed = NumberRange.new(style.speedMin, style.speedMax),
            SpreadAngle = Vector2.new(30, 30),
            Acceleration = Vector3.new(0, style.accelY or 8, 0),
            Rate = 0,
            LightEmission = 1,
            Texture = style.particleTexture,
            Rotation = NumberRange.new(0, 360),
            RotSpeed = NumberRange.new(-200, 200),
            Enabled = false,
        }, att)
    end

    walkAura = new("ParticleEmitter", {
        Color = ColorSequence.new(style.colorA, style.colorB),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.35),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.35),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.5, 1),
        Speed = NumberRange.new(0.5, 2),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, 2, 0),
        Rate = 0,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Enabled = false,
    }, walkRootAttach)

    walkLight = new("PointLight", {
        Brightness = 0,
        Range = 9,
        Color = style.colorA,
    }, root)

    walkExtra.spawnBolt = function(root, ca, cb)
        local model = new("Model", { Name = "BenchWalkBolt" }, fxFolder)
        local origin = root.CFrame * CFrame.new(
            (math.random() - 0.5) * 2.4,
            1.1 + math.random() * 1.2,
            1.0 + math.random() * 1.4
        )
        local target = root.CFrame * CFrame.new(
            (math.random() - 0.5) * 5.5,
            -2.8 + math.random() * 1.2,
            2.4 + math.random() * 3.2
        )
        local a = origin.Position
        local b = target.Position
        local points = { a }
        local segments = 6
        for i = 1, segments - 1 do
            local t = i / segments
            local base = a:Lerp(b, t)
            points[#points + 1] = base + Vector3.new(
                (math.random() - 0.5) * 1.4,
                (math.random() - 0.5) * 0.8,
                (math.random() - 0.5) * 1.0
            )
        end
        points[#points + 1] = b
        local parts = {}
        for i = 1, #points - 1 do
            local p0, p1 = points[i], points[i + 1]
            local mid = (p0 + p1) * 0.5
            local len = (p1 - p0).Magnitude
            if len > 0.05 then
                parts[#parts + 1] = new("Part", {
                    Anchored = true,
                    CanCollide = false,
                    CanQuery = false,
                    CanTouch = false,
                    CastShadow = false,
                    Material = Enum.Material.Neon,
                    Color = ca:Lerp(Color3.new(1, 1, 1), 0.55),
                    Size = Vector3.new(0.14, 0.14, len),
                    CFrame = CFrame.lookAt(mid, p1),
                    Transparency = 0.05,
                }, model)
            end
        end
        local lightPart = new("Part", {
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Transparency = 1,
            Size = Vector3.new(0.2, 0.2, 0.2),
            CFrame = CFrame.new(a),
        }, model)
        local light = new("PointLight", {
            Brightness = 5,
            Range = 12,
            Color = ca,
        }, lightPart)
        local start = tick()
        local conn
        conn = RunService.RenderStepped:Connect(function()
            if not model.Parent then
                conn:Disconnect()
                return
            end
            local age = tick() - start
            local fade = math.clamp(age / 0.22, 0, 1)
            for _, part in ipairs(parts) do
                part.Transparency = 0.05 + fade * 0.95
                part.Size = Vector3.new(
                    0.14 * (1 - fade * 0.7),
                    0.14 * (1 - fade * 0.7),
                    part.Size.Z
                )
            end
            light.Brightness = 5 * (1 - fade)
            if fade >= 1 then
                conn:Disconnect()
                model:Destroy()
            end
        end)
    end
end

local function updateWalk(dt)
    local style = walkStyle()

    if not Config.walk.enabled then
        if walkTrail and walkTrail.Parent then
            walkTrail.Enabled = false
        end
        if walkGlow and walkGlow.Parent then
            walkGlow.Enabled = false
        end
        for _, emitter in ipairs(walkEmitters) do
            if emitter and emitter.Parent then
                emitter.Rate = 0
                emitter.Enabled = false
            end
        end
        if walkAura and walkAura.Parent then
            walkAura.Rate = 0
            walkAura.Enabled = false
        end
        if walkLight and walkLight.Parent then
            walkLight.Brightness = 0
        end
        if walkExtra.rearFlame then
            walkExtra.rearFlame.Rate = 0
            walkExtra.rearFlame.Enabled = false
        end
        if walkExtra.rearSparks then
            walkExtra.rearSparks.Rate = 0
            walkExtra.rearSparks.Enabled = false
        end
        if walkExtra.rearLight then
            walkExtra.rearLight.Brightness = 0
        end
        return
    end

    local char = LocalPlayer.Character
    if char ~= walkChar or not walkTrail or not walkTrail.Parent then
        buildWalkTrail(char)
    end
    if not walkTrail or not walkTrail.Parent then
        return
    end

    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then
        return
    end

    local speed = root.AssemblyLinearVelocity.Magnitude
    local moving = hum.MoveDirection.Magnitude > 0.1 or speed > 2
    local boost = math.clamp(speed / 22, 0, 1)
    local power = 0.6 + (Config.walk.power or 1) * 0.4
    local width = style.width * power * (Config.walk.width or 1) * (1 + boost * 0.9)

    walkTrail.Enabled = moving
    walkGlow.Enabled = moving
    walkTrail.Lifetime = style.lifetime * (Config.walk.length or 1) * (1 + boost * 0.5)
    walkGlow.Lifetime = walkTrail.Lifetime * 1.6
    walkTrail.WidthScale = NumberSequence.new({
        NumberSequenceKeypoint.new(0, width),
        NumberSequenceKeypoint.new(1, 0.12),
    })
    walkGlow.WidthScale = NumberSequence.new({
        NumberSequenceKeypoint.new(0, width * 2.2),
        NumberSequenceKeypoint.new(1, 0.3),
    })

    local ca, cb = style.colorA, style.colorB
    if style.custom then
        ca = Config.walk.color
        cb = Config.walk.color:Lerp(Color3.new(1, 1, 1), 0.3)
    end
    if Config.walk.rainbow or style.name == "Rainbow" then
        local h = (tick() * 0.55) % 1
        ca = Color3.fromHSV(h, 0.9, 1)
        cb = Color3.fromHSV((h + 0.33) % 1, 0.9, 1)
    end
    local seq = ColorSequence.new({
        ColorSequenceKeypoint.new(0, ca),
        ColorSequenceKeypoint.new(0.5, cb),
        ColorSequenceKeypoint.new(1, ca:Lerp(Color3.new(1, 1, 1), 0.35)),
    })
    walkTrail.Color = seq
    walkGlow.Color = ColorSequence.new(
        ca:Lerp(Color3.new(1, 1, 1), 0.25),
        cb:Lerp(Color3.new(1, 1, 1), 0.15)
    )
    walkTrail.Texture = style.trailTexture
    walkGlow.Texture = style.glowTexture

    local rate = math.min(style.rate * power * (Config.walk.rate or 1) * (1 + boost), 240)
    for _, emitter in ipairs(walkEmitters) do
        if emitter and emitter.Parent then
            emitter.Color = seq
            emitter.Texture = style.particleTexture
            emitter.Speed = NumberRange.new(
                style.speedMin * (1 + boost * 0.6),
                style.speedMax * (1 + boost * 0.6)
            )
            emitter.Acceleration = Vector3.new(0, style.accelY or 8, 0)
            emitter.Rate = moving and rate or 0
            emitter.Enabled = moving
        end
    end

    if walkAura and walkAura.Parent then
        walkAura.Color = seq
        walkAura.Rate = moving and math.min(12 * power * (1 + boost), 40) or 0
        walkAura.Enabled = moving
    end

    if walkLight and walkLight.Parent then
        walkLight.Color = ca
        walkLight.Brightness = moving
            and (1.2 + boost * 2.2) * (Config.walk.brightness or 1.5)
            or 0
        walkLight.Range = 8 + boost * 4
    end

    local isFire = style.name == "Fire"
    local isLightning = style.name == "Lightning"
    local brightness = Config.walk.brightness or 1.5
    local rearFlame = walkExtra.rearFlame
    if rearFlame and rearFlame.Parent then
        rearFlame.Texture = isFire
            and "rbxasset://textures/particles/fire_main.dds"
            or style.particleTexture
        rearFlame.Color = seq
        rearFlame.Rate = moving
            and math.min(style.rate * power * (Config.walk.rate or 1) * 0.8, 200)
            or 0
        rearFlame.Enabled = moving
        rearFlame.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(
                0,
                (isFire and 1.7 or 1.0) * brightness * 0.75
            ),
            NumberSequenceKeypoint.new(1, 0.08),
        })
        rearFlame.Speed = NumberRange.new(
            (isFire and 1.8 or 4) * (1 + boost * 0.5),
            (isFire and 4.5 or 9) * (1 + boost * 0.5)
        )
        rearFlame.Acceleration = Vector3.new(
            0,
            isFire and 8 or (style.accelY or 3),
            0
        )
    end
    local rearSparks = walkExtra.rearSparks
    if rearSparks and rearSparks.Parent then
        rearSparks.Color = seq
        rearSparks.Rate = moving
            and math.min(style.rate * power * (Config.walk.rate or 1) * 0.5, 100)
            or 0
        rearSparks.Enabled = moving
        rearSparks.Speed = NumberRange.new(
            3 * (1 + boost * 0.6),
            (isLightning and 14 or 8) * (1 + boost * 0.6)
        )
        rearSparks.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(
                0,
                (isLightning and 0.5 or 0.3) * brightness
            ),
            NumberSequenceKeypoint.new(1, 0),
        })
    end
    local rearLight = walkExtra.rearLight
    if rearLight and rearLight.Parent then
        rearLight.Color = ca
        rearLight.Brightness = moving
            and (isFire and 3.2 or 1.6) * brightness
            or 0
        rearLight.Range = 10 + boost * 4
    end
    if isLightning and moving then
        walkExtra.boltAcc = (walkExtra.boltAcc or 0) + (dt or 0.016)
        if walkExtra.boltAcc >= 0.26 + math.random() * 0.34 then
            walkExtra.boltAcc = 0
            if walkExtra.spawnBolt then
                walkExtra.spawnBolt(root, ca, cb)
            end
        end
    else
        walkExtra.boltAcc = 0
    end
end

--// orbit fx
local orbitEntities = {}
local orbitAcc = 0

local function clearOrbit()
    for _, entity in ipairs(orbitEntities) do
        if entity.model then
            entity.model:Destroy()
        end
    end
    orbitEntities = {}
    orbitAcc = 0
end

local function orbitColor()
    if Config.orbit.rainbow then
        return Color3.fromHSV((tick() * 0.35 + math.random()) % 1, 0.85, 1)
    end
    return Config.orbit.color
end

local function fxPart(model, size, cf, color, transparency, material, shape)
    return new("Part", {
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Size = size,
        CFrame = cf,
        Color = color,
        Transparency = transparency or 0,
        Material = material or Enum.Material.SmoothPlastic,
        Shape = shape or Enum.PartType.Block,
    }, model)
end

local function registerOrbit(model, base, life, kind, extra)
    local parts = {}
    local lights = {}
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") then
            parts[#parts + 1] = { part = d, base = d.Transparency }
        elseif d:IsA("PointLight") then
            lights[#lights + 1] = { light = d, base = d.Brightness }
        end
    end
    orbitEntities[#orbitEntities + 1] = {
        model = model,
        base = base,
        t0 = tick(),
        life = life,
        kind = kind,
        parts = parts,
        lights = lights,
        phase = math.random() * math.pi * 2,
        scale = extra and extra.scale or 1,
        trail = extra and extra.trail or nil,
        emitter = extra and extra.emitter or nil,
        wingL = extra and extra.wingL or nil,
        wingR = extra and extra.wingR or nil,
        wingLOffset = extra and extra.wingLOffset or nil,
        wingROffset = extra and extra.wingROffset or nil,
    }
end

local function spawnSparkle(base, col, scale)
    local model = new("Model", { Name = "BenchSparkle" }, fxFolder)
    local core = fxPart(
        model,
        Vector3.new(0.2, 0.2, 0.2) * scale,
        CFrame.new(base),
        col,
        0.05,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    model.PrimaryPart = core

    for i = 1, 4 do
        local ang = (i - 1) / 4 * math.pi * 2
        fxPart(
            model,
            Vector3.new(0.05, 0.42, 0.05) * scale,
            CFrame.new(base) * CFrame.Angles(math.rad(35), ang, math.rad(28)),
            col:Lerp(Color3.new(1, 1, 1), 0.25),
            0.15,
            Enum.Material.Neon,
            Enum.PartType.Block
        )
    end

    new("PointLight", {
        Brightness = 1.4,
        Range = 7,
        Color = col,
    }, core)

    local emitter = new("ParticleEmitter", {
        Color = ColorSequence.new(col),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.28 * scale),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.4, 0.8),
        Speed = NumberRange.new(0.5, 1.8),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 10,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
    }, core)

    registerOrbit(model, base, 2.4 + math.random() * 0.6, 1, {
        scale = scale,
        emitter = emitter,
    })
end

local function spawnLantern(base, col, scale)
    local model = new("Model", { Name = "BenchLantern" }, fxFolder)
    local frameColor = Color3.fromRGB(48, 30, 20)
    local paperColor = col:Lerp(Color3.fromRGB(255, 245, 220), 0.55)

    local root = fxPart(
        model,
        Vector3.new(0.2, 0.2, 0.2) * scale,
        CFrame.new(base),
        Color3.new(1, 1, 1),
        1,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Block
    )
    model.PrimaryPart = root

    fxPart(
        model,
        Vector3.new(0.62, 0.52, 0.52) * scale,
        CFrame.new(base) * CFrame.Angles(0, 0, math.rad(90)),
        paperColor,
        0.45,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Cylinder
    )

    for i = 1, 4 do
        local ang = (i - 1) / 4 * math.pi * 2
        fxPart(
            model,
            Vector3.new(0.05, 0.64, 0.05) * scale,
            CFrame.new(base + Vector3.new(
                math.cos(ang) * 0.28 * scale,
                0,
                math.sin(ang) * 0.28 * scale
            )),
            frameColor,
            0,
            Enum.Material.Wood,
            Enum.PartType.Block
        )
    end

    fxPart(
        model,
        Vector3.new(0.07, 0.68, 0.68) * scale,
        CFrame.new(base + Vector3.new(0, 0.32 * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Cylinder
    )
    fxPart(
        model,
        Vector3.new(0.07, 0.68, 0.68) * scale,
        CFrame.new(base + Vector3.new(0, -0.32 * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Cylinder
    )

    fxPart(
        model,
        Vector3.new(0.07, 0.8, 0.8) * scale,
        CFrame.new(base + Vector3.new(0, 0.37 * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Cylinder
    )
    fxPart(
        model,
        Vector3.new(0.07, 0.62, 0.62) * scale,
        CFrame.new(base + Vector3.new(0, 0.43 * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Cylinder
    )
    fxPart(
        model,
        Vector3.new(0.07, 0.4, 0.4) * scale,
        CFrame.new(base + Vector3.new(0, 0.49 * scale, 0)) * CFrame.Angles(0, 0, math.rad(90)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Cylinder
    )
    fxPart(
        model,
        Vector3.new(0.1, 0.1, 0.1) * scale,
        CFrame.new(base + Vector3.new(0, 0.55 * scale, 0)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Ball
    )

    fxPart(
        model,
        Vector3.new(0.04, 0.3, 0.04) * scale,
        CFrame.new(base + Vector3.new(-0.19 * scale, 0.66 * scale, 0)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Block
    )
    fxPart(
        model,
        Vector3.new(0.04, 0.3, 0.04) * scale,
        CFrame.new(base + Vector3.new(0.19 * scale, 0.66 * scale, 0)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Block
    )
    fxPart(
        model,
        Vector3.new(0.42, 0.04, 0.04) * scale,
        CFrame.new(base + Vector3.new(0, 0.81 * scale, 0)),
        frameColor,
        0,
        Enum.Material.Wood,
        Enum.PartType.Block
    )

    fxPart(
        model,
        Vector3.new(0.03, 0.16, 0.03) * scale,
        CFrame.new(base + Vector3.new(0, -0.4 * scale, 0)),
        Color3.fromRGB(150, 30, 30),
        0,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Block
    )
    fxPart(
        model,
        Vector3.new(0.08, 0.08, 0.08) * scale,
        CFrame.new(base + Vector3.new(0, -0.5 * scale, 0)),
        Color3.fromRGB(190, 40, 40),
        0,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Ball
    )

    local flame = fxPart(
        model,
        Vector3.new(0.3, 0.3, 0.3) * scale,
        CFrame.new(base),
        col,
        0.05,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    new("PointLight", {
        Brightness = 2.2,
        Range = 8,
        Color = col,
    }, flame)

    local emitter = new("ParticleEmitter", {
        Color = ColorSequence.new(col, col:Lerp(Color3.new(1, 1, 1), 0.4)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.18 * scale),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.4, 0.9),
        Speed = NumberRange.new(0.8, 2),
        SpreadAngle = Vector2.new(25, 25),
        Acceleration = Vector3.new(0, 3, 0),
        Rate = 8,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/fire_main.dds",
    }, flame)

    registerOrbit(model, base, 5 + math.random(), 2, {
        scale = scale,
        emitter = emitter,
    })
end

local function spawnFirefly(base, col, scale)
    local model = new("Model", { Name = "BenchFirefly" }, fxFolder)
    local dark = Color3.fromRGB(26, 24, 30)
    local baseCF = CFrame.new(base)

    local abdomen = fxPart(
        model,
        Vector3.new(0.16, 0.16, 0.16) * scale,
        baseCF,
        col,
        0.05,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    model.PrimaryPart = abdomen

    fxPart(
        model,
        Vector3.new(0.12, 0.12, 0.14) * scale,
        baseCF * CFrame.new(0, 0, -0.1 * scale),
        dark,
        0,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Ball
    )
    fxPart(
        model,
        Vector3.new(0.09, 0.09, 0.09) * scale,
        baseCF * CFrame.new(0, 0.01 * scale, -0.18 * scale),
        dark,
        0,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Ball
    )

    local wingLOffset = CFrame.new(-0.07 * scale, 0.06 * scale, 0.01 * scale)
        * CFrame.Angles(0, math.rad(18), math.rad(38))
    local wingROffset = CFrame.new(0.07 * scale, 0.06 * scale, 0.01 * scale)
        * CFrame.Angles(0, math.rad(-18), math.rad(-38))

    local wingL = fxPart(
        model,
        Vector3.new(0.02, 0.1, 0.2) * scale,
        baseCF * wingLOffset,
        Color3.fromRGB(220, 255, 240),
        0.35,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Block
    )
    local wingR = fxPart(
        model,
        Vector3.new(0.02, 0.1, 0.2) * scale,
        baseCF * wingROffset,
        Color3.fromRGB(220, 255, 240),
        0.35,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Block
    )

    fxPart(
        model,
        Vector3.new(0.012, 0.12, 0.012) * scale,
        baseCF * CFrame.new(-0.03 * scale, 0.07 * scale, -0.22 * scale)
            * CFrame.Angles(math.rad(-25), 0, math.rad(20)),
        dark,
        0,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Block
    )
    fxPart(
        model,
        Vector3.new(0.012, 0.12, 0.012) * scale,
        baseCF * CFrame.new(0.03 * scale, 0.07 * scale, -0.22 * scale)
            * CFrame.Angles(math.rad(-25), 0, math.rad(-20)),
        dark,
        0,
        Enum.Material.SmoothPlastic,
        Enum.PartType.Block
    )

    local a0 = new("Attachment", {
        Position = Vector3.new(0, 0, 0.09 * scale),
    }, abdomen)
    local a1 = new("Attachment", {
        Position = Vector3.new(0, 0, -0.07 * scale),
    }, abdomen)
    local trail = new("Trail", {
        Attachment0 = a0,
        Attachment1 = a1,
        Lifetime = 0.35,
        MinLength = 0.05,
        LightEmission = 1,
        LightInfluence = 0,
        FaceCamera = true,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        TextureMode = Enum.TextureMode.Stretch,
        WidthScale = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.18 * scale),
            NumberSequenceKeypoint.new(1, 0.01),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Color = ColorSequence.new(col),
    }, abdomen)

    new("PointLight", {
        Brightness = 1.6,
        Range = 5,
        Color = col,
    }, abdomen)

    local emitter = new("ParticleEmitter", {
        Color = ColorSequence.new(col),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.12 * scale),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.3, 0.7),
        Speed = NumberRange.new(0.2, 1),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 8,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
    }, abdomen)

    registerOrbit(model, base, 3.6 + math.random(), 3, {
        scale = scale,
        trail = trail,
        emitter = emitter,
        wingL = wingL,
        wingR = wingR,
        wingLOffset = wingLOffset,
        wingROffset = wingROffset,
    })
end

do
local function spawnSnow(base, col, scale)
    local model = new("Model", { Name = "BenchSnowOrb" }, fxFolder)
    local ice = Color3.fromRGB(198, 238, 255)
    local deep = Color3.fromRGB(120, 196, 255)

    local core = fxPart(
        model,
        Vector3.new(1.35, 1.35, 1.35) * scale,
        CFrame.new(base),
        col,
        0.08,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    model.PrimaryPart = core

    fxPart(
        model,
        Vector3.new(0.82, 0.82, 0.82) * scale,
        CFrame.new(base),
        Color3.new(1, 1, 1),
        0.02,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )

    -- vo bang: 3 vong nghieng
    for i = 1, 3 do
        fxPart(
            model,
            Vector3.new(0.055, 2.55, 2.55) * scale,
            CFrame.new(base)
                * CFrame.Angles(0, i * math.pi / 3, 0)
                * CFrame.Angles(0, 0, math.rad(90)),
            ice,
            0.34,
            Enum.Material.Neon,
            Enum.PartType.Cylinder
        )
    end

    -- 6 canh tuyet toa ra mat phang ngang
    for i = 1, 6 do
        local ang = (i - 1) * math.pi / 3
        local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
        local armCenter = base + dir * 1.42 * scale
        fxPart(
            model,
            Vector3.new(0.075, 0.075, 1.55) * scale,
            CFrame.lookAt(armCenter, armCenter + dir),
            ice,
            0.12,
            Enum.Material.Neon,
            Enum.PartType.Block
        )
        for side = -1, 1, 2 do
            local bAng = ang + side * math.rad(42)
            local bDir = Vector3.new(math.cos(bAng), 0, math.sin(bAng))
            local bStart = base + dir * 1.12 * scale
            local bCenter = bStart + bDir * 0.48 * scale
            fxPart(
                model,
                Vector3.new(0.05, 0.05, 0.82) * scale,
                CFrame.lookAt(bCenter, bCenter + bDir),
                ice,
                0.26,
                Enum.Material.Neon,
                Enum.PartType.Block
            )
        end
        -- dau canh ket tinh
        fxPart(
            model,
            Vector3.new(0.22, 0.22, 0.22) * scale,
            CFrame.new(base + dir * 2.2 * scale),
            deep,
            0.05,
            Enum.Material.Neon,
            Enum.PartType.Ball
        )
    end

    -- 8 tinh the bang huong ra ngoai
    for i = 1, 8 do
        local ang = (i - 1) * math.pi / 4
        local rise = (i % 2 == 0) and 0.42 or -0.3
        local dir = Vector3.new(math.cos(ang), rise, math.sin(ang)).Unit
        local p = base + dir * 0.82 * scale
        fxPart(
            model,
            Vector3.new(0.11, 0.11, 0.82) * scale,
            CFrame.lookAt(p, p + dir),
            ice,
            0.08,
            Enum.Material.Neon,
            Enum.PartType.Block
        )
    end

    new("PointLight", {
        Brightness = 2.8,
        Range = 16,
        Color = col,
    }, core)

    local emitter = new("ParticleEmitter", {
        Color = ColorSequence.new(ice, Color3.new(1, 1, 1)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.22 * scale),
            NumberSequenceKeypoint.new(0.6, 0.14 * scale),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.9, 1.8),
        Speed = NumberRange.new(0.2, 0.9),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 12,
        LightEmission = 0.8,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
    }, core)

    registerOrbit(model, base, 7 + math.random() * 2, 6, {
        scale = scale,
        emitter = emitter,
    })
end

local function spawnSkyOrb(base, col, scale)
    local model = new("Model", { Name = "BenchSkyOrb" }, fxFolder)
    local pale = col:Lerp(Color3.new(1, 1, 1), 0.55)
    local core = fxPart(
        model,
        Vector3.new(2.1, 2.1, 2.1) * scale,
        CFrame.new(base),
        col,
        0.12,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )
    model.PrimaryPart = core

    fxPart(
        model,
        Vector3.new(1.35, 1.35, 1.35) * scale,
        CFrame.new(base),
        Color3.new(1, 1, 1),
        0.02,
        Enum.Material.Neon,
        Enum.PartType.Ball
    )

    -- vong nang luong lon quanh orb
    fxPart(
        model,
        Vector3.new(0.09, 5.6, 5.6) * scale,
        CFrame.new(base) * CFrame.Angles(0, 0, math.rad(90)),
        pale,
        0.32,
        Enum.Material.Neon,
        Enum.PartType.Cylinder
    )
    fxPart(
        model,
        Vector3.new(0.06, 6.4, 6.4) * scale,
        CFrame.new(base)
            * CFrame.Angles(math.rad(58), 0, 0)
            * CFrame.Angles(0, 0, math.rad(90)),
        col,
        0.48,
        Enum.Material.Neon,
        Enum.PartType.Cylinder
    )
    fxPart(
        model,
        Vector3.new(0.05, 7.2, 7.2) * scale,
        CFrame.new(base)
            * CFrame.Angles(0, math.rad(32), math.rad(24)),
        col,
        0.62,
        Enum.Material.Neon,
        Enum.PartType.Cylinder
    )

    -- ve tinh nho bay quanh
    for i = 1, 5 do
        local ang = (i - 1) * math.pi * 2 / 5
        local r = (3.0 + (i % 2) * 0.45) * scale
        fxPart(
            model,
            Vector3.new(0.34, 0.34, 0.34) * scale,
            CFrame.new(base + Vector3.new(
                math.cos(ang) * r,
                math.sin(ang * 2) * 0.55 * scale,
                math.sin(ang) * r
            )),
            pale,
            0.04,
            Enum.Material.Neon,
            Enum.PartType.Ball
        )
    end

    new("PointLight", {
        Brightness = 4,
        Range = 26,
        Color = col,
    }, core)

    local emitter = new("ParticleEmitter", {
        Color = ColorSequence.new(pale, col),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.5 * scale),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(1.2, 2.4),
        Speed = NumberRange.new(0.4, 1.6),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 9,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
    }, core)

    registerOrbit(model, base, 10 + math.random() * 3, 7, {
        scale = scale,
        emitter = emitter,
    })
end
ui.spawnSnow = spawnSnow
ui.spawnSkyOrb = spawnSkyOrb
end

local function updateOrbit(dt)
    dt = dt or 0.016
    local now = tick()
    local radius = Config.orbit.radius or 3.5
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local persistent = Config.orbit.persistent and Config.orbit.enabled
    if ui.orbitPersistentPrev and not persistent then
        clearOrbit()
    end
    ui.orbitPersistentPrev = persistent

    for i = #orbitEntities, 1, -1 do
        local entity = orbitEntities[i]
        local age = now - entity.t0
        local a = entity.life and (age / entity.life) or 0
        if not entity.model or not entity.model.Parent
            or (not persistent and a >= 1) then
            if entity.model then
                entity.model:Destroy()
            end
            table.remove(orbitEntities, i)
        else
            local modelCF
            local fade = math.clamp(a * a, 0, 1)
            if persistent and root then
                if not entity.orbitRadius then
                    local rel = entity.base - root.Position
                    entity.orbitRadius = math.clamp(
                        rel.Magnitude,
                        0.5,
                        radius * 1.6
                    )
                    entity.orbitAngle = math.atan2(rel.Z, rel.X)
                    local maxY = (entity.kind == 6 or entity.kind == 7) and 40 or 3
                    entity.orbitY = math.clamp(rel.Y, -3, maxY)
                    entity.orbitSpeed = 0.12 + math.random() * 0.22
                end
                local angle = entity.orbitAngle + now * entity.orbitSpeed
                local r = entity.orbitRadius
                local y = entity.orbitY + math.sin(now * 1.1 + entity.phase) * 0.35
                local pos = root.Position + Vector3.new(
                    math.cos(angle) * r,
                    y,
                    math.sin(angle) * r
                )
                local tangent = Vector3.new(-math.sin(angle), 0, math.cos(angle))
                modelCF = CFrame.lookAt(pos, pos + tangent)
                if entity.kind == 1 then
                    modelCF = modelCF * CFrame.Angles(now * 2, now * 2.6, now * 1.4)
                elseif entity.kind == 6 then
                    modelCF = modelCF
                        * CFrame.Angles(now * 0.5, now * 0.7, now * 0.3)
                elseif entity.kind == 7 then
                    modelCF = modelCF
                        * CFrame.Angles(now * 0.24, now * 0.36, now * 0.12)
                end
            elseif persistent then
                modelCF = CFrame.new(entity.base)
            elseif entity.kind == 2 then
                local pos = entity.base + Vector3.new(
                    math.sin(age * 0.6 + entity.phase) * 0.35,
                    age * 1.1 + math.sin(age * 1.8 + entity.phase) * 0.25,
                    math.cos(age * 0.5 + entity.phase) * 0.35
                )
                modelCF = CFrame.new(pos)
                    * CFrame.Angles(
                        0,
                        age * 0.7 + entity.phase,
                        math.sin(age * 1.3 + entity.phase) * 0.08
                    )
            elseif entity.kind == 6 then
                local pos = entity.base + Vector3.new(
                    math.sin(age * 0.5 + entity.phase) * 0.6,
                    math.sin(age * 0.9 + entity.phase) * 0.35,
                    math.cos(age * 0.55 + entity.phase) * 0.6
                )
                modelCF = CFrame.new(pos)
                    * CFrame.Angles(
                        math.sin(age * 0.7 + entity.phase) * 0.12,
                        age * 0.55 + entity.phase,
                        math.cos(age * 0.6 + entity.phase) * 0.10
                    )
            elseif entity.kind == 7 then
                local pos = entity.base + Vector3.new(
                    math.sin(age * 0.32 + entity.phase) * 1.1,
                    math.sin(age * 0.55 + entity.phase) * 0.55,
                    math.cos(age * 0.30 + entity.phase) * 1.1
                )
                modelCF = CFrame.new(pos)
                    * CFrame.Angles(
                        age * 0.28 + entity.phase,
                        age * 0.42 + entity.phase,
                        age * 0.16
                    )
            elseif entity.kind == 3 then
                local pos = entity.base + Vector3.new(
                    math.sin(age * 1.7 + entity.phase) * 1.3,
                    math.sin(age * 2.3 + entity.phase * 1.7) * 0.55 + age * 0.35,
                    math.cos(age * 1.3 + entity.phase) * 1.3
                )
                local nextPos = entity.base + Vector3.new(
                    math.sin((age + 0.08) * 1.7 + entity.phase) * 1.3,
                    math.sin((age + 0.08) * 2.3 + entity.phase * 1.7) * 0.55
                        + (age + 0.08) * 0.35,
                    math.cos((age + 0.08) * 1.3 + entity.phase) * 1.3
                )
                local dir = nextPos - pos
                if dir.Magnitude < 0.001 then
                    dir = Vector3.new(0, 0, 1)
                end
                modelCF = CFrame.lookAt(pos, pos + dir.Unit)
            else
                local pos = entity.base + Vector3.new(
                    math.sin(age * 0.9 + entity.phase) * 0.4,
                    age * 1.6,
                    math.cos(age * 0.8 + entity.phase) * 0.4
                )
                modelCF = CFrame.new(pos)
                    * CFrame.Angles(age * 2.2, age * 3.1, age * 1.7)
            end

            entity.model:PivotTo(modelCF)
            if entity.wingL then
                local flap = math.sin(age * 34 + entity.phase) * 0.55
                entity.wingL.CFrame = modelCF * entity.wingLOffset
                    * CFrame.Angles(0, 0, flap)
                entity.wingR.CFrame = modelCF * entity.wingROffset
                    * CFrame.Angles(0, 0, -flap)
            end

            if persistent then
                for _, entry in ipairs(entity.parts) do
                    entry.part.Transparency = entry.base
                end
                for _, entry in ipairs(entity.lights) do
                    entry.light.Brightness = entry.base
                end
                if entity.trail then
                    entity.trail.Enabled = true
                end
                if entity.emitter then
                    entity.emitter.Enabled = true
                end
            else
                for _, entry in ipairs(entity.parts) do
                    entry.part.Transparency = math.clamp(
                        entry.base + (1 - entry.base) * fade,
                        0,
                        1
                    )
                end
                for _, entry in ipairs(entity.lights) do
                    entry.light.Brightness = entry.base * (1 - fade)
                end
                if entity.trail and a > 0.6 then
                    entity.trail.Enabled = false
                end
                if entity.emitter and a > 0.65 then
                    entity.emitter.Enabled = false
                end
            end
        end
    end

    if not Config.orbit.enabled then
        return
    end

    local kind = Config.orbit.kind
    local count = math.max(Config.orbit.count or 8, 1)
    local baseCap = 20
    if kind == 2 then
        baseCap = 12
    elseif kind == 3 then
        baseCap = 16
    elseif kind == 6 then
        baseCap = 10
    elseif kind == 7 then
        baseCap = 7
    end
    local cap = math.floor(baseCap * (1 + radius / 20) * (0.55 + count / 12))
    cap = math.clamp(cap, baseCap, 90)
    if #orbitEntities > cap then
        for i = #orbitEntities, cap + 1, -1 do
            local entity = orbitEntities[i]
            if entity and entity.model then
                entity.model:Destroy()
            end
            table.remove(orbitEntities, i)
        end
    end
    if #orbitEntities >= cap then
        return
    end

    orbitAcc = orbitAcc + dt
    local baseInterval = 1
    if kind == 2 then
        baseInterval = 2.4
    elseif kind == 3 then
        baseInterval = 1.5
    elseif kind == 6 then
        baseInterval = 2.2
    elseif kind == 7 then
        baseInterval = 3.2
    end
    local interval = baseInterval / math.max(count * (1 + radius / 28), 1)
    interval = math.max(interval, 0.05)
    if orbitAcc < interval then
        return
    end
    orbitAcc = 0

    if not root then
        return
    end

    local scale = 0.7 + (Config.orbit.size or 1) * 0.3
    local angle = math.random() * math.pi * 2
    local dist = radius * (0.45 + math.random() * 0.75)
    local orbitY
    if kind == 2 then
        orbitY = -2.4 + math.random() * 0.8
    elseif kind == 3 then
        orbitY = -0.5 + math.random() * 2.5
    elseif kind == 6 then
        -- tuyet roi cao tren dau, khong bam sat mat dat
        orbitY = 10 + math.random() * 7
    elseif kind == 7 then
        -- orb lung hung tren troi
        orbitY = 18 + math.random() * 12
    else
        orbitY = -1 + math.random() * 3
    end
    local base = root.Position + Vector3.new(
        math.cos(angle) * dist,
        orbitY,
        math.sin(angle) * dist
    )

    local col = orbitColor()
    if kind == 2 then
        spawnLantern(base, col, scale)
    elseif kind == 3 then
        spawnFirefly(base, col, scale)
    elseif kind == 6 then
        ui.spawnSnow(base, col, scale)
    elseif kind == 7 then
        ui.spawnSkyOrb(base, col, scale)
    else
        spawnSparkle(base, col, scale)
    end
    local entity = orbitEntities[#orbitEntities]
    if entity then
        entity.orbitRadius = dist
        entity.orbitY = orbitY
        entity.orbitAngle = angle
        entity.orbitSpeed = (0.10 + math.random() * 0.22)
            * (kind == 3 and 1.8 or (kind == 7 and 0.45 or 1))
    end
end

--// cosmetic engine + music player
local function initCosmeticsAndMusic()
    local COS_KEYS = {
        "hat", "halo", "wizard", "wings", "dragonwings", "crown", "dragon",
        "firedragon", "trident", "thorhammer", "scythe", "orb", "cape",
        "starCrown", "energyOrb", "constellationAura", "neonHalo",
    }
    local cosFolder = new("Folder", { Name = "BenchCosmetics" }, fxFolder)
    local worldModels = {}
    local previewWorld = nil
    local previewChar = nil
    local previewModels = {}
    local previewAngles = {}
    local previewSpin = 0
    local previewYaw = 0
    local previewPitch = 0
    local previewDrag = nil
    local previewRing = nil
    local previewHand = nil
    local previewHandShown = false
    local previewBodyParts = {}
    local previewItemTarget = Vector3.new(0, 0.8, 0)
    local previewItemRadius = 7
    local saveAcc = 0
    local petStates = {}
    local PET_KEYS = { dragon = true, firedragon = true }

    local function addCosPart(model, parts, size, offset, color, transparency, shape, extra)
        local class = (extra and extra.class) or "Part"
        local props = {
            Size = size,
            CFrame = offset,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = (extra and extra.material) or Enum.Material.Neon,
            Color = color,
            Transparency = transparency or 0,
        }
        if shape and class == "Part" then
            props.Shape = shape
        end
        local part = new(class, props, model)
        local item = {
            part = part,
            size = size,
            offset = offset,
            baseTrans = transparency or 0,
            kind = (extra and extra.kind) or "static",
            side = (extra and extra.side) or 1,
            radius = (extra and extra.radius) or 0,
            y = (extra and extra.y) or 0,
            angle = (extra and extra.angle) or 0,
            lerp = (extra and extra.lerp) or 0,
            fixed = extra and extra.fixed or nil,
            pivot = extra and extra.pivot or nil,
            pivot2 = extra and extra.pivot2 or nil,
            phase = (extra and extra.phase) or 0,
            amp = extra and extra.amp or nil,
            flex = (extra and extra.flex) or 0,
            animKind = extra and extra.animKind or nil,
        }
        parts[#parts + 1] = item
        return part
    end

    --// nang cap do hoa: hieu ung phat sang cho cosmetic
    local function addSpecialMesh(part, meshType, meshId, scale, offset)
        local mesh = new("SpecialMesh", {
            MeshType = meshType or Enum.MeshType.Brick,
            MeshId = meshId or "",
            Scale = scale or Vector3.new(1, 1, 1),
            Offset = offset or Vector3.zero,
        }, part)
        return mesh
    end

    local function addParticle(part, opts)
        local o = opts or {}
        local emitter = new("ParticleEmitter", {
            Name = o.name or "CosFx",
            Texture = o.texture or "rbxasset://textures/particles/sparkles_main.dds",
            Color = o.color or ColorSequence.new(part.Color, part.Color),
            Size = o.size or NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.35),
                NumberSequenceKeypoint.new(0.5, 0.15),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = o.transparency or NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(0.7, 0.5),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = o.lifetime or NumberRange.new(0.6, 1.4),
            Rate = o.rate or 12,
            Speed = o.speed or NumberRange.new(0.4, 1.2),
            SpreadAngle = o.spreadAngle or Vector2.new(36, 36),
            Rotation = o.rotation or NumberRange.new(0, 360),
            RotSpeed = o.rotSpeed or NumberRange.new(-90, 90),
            LightEmission = o.lightEmission or 0.65,
            LightInfluence = o.lightInfluence or 0,
            Acceleration = o.acceleration or Vector3.new(0, 0.6, 0),
            Drag = o.drag or 1.5,
            VelocityInheritance = o.velocityInheritance or 0,
            ZOffset = o.zOffset or 0,
        }, part)
        if o.shape then
            emitter.Shape = o.shape
        end
        if o.shapePartial then
            emitter.ShapePartial = o.shapePartial
        end
        if o.lockedToPart then
            emitter.LockedToPart = true
        end
        if o.enabled == false then
            emitter.Enabled = false
        end
        return emitter
    end

    local function addLight(part, opts)
        local o = opts or {}
        local light = new("PointLight", {
            Name = o.name or "CosGlow",
            Color = o.color or part.Color,
            Brightness = o.brightness or 1.2,
            Range = o.range or 8,
            Shadows = o.shadows == true,
        }, part)
        return light
    end

    local function addSparkles(part, opts)
        local o = opts or {}
        local sp = new("Sparkles", {
            Name = o.name or "CosSparkles",
            Color = o.color or part.Color,
            Enabled = o.enabled ~= false,
        }, part)
        return sp
    end

    local function addTrail(part, opts)
        local o = opts or {}
        local a0 = new("Attachment", { Name = "Trail0", Position = o.a0 or Vector3.new(0, 0.5, 0) }, part)
        local a1 = new("Attachment", { Name = "Trail1", Position = o.a1 or Vector3.new(0, -0.5, 0) }, part)
        local trail = new("Trail", {
            Name = o.name or "CosTrail",
            Attachment0 = a0,
            Attachment1 = a1,
            Color = o.color or ColorSequence.new(part.Color, part.Color),
            Transparency = o.transparency or NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.05),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = o.lifetime or 0.35,
            MinLength = o.minLength or 0.05,
            FaceCamera = true,
            LightEmission = o.lightEmission or 0.5,
            LightInfluence = 0,
            WidthScale = o.widthScale or NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0.1),
            }),
        }, part)
        return trail
    end

    local function addBeam(part, opts)
        local o = opts or {}
        local a0 = new("Attachment", { Name = "Beam0", Position = o.a0 or Vector3.new(0, 0, 0) }, part)
        local a1 = new("Attachment", { Name = "Beam1", Position = o.a1 or Vector3.new(0, 0.8, 0) }, part)
        local beam = new("Beam", {
            Name = o.name or "CosBeam",
            Attachment0 = a0,
            Attachment1 = a1,
            Color = o.color or ColorSequence.new(part.Color, part.Color),
            Transparency = o.transparency or NumberSequence.new(0.2),
            Width0 = o.width0 or 0.15,
            Width1 = o.width1 or 0.05,
            Segments = o.segments or 8,
            CurveSize0 = o.curveSize0 or 0,
            CurveSize1 = o.curveSize1 or 0,
            FaceCamera = true,
            LightEmission = o.lightEmission or 0.5,
            LightInfluence = 0,
            Texture = o.texture or "",
            TextureMode = Enum.TextureMode.Stretch,
            TextureSpeed = o.textureSpeed or 0.2,
        }, part)
        return beam
    end

    local function addGlow(part, opts)
        local o = opts or {}
        local h = new("Highlight", {
            Name = o.name or "CosHighlight",
            FillColor = o.fillColor or part.Color,
            OutlineColor = o.outlineColor or Color3.new(1, 1, 1),
            FillTransparency = o.fillTransparency or 0.6,
            OutlineTransparency = o.outlineTransparency or 0.2,
            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        }, part)
        return h
    end

    local function enhanceModel(model, color)
        local target = model:FindFirstChildOfClass("Part") or model:FindFirstChildOfClass("WedgePart")
        if not target then
            return
        end
        addLight(target, { color = color, brightness = 1.25, range = 10 })
        addSparkles(target, { color = color })
        addParticle(target, {
            color = ColorSequence.new(color, color),
            rate = 10,
            lifetime = NumberRange.new(0.6, 1.3),
            size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.28),
                NumberSequenceKeypoint.new(0.5, 0.12),
                NumberSequenceKeypoint.new(1, 0),
            }),
        })
        addGlow(target, {
            fillColor = color,
            outlineColor = color:Lerp(Color3.new(1, 1, 1), 0.4),
            fillTransparency = 0.58,
            outlineTransparency = 0.2,
        })
    end

    local function buildOrb(parent, color)
        local model = new("Model", { Name = "CosOrbVortex" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end
        local magenta = color
        local purple = color:Lerp(Color3.fromRGB(80, 0, 150), 0.5)
        local white = Color3.fromRGB(255, 220, 255)
        add(Vector3.new(0.35, 2.6, 2.6), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.05, Enum.PartType.Cylinder, { kind = "rune", angle = 0, radius = 1.3, y = 0, lerp = 0.05, fixed = white })
        add(Vector3.new(0.18, 2.0, 2.0), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.18, Enum.PartType.Cylinder, { kind = "rune", angle = 0.7, radius = 1.0, y = 0, lerp = 0.12, fixed = magenta })
        for i = 1, 6 do
            local a = (i - 1) * math.pi / 3
            local r = 2.2
            add(Vector3.new(0.22, 0.22, 1.6), CFrame.new(math.cos(a) * r, 0.4, math.sin(a) * r) * CFrame.Angles(0, -a, math.rad(20)), 0.25, Enum.PartType.Block, { kind = "static", lerp = 0.25 + i * 0.04, fixed = magenta })
        end
        add(Vector3.new(0.12, 3.4, 3.4), CFrame.new(0, 0.4, 0) * CFrame.Angles(math.rad(15), 0, math.rad(90)), 0.42, Enum.PartType.Cylinder, { kind = "rune", angle = 1.2, radius = 1.7, y = 0.4, lerp = 0.35, fixed = purple })
        add(Vector3.new(0.06, 5.2, 5.2), CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.72, Enum.PartType.Cylinder, { kind = "static", lerp = 0.6, fixed = purple })
        add(Vector3.new(0.04, 6.0, 6.0), CFrame.new(0, 0.2, 0) * CFrame.Angles(math.rad(30), 0, math.rad(90)), 0.82, Enum.PartType.Cylinder, { kind = "static", lerp = 0.7, fixed = purple })
        for i = 1, 4 do
            local a = (i - 1) * math.pi / 2
            local r = 1.6
            add(Vector3.new(0.12, 2.4, 0.12), CFrame.new(math.cos(a) * r, 1.2, math.sin(a) * r), 0.32, Enum.PartType.Block, { kind = "static", lerp = 0.4, fixed = magenta })
        end
        add(Vector3.new(0.06, 4.6, 4.6), CFrame.new(0, -2.6, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.55, Enum.PartType.Cylinder, { kind = "static", lerp = 0.65, fixed = magenta })
        add(Vector3.new(0.04, 6.2, 6.2), CFrame.new(0, -2.6, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.72, Enum.PartType.Cylinder, { kind = "static", lerp = 0.78, fixed = purple })
        local core = parts[1] and parts[1].part
        if core then
            new("ParticleEmitter", {
                Name = "OrbParticles",
                Color = ColorSequence.new(Color3.fromRGB(255,255,255), magenta),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 0) }),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
                Lifetime = NumberRange.new(1.0, 2.0),
                Speed = NumberRange.new(3, 8),
                SpreadAngle = Vector2.new(180, 180),
                Acceleration = Vector3.new(0, 2, 0),
                Rate = 40,
                LightEmission = 1,
                Texture = "rbxasset://textures/particles/sparkles_main.dds",
            }, core)
            new("PointLight", { Brightness = 4, Range = 24, Color = magenta }, core)
        end
        enhanceModel(model, magenta)
        return { model = model, parts = parts, noSpin = false }
    end
    local function buildCape(parent, color)
        local model = new("Model", { Name = "CosCape" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end
        local col2 = color:Lerp(Color3.new(1,1,1), 0.4)
        -- cape body: layered plates
        for i = 1, 7 do
            local y = -0.2 - i * 0.35
            local w = 1.6 - i * 0.08
            add(Vector3.new(w, 0.12, 0.6 + i * 0.15), CFrame.new(0, y, 0.3 + i * 0.05) * CFrame.Angles(math.rad(15 + i*3), 0, 0), 0.15 + i*0.04, Enum.PartType.Block, { kind = "static", lerp = 0.1 + i*0.05, fixed = color })
        end
        -- shoulder clasps
        for side = -1, 1, 2 do
            add(Vector3.new(0.25, 0.25, 0.25), CFrame.new(side * 0.7, 0.1, 0.1), 0.05, Enum.PartType.Ball, { kind = "static", lerp = 0.05, fixed = col2 })
        end
        -- particle flow
        local core = parts[1] and parts[1].part
        if core then
            new("ParticleEmitter", {
                Name = "CapeFlow",
                Color = ColorSequence.new(color, col2),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0) }),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
                Lifetime = NumberRange.new(0.6, 1.2),
                Speed = NumberRange.new(2, 5),
                SpreadAngle = Vector2.new(20, 20),
                Acceleration = Vector3.new(0, -1, 2),
                Rate = 25,
                LightEmission = 0.8,
                EmissionDirection = Enum.NormalId.Back,
            }, core)
            new("PointLight", { Brightness = 1.5, Range = 10, Color = color }, core)
        end
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = false }
    end

    local function buildStarCrown(parent, color)
        local model = new("Model", { Name = "CosStarCrown" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end
        local white = Color3.fromRGB(255, 250, 220)
        -- base ring
        add(Vector3.new(0.12, 3.0, 3.0), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.15, Enum.PartType.Cylinder, { kind = "rune", angle = 0, radius = 1.5, y = 0, lerp = 0.1 })
        -- 5 star spikes
        for i = 1, 5 do
            local a = (i - 1) * math.pi * 2 / 5
            local r = 1.5
            add(Vector3.new(0.15, 0.15, 0.8), CFrame.new(math.cos(a)*r, 0.6, math.sin(a)*r) * CFrame.Angles(math.rad(-20), -a, 0), 0.05, Enum.PartType.Block, { kind = "static", lerp = 0.2, fixed = color })
            add(Vector3.new(0.3, 0.3, 0.3), CFrame.new(math.cos(a)*r, 1.0, math.sin(a)*r), 0.02, Enum.PartType.Ball, { kind = "static", lerp = 0.1, fixed = white })
            -- small star particle
            local p = parts[#parts].part
            if p then
                new("ParticleEmitter", {
                    Name = "StarSpark",
                    Color = ColorSequence.new(white, color),
                    Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0) }),
                    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
                    Lifetime = NumberRange.new(0.5, 1.2),
                    Speed = NumberRange.new(0.3, 1),
                    SpreadAngle = Vector2.new(180, 180),
                    Rate = 4,
                    LightEmission = 1,
                    Texture = "rbxasset://textures/particles/sparkles_main.dds",
                }, p)
            end
        end
        -- floating stars around
        for i = 1, 8 do
            local a = (i - 1) * math.pi / 4
            local r = 2.0
            add(Vector3.new(0.12, 0.12, 0.12), CFrame.new(math.cos(a)*r, 0.3, math.sin(a)*r), 0.05, Enum.PartType.Ball, { kind = "rune", angle = a, radius = r, y = 0.3, lerp = 0.35, fixed = white })
        end
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = false }
    end

    local function buildEnergyOrb(parent, color)
        local model = new("Model", { Name = "CosEnergyOrb" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end
        local white = Color3.fromRGB(255, 255, 255)
        local count = 6
        -- central core
        add(Vector3.new(0.8, 0.8, 0.8), CFrame.new(0, 0, 0), 0.05, Enum.PartType.Ball, { kind = "static", lerp = 0.05, fixed = white })
        add(Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 0, 0), 0.25, Enum.PartType.Ball, { kind = "static", lerp = 0.15 })
        -- orbiting orbs
        for i = 1, count do
            local a = (i - 1) * math.pi * 2 / count
            local r = 2.0
            add(Vector3.new(0.4, 0.4, 0.4), CFrame.new(math.cos(a)*r, 0.2, math.sin(a)*r), 0.05, Enum.PartType.Ball, { kind = "rune", angle = a, radius = r, y = 0.2, lerp = 0.2, fixed = color })
            local p = parts[#parts].part
            if p then
                new("ParticleEmitter", {
                    Name = "OrbTrail",
                    Color = ColorSequence.new(color, white),
                    Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0) }),
                    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
                    Lifetime = NumberRange.new(0.4, 0.8),
                    Speed = NumberRange.new(0.5, 1.5),
                    SpreadAngle = Vector2.new(180, 180),
                    Rate = 8,
                    LightEmission = 1,
                    Texture = "rbxasset://textures/particles/sparkles_main.dds",
                }, p)
            end
        end
        -- outer shell
        add(Vector3.new(0.05, 3.6, 3.6), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.7, Enum.PartType.Cylinder, { kind = "static", lerp = 0.6 })
        local core = parts[1] and parts[1].part
        if core then
            new("PointLight", { Brightness = 2.5, Range = 16, Color = color }, core)
        end
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = false }
    end

    local function buildConstellationAura(parent, color)
        local model = new("Model", { Name = "CosConstellationAura" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end
        local white = Color3.fromRGB(255, 255, 255)
        -- star nodes (12)
        local nodes = {}
        for i = 1, 12 do
            local a = (i - 1) * math.pi / 6
            local r = 1.8 + (i % 3) * 0.3
            local y = (i % 4) * 0.25 - 0.4
            add(Vector3.new(0.15, 0.15, 0.15), CFrame.new(math.cos(a)*r, y, math.sin(a)*r), 0.05, Enum.PartType.Ball, { kind = "rune", angle = a, radius = r, y = y, lerp = 0.1, fixed = white })
            nodes[#nodes+1] = { a = a, r = r, y = y }
        end
        -- connect lines between adjacent nodes
        for i = 1, #nodes do
            local n1 = nodes[i]
            local n2 = nodes[(i % #nodes) + 1]
            local p1 = Vector3.new(math.cos(n1.a)*n1.r, n1.y, math.sin(n1.a)*n1.r)
            local p2 = Vector3.new(math.cos(n2.a)*n2.r, n2.y, math.sin(n2.a)*n2.r)
            local mid = (p1 + p2) * 0.5
            local len = (p1 - p2).Magnitude
            if len > 0.5 then
                add(Vector3.new(0.04, 0.04, len), CFrame.lookAt(mid, p2), 0.35, Enum.PartType.Block, { kind = "static", lerp = 0.4, fixed = color })
            end
        end
        -- center core
        add(Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 0, 0), 0.05, Enum.PartType.Ball, { kind = "static", lerp = 0.05, fixed = white })
        local core = parts[#parts].part
        if core then
            new("ParticleEmitter", {
                Name = "ConstellationSpark",
                Color = ColorSequence.new(white, color),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0) }),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) }),
                Lifetime = NumberRange.new(0.8, 1.6),
                Speed = NumberRange.new(0.5, 2),
                SpreadAngle = Vector2.new(180, 180),
                Rate = 12,
                LightEmission = 1,
                Texture = "rbxasset://textures/particles/sparkles_main.dds",
            }, core)
            new("PointLight", { Brightness = 2, Range = 14, Color = color }, core)
        end
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = false }
    end

    local function buildNeonHalo(parent, color)
        local model = new("Model", { Name = "CosNeonHalo" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end
        local white = Color3.fromRGB(255, 255, 255)
        -- main ring
        add(Vector3.new(0.15, 4.0, 4.0), CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.1, Enum.PartType.Cylinder, { kind = "rune", angle = 0, radius = 2.0, y = 0.6, lerp = 0.1 })
        -- inner ring
        add(Vector3.new(0.08, 3.2, 3.2), CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.3, Enum.PartType.Cylinder, { kind = "rune", angle = 0.5, radius = 1.6, y = 0.6, lerp = 0.25 })
        -- outer glow ring
        add(Vector3.new(0.05, 4.8, 4.8), CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), 0.6, Enum.PartType.Cylinder, { kind = "static", lerp = 0.5 })
        -- spikes around ring
        for i = 1, 12 do
            local a = (i - 1) * math.pi / 6
            local r = 2.0
            add(Vector3.new(0.1, 0.6, 0.1), CFrame.new(math.cos(a)*r, 0.6, math.sin(a)*r) * CFrame.Angles(0, -a, math.rad(-30)), 0.15, Enum.PartType.Block, { kind = "static", lerp = 0.3, fixed = color })
        end
        -- center gem
        add(Vector3.new(0.35, 0.35, 0.35), CFrame.new(0, 0.6, -2.1), 0.02, Enum.PartType.Ball, { kind = "static", lerp = 0.05, fixed = white })
        local core = parts[#parts].part
        if core then
            new("PointLight", { Brightness = 3, Range = 16, Color = color }, core)
            new("ParticleEmitter", {
                Name = "HaloSpark",
                Color = ColorSequence.new(color, white),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0) }),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) }),
                Lifetime = NumberRange.new(0.6, 1.2),
                Speed = NumberRange.new(0.5, 1.5),
                SpreadAngle = Vector2.new(180, 180),
                Rate = 10,
                LightEmission = 1,
                Texture = "rbxasset://textures/particles/sparkles_main.dds",
            }, core)
        end
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = false }
    end

    local function buildHat(parent, color)
        local model = new("Model", { Name = "CosHat" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end

        add(
            Vector3.new(0.16, 4.4, 4.4),
            CFrame.Angles(0, 0, math.rad(90)),
            0.22,
            Enum.PartType.Cylinder
        )
        add(
            Vector3.new(0.08, 4.7, 4.7),
            CFrame.new(0, 0.02, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.10,
            Enum.PartType.Cylinder
        )

        local tiers = {
            { 0.16, 3.55 },
            { 0.14, 2.85 },
            { 0.12, 2.15 },
            { 0.10, 1.50 },
            { 0.08, 0.90 },
        }
        local y = 0.06
        for _, tier in ipairs(tiers) do
            add(
                Vector3.new(tier[1], tier[2], tier[2]),
                CFrame.new(0, y + tier[1] * 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
                0.03,
                Enum.PartType.Cylinder
            )
            y = y + tier[1]
        end

        add(Vector3.new(0.38, 0.38, 0.38), CFrame.new(0, y + 0.19, 0), 0, Enum.PartType.Ball, {
            lerp = 0.35,
        })

        for i = 1, 6 do
            local a = (i - 1) * math.pi / 3
            add(
                Vector3.new(0.11, 0.40, 0.11),
                CFrame.Angles(0, -a, 0),
                0,
                Enum.PartType.Block,
                { kind = "rune", angle = a, radius = 1.70, y = 0.28, lerp = 0.45 }
            )
        end

        enhanceModel(model, color)
        return { model = model, parts = parts }
    end

    local function buildHalo(parent, color)
        local model = new("Model", { Name = "CosHalo" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end

        -- vong chinh + vong phu: halo roi xuong quanh dau
        add(
            Vector3.new(0.18, 4.35, 4.35),
            CFrame.new(0, 0.62, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.12,
            Enum.PartType.Cylinder,
            { kind = "static", lerp = 0.12 }
        )
        add(
            Vector3.new(0.08, 3.72, 3.72),
            CFrame.new(0, 0.64, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.46,
            Enum.PartType.Cylinder,
            { kind = "static", lerp = 0.38 }
        )
        add(
            Vector3.new(0.055, 4.92, 4.92),
            CFrame.new(0, 0.62, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.74,
            Enum.PartType.Cylinder,
            { kind = "static", lerp = 0.62 }
        )

        -- 12 vien bang pha le tren vong
        for i = 1, 12 do
            local a = (i - 1) * math.pi * 2 / 12
            add(
                Vector3.new(0.18, 0.18, 0.18),
                CFrame.new(0, 0, 0),
                0.02,
                Enum.PartType.Ball,
                { kind = "rune", angle = a, radius = 2.18, y = 0.62, lerp = 0.15 }
            )
            if i % 2 == 0 then
                add(
                    Vector3.new(0.07, 0.07, 0.62),
                    CFrame.Angles(0, -a, math.rad(90)),
                    0.32,
                    Enum.PartType.Block,
                    { kind = "rune", angle = a, radius = 2.28, y = 0.62, lerp = 0.45 }
                )
            end
        end

        -- 6 canh tuyet / tia bang quanh halo
        for i = 1, 6 do
            local a = (i - 1) * math.pi * 2 / 6
            add(
                Vector3.new(0.075, 0.92, 0.075),
                CFrame.Angles(0, -a, 0)
                    * CFrame.new(0, 0, 1.95)
                    * CFrame.Angles(math.rad(90), 0, 0),
                0.16,
                Enum.PartType.Block,
                { kind = "rune", angle = a, radius = 2.35, y = 0.62, lerp = 0.18 }
            )
            for branch = -1, 1, 2 do
                add(
                    Vector3.new(0.055, 0.46, 0.055),
                    CFrame.Angles(0, -a, 0)
                        * CFrame.new(0, 0, 2.22)
                        * CFrame.Angles(math.rad(90), 0, branch * math.rad(42)),
                    0.22,
                    Enum.PartType.Block,
                    { kind = "rune", angle = a, radius = 2.42, y = 0.62, lerp = 0.28 }
                )
            end
        end

        -- vong cung nang luong phia tren
        for i = 1, 8 do
            local a = (i - 1) * math.pi * 2 / 8 + math.pi / 8
            add(
                Vector3.new(0.07, 0.58, 0.07),
                CFrame.Angles(0, -a, 0)
                    * CFrame.new(0, 0.34, 1.48)
                    * CFrame.Angles(math.rad(28), 0, 0),
                0.30,
                Enum.PartType.Block,
                { kind = "rune", angle = a, radius = 1.72, y = 0.86, lerp = 0.40 }
            )
        end

        -- vien pha le lung linh
        for i = 1, 8 do
            local a = (i - 1) * math.pi * 2 / 8
            add(
                Vector3.new(0.12, 0.12, 0.12),
                CFrame.new(0, 0, 0),
                0.18,
                Enum.PartType.Ball,
                { kind = "rune", angle = a, radius = 2.55, y = 0.92, lerp = 0.65 }
            )
        end

        -- vien da chinh giua phia truoc
        add(
            Vector3.new(0.34, 0.46, 0.34),
            CFrame.new(0, 0.62, -2.26),
            0.02,
            Enum.PartType.Ball,
            { kind = "static", lerp = 0.08 }
        )
        add(
            Vector3.new(0.16, 0.20, 0.16),
            CFrame.new(0, 0.62, -2.44),
            0.10,
            Enum.PartType.Ball,
            { kind = "static", lerp = 0.60 }
        )

        enhanceModel(model, color)
        return { model = model, parts = parts }
    end

    local function buildWings(parent, color)
        local model = new("Model", { Name = "CosWings" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end

        for side = -1, 1, 2 do
            for i = 1, 6 do
                local len = 3.80 - (i - 1) * 0.42
                local off = CFrame.new(
                    side * (0.22 + i * 0.07),
                    0.24 + (i - 1) * 0.04,
                    0.10
                )
                    * CFrame.Angles(
                        0,
                        side * math.rad(12 + i * 4),
                        side * math.rad(18 + i * 8)
                    )
                    * CFrame.new(0, len * 0.5, 0)

                add(
                    Vector3.new(0.14, len, 0.38),
                    off,
                    0.10,
                    Enum.PartType.Block,
                    { kind = "wing", side = side }
                )
                add(
                    Vector3.new(0.055, len * 0.88, 0.12),
                    off * CFrame.new(0, 0, -0.14),
                    0.01,
                    Enum.PartType.Block,
                    { kind = "wing", side = side, lerp = 0.55 }
                )
            end

            add(
                Vector3.new(0.46, 0.46, 0.46),
                CFrame.new(side * 0.34, 0.46, 0.10),
                0.03,
                Enum.PartType.Ball,
                { kind = "wing", side = side, lerp = 0.30 }
            )
        end

        enhanceModel(model, color)
        return { model = model, parts = parts }
    end

    local function buildCrown(parent, color)
        local model = new("Model", { Name = "CosCrown" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end

        add(
            Vector3.new(0.15, 1.30, 1.30),
            CFrame.new(0, 0.08, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.05,
            Enum.PartType.Cylinder
        )
        add(
            Vector3.new(0.10, 1.08, 1.08),
            CFrame.new(0, 0.10, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.45,
            Enum.PartType.Cylinder
        )

        for i = 1, 5 do
            local a = (i - 1) * math.pi * 2 / 5
            local x = math.cos(a) * 0.42
            local z = math.sin(a) * 0.42
            for tier = 1, 3 do
                local h = 0.30 - tier * 0.045
                local d = 0.30 - tier * 0.065
                local y = 0.12 + (tier - 1) * 0.21
                add(
                    Vector3.new(h, d, d),
                    CFrame.new(x, y + h * 0.5, z) * CFrame.Angles(0, 0, math.rad(90)),
                    0.03,
                    Enum.PartType.Cylinder,
                    { lerp = 0.10 }
                )
            end
        end

        add(
            Vector3.new(0.24, 0.24, 0.24),
            CFrame.new(0, 0.30, -0.56),
            0,
            Enum.PartType.Ball,
            { kind = "gem", lerp = 0.55 }
        )

        enhanceModel(model, color)
        return { model = model, parts = parts }
    end

    local function buildWizard(parent, color)
        local model = new("Model", { Name = "CosWizard" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end

        local black = Color3.fromRGB(16, 13, 24)
        local function bar(a, b, thick)
            local dir = b - a
            local len = dir.Magnitude
            if len < 0.001 then
                return
            end
            local center = (a + b) * 0.5
            local up = math.abs(dir.Unit.Z) > 0.9
                and Vector3.new(0, 1, 0)
                or Vector3.new(0, 0, 1)
            add(
                Vector3.new(thick, thick, len),
                CFrame.lookAt(center, center + dir, up),
                0.02,
                Enum.PartType.Block,
                { lerp = 0.35, kind = "star" }
            )
        end

        for i = 1, 8 do
            local a = (i - 1) * math.pi / 4
            local tip = (i % 2 == 0) and 1.62 or 1.26
            add(
                Vector3.new(0.62, 0.11, tip),
                CFrame.Angles(0, -a, 0)
                    * CFrame.new(0, 0.06, tip * 0.5)
                    * CFrame.Angles(math.rad(-9), 0, 0),
                0.02,
                Enum.PartType.Block,
                { fixed = black }
            )
        end
        add(
            Vector3.new(0.20, 1.95, 1.95),
            CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.05,
            Enum.PartType.Cylinder,
            { fixed = black }
        )
        add(
            Vector3.new(0.12, 2.12, 2.12),
            CFrame.new(0, 0.19, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.55,
            Enum.PartType.Cylinder,
            { fixed = black }
        )

        local starY = 2.55
        local R = 1.38
        local function tri(rotY, flip)
            local rot = CFrame.Angles(0, rotY, 0)
            local verts = {}
            for k = 0, 2 do
                local ang = math.rad(90 + k * 120 + (flip and 180 or 0))
                verts[#verts + 1] = rot * Vector3.new(
                    math.cos(ang) * R,
                    starY + math.sin(ang) * R,
                    0
                )
            end
            for k = 1, 3 do
                bar(verts[k], verts[(k % 3) + 1], 0.12)
            end
        end
        tri(0, false)
        tri(0, true)
        tri(math.rad(90), false)
        tri(math.rad(90), true)

        add(
            Vector3.new(0.34, 0.34, 0.34),
            CFrame.new(0, starY, 0),
            0,
            Enum.PartType.Ball,
            { lerp = 0.75 }
        )

        for i = 1, 10 do
            local a = (i - 1) * math.pi * 2 / 10
            add(
                Vector3.new(0.14, 0.14, 0.14),
                CFrame.Angles(0, -a, 0),
                0.05,
                Enum.PartType.Ball,
                {
                    kind = "rune",
                    angle = a,
                    radius = 1.62,
                    y = 0.85 + (i % 3) * 0.30,
                    lerp = 0.65,
                }
            )
        end

        add(
            Vector3.new(0.10, 2.6, 2.6),
            CFrame.new(0, 0.62, 0) * CFrame.Angles(0, 0, math.rad(90)),
            0.82,
            Enum.PartType.Cylinder,
            { kind = "aura", lerp = 0.45 }
        )

        enhanceModel(model, color)
        return { model = model, parts = parts }
    end

    local function buildDragonWings(parent, color)
        local model = new("Model", { Name = "CosDragonWings" }, parent)
        local parts = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end

        local function bone(a, b, thick, depth, trans, extra)
            local d = b - a
            local len = d.Magnitude
            if len < 0.02 then
                return
            end
            local mid = (a + b) * 0.5
            add(
                Vector3.new(thick, depth, len),
                CFrame.lookAt(mid, b),
                trans,
                Enum.PartType.Block,
                extra
            )
        end

        local function membrane(a, b, c, trans, extra)
            local ab = b - a
            local ac = c - a
            local n = ab:Cross(ac)
            if n.Magnitude < 0.001 then
                return
            end
            n = n.Unit
            local right = ab.Unit
            local up = n:Cross(right).Unit
            local center = (a + b + c) / 3
            local w = ab.Magnitude
            local h = math.abs(ac:Dot(up))
            if h < 0.08 then
                h = ac.Magnitude * 0.6
            end
            add(
                Vector3.new(w * 0.96, h * 0.96, 0.035),
                CFrame.fromMatrix(center, right, up, n),
                trans,
                Enum.PartType.Block,
                extra
            )
        end

        for side = -1, 1, 2 do
            local shoulder = Vector3.new(side * 0.52, 0.38, 0.02)
            local elbow = Vector3.new(side * 1.18, 1.02, 0.02)
            local wrist = Vector3.new(side * 1.88, 1.62, 0.02)
            local bodyAnchor = Vector3.new(side * 0.42, 0.02, 0.06)
            local tips = {
                Vector3.new(side * 3.18, 2.34, -0.02),
                Vector3.new(side * 2.98, 1.72, 0.10),
                Vector3.new(side * 2.56, 1.10, 0.18),
                Vector3.new(side * 2.06, 0.54, 0.24),
            }
            local base = {
                pivot = shoulder,
                side = side,
                phase = side * 0.55,
                amp = 0.58,
                flex = 0.30,
            }

            -- xuong canh: vai -> khuyu -> co tay
            bone(shoulder, elbow, 0.19, 0.21, 0.02, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, flex = 0.12,
            })
            bone(elbow, wrist, 0.15, 0.17, 0.02, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase + 0.35, amp = 0.58, flex = 0.12,
            })
            add(Vector3.new(0.30, 0.30, 0.30), CFrame.new(shoulder), 0.02, Enum.PartType.Ball, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.10,
            })
            add(Vector3.new(0.24, 0.24, 0.24), CFrame.new(elbow), 0.02, Enum.PartType.Ball, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.18,
            })
            add(Vector3.new(0.20, 0.20, 0.20), CFrame.new(wrist), 0.02, Enum.PartType.Ball, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.28,
            })

            -- 4 ngon dai toa ra tu co tay
            for i = 1, 4 do
                local tip = tips[i]
                local flex = 0.34 - (i - 1) * 0.04
                bone(wrist, tip, 0.105 - (i - 1) * 0.008, 0.12, 0.02, {
                    kind = "dragonwing", side = side, pivot = shoulder,
                    pivot2 = wrist, flex = flex, phase = base.phase + i * 0.18,
                    amp = 0.58,
                })
                add(Vector3.new(0.16, 0.16, 0.16), CFrame.new(tip), 0.02, Enum.PartType.Ball, {
                    kind = "dragonwing", side = side, pivot = shoulder,
                    pivot2 = wrist, flex = flex, phase = base.phase + i * 0.18,
                    amp = 0.58, lerp = 0.36,
                })
                -- vuot nho o dau ngon
                local clawDir = (tip - wrist).Unit
                local clawBase = tip + clawDir * 0.08
                bone(clawBase, clawBase + clawDir * 0.34, 0.075, 0.075, 0.02, {
                    kind = "dragonwing", side = side, pivot = shoulder,
                    pivot2 = wrist, flex = flex, phase = base.phase + i * 0.18,
                    amp = 0.58, lerp = 0.55,
                })
            end

            -- mang canh giua cac ngon
            membrane(bodyAnchor, wrist, tips[1], 0.58, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.12,
            })
            membrane(wrist, tips[1], tips[2], 0.55, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.20,
            })
            membrane(wrist, tips[2], tips[3], 0.55, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.24,
            })
            membrane(wrist, tips[3], tips[4], 0.55, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.28,
            })
            membrane(bodyAnchor, tips[4], wrist, 0.62, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.34,
            })

            -- vien phat sang doc theo canh truoc
            bone(wrist, tips[1], 0.045, 0.045, 0.06, {
                kind = "dragonwing", side = side, pivot = shoulder,
                pivot2 = wrist, flex = 0.30, phase = base.phase,
                amp = 0.58, lerp = 0.75,
            })
            bone(bodyAnchor, tips[4], 0.04, 0.04, 0.25, {
                kind = "dragonwing", side = side, pivot = shoulder,
                phase = base.phase, amp = 0.58, lerp = 0.62,
            })

            -- gai nho tren khuyu va vai
            for i = 1, 3 do
                local p = shoulder:Lerp(elbow, i / 3)
                bone(
                    p,
                    p + Vector3.new(side * 0.10, 0.22, -0.05),
                    0.06, 0.06, 0.10,
                    {
                        kind = "dragonwing", side = side, pivot = shoulder,
                        phase = base.phase, amp = 0.58, lerp = 0.45,
                    }
                )
            end
        end

        enhanceModel(model, color)
        return { model = model, parts = parts }
    end

    local function buildPetDragon(parent, color, fire)
        local model = new("Model", { Name = fire and "CosFireDragon" or "CosDragon" }, parent)
        local parts = {}
        local fireEmitters = {}
        local fireLights = {}
        local function add(size, off, trans, shape, extra)
            return addCosPart(model, parts, size, off, color, trans, shape, extra)
        end
        local function bone(a, b, thick, depth, trans, extra)
            local d = b - a
            local len = d.Magnitude
            if len < 0.02 then
                return
            end
            add(
                Vector3.new(thick, depth, len),
                CFrame.lookAt((a + b) * 0.5, b),
                trans,
                Enum.PartType.Block,
                extra
            )
        end
        local function membrane(a, b, c, trans, extra)
            local ab = b - a
            local ac = c - a
            local n = ab:Cross(ac)
            if n.Magnitude < 0.001 then
                return
            end
            n = n.Unit
            local right = ab.Unit
            local up = n:Cross(right).Unit
            local center = (a + b + c) / 3
            local w = ab.Magnitude
            local h = math.abs(ac:Dot(up))
            if h < 0.06 then
                h = ac.Magnitude * 0.55
            end
            add(
                Vector3.new(w * 0.95, h * 0.95, 0.035),
                CFrame.fromMatrix(center, right, up, n),
                trans,
                Enum.PartType.Block,
                extra
            )
        end

        local white = Color3.fromRGB(255, 248, 230)
        local dark = Color3.fromRGB(24, 16, 20)
        local ember = Color3.fromRGB(255, 120, 30)
        local headPivot = Vector3.new(0, 0.12, -0.92)
        local tailPivot = Vector3.new(0, 0.02, 0.68)

        -- than + uc
        add(Vector3.new(0.84, 0.66, 1.48), CFrame.new(0, 0, 0), 0.02, Enum.PartType.Block, {
            kind = "petbody",
        })
        add(Vector3.new(0.64, 0.54, 0.60), CFrame.new(0, -0.04, -0.52), 0.12, Enum.PartType.Ball, {
            kind = "petbody", lerp = 0.20,
        })

        -- co + dau
        for i = 1, 3 do
            add(
                Vector3.new(0.44 - i * 0.03, 0.38, 0.40),
                CFrame.new(0, 0.16 + (i - 1) * 0.11, -0.86 - (i - 1) * 0.18),
                0.02,
                Enum.PartType.Block,
                { kind = "pethead", pivot = headPivot, phase = i * 0.28, amp = 0.07 }
            )
        end
        add(Vector3.new(0.62, 0.50, 0.64), CFrame.new(0, 0.50, -1.54), 0.02, Enum.PartType.Block, {
            kind = "pethead", pivot = headPivot, amp = 0.10,
        })
        add(Vector3.new(0.42, 0.27, 0.40), CFrame.new(0, 0.42, -1.96), 0.02, Enum.PartType.Block, {
            kind = "pethead", pivot = headPivot, amp = 0.10,
        })
        add(Vector3.new(0.34, 0.10, 0.32), CFrame.new(0, 0.30, -1.94), 0.18, Enum.PartType.Block, {
            kind = "pethead", pivot = headPivot, amp = 0.10, lerp = 0.25,
        })

        for side = -1, 1, 2 do
            add(Vector3.new(0.16, 0.16, 0.16), CFrame.new(side * 0.23, 0.60, -1.72), 0.02, Enum.PartType.Ball, {
                fixed = white, kind = "pethead", pivot = headPivot,
            })
            add(Vector3.new(0.09, 0.09, 0.09), CFrame.new(side * 0.23, 0.60, -1.81), 0.02, Enum.PartType.Ball, {
                fixed = dark, kind = "pethead", pivot = headPivot,
            })
            add(
                Vector3.new(0.09, 0.46, 0.09),
                CFrame.new(side * 0.22, 0.86, -1.42)
                    * CFrame.Angles(math.rad(-28), 0, side * math.rad(16)),
                0.02,
                Enum.PartType.Cylinder,
                { kind = "pethead", pivot = headPivot, lerp = 0.30 }
            )
            add(
                Vector3.new(0.06, 0.28, 0.06),
                CFrame.new(side * 0.32, 0.80, -1.30)
                    * CFrame.Angles(math.rad(-34), 0, side * math.rad(30)),
                0.10,
                Enum.PartType.Cylinder,
                { kind = "pethead", pivot = headPivot, lerp = 0.45 }
            )
        end

        -- gai lung
        for i = 1, 5 do
            add(
                Vector3.new(0.10, 0.24, 0.16),
                CFrame.new(0, 0.42 + (i % 2) * 0.03, -0.30 + i * 0.30)
                    * CFrame.Angles(math.rad(-20), 0, 0),
                0.05,
                Enum.PartType.Block,
                { kind = "petbody", lerp = 0.45 }
            )
        end

        -- canh
        for side = -1, 1, 2 do
            local shoulder = Vector3.new(side * 0.36, 0.20, -0.06)
            local elbow = Vector3.new(side * 0.94, 0.66, -0.02)
            local wrist = Vector3.new(side * 1.40, 0.98, 0.02)
            local bodyAnchor = Vector3.new(side * 0.30, -0.02, 0.06)
            local tips = {
                Vector3.new(side * 2.24, 1.38, 0.02),
                Vector3.new(side * 2.10, 0.98, 0.08),
                Vector3.new(side * 1.84, 0.62, 0.12),
                Vector3.new(side * 1.54, 0.34, 0.16),
            }
            bone(shoulder, elbow, 0.13, 0.15, 0.02, {
                kind = "petwing", side = side, pivot = shoulder,
                phase = side * 0.5, amp = 0.62, flex = 0.10,
            })
            bone(elbow, wrist, 0.10, 0.12, 0.02, {
                kind = "petwing", side = side, pivot = shoulder,
                phase = side * 0.5 + 0.3, amp = 0.62, flex = 0.10,
            })
            add(Vector3.new(0.22, 0.22, 0.22), CFrame.new(shoulder), 0.02, Enum.PartType.Ball, {
                kind = "petwing", side = side, pivot = shoulder, amp = 0.62, lerp = 0.10,
            })
            add(Vector3.new(0.18, 0.18, 0.18), CFrame.new(elbow), 0.02, Enum.PartType.Ball, {
                kind = "petwing", side = side, pivot = shoulder, amp = 0.62, lerp = 0.16,
            })
            add(Vector3.new(0.15, 0.15, 0.15), CFrame.new(wrist), 0.02, Enum.PartType.Ball, {
                kind = "petwing", side = side, pivot = shoulder, amp = 0.62, lerp = 0.24,
            })
            for i = 1, 4 do
                bone(wrist, tips[i], 0.075 - (i - 1) * 0.006, 0.09, 0.02, {
                    kind = "petwing", side = side, pivot = shoulder,
                    pivot2 = wrist, flex = 0.26 - (i - 1) * 0.03,
                    phase = side * 0.5 + i * 0.16, amp = 0.62,
                })
                add(Vector3.new(0.11, 0.11, 0.11), CFrame.new(tips[i]), 0.02, Enum.PartType.Ball, {
                    kind = "petwing", side = side, pivot = shoulder,
                    pivot2 = wrist, flex = 0.24, phase = side * 0.5 + i * 0.16,
                    amp = 0.62, lerp = 0.32,
                })
            end
            membrane(bodyAnchor, wrist, tips[1], 0.62, {
                kind = "petwing", side = side, pivot = shoulder,
                phase = side * 0.5, amp = 0.62, lerp = 0.10,
            })
            membrane(wrist, tips[1], tips[2], 0.58, {
                kind = "petwing", side = side, pivot = shoulder,
                phase = side * 0.5, amp = 0.62, lerp = 0.18,
            })
            membrane(wrist, tips[2], tips[3], 0.58, {
                kind = "petwing", side = side, pivot = shoulder,
                phase = side * 0.5, amp = 0.62, lerp = 0.22,
            })
            membrane(wrist, tips[3], tips[4], 0.58, {
                kind = "petwing", side = side, pivot = shoulder,
                phase = side * 0.5, amp = 0.62, lerp = 0.26,
            })
            membrane(bodyAnchor, tips[4], wrist, 0.66, {
                kind = "petwing", side = side, pivot = shoulder,
                phase = side * 0.5, amp = 0.62, lerp = 0.34,
            })
            bone(wrist, tips[1], 0.035, 0.035, 0.04, {
                kind = "petwing", side = side, pivot = shoulder,
                pivot2 = wrist, flex = 0.24, phase = side * 0.5,
                amp = 0.62, lerp = 0.72,
            })
        end

        -- 4 chan nho
        for side = -1, 1, 2 do
            for leg = 1, 2 do
                local z = leg == 1 and -0.40 or 0.42
                add(
                    Vector3.new(0.18, 0.36, 0.18),
                    CFrame.new(side * 0.38, -0.40, z)
                        * CFrame.Angles(math.rad(leg == 1 and -12 or 12), 0, 0),
                    0.02,
                    Enum.PartType.Block,
                    {
                        kind = "petleg", phase = (leg - 1) * math.pi + (side > 0 and 0 or 0.4),
                        amp = 0.28, lerp = 0.10,
                    }
                )
                add(
                    Vector3.new(0.14, 0.12, 0.26),
                    CFrame.new(side * 0.38, -0.57, z - 0.08),
                    0.04,
                    Enum.PartType.Block,
                    {
                        kind = "petleg", phase = (leg - 1) * math.pi + (side > 0 and 0 or 0.4),
                        amp = 0.28, lerp = 0.30,
                    }
                )
            end
        end

        -- duoi dai 7 dot
        for i = 1, 7 do
            local s = 0.34 - (i - 1) * 0.035
            add(
                Vector3.new(s, s * 0.82, 0.30),
                CFrame.new(0, 0.02 - (i - 1) * 0.018, 0.76 + (i - 1) * 0.27),
                0.02,
                Enum.PartType.Block,
                {
                    kind = "pettail", pivot = tailPivot, phase = i * 0.36,
                    amp = 0.13 + i * 0.012, lerp = 0.06 + i * 0.025,
                }
            )
        end
        add(
            Vector3.new(0.30, 0.10, 0.42),
            CFrame.new(0, -0.10, 2.72) * CFrame.Angles(math.rad(-12), 0, 0),
            0.04,
            Enum.PartType.Block,
            { kind = "pettail", pivot = tailPivot, phase = 2.8, amp = 0.20, lerp = 0.45 }
        )

        -- lua / khoi lua cho fire dragon
        if fire then
            local mouth = add(
                Vector3.new(0.20, 0.14, 0.18),
                CFrame.new(0, 0.36, -2.12),
                0.30,
                Enum.PartType.Ball,
                { kind = "pethead", pivot = headPivot, lerp = 0.80 }
            )
            local fireMain = addParticle(mouth, {
                name = "FireBreath",
                texture = "rbxasset://textures/particles/fire_main.dds",
                color = ColorSequence.new(ember, Color3.fromRGB(255, 40, 0)),
                size = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.55),
                    NumberSequenceKeypoint.new(0.45, 0.35),
                    NumberSequenceKeypoint.new(1, 0),
                }),
                transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.15),
                    NumberSequenceKeypoint.new(0.7, 0.55),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                lifetime = NumberRange.new(0.25, 0.65),
                rate = 0,
                speed = NumberRange.new(3, 7),
                spreadAngle = Vector2.new(18, 18),
                acceleration = Vector3.new(0, 2.5, -2),
                lightEmission = 1,
                enabled = false,
            })
            fireEmitters[#fireEmitters + 1] = fireMain
            fireLights[#fireLights + 1] = addLight(mouth, {
                color = ember, brightness = 0, range = 9,
            })
            local tailFire = addParticle(
                parts[#parts].part,
                {
                    name = "TailFire",
                    texture = "rbxasset://textures/particles/fire_main.dds",
                    color = ColorSequence.new(ember, Color3.fromRGB(120, 20, 0)),
                    size = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.36),
                        NumberSequenceKeypoint.new(1, 0),
                    }),
                    transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.25),
                        NumberSequenceKeypoint.new(1, 1),
                    }),
                    lifetime = NumberRange.new(0.35, 0.8),
                    rate = 0,
                    speed = NumberRange.new(1, 3),
                    spreadAngle = Vector2.new(180, 180),
                    acceleration = Vector3.new(0, 2, 0),
                    lightEmission = 1,
                    enabled = false,
                }
            )
            fireEmitters[#fireEmitters + 1] = tailFire
        end

        enhanceModel(model, color)
        return {
            model = model,
            parts = parts,
            fireEmitters = fireEmitters,
            fireLights = fireLights,
        }
    end

    local function buildDragon(parent, color)
        return buildPetDragon(parent, color, false)
    end

    local function buildFireDragon(parent, color)
        return buildPetDragon(parent, color, true)
    end

    --// weapon rig: truc Y la chieu cao, goc toa do (0,0,0) la diem cam tay
    local function addCyl(model, parts, len, dia, cf, color, trans, extra)
        return addCosPart(
            model, parts,
            Vector3.new(len, dia, dia),
            cf * CFrame.Angles(0, 0, math.rad(90)),
            color, trans, Enum.PartType.Cylinder, extra
        )
    end

    local function addRing(model, parts, dia, thick, cf, color, trans, extra)
        return addCosPart(
            model, parts,
            Vector3.new(thick, dia, dia),
            cf * CFrame.Angles(0, 0, math.rad(90)),
            color, trans, Enum.PartType.Cylinder, extra
        )
    end

    local function addSpike(model, parts, cf, w, h, color, trans, extra)
        local steps = { 1.0, 0.70, 0.42 }
        local y = 0
        for i = 1, #steps do
            local sc = steps[i]
            local segH = h * (i == 1 and 0.5 or 0.26)
            addCosPart(
                model, parts,
                Vector3.new(w * sc, segH, w * sc),
                cf * CFrame.new(0, y + segH * 0.5, 0),
                color, trans, nil,
                {
                    kind = "static",
                    class = "Part",
                    lerp = (extra and extra.lerp) or 0,
                }
            )
            y = y + segH
        end
    end

    local function buildTrident(parent, color)
        local model = new("Model", { Name = "CosTrident" }, parent)
        local parts = {}
        local function add(size, cf, trans, shape, extra)
            return addCosPart(model, parts, size, cf, color, trans, shape, extra)
        end
        local steel = Color3.fromRGB(190, 200, 218)
        local dark = Color3.fromRGB(44, 50, 66)
        local M = { kind = "static", fixed = steel, material = Enum.Material.Metal }
        local D = { kind = "static", fixed = dark }

        -- than doc, diem cam o y = 0
        addCyl(model, parts, 2.5, 0.135, CFrame.new(0, 0.28, 0), color, 0.03, M)
        -- dai quan tay
        for i = 1, 5 do
            addRing(model, parts, 0.175, 0.075, CFrame.new(0, -0.66 + i * 0.15, 0), color, 0.12, D)
        end
        -- duoi
        addCyl(model, parts, 0.16, 0.22, CFrame.new(0, -0.99, 0), color, 0.02, M)
        add(Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, -1.09, 0), 0, Enum.PartType.Ball, M)
        -- co noi
        addCyl(model, parts, 0.24, 0.19, CFrame.new(0, 1.5, 0), color, 0.02, D)
        -- thanh ngang
        add(Vector3.new(1.2, 0.11, 0.13), CFrame.new(0, 1.62, 0), 0.02, nil, M)
        add(Vector3.new(0.17, 0.21, 0.21), CFrame.new(0, 1.62, 0), 0, Enum.PartType.Ball, M)
        -- nhanh giua
        addCyl(model, parts, 1.0, 0.085, CFrame.new(0, 2.14, 0), color, 0.02, M)
        addSpike(model, parts, CFrame.new(0, 2.63, 0), 0.16, 0.66, color, 0, { lerp = 0.4 })
        -- hai nhanh ben
        for side = -1, 1, 2 do
            add(Vector3.new(0.52, 0.09, 0.09), CFrame.new(side * 0.3, 1.62, 0), 0.02, nil, M)
            addCyl(model, parts, 0.94, 0.075, CFrame.new(side * 0.55, 2.11, 0), color, 0.02, M)
            addSpike(model, parts, CFrame.new(side * 0.55, 2.57, 0), 0.13, 0.54, color, 0, { lerp = 0.4 })
        end
        -- loi nang luong
        add(Vector3.new(0.23, 0.23, 0.23), CFrame.new(0, 1.62, 0), 0.12, Enum.PartType.Ball, { kind = "static", lerp = 0.55 })
        addRing(model, parts, 0.64, 0.05, CFrame.new(0, 1.28, 0), color, 0.42, { kind = "static", lerp = 0.5 })
        addRing(model, parts, 0.3, 0.04, CFrame.new(0, 0.62, 0), color, 0.5, { kind = "static", lerp = 0.5 })
        addRing(model, parts, 0.24, 0.035, CFrame.new(0, 0.05, 0), color, 0.55, { kind = "static", lerp = 0.5 })
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = true }
    end

    local function buildThorHammer(parent, color)
        local model = new("Model", { Name = "CosThorHammer" }, parent)
        local parts = {}
        local function add(size, cf, trans, shape, extra)
            return addCosPart(model, parts, size, cf, color, trans, shape, extra)
        end
        local steel = Color3.fromRGB(156, 162, 180)
        local dark = Color3.fromRGB(38, 40, 54)
        local M = { kind = "static", fixed = steel, material = Enum.Material.Metal }
        local D = { kind = "static", fixed = dark, material = Enum.Material.Slate }

        -- chuoi
        addCyl(model, parts, 1.9, 0.14, CFrame.new(0, -0.18, 0), color, 0.02, M)
        for i = 1, 6 do
            addRing(model, parts, 0.18, 0.07, CFrame.new(0, -1.0 + i * 0.15, 0), color, 0.1, D)
        end
        addCyl(model, parts, 0.12, 0.24, CFrame.new(0, -1.16, 0), color, 0.02, M)
        add(Vector3.new(0.22, 0.22, 0.22), CFrame.new(0, -1.26, 0), 0, Enum.PartType.Ball, M)

        -- dau bua: khoi lon vuong goc voi chuoi
        add(Vector3.new(1.5, 0.8, 0.94), CFrame.new(0, 0.92, 0), 0.02, nil, D)
        add(Vector3.new(1.3, 0.62, 0.78), CFrame.new(0, 0.92, 0), 0.62, nil, { kind = "static", lerp = 0.1, material = Enum.Material.Neon })
        -- mat hai ben
        for side = -1, 1, 2 do
            add(Vector3.new(0.14, 0.9, 1.04), CFrame.new(side * 0.8, 0.92, 0), 0.02, nil, M)
            add(Vector3.new(0.07, 0.6, 0.7), CFrame.new(side * 0.88, 0.92, 0), 0.2, nil, { kind = "static", lerp = 0.4 })
        end
        -- vien tren duoi
        add(Vector3.new(1.62, 0.1, 1.0), CFrame.new(0, 1.36, 0), 0.02, nil, M)
        add(Vector3.new(1.62, 0.1, 1.0), CFrame.new(0, 0.48, 0), 0.02, nil, M)
        -- loi set
        add(Vector3.new(0.4, 0.42, 0.98), CFrame.new(0, 0.92, 0), 0.02, nil, { kind = "static", lerp = 0.6 })
        -- tia set tren mat truoc
        for i = 1, 4 do
            add(
                Vector3.new(0.07, 0.44, 0.04),
                CFrame.new(-0.5 + i * 0.25, 0.92 + (i % 2 == 0 and 0.07 or -0.07), 0.48)
                    * CFrame.Angles(0, 0, math.rad(i % 2 == 0 and 36 or -36)),
                0.03, nil, { kind = "static", lerp = 0.65 }
            )
        end
        -- vong nang luong
        addRing(model, parts, 0.58, 0.05, CFrame.new(0, 0.42, 0), color, 0.38, { kind = "static", lerp = 0.5 })
        addRing(model, parts, 0.3, 0.04, CFrame.new(0, -0.3, 0), color, 0.5, { kind = "static", lerp = 0.5 })
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = true }
    end

    local function buildScythe(parent, color)
        local model = new("Model", { Name = "CosScythe" }, parent)
        local parts = {}
        local function add(size, cf, trans, shape, extra)
            return addCosPart(model, parts, size, cf, color, trans, shape, extra)
        end
        local steel = Color3.fromRGB(208, 216, 228)
        local dark = Color3.fromRGB(32, 36, 48)
        local M = { kind = "static", fixed = steel, material = Enum.Material.Metal }
        local D = { kind = "static", fixed = dark }

        -- than
        addCyl(model, parts, 2.6, 0.125, CFrame.new(0, 0.08, 0), color, 0.02, D)
        for i = 1, 5 do
            addRing(model, parts, 0.165, 0.07, CFrame.new(0, -0.92 + i * 0.15, 0), color, 0.1, M)
        end
        add(Vector3.new(0.22, 0.22, 0.22), CFrame.new(0, -1.22, 0), 0, Enum.PartType.Ball, M)
        -- co noi
        addCyl(model, parts, 0.28, 0.2, CFrame.new(0, 1.36, 0), color, 0.02, M)
        addRing(model, parts, 0.36, 0.05, CFrame.new(0, 1.5, 0), color, 0.34, { kind = "static", lerp = 0.5 })
        -- moc noi luoi
        add(Vector3.new(0.16, 0.42, 0.16), CFrame.new(0, 1.6, 0.14), 0.02, nil, M)

        -- luoi liem cong (crescent) quet ra truoc roi cong xuong
        local cf = CFrame.new(0, 1.55, 0.06)
        local pitch = math.rad(-26)
        for i = 1, 10 do
            cf = cf * CFrame.Angles(pitch, 0, 0) * CFrame.new(0, 0, 0.225)
            local h = 0.56 - math.abs(i - 3.5) * 0.028
            add(Vector3.new(0.07, h, 0.3), cf, 0.02, nil, M)
            add(
                Vector3.new(0.045, 0.07, 0.28),
                cf * CFrame.new(0, -h * 0.5, 0),
                0.3, nil, { kind = "static", lerp = 0.65 }
            )
            pitch = pitch + math.rad(8.2)
        end
        -- rune tren than
        for i = 1, 3 do
            addRing(model, parts, 0.22, 0.04, CFrame.new(0, 0.15 + i * 0.34, 0), color, 0.5, { kind = "static", lerp = 0.5 })
        end
        enhanceModel(model, color)
        return { model = model, parts = parts, noSpin = true }
    end

    local builders = {
        hat = buildHat,
        halo = buildHalo,
        wizard = buildWizard,
        wings = buildWings,
        dragonwings = buildDragonWings,
        crown = buildCrown,
        dragon = buildDragon,
        firedragon = buildFireDragon,
        orb = buildOrb,
        cape = buildCape,
        starCrown = buildStarCrown,
        energyOrb = buildEnergyOrb,
        constellationAura = buildConstellationAura,
        neonHalo = buildNeonHalo,
        cape = buildCape,
        starCrown = buildStarCrown,
        energyOrb = buildEnergyOrb,
        constellationAura = buildConstellationAura,
        neonHalo = buildNeonHalo,
        trident = buildTrident,
        thorhammer = buildThorHammer,
        scythe = buildScythe,
    }

    for _, key in ipairs(COS_KEYS) do
        worldModels[key] = builders[key](cosFolder, Config.cosmetic[key].color)
    end

    -- thumbnail 3D cho tung card trong danh sach cosmetic
    ui.thumbBuilder = function(key, world)
        local build = builders[key]
        if not build then
            return nil
        end
        return build(world, Config.cosmetic[key].color)
    end

    local function setModelVisible(cm, visible, ghost)
        if not cm then
            return
        end
        for _, item in ipairs(cm.parts) do
            local part = item.part
            if part and part.Parent then
                if visible then
                    part.Transparency = ghost
                        and math.max(item.baseTrans, 0.62)
                        or item.baseTrans
                else
                    part.Transparency = 1
                end
            end
        end
    end

    local WEAPON_KEYS = { trident = true, thorhammer = true, scythe = true }

    -- Roll quanh truc doc cua vu khi cho tung mon / tung kieu cam.
    -- 1 = Forward (ngang, chi ra truoc), 2 = Side (ngang, quay ra ngoai),
    -- 3 = Up (dung, giong cam giao).
    local WEAPON_ROLL = {
        trident = { 0, 0, 0 },
        thorhammer = { 90, 90, 0 },
        scythe = { 180, 180, 0 },
    }

    -- Tra ve CFrame goc cua vu khi. Goc toa do (0,0,0) cua model la diem cam.
    -- Dung huong cua nhan vat (root) thay vi huong ban tay de vu khi luon
    -- nam ngang on dinh, khong bi xoay lung tung theo animation tay.
    local function weaponBase(char, hand, grip, key)
        if not char or not hand then
            return nil
        end
        local root = char:FindFirstChild("HumanoidRootPart")
            or char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("Torso")
        if not root then
            return nil
        end
        local gripCF = hand.CFrame * (grip or CFrame.new())
        local mode = math.floor(math.clamp(Config.cosmetic.hold or 1, 1, 3))
        local pos = gripCF.Position
        local cf
        if mode == 3 then
            -- Up: +Y = len tren, +Z = huong mat
            pos = pos
                + root.CFrame.LookVector * 0.05
                + root.CFrame.RightVector * 0.08
            local left = -root.CFrame.RightVector
            cf = CFrame.fromMatrix(
                pos,
                left,
                Vector3.new(0, 1, 0),
                root.CFrame.LookVector
            )
            cf = cf * CFrame.Angles(math.rad(-10), 0, math.rad(6))
        elseif mode == 2 then
            -- Side: +Y = huong sang phai, +Z = len tren
            pos = pos
                + root.CFrame.LookVector * 0.32
                + root.CFrame.RightVector * 0.18
            cf = CFrame.fromMatrix(
                pos,
                -root.CFrame.LookVector,
                root.CFrame.RightVector,
                root.CFrame.UpVector
            )
        else
            -- Forward: +Y = huong mat, +Z = len tren
            pos = pos
                + root.CFrame.LookVector * 0.30
                + root.CFrame.RightVector * 0.12
            cf = CFrame.fromMatrix(
                pos,
                root.CFrame.RightVector,
                root.CFrame.LookVector,
                root.CFrame.UpVector
            )
        end
        local rolls = WEAPON_ROLL[key]
        local roll = rolls and rolls[mode] or 0
        if roll ~= 0 then
            cf = cf * CFrame.Angles(0, math.rad(roll), 0)
        end
        return cf
    end

    local function findRightHand(char)
        if not char then
            return nil, nil
        end
        local hand = char:FindFirstChild("RightHand")
            or char:FindFirstChild("RightHand2")
        if hand then
            return hand, CFrame.new(0.1, -0.14, -0.42)
        end
        local arm = char:FindFirstChild("Right Arm")
            or char:FindFirstChild("RightArm")
            or char:FindFirstChild("RightLeg")
        if arm then
            local drop = math.max(0, arm.Size.Y * 0.5 - 0.22)
            return arm, CFrame.new(0.1, -drop, -0.42)
        end
        return nil, nil
    end

    local function updateModel(cm, base, cfg, t, angle, visible, ghost, motion)
        local scale = math.max(0.1, cfg.scale or 1)
        local root = base
            * CFrame.new(cfg.x or 0, cfg.y or 0, cfg.z or 0)
            * CFrame.Angles(0, angle or 0, 0)
        local motion = motion or {}
        local flapSpeed = motion.flapSpeed or math.max(cfg.spin or 0, 0) * 0.11
        local flapAmp = motion.flapAmp or (cfg.flap or 1) * 0.58

        for _, item in ipairs(cm.parts) do
            local part = item.part
            if part and part.Parent then
                local cf
                local kind = item.kind
                if kind == "rune" and not cm.noSpin then
                    cf = root
                        * CFrame.Angles(0, t * 1.6 + item.angle, 0)
                        * CFrame.new(item.radius * scale, item.y * scale, 0)
                        * item.offset.Rotation
                elseif kind == "wing" then
                    local speed = math.max(0, cfg.spin or 0)
                    local flap = math.rad(
                        math.sin(t * speed * 0.12 + item.side * 0.7)
                            * 9 * (cfg.flap or 1)
                    )
                    cf = root
                        * CFrame.Angles(0, item.side * flap, 0)
                        * CFrame.new(item.offset.Position * scale)
                        * item.offset.Rotation
                elseif kind == "dragonwing" or kind == "petwing" then
                    local pivot = (item.pivot or Vector3.new(0, 0.4, 0)) * scale
                    local phase = item.phase or 0
                    local amp = item.amp or flapAmp
                    if motion.flapAmp then
                        amp = motion.flapAmp
                    end
                    local flap = math.sin(t * flapSpeed + phase) * amp
                    cf = root
                        * CFrame.new(pivot)
                        * CFrame.Angles(0, 0, (item.side or 1) * flap)
                        * CFrame.new(-pivot)
                    if item.pivot2 then
                        local p2 = item.pivot2 * scale
                        local flex = math.sin(t * flapSpeed * 1.45 + phase + 0.9)
                            * amp * (item.flex or 0.3)
                        cf = cf
                            * CFrame.new(p2)
                            * CFrame.Angles(0, 0, (item.side or 1) * flex)
                            * CFrame.new(-p2)
                    end
                    cf = cf
                        * CFrame.new(item.offset.Position * scale)
                        * item.offset.Rotation
                elseif kind == "pettail" then
                    local pivot = (item.pivot or Vector3.new(0, 0, 0.8)) * scale
                    local sway = math.sin(
                        t * (motion.tailSpeed or 2.8) + (item.phase or 0)
                    ) * (item.amp or 0.22)
                    cf = root
                        * CFrame.new(pivot)
                        * CFrame.Angles(0, sway, 0)
                        * CFrame.new(-pivot)
                        * CFrame.new(item.offset.Position * scale)
                        * item.offset.Rotation
                elseif kind == "pethead" then
                    local pivot = (item.pivot or Vector3.new(0, 0.2, -0.8)) * scale
                    local nod = math.sin(
                        t * (motion.headSpeed or 2.2) + (item.phase or 0)
                    ) * (item.amp or 0.12)
                    cf = root
                        * CFrame.new(pivot)
                        * CFrame.Angles(nod, 0, 0)
                        * CFrame.new(-pivot)
                        * CFrame.new(item.offset.Position * scale)
                        * item.offset.Rotation
                elseif kind == "petleg" then
                    local swing = math.sin(
                        t * (motion.legSpeed or 6) + (item.phase or 0)
                    ) * (item.amp or 0.35)
                    cf = root
                        * CFrame.Angles(swing, 0, 0)
                        * CFrame.new(item.offset.Position * scale)
                        * item.offset.Rotation
                else
                    cf = root
                        * CFrame.new(item.offset.Position * scale)
                        * item.offset.Rotation
                end
                part.CFrame = cf
                part.Size = item.size * scale
                if visible then
                    part.Transparency = ghost
                        and math.max(item.baseTrans, 0.62)
                        or item.baseTrans
                else
                    part.Transparency = 1
                end
            end
        end
    end

    local function recolorFx(part, col)
        for _, child in ipairs(part:GetChildren()) do
            if child:IsA("PointLight") then
                child.Color = col
            elseif child:IsA("Sparkles") then
                child.Color = col
            elseif child:IsA("ParticleEmitter") then
                child.Color = ColorSequence.new(col, col)
            elseif child:IsA("Highlight") then
                child.FillColor = col
                child.OutlineColor = col:Lerp(Color3.new(1, 1, 1), 0.4)
            elseif child:IsA("Trail") then
                child.Color = ColorSequence.new(col, col)
            elseif child:IsA("Beam") then
                child.Color = ColorSequence.new(col, col)
            end
        end
    end

    cosmeticRefresh = function()
        for _, key in ipairs(COS_KEYS) do
            local cfg = Config.cosmetic[key]
            local cm = worldModels[key]
            if cm then
                for _, item in ipairs(cm.parts) do
                    local col = item.fixed or cfg.color
                    if not item.fixed and item.lerp > 0 then
                        col = col:Lerp(Color3.new(1, 1, 1), item.lerp)
                    end
                    item.part.Color = col
                    recolorFx(item.part, col)
                end
                if not cfg.enabled then
                    setModelVisible(cm, false, false)
                end
            end

            local pm = previewModels[key]
            if pm then
                for _, item in ipairs(pm.parts) do
                    local col = item.fixed or cfg.color
                    if not item.fixed and item.lerp > 0 then
                        col = col:Lerp(Color3.new(1, 1, 1), item.lerp)
                    end
                    item.part.Color = col
                    recolorFx(item.part, col)
                end
            end
        end
        if previewRing and previewRing.Parent then
            previewRing.Color = Theme.accent
        end
    end

    local function ensurePreviewWorld()
        if not ui.cosPreview then
            return nil
        end
        local world = ui.cosPreview:FindFirstChildOfClass("WorldModel")
        if not world then
            world = new("WorldModel", { Name = "PreviewWorld" }, ui.cosPreview)
        end
        previewWorld = world
        return world
    end

    local function buildPlatform(world)
        new("Part", {
            Name = "PreviewBase",
            Size = Vector3.new(0.22, 5.2, 5.2),
            CFrame = CFrame.new(0, -2.9, 0) * CFrame.Angles(0, 0, math.rad(90)),
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.SmoothPlastic,
            Color = Color3.fromRGB(46, 52, 72),
        }, world)
        previewRing = new("Part", {
            Name = "PreviewRing",
            Size = Vector3.new(0.08, 5.4, 5.4),
            CFrame = CFrame.new(0, -2.78, 0) * CFrame.Angles(0, 0, math.rad(90)),
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = Theme.accent,
            Transparency = 0.10,
        }, world)
        -- inner glow ring
        new("Part", {
            Name = "PreviewRingInner",
            Size = Vector3.new(0.04, 4.6, 4.6),
            CFrame = CFrame.new(0, -2.70, 0) * CFrame.Angles(0, 0, math.rad(90)),
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = Theme.accent:Lerp(Color3.new(1, 1, 1), 0.4),
            Transparency = 0.35,
        }, world)
        -- center pillar
        new("Part", {
            Name = "PreviewPillar",
            Size = Vector3.new(0.12, 0.12, 2.0),
            CFrame = CFrame.new(0, -1.6, 0),
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = Theme.accent:Lerp(Color3.new(1, 1, 1), 0.3),
            Transparency = 0.45,
        }, world)
        -- vong sang phu de nen sang hon
        new("Part", {
            Name = "PreviewGlowFloor",
            Size = Vector3.new(0.06, 6.6, 6.6),
            CFrame = CFrame.new(0, -2.98, 0) * CFrame.Angles(0, 0, math.rad(90)),
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = Color3.fromRGB(120, 140, 210),
            Transparency = 0.62,
        }, world)
    end

    local function buildDummyPreview(world)
        local model = new("Model", { Name = "PreviewDummy" }, world)
        local skin = Color3.fromRGB(232, 200, 170)
        local cloth = Color3.fromRGB(58, 66, 92)
        local function part(name, size, cf, color)
            return new("Part", {
                Name = name,
                Size = size,
                CFrame = cf,
                Anchored = true,
                CanCollide = false,
                CanQuery = false,
                CanTouch = false,
                CastShadow = false,
                Material = Enum.Material.SmoothPlastic,
                Color = color,
            }, model)
        end
        part("Torso", Vector3.new(2, 2, 1), CFrame.new(0, 0, 0), cloth)
        part("Head", Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 1.6, 0), skin)
        part("Left Arm", Vector3.new(0.8, 2, 0.8), CFrame.new(-1.45, 0, 0), skin)
        part("Right Arm", Vector3.new(0.8, 2, 0.8), CFrame.new(1.45, 0, 0), skin)
        part("Left Leg", Vector3.new(0.8, 2, 0.8), CFrame.new(-0.5, -1.6, 0), cloth)
        part("Right Leg", Vector3.new(0.8, 2, 0.8), CFrame.new(0.5, -1.6, 0), cloth)
        return model
    end

    local function buildPreviewHand(world)
        local model = new("Model", { Name = "PreviewHand" }, world)
        local skin = Color3.fromRGB(232, 200, 170)
        local cloth = Color3.fromRGB(58, 66, 92)
        local function part(name, size, cf, color, shape)
            local props = {
                Name = name,
                Size = size,
                CFrame = cf,
                Anchored = true,
                CanCollide = false,
                CanQuery = false,
                CanTouch = false,
                CastShadow = false,
                Material = Enum.Material.SmoothPlastic,
                Color = color,
            }
            if shape then
                props.Shape = shape
            end
            return new("Part", props, model)
        end
        part("Palm", Vector3.new(0.95, 0.95, 0.95), CFrame.new(0, 0, 0), skin)
        for i = 1, 4 do
            local z = -0.30 + (i - 1) * 0.20
            part(
                "Finger" .. i,
                Vector3.new(0.26, 0.22, 0.18),
                CFrame.new(-0.34, 0.34, z) * CFrame.Angles(0, 0, math.rad(-8)),
                skin
            )
        end
        part(
            "Thumb",
            Vector3.new(0.24, 0.30, 0.24),
            CFrame.new(0.18, 0.30, 0.42)
                * CFrame.Angles(math.rad(18), 0, math.rad(-20)),
            skin
        )
        part("Wrist", Vector3.new(0.78, 0.78, 0.78), CFrame.new(0.86, 0, 0), skin)
        part("Sleeve", Vector3.new(1.25, 1.02, 1.02), CFrame.new(1.75, 0, 0), cloth)
        local glow = part(
            "Glow",
            Vector3.new(2.6, 2.6, 2.6),
            CFrame.new(0.2, 0, 0),
            Color3.fromRGB(80, 140, 255),
            Enum.PartType.Ball
        )
        glow.Material = Enum.Material.Neon
        glow.Transparency = 0.86
        return model
    end

    local function setPreviewBodyVisible(visible)
        for _, item in ipairs(previewBodyParts) do
            local part = item.part
            if part and part.Parent then
                part.Transparency = visible and item.trans or 1
            end
        end
    end

    local function modelBounds(cm)
        local minV = Vector3.new(math.huge, math.huge, math.huge)
        local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
        if not cm then
            return Vector3.new(0, 0, 0), 2
        end
        for _, item in ipairs(cm.parts) do
            local pos = item.offset.Position
            local h = item.size * 0.5
            minV = Vector3.new(
                math.min(minV.X, pos.X - h.X),
                math.min(minV.Y, pos.Y - h.Y),
                math.min(minV.Z, pos.Z - h.Z)
            )
            maxV = Vector3.new(
                math.max(maxV.X, pos.X + h.X),
                math.max(maxV.Y, pos.Y + h.Y),
                math.max(maxV.Z, pos.Z + h.Z)
            )
        end
        if minV.X > maxV.X then
            return Vector3.new(0, 0, 0), 2
        end
        local ext = maxV - minV
        local maxDim = math.max(ext.X, ext.Y, ext.Z)
        return (minV + maxV) * 0.5, math.max(maxDim, 0.8)
    end

    local function itemBase(key, def, cm)
        if def.cat == "hand" then
            local mode = math.floor(math.clamp(Config.cosmetic.hold or 1, 1, 3))
            local cf = CFrame.new(0, 0.45, 0)
            if mode == 3 then
                cf = cf * CFrame.Angles(0, 0, 0)
            elseif mode == 2 then
                cf = cf
                    * CFrame.Angles(0, math.rad(90), 0)
                    * CFrame.Angles(0, 0, math.rad(90))
            else
                cf = cf * CFrame.Angles(0, 0, math.rad(90))
            end
            local rolls = WEAPON_ROLL[key]
            local roll = rolls and rolls[mode] or 0
            if roll ~= 0 then
                cf = cf * CFrame.Angles(0, math.rad(roll), 0)
            end
            return cf
        end
        local center = modelBounds(cm)
        return CFrame.new(Vector3.new(0, 1.0, 0) - center)
    end

    local function setupPreview()
        if not benchAlive or not ui.cosPreview then
            return
        end
        local world = ensurePreviewWorld()
        if not world then
            return
        end
        world:ClearAllChildren()
        previewModels = {}
        previewAngles = {}
        previewChar = nil
        previewRing = nil
        if previewHand then
            previewHand:Destroy()
        end
        previewHand = nil
        previewHandShown = false
        previewBodyParts = {}
        buildPlatform(world)

        local char = LocalPlayer.Character
        local model = nil
        if char and char:FindFirstChild("Head") then
            local ok, clone = pcall(function()
                return char:Clone()
            end)
            if ok and clone then
                model = clone
                local remove = {}
                for _, d in ipairs(model:GetDescendants()) do
                    if d:IsA("Script")
                        or d:IsA("LocalScript")
                        or d:IsA("Humanoid")
                        or d:IsA("Accessory")
                        or d:IsA("Hat")
                        or d:IsA("Tool") then
                        remove[#remove + 1] = d
                    end
                end
                for _, d in ipairs(remove) do
                    d:Destroy()
                end
                for _, d in ipairs(model:GetDescendants()) do
                    if d:IsA("BasePart") then
                        d.Anchored = true
                        d.CanCollide = false
                        d.CanQuery = false
                        d.CanTouch = false
                        d.CastShadow = false
                    end
                end
                model.Parent = world
                pcall(function()
                    model:PivotTo(CFrame.new(0, 0, 0))
                end)
            end
        end
        if not model then
            model = buildDummyPreview(world)
        end
        previewChar = model
        previewBodyParts = {}
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                previewBodyParts[#previewBodyParts + 1] = {
                    part = d,
                    trans = d.Transparency,
                }
            end
        end
        previewHand = buildPreviewHand(world)
        previewHand.PrimaryPart = previewHand:FindFirstChild("Palm")
        if previewHand.PrimaryPart then
            previewHand:PivotTo(CFrame.new(0, 0.45, 0))
        end
        previewHand.Parent = nil

        for _, key in ipairs(COS_KEYS) do
            previewModels[key] = builders[key](world, Config.cosmetic[key].color)
            previewAngles[key] = 0
        end
        cosmeticRefresh()
    end

    if ui.cosPreview then
        track(ui.cosPreview.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                previewDrag = input.Position
            end
        end))
        track(UIS.InputChanged:Connect(function(input)
            if not previewDrag then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                local d = input.Position - previewDrag
                previewDrag = input.Position
                previewYaw = previewYaw - d.X * 0.01
                previewPitch = math.clamp(previewPitch + d.Y * 0.01, -1.2, 1.2)
            end
        end))
        track(UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                previewDrag = nil
            end
        end))
    end

    local function updatePreviewImpl(dt, t)
        if not previewWorld or not previewChar then
            return
        end
        local head = previewChar:FindFirstChild("Head")
        local torso = previewChar:FindFirstChild("UpperTorso")
            or previewChar:FindFirstChild("Torso")
        local selDef = ui.cosDefs and ui.cosDefs[Config.cosmetic.selected]
        local itemOnly = ui.cosItemOnly and selDef ~= nil

        setPreviewBodyVisible(not itemOnly)
        local handShown = itemOnly and selDef and selDef.cat == "hand"
        if handShown ~= previewHandShown then
            previewHandShown = handShown
            if previewHand then
                previewHand.Parent = handShown and previewWorld or nil
            end
        end

        for i, key in ipairs(COS_KEYS) do
            local cm = previewModels[key]
            local cfg = Config.cosmetic[key]
            if cm then
                local base
                if itemOnly then
                    if selDef and key == selDef.key then
                        base = itemBase(key, selDef, cm)
                        local center, maxDim = modelBounds(cm)
                        previewItemTarget = base * center
                        previewItemRadius = maxDim * 1.35 + 1.2
                    end
                elseif key == "wings" or key == "dragonwings" then
                    if torso then
                        base = torso.CFrame
                            * CFrame.new(0, 0.35, torso.Size.Z * 0.5 + 0.12)
                    end
                elseif key == "orb" then
                    if torso then
                        base = torso.CFrame * CFrame.new(0, -2.6, 0)
                    end
                elseif key == "orb" then
                    if torso then
                        base = torso.CFrame * CFrame.new(0, -2.6, 0)
                    end
                elseif key == "cape" then
                    if torso then
                        base = torso.CFrame * CFrame.new(0, 0.3, torso.Size.Z * 0.5 + 0.1)
                    end
                elseif key == "starCrown" or key == "neonHalo" then
                    if head then
                        base = head.CFrame * CFrame.new(0, head.Size.Y * 0.5 + 0.1, 0)
                    end
                elseif key == "energyOrb" or key == "constellationAura" then
                    if torso then
                        base = torso.CFrame
                    end
                elseif key == "dragon" or key == "firedragon" then
                    local root = torso or head
                    if root then
                        local a = t * 1.35
                        local pos = Vector3.new(
                            math.cos(a) * 2.35,
                            0.85 + math.sin(t * 2.3) * 0.32,
                            math.sin(a) * 2.35
                        )
                        local vel = Vector3.new(-math.sin(a), 0, math.cos(a))
                        base = root.CFrame
                            * CFrame.lookAt(pos, pos + vel)
                    end
                elseif WEAPON_KEYS[key] then
                    local hand, grip = findRightHand(previewChar)
                    if hand then
                        base = weaponBase(previewChar, hand, grip, key)
                    end
                elseif head then
                    base = head.CFrame
                        * CFrame.new(0, head.Size.Y * 0.5 + 0.05, 0)
                end

                local ghost = not cfg.enabled
                local visible = cfg.enabled or (Config.cosmetic.selected == i)
                if ui.cosPreviewOnly then
                    visible = Config.cosmetic.selected == i
                    ghost = false
                end
                if itemOnly then
                    visible = selDef and key == selDef.key
                    ghost = false
                end
                if base and visible then
                    if key ~= "wings" and key ~= "dragonwings"
                        and key ~= "dragon" and key ~= "firedragon"
                        and not WEAPON_KEYS[key] then
                        previewAngles[key] =
                            (previewAngles[key] or 0) + dt * math.rad(cfg.spin or 0)
                    end
                    updateModel(
                        cm,
                        base,
                        cfg,
                        t,
                        previewAngles[key] or 0,
                        true,
                        ghost
                    )
                else
                    setModelVisible(cm, false, false)
                end
            end
        end

        if ui.cosPreviewCam then
            if not previewDrag then
                previewSpin = previewSpin + dt * 0.45
            end
            local spin = previewSpin + previewYaw
            local target = Vector3.new(0, 0.25, 0)
            local radius = 9.6
            local camY = 1.5
            if itemOnly then
                target = previewItemTarget
                radius = previewItemRadius
                camY = target.Y + radius * 0.35
            end
            ui.cosPreviewCam.CFrame = CFrame.lookAt(
                Vector3.new(
                    target.X + math.cos(spin) * radius,
                    camY + previewPitch,
                    target.Z + math.sin(spin) * radius
                ),
                target
            )
        end
    end

    local function updatePet(key, cm, cfg, dt, t, char, root, humanoid)
        local st = petStates[key]
        if not st then
            st = {
                pos = nil,
                vel = Vector3.new(0, 0, 0),
                groundY = nil,
                angle = math.random() * math.pi * 2,
                phase = math.random() * math.pi * 2,
            }
            petStates[key] = st
        end
        if not root then
            return
        end
        local rootPos = root.Position
        local rootCF = root.CFrame
        local floor = humanoid and humanoid.FloorMaterial
        local grounded = humanoid ~= nil
        if floor ~= nil then
            grounded = floor ~= Enum.Material.Air
        end
        local hip = (humanoid and humanoid.HipHeight) or 2
        local ground = rootPos.Y - hip
        if st.groundY == nil then
            st.groundY = ground
        end
        if grounded then
            st.groundY = st.groundY + (ground - st.groundY) * math.min(1, dt * 8)
        end
        local baseY = st.groundY + (cfg.height or 0.8)
        baseY = math.min(baseY, rootPos.Y + 1.2)
        local mode = cfg.mode or 2
        local dist = cfg.distance or 3.2
        local target
        if mode == 1 then
            st.angle = st.angle + dt * math.rad(cfg.spin or 70)
            target = Vector3.new(
                rootPos.X + math.cos(st.angle) * dist,
                baseY + math.sin(t * 1.7 + st.phase) * 0.25,
                rootPos.Z + math.sin(st.angle) * dist
            )
        else
            local back = rootCF.LookVector * -dist
            local side = rootCF.RightVector * 0.55
            target = rootPos + back + side
            target = Vector3.new(
                target.X,
                baseY + math.sin(t * 2.2 + st.phase) * 0.16,
                target.Z
            )
        end
        if not st.pos or (st.pos - target).Magnitude > 30 then
            st.pos = target
            st.vel = Vector3.new(0, 0, 0)
        end
        local k = mode == 1 and 6.5 or 4.2
        local old = st.pos
        st.pos = st.pos + (target - st.pos) * (1 - math.exp(-k * dt))
        local vx = (st.pos.X - old.X) / math.max(dt, 0.001)
        local vy = (st.pos.Y - old.Y) / math.max(dt, 0.001)
        local vz = (st.pos.Z - old.Z) / math.max(dt, 0.001)
        local blend = math.min(1, dt * 8)
        st.vel = Vector3.new(
            st.vel.X + (vx - st.vel.X) * blend,
            st.vel.Y + (vy - st.vel.Y) * blend,
            st.vel.Z + (vz - st.vel.Z) * blend
        )
        local speed = math.sqrt(vx * vx + vy * vy + vz * vz)
        local dir
        if mode == 1 then
            dir = Vector3.new(-math.sin(st.angle), 0, math.cos(st.angle))
        elseif speed > 1.4 then
            dir = Vector3.new(vx, 0, vz)
            if dir.Magnitude < 0.01 then
                dir = rootCF.LookVector
            end
            dir = dir.Unit
        else
            dir = rootPos - st.pos
            dir = Vector3.new(dir.X, 0, dir.Z)
            if dir.Magnitude < 0.1 then
                dir = rootCF.LookVector
            end
            dir = dir.Unit
        end
        local base = CFrame.lookAt(st.pos, st.pos + dir)
        local right = base.RightVector
        local lateral = st.vel.X * right.X + st.vel.Z * right.Z
        local bank = math.clamp(-lateral * 0.018, -0.35, 0.35)
        local pitch = math.clamp(st.vel.Y * 0.015, -0.25, 0.25)
        base = base * CFrame.Angles(pitch, 0, bank)
        base = base * CFrame.new(0, math.sin(t * 3.1 + st.phase) * 0.05, 0)
        local motion = {
            flapSpeed = 6.5 + math.min(speed, 24) * 0.55,
            flapAmp = 0.45 + math.min(speed, 24) * 0.018,
            tailSpeed = 2.2 + math.min(speed, 16) * 0.08,
            headSpeed = 1.8 + math.min(speed, 16) * 0.05,
            legSpeed = 4 + math.min(speed, 16) * 0.2,
        }
        updateModel(cm, base, cfg, t, 0, true, false, motion)
        if cm.fireEmitters then
            local active = cfg.fireTrail ~= false and speed > 1.2
            for _, emitter in ipairs(cm.fireEmitters) do
                if emitter and emitter.Parent then
                    emitter.Enabled = active
                    if active then
                        emitter.Rate = 14 + math.min(speed * 2.2, 36)
                    end
                end
            end
            for _, light in ipairs(cm.fireLights or {}) do
                if light and light.Parent then
                    light.Brightness = active
                        and (1.5 + math.min(speed * 0.08, 1.5))
                        or 0
                end
            end
        end
    end

    local function updateCosmeticsImpl(dt)
        if not benchAlive then
            return
        end
        dt = dt or 0.016
        local t = tick()
        local char = LocalPlayer.Character
        local head = char and char:FindFirstChild("Head")
        local torso = char
            and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))

        local petRoot = torso or head
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")

        for _, key in ipairs(COS_KEYS) do
            local cm = worldModels[key]
            local cfg = Config.cosmetic[key]
            if cm then
                if PET_KEYS[key] then
                    if cfg.enabled then
                        updatePet(key, cm, cfg, dt, t, char, petRoot, humanoid)
                    else
                        setModelVisible(cm, false, false)
                    end
                else
                    local base
                    if key == "wings" or key == "dragonwings" then
                        if torso then
                            base = torso.CFrame
                                * CFrame.new(0, 0.35, torso.Size.Z * 0.5 + 0.12)
                        end
                    elseif WEAPON_KEYS[key] then
                        local hand, grip = findRightHand(char)
                        if hand then
                            base = weaponBase(char, hand, grip, key)
                        end
                    elseif head then
                        base = head.CFrame
                            * CFrame.new(0, head.Size.Y * 0.5 + 0.05, 0)
                    end

                    if base and cfg.enabled then
                        if key ~= "wings" and key ~= "dragonwings"
                            and not WEAPON_KEYS[key] then
                            cm.angle = (cm.angle or 0) + dt * math.rad(cfg.spin or 0)
                        end
                        updateModel(cm, base, cfg, t, cm.angle or 0, true, false)
                    else
                        setModelVisible(cm, false, false)
                    end
                end
            end
        end

        updatePreviewImpl(dt, t)
        if ui.tickThumbs then
            ui.tickThumbs(t)
        end

        saveAcc = saveAcc + dt
        if saveAcc >= 5 then
            saveAcc = 0
            saveSettings()
        end
    end
    updateCosmetics = function(dt)
        updateCosmeticsImpl(dt)
        if updateExpansion then pcall(updateExpansion, dt) end
    end

    setupPreview()
    track(LocalPlayer.CharacterAdded:Connect(function()
        task.delay(0.8, setupPreview)
    end))

    cosmeticRefresh()
    if initExpansion then pcall(initExpansion) end
    if initExpansion2 then pcall(initExpansion2) end
    if initExpansion3 then pcall(initExpansion3) end
    if initExpansion4 then pcall(initExpansion4) end
    if initExpansion5 then pcall(initExpansion5) end
    if initExpansion6 then pcall(initExpansion6) end
    if initExpansion7 then pcall(initExpansion7) end
    if initExpansion8 then pcall(initExpansion8) end
    if initExpansion9 then pcall(initExpansion9) end
    if initExpansion10 then pcall(initExpansion10) end
    if initExpansion11 then pcall(initExpansion11) end
    if initExpansion12 then pcall(initExpansion12) end
    if initExpansion13 then pcall(initExpansion13) end
    if initExpansion14 then pcall(initExpansion14) end
    if initExpansion15 then pcall(initExpansion15) end
    if initExpansion16 then pcall(initExpansion16) end
    if initExpansion17 then pcall(initExpansion17) end
    if ui.refreshCosThumbs then
        pcall(ui.refreshCosThumbs)
    end

    hubSound = new("Sound", {
        Name = "BenchMusicSound",
        Volume = math.clamp(Config.yt.volume / 100, 0, 1),
        Looped = false,
    }, SoundService)
    track(hubSound.Ended:Connect(function()
        if benchAlive and ui.ytNext then
            task.defer(ui.ytNext)
        end
    end))
    local firstSong = Config.yt.tracks[Config.yt.index]
    if firstSong and ui.trackAsset then
        local id = ui.trackAsset(firstSong)
        if id ~= "" then
            hubSound.SoundId = id
        end
    end
    ytUpdateHub()
end
--// fov circle
local fovCircle = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(Config.aim.fov, Config.aim.fov),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
}, espGui)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, fovCircle)
local fovStroke = new("UIStroke", { Color = Theme.accent, Thickness = 1.5 }, fovCircle)

--// diem aim khi dung che do Swipe
ui.swipeDot = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(34, 34),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 4,
}, espGui)
ui.swipeStroke = new("UIStroke", {
    Color = Theme.accent,
    Thickness = 1.5,
    Transparency = 0.2,
}, ui.swipeDot)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, ui.swipeDot)
ui.swipeCore = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(4, 4),
    BackgroundColor3 = Theme.accent,
    BorderSizePixel = 0,
}, ui.swipeDot)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, ui.swipeCore)

--// main loop
track(RunService.RenderStepped:Connect(function(dt)
    local cam = workspace.CurrentCamera
    if not cam then
        return
    end

    currentTarget = findTarget()
    local mode = Config.aim.mode
    if Config.aim.enabled and currentTarget then
        if mode == 2 or mode == 3 or mode == 4 then
            installSilent()
            silentTarget = currentTarget
        else
            silentTarget = nil
        end
        if mode == 1 or mode == 3 then
            applyAim(currentTarget, mode == 3 and 0.45 or 1)
        elseif mode == 2 and not silentReady then
            applyAim(currentTarget, 1)
        elseif mode == 4 then
            applyAim(currentTarget, 0.35)
        end
    else
        silentTarget = nil
    end

    updateEsp()
    updateTargetFx()
    updateAurora(dt)
    updateWalk(dt)
    updateOrbit(dt)
    updateCosmetics(dt)
    if ui.updateCrosshair then
        ui.updateCrosshair()
    end
    if ytUpdateHub then
        ytUpdateHub()
    end

    fovCircle.Visible = Config.aim.enabled
    if Config.aim.enabled then
        fovCircle.Size = UDim2.fromOffset(Config.aim.fov, Config.aim.fov)
        fovStroke.Color = Theme.accent
    end

    local swipeOn = Config.aim.enabled and Config.aim.mode == 4
    ui.swipeDot.Visible = swipeOn
    if swipeOn then
        ui.swipeDot.Position = UDim2.fromOffset(
            cam.ViewportSize.X * 0.5 + aimSwipeOffset.X,
            cam.ViewportSize.Y * 0.5 + aimSwipeOffset.Y
        )
        ui.swipeStroke.Color = Theme.accent
        ui.swipeCore.BackgroundColor3 = Theme.accent
    end
end))

--// players
for _, plr in ipairs(Players:GetPlayers()) do
    createEsp(plr)
end

track(Players.PlayerAdded:Connect(createEsp))
track(Players.PlayerRemoving:Connect(function(plr)
    local cache = espCache[plr]
    if cache then
        cache.holder:Destroy()
    end
    espCache[plr] = nil
end))

--// teardown
unload = function()
    benchAlive = false
    pcall(saveSettings)

    if hubSound then
        pcall(function()
            hubSound:Stop()
            hubSound:Destroy()
        end)
        hubSound = nil
    end
    if musicGui then
        pcall(function()
            musicGui:Destroy()
        end)
        musicGui = nil
        musicHub = nil
    end

    for _, conn in ipairs(connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    connections = {}

    if humConn then
        pcall(function()
            humConn:Disconnect()
        end)
        humConn = nil
    end

    silentTarget = nil
    if silentReady and silentOld and restorefunction then
        pcall(function()
            restorefunction(silentOld)
        end)
        silentReady = false
    end

    pcall(disableSky)
    pcall(clearOrbit)
    pcall(clearWalkTrail)
    pcall(function()
        if fxFolder then
            fxFolder:Destroy()
        end
    end)
    pcall(function()
        gui:Destroy()
    end)
    pcall(function()
        espGui:Destroy()
    end)
    pcall(function()
        if ui.crossGui then
            ui.crossGui:Destroy()
        end
    end)
    pcall(function()
        targetHighlight:Destroy()
    end)

    if getgenv then
        getgenv().BenchUnload = nil
    end
end

if getgenv then
    getgenv().BenchUnload = unload


--// extra features and configs
-- Added for 10k+ line milestone
local MILESTONE = true
print("Bench UI: Running on " .. tostring(MILESTONE) .. " - aiming for 10,000+ lines!")

-- Extra config fields
Config.misc.moonPhase = 0
Config.misc.timeScale = 1
Config.misc.rainbowSpeed = 1

-- Extra UI note
note(pages.gui,
    "10k Line Milestone: This script has surpassed 10,000 lines of Lua code! " ..
    "Features include: aim prediction, walk FX customization, dragon wings, " ..
    "music volume up to 200, mist/fog effects, and more. " ..
    "Keep playing and enjoy the features!", 58)


function initExpansion()
--// ============================================================
--// EXPANSION: AURA CATALOG + WEATHER + WORLD FOG + ORB V2
--// ============================================================

Config.aura = Config.aura or {
    enabled = false,
    selected = 1,
    size = 1,
    spin = 60,
    colorOverride = false,
    color = Color3.fromRGB(120, 200, 255),
    rainbow = false,
    particles = true,
    beams = true,
    rings = true,
    trail = true,
    glow = true,
    pulse = true,
}
Config.weather = Config.weather or {
    enabled = true, -- SHOWCASE ON: rain visible immediately when script loads
    type = 1,
    intensity = 1,
    direction = 0,
    color = Color3.fromRGB(180, 200, 255),
    speed = 1,
    wetGloss = 0.6,
    size = 1,
}
Config.worldFog = Config.worldFog or {
    enabled = true,
    color = Color3.fromRGB(170, 190, 220),
    density = 0.35,
    height = 120,
    start = 20,
    minecraft = true,
    haze = 0.5,
}

local AURA_DEFS = {}
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Phantom Crown Common",
        rarity = "Common",
        color = Color3.fromRGB(110, 102, 97),
        color2 = Color3.fromRGB(75, 228, 66),
        accent = Color3.fromRGB(213, 229, 179),
        size = 0.94,
        rings = 4,
        beams = 0,
        particles = 4,
        spin = 47,
        glow = 0.66,
        trail = true,
        pulse = 0.55,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Inferno Beam Common",
        rarity = "Common",
        color = Color3.fromRGB(154, 190, 111),
        color2 = Color3.fromRGB(247, 41, 234),
        accent = Color3.fromRGB(246, 80, 218),
        size = 1.48,
        rings = 3,
        beams = 1,
        particles = 10,
        spin = 172,
        glow = 0.52,
        trail = false,
        pulse = 1.22,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Quantum Singularity Common",
        rarity = "Common",
        color = Color3.fromRGB(51, 226, 157),
        color2 = Color3.fromRGB(177, 71, 136),
        accent = Color3.fromRGB(60, 181, 115),
        size = 2.13,
        rings = 5,
        beams = 6,
        particles = 15,
        spin = 295,
        glow = 0.63,
        trail = false,
        pulse = 1.82,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Aurora Flare Common",
        rarity = "Common",
        color = Color3.fromRGB(99, 65, 137),
        color2 = Color3.fromRGB(111, 156, 202),
        accent = Color3.fromRGB(253, 133, 81),
        size = 1.39,
        rings = 2,
        beams = 5,
        particles = 12,
        spin = 359,
        glow = 1.52,
        trail = true,
        pulse = 1.72,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Frost Beam Common",
        rarity = "Common",
        color = Color3.fromRGB(81, 158, 137),
        color2 = Color3.fromRGB(109, 203, 216),
        accent = Color3.fromRGB(182, 96, 215),
        size = 1.32,
        rings = 1,
        beams = 1,
        particles = 5,
        spin = 161,
        glow = 0.88,
        trail = false,
        pulse = 2.33,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Tera Glow Common",
        rarity = "Common",
        color = Color3.fromRGB(167, 141, 204),
        color2 = Color3.fromRGB(157, 76, 107),
        accent = Color3.fromRGB(75, 103, 230),
        size = 1.7,
        rings = 3,
        beams = 5,
        particles = 22,
        spin = 219,
        glow = 1.48,
        trail = false,
        pulse = 0.94,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Lunar Orb Common",
        rarity = "Common",
        color = Color3.fromRGB(233, 52, 68),
        color2 = Color3.fromRGB(79, 200, 80),
        accent = Color3.fromRGB(242, 214, 148),
        size = 1.75,
        rings = 4,
        beams = 3,
        particles = 23,
        spin = 239,
        glow = 1.03,
        trail = true,
        pulse = 2.22,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Neon Crown Common",
        rarity = "Common",
        color = Color3.fromRGB(177, 232, 108),
        color2 = Color3.fromRGB(236, 204, 127),
        accent = Color3.fromRGB(68, 115, 151),
        size = 1.05,
        rings = 1,
        beams = 5,
        particles = 12,
        spin = 256,
        glow = 1.31,
        trail = true,
        pulse = 0.71,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Phantom Flare Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(169, 195, 90),
        color2 = Color3.fromRGB(79, 135, 235),
        accent = Color3.fromRGB(81, 178, 239),
        size = 2.28,
        rings = 1,
        beams = 4,
        particles = 14,
        spin = 250,
        glow = 0.42,
        trail = true,
        pulse = 2.26,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Galaxy Flare Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(101, 185, 60),
        color2 = Color3.fromRGB(61, 227, 164),
        accent = Color3.fromRGB(248, 57, 234),
        size = 1.65,
        rings = 2,
        beams = 1,
        particles = 19,
        spin = 281,
        glow = 0.6,
        trail = true,
        pulse = 1.71,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Inferno Beam Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(216, 91, 222),
        color2 = Color3.fromRGB(119, 142, 211),
        accent = Color3.fromRGB(206, 135, 152),
        size = 2.24,
        rings = 4,
        beams = 0,
        particles = 11,
        spin = 115,
        glow = 0.48,
        trail = false,
        pulse = 1.61,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Tera Wave Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(221, 201, 55),
        color2 = Color3.fromRGB(98, 57, 48),
        accent = Color3.fromRGB(124, 58, 171),
        size = 1.18,
        rings = 4,
        beams = 1,
        particles = 21,
        spin = 67,
        glow = 1.27,
        trail = true,
        pulse = 1.65,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Toxic Ring Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(88, 64, 64),
        color2 = Color3.fromRGB(208, 150, 130),
        accent = Color3.fromRGB(148, 145, 159),
        size = 2.18,
        rings = 1,
        beams = 5,
        particles = 24,
        spin = 330,
        glow = 0.52,
        trail = false,
        pulse = 1.18,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Starlight Crown Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(88, 177, 154),
        color2 = Color3.fromRGB(75, 148, 86),
        accent = Color3.fromRGB(111, 158, 103),
        size = 2.2,
        rings = 1,
        beams = 3,
        particles = 21,
        spin = 50,
        glow = 0.46,
        trail = true,
        pulse = 2.17,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Void Wave Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(164, 163, 94),
        color2 = Color3.fromRGB(142, 55, 82),
        accent = Color3.fromRGB(137, 40, 139),
        size = 1.22,
        rings = 4,
        beams = 2,
        particles = 17,
        spin = 356,
        glow = 1.55,
        trail = true,
        pulse = 1.61,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Radiant Ring Uncommon",
        rarity = "Uncommon",
        color = Color3.fromRGB(115, 95, 54),
        color2 = Color3.fromRGB(188, 228, 178),
        accent = Color3.fromRGB(55, 231, 120),
        size = 0.89,
        rings = 5,
        beams = 3,
        particles = 20,
        spin = 271,
        glow = 0.59,
        trail = true,
        pulse = 0.66,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Frost Halo Rare",
        rarity = "Rare",
        color = Color3.fromRGB(212, 100, 143),
        color2 = Color3.fromRGB(70, 185, 103),
        accent = Color3.fromRGB(188, 192, 50),
        size = 1.79,
        rings = 4,
        beams = 5,
        particles = 22,
        spin = 289,
        glow = 1.03,
        trail = true,
        pulse = 0.91,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Radiant Glow Rare",
        rarity = "Rare",
        color = Color3.fromRGB(141, 73, 211),
        color2 = Color3.fromRGB(205, 116, 157),
        accent = Color3.fromRGB(120, 232, 58),
        size = 0.81,
        rings = 5,
        beams = 4,
        particles = 7,
        spin = 37,
        glow = 1.05,
        trail = true,
        pulse = 0.76,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Quantum Halo Rare",
        rarity = "Rare",
        color = Color3.fromRGB(134, 112, 80),
        color2 = Color3.fromRGB(152, 253, 179),
        accent = Color3.fromRGB(220, 117, 196),
        size = 2.37,
        rings = 5,
        beams = 0,
        particles = 21,
        spin = 153,
        glow = 1.52,
        trail = false,
        pulse = 2.26,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Crystal Crown Rare",
        rarity = "Rare",
        color = Color3.fromRGB(230, 181, 79),
        color2 = Color3.fromRGB(109, 112, 194),
        accent = Color3.fromRGB(93, 223, 127),
        size = 1.13,
        rings = 3,
        beams = 4,
        particles = 19,
        spin = 128,
        glow = 1.49,
        trail = true,
        pulse = 0.68,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Alpha Pulse Rare",
        rarity = "Rare",
        color = Color3.fromRGB(125, 237, 73),
        color2 = Color3.fromRGB(203, 107, 81),
        accent = Color3.fromRGB(229, 153, 181),
        size = 1.93,
        rings = 5,
        beams = 0,
        particles = 7,
        spin = 38,
        glow = 1.53,
        trail = true,
        pulse = 0.8,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Cosmic Shroud Rare",
        rarity = "Rare",
        color = Color3.fromRGB(77, 150, 72),
        color2 = Color3.fromRGB(50, 118, 133),
        accent = Color3.fromRGB(243, 50, 131),
        size = 1.14,
        rings = 2,
        beams = 5,
        particles = 7,
        spin = 181,
        glow = 1.34,
        trail = true,
        pulse = 1.31,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Echo Wings Epic",
        rarity = "Epic",
        color = Color3.fromRGB(100, 81, 244),
        color2 = Color3.fromRGB(247, 85, 145),
        accent = Color3.fromRGB(46, 85, 228),
        size = 2.28,
        rings = 4,
        beams = 6,
        particles = 11,
        spin = 136,
        glow = 0.59,
        trail = true,
        pulse = 1.27,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Cosmic Ring Epic",
        rarity = "Epic",
        color = Color3.fromRGB(249, 157, 129),
        color2 = Color3.fromRGB(118, 250, 243),
        accent = Color3.fromRGB(98, 97, 46),
        size = 1.86,
        rings = 4,
        beams = 2,
        particles = 12,
        spin = 35,
        glow = 1.56,
        trail = false,
        pulse = 1.78,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Omega Beam Epic",
        rarity = "Epic",
        color = Color3.fromRGB(47, 69, 106),
        color2 = Color3.fromRGB(85, 188, 107),
        accent = Color3.fromRGB(49, 67, 192),
        size = 1.5,
        rings = 3,
        beams = 3,
        particles = 23,
        spin = 261,
        glow = 0.54,
        trail = true,
        pulse = 0.88,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Cosmic Mantle Epic",
        rarity = "Epic",
        color = Color3.fromRGB(246, 177, 215),
        color2 = Color3.fromRGB(224, 229, 228),
        accent = Color3.fromRGB(211, 90, 133),
        size = 1.49,
        rings = 3,
        beams = 4,
        particles = 14,
        spin = 339,
        glow = 1.42,
        trail = true,
        pulse = 1.1,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Shadow Mantle Epic",
        rarity = "Epic",
        color = Color3.fromRGB(218, 115, 181),
        color2 = Color3.fromRGB(72, 89, 147),
        accent = Color3.fromRGB(210, 137, 213),
        size = 2.0,
        rings = 2,
        beams = 4,
        particles = 22,
        spin = 154,
        glow = 0.89,
        trail = true,
        pulse = 1.11,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Inferno Mantle Epic",
        rarity = "Epic",
        color = Color3.fromRGB(195, 207, 122),
        color2 = Color3.fromRGB(159, 153, 153),
        accent = Color3.fromRGB(212, 94, 170),
        size = 1.56,
        rings = 2,
        beams = 5,
        particles = 6,
        spin = 145,
        glow = 1.02,
        trail = true,
        pulse = 1.17,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Galaxy Wave Legendary",
        rarity = "Legendary",
        color = Color3.fromRGB(97, 246, 90),
        color2 = Color3.fromRGB(77, 46, 51),
        accent = Color3.fromRGB(102, 161, 196),
        size = 2.16,
        rings = 1,
        beams = 3,
        particles = 17,
        spin = 322,
        glow = 1.09,
        trail = true,
        pulse = 1.27,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Omega Wave Legendary",
        rarity = "Legendary",
        color = Color3.fromRGB(216, 41, 232),
        color2 = Color3.fromRGB(237, 67, 239),
        accent = Color3.fromRGB(148, 96, 85),
        size = 2.09,
        rings = 5,
        beams = 3,
        particles = 5,
        spin = 285,
        glow = 0.7,
        trail = true,
        pulse = 1.41,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Nebula Aura Legendary",
        rarity = "Legendary",
        color = Color3.fromRGB(183, 192, 121),
        color2 = Color3.fromRGB(233, 153, 196),
        accent = Color3.fromRGB(248, 224, 169),
        size = 1.48,
        rings = 5,
        beams = 3,
        particles = 9,
        spin = 243,
        glow = 0.94,
        trail = true,
        pulse = 2.18,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Crystal Orb Legendary",
        rarity = "Legendary",
        color = Color3.fromRGB(101, 110, 152),
        color2 = Color3.fromRGB(59, 222, 113),
        accent = Color3.fromRGB(100, 109, 125),
        size = 1.31,
        rings = 5,
        beams = 0,
        particles = 8,
        spin = 77,
        glow = 0.68,
        trail = true,
        pulse = 1.91,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Void Mantle Legendary",
        rarity = "Legendary",
        color = Color3.fromRGB(178, 159, 146),
        color2 = Color3.fromRGB(55, 92, 253),
        accent = Color3.fromRGB(147, 139, 237),
        size = 1.73,
        rings = 1,
        beams = 6,
        particles = 22,
        spin = 194,
        glow = 0.97,
        trail = true,
        pulse = 1.1,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Omega Mantle Legendary",
        rarity = "Legendary",
        color = Color3.fromRGB(228, 179, 244),
        color2 = Color3.fromRGB(194, 96, 164),
        accent = Color3.fromRGB(96, 109, 151),
        size = 1.58,
        rings = 4,
        beams = 2,
        particles = 16,
        spin = 84,
        glow = 1.41,
        trail = true,
        pulse = 2.46,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Giga Aura Mythic",
        rarity = "Mythic",
        color = Color3.fromRGB(191, 184, 209),
        color2 = Color3.fromRGB(46, 61, 204),
        accent = Color3.fromRGB(149, 74, 158),
        size = 1.09,
        rings = 3,
        beams = 3,
        particles = 14,
        spin = 108,
        glow = 0.95,
        trail = false,
        pulse = 2.26,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Crystal Mantle Mythic",
        rarity = "Mythic",
        color = Color3.fromRGB(60, 160, 44),
        color2 = Color3.fromRGB(231, 178, 53),
        accent = Color3.fromRGB(129, 97, 206),
        size = 0.91,
        rings = 1,
        beams = 6,
        particles = 4,
        spin = 126,
        glow = 0.64,
        trail = false,
        pulse = 0.8,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Lunar Ring Mythic",
        rarity = "Mythic",
        color = Color3.fromRGB(184, 95, 159),
        color2 = Color3.fromRGB(219, 105, 236),
        accent = Color3.fromRGB(134, 82, 195),
        size = 1.77,
        rings = 1,
        beams = 6,
        particles = 9,
        spin = 159,
        glow = 0.53,
        trail = false,
        pulse = 1.12,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Spectral Veil Mythic",
        rarity = "Mythic",
        color = Color3.fromRGB(223, 90, 59),
        color2 = Color3.fromRGB(191, 216, 252),
        accent = Color3.fromRGB(200, 102, 66),
        size = 1.92,
        rings = 3,
        beams = 6,
        particles = 23,
        spin = 61,
        glow = 1.36,
        trail = true,
        pulse = 0.58,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Giga Mantle Mythic",
        rarity = "Mythic",
        color = Color3.fromRGB(57, 169, 205),
        color2 = Color3.fromRGB(127, 43, 147),
        accent = Color3.fromRGB(250, 165, 67),
        size = 1.49,
        rings = 3,
        beams = 5,
        particles = 18,
        spin = 78,
        glow = 0.92,
        trail = true,
        pulse = 2.43,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Crystal Singularity Mythic",
        rarity = "Mythic",
        color = Color3.fromRGB(177, 238, 163),
        color2 = Color3.fromRGB(159, 151, 251),
        accent = Color3.fromRGB(227, 191, 108),
        size = 1.32,
        rings = 2,
        beams = 6,
        particles = 6,
        spin = 142,
        glow = 1.46,
        trail = false,
        pulse = 1.43,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Echo Veil Divine",
        rarity = "Divine",
        color = Color3.fromRGB(166, 123, 86),
        color2 = Color3.fromRGB(164, 94, 130),
        accent = Color3.fromRGB(244, 106, 127),
        size = 1.25,
        rings = 5,
        beams = 5,
        particles = 12,
        spin = 284,
        glow = 0.41,
        trail = true,
        pulse = 0.67,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Obsidian Mantle Divine",
        rarity = "Divine",
        color = Color3.fromRGB(234, 101, 216),
        color2 = Color3.fromRGB(161, 205, 222),
        accent = Color3.fromRGB(165, 154, 242),
        size = 0.83,
        rings = 3,
        beams = 1,
        particles = 16,
        spin = 354,
        glow = 0.69,
        trail = true,
        pulse = 1.24,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Giga Orb Divine",
        rarity = "Divine",
        color = Color3.fromRGB(230, 180, 124),
        color2 = Color3.fromRGB(130, 219, 156),
        accent = Color3.fromRGB(109, 118, 104),
        size = 1.17,
        rings = 2,
        beams = 2,
        particles = 7,
        spin = 274,
        glow = 1.54,
        trail = true,
        pulse = 0.88,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Obsidian Ring Divine",
        rarity = "Divine",
        color = Color3.fromRGB(190, 234, 174),
        color2 = Color3.fromRGB(192, 112, 65),
        accent = Color3.fromRGB(253, 89, 115),
        size = 1.16,
        rings = 2,
        beams = 2,
        particles = 4,
        spin = 273,
        glow = 0.55,
        trail = false,
        pulse = 0.61,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Shadow Wings Divine",
        rarity = "Divine",
        color = Color3.fromRGB(232, 165, 66),
        color2 = Color3.fromRGB(43, 186, 112),
        accent = Color3.fromRGB(160, 162, 152),
        size = 1.35,
        rings = 1,
        beams = 2,
        particles = 19,
        spin = 58,
        glow = 1.39,
        trail = false,
        pulse = 0.65,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Phantom Field Divine",
        rarity = "Divine",
        color = Color3.fromRGB(247, 184, 117),
        color2 = Color3.fromRGB(61, 103, 70),
        accent = Color3.fromRGB(182, 235, 146),
        size = 1.77,
        rings = 5,
        beams = 1,
        particles = 20,
        spin = 194,
        glow = 0.94,
        trail = false,
        pulse = 2.22,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Alpha Flare Prismatic",
        rarity = "Prismatic",
        color = Color3.fromRGB(55, 196, 229),
        color2 = Color3.fromRGB(65, 235, 93),
        accent = Color3.fromRGB(200, 94, 107),
        size = 1.86,
        rings = 2,
        beams = 1,
        particles = 9,
        spin = 282,
        glow = 0.49,
        trail = false,
        pulse = 1.4,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Echo Ring Prismatic",
        rarity = "Prismatic",
        color = Color3.fromRGB(99, 113, 220),
        color2 = Color3.fromRGB(112, 219, 156),
        accent = Color3.fromRGB(58, 215, 99),
        size = 2.28,
        rings = 5,
        beams = 5,
        particles = 10,
        spin = 217,
        glow = 0.54,
        trail = false,
        pulse = 0.8,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Crystal Wings Prismatic",
        rarity = "Prismatic",
        color = Color3.fromRGB(82, 242, 118),
        color2 = Color3.fromRGB(192, 231, 251),
        accent = Color3.fromRGB(185, 113, 152),
        size = 1.0,
        rings = 3,
        beams = 5,
        particles = 16,
        spin = 139,
        glow = 1.0,
        trail = false,
        pulse = 0.66,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Cosmic Mantle Prismatic",
        rarity = "Prismatic",
        color = Color3.fromRGB(194, 104, 46),
        color2 = Color3.fromRGB(63, 98, 212),
        accent = Color3.fromRGB(254, 187, 190),
        size = 2.32,
        rings = 3,
        beams = 4,
        particles = 5,
        spin = 89,
        glow = 0.96,
        trail = true,
        pulse = 2.33,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Frost Nova Prismatic",
        rarity = "Prismatic",
        color = Color3.fromRGB(248, 165, 63),
        color2 = Color3.fromRGB(160, 129, 144),
        accent = Color3.fromRGB(125, 122, 211),
        size = 0.97,
        rings = 2,
        beams = 2,
        particles = 17,
        spin = 355,
        glow = 0.99,
        trail = true,
        pulse = 1.3,
    }
AURA_DEFS[#AURA_DEFS+1] = {
        name = "Aurora Beam Prismatic",
        rarity = "Prismatic",
        color = Color3.fromRGB(62, 120, 104),
        color2 = Color3.fromRGB(122, 69, 237),
        accent = Color3.fromRGB(143, 171, 251),
        size = 2.38,
        rings = 5,
        beams = 3,
        particles = 17,
        spin = 27,
        glow = 0.63,
        trail = false,
        pulse = 2.01,
    }


local WEATHER_KINDS = { "Rain", "Snow" }

local weatherFolder = new("Folder", { Name = "BenchWeather" }, fxFolder)
local weatherEmitter = nil
local weatherPart = nil

local function clearWeather()
    if weatherEmitter then pcall(function() weatherEmitter:Destroy() end) end
    if weatherPart then pcall(function() weatherPart:Destroy() end) end
    weatherEmitter = nil
    weatherPart = nil
end

local function buildWeather()
    clearWeather()
    if not Config.weather.enabled then return end
    local part = new("Part", {
        Name = "WeatherEmitterPart",
        Size = Vector3.new(80, 1, 80),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, weatherFolder)
    weatherPart = part
    local col = Config.weather.color
    local intensity = math.clamp(Config.weather.intensity or 1, 0.1, 5)
    local size = math.clamp(Config.weather.size or 1, 0.4, 3)
    local dir = math.rad(Config.weather.direction or 0)
    local slant = Vector3.new(math.sin(dir), -1, math.cos(dir))
    if Config.weather.type == 1 then
        local em = new("ParticleEmitter", {
            Name = "Rain",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.3)),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.06 * size),
                NumberSequenceKeypoint.new(1, 0.02 * size),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(1, 0.6),
            }),
            Lifetime = NumberRange.new(0.6, 1.1),
            Speed = NumberRange.new(40 * (Config.weather.speed or 1), 70 * (Config.weather.speed or 1)),
            SpreadAngle = Vector2.new(4, 4),
            Acceleration = Vector3.new(slant.X * 8, -12, slant.Z * 8),
            Rate = 200 * intensity,
            LightEmission = 0.4,
            LightInfluence = 0.6,
            EmissionDirection = Enum.NormalId.Bottom,
        }, part)
        weatherEmitter = em
    else
        local em = new("ParticleEmitter", {
            Name = "Snow",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(Color3.new(1,1,1), col),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.18 * size),
                NumberSequenceKeypoint.new(1, 0.08 * size),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(1, 0.5),
            }),
            Lifetime = NumberRange.new(2.5, 5),
            Speed = NumberRange.new(2 * (Config.weather.speed or 1), 6 * (Config.weather.speed or 1)),
            SpreadAngle = Vector2.new(180, 180),
            Acceleration = Vector3.new(slant.X * 2, -1.5, slant.Z * 2),
            Rate = 80 * intensity,
            LightEmission = 0.7,
            LightInfluence = 0.3,
            RotSpeed = NumberRange.new(-60, 60),
            EmissionDirection = Enum.NormalId.Bottom,
        }, part)
        weatherEmitter = em
    end
end

local function updateWeather(dt)
    if not Config.weather.enabled then
        clearWeather()
        return
    end
    if not weatherPart then buildWeather() end
    if not weatherPart then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.CFrame.Position
    weatherPart.CFrame = CFrame.new(pos.X, pos.Y + 25, pos.Z)
    if weatherEmitter then
        weatherEmitter.Rate = (Config.weather.type == 1 and 200 or 80)
            * math.clamp(Config.weather.intensity or 1, 0.1, 5)
        weatherEmitter.Color = ColorSequence.new(Config.weather.color, Config.weather.color:Lerp(Color3.new(1,1,1), 0.4))
    end
    local wet = (Config.weather.type == 1) and (Config.weather.wetGloss or 0.6) or 0
    pcall(function()
        Lighting.EnvironmentDiffuseScale = 1 - wet * 0.35
        Lighting.EnvironmentSpecularScale = 0.5 + wet * 0.5
    end)
end

local function applyWorldFog()
    if not Config.worldFog.enabled then
        pcall(function()
            Lighting.FogEnd = 100000
            Lighting.FogStart = 0
        end)
        return
    end
    local col = Config.worldFog.color
    local density = math.clamp(Config.worldFog.density or 0.35, 0, 1)
    local start = math.clamp(Config.worldFog.start or 20, 0, 500)
    local endDist = start + (1 - density) * 400 + 40
    endDist = math.clamp(endDist, start + 10, 2000)
    pcall(function()
        Lighting.FogColor = col
        Lighting.FogStart = start
        Lighting.FogEnd = endDist
    end)
    local atm = Lighting:FindFirstChild("BenchAtmosphere")
    if not atm then
        atm = new("Atmosphere", { Name = "BenchAtmosphere" }, Lighting)
    end
    pcall(function()
        atm.Color = col
        atm.Decay = col:Lerp(Color3.new(1,1,1), 0.5)
        atm.Glare = 0
        atm.Haze = (Config.worldFog.haze or 0.5) * 10
        atm.Density = density * 0.6
        atm.Offset = 0
    end)
end

--// ---- Aura builder (uses fxPart) ----
local function buildAura(parent, def, colorOverride)
    local model = new("Model", { Name = "CosAura" }, parent)
    local col = colorOverride or def.color
    local col2 = def.color2
    local accent = def.accent
    local scale = def.size or 1
    -- core
    local core = fxPart(model, Vector3.new(0.9,0.9,0.9)*scale, CFrame.new(0,0,0), col, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
    fxPart(model, Vector3.new(0.55,0.55,0.55)*scale, CFrame.new(0,0,0), Color3.new(1,1,1), 0.0, Enum.Material.Neon, Enum.PartType.Ball)
    -- rings
    if def.rings and def.rings > 0 then
        for i = 1, def.rings do
            local r = (1.4 + i * 0.55) * scale
            fxPart(model, Vector3.new(0.07, r*2, r*2)*scale, CFrame.new(0,0,0)*CFrame.Angles(0, i*0.7, math.rad(90)), col, 0.18 + i*0.05, Enum.Material.Neon, Enum.PartType.Cylinder)
            fxPart(model, Vector3.new(0.05, (r+0.3)*2, (r+0.3)*2)*scale, CFrame.new(0,0,0)*CFrame.Angles(math.rad(58), i*1.2, math.rad(90)), col2, 0.45, Enum.Material.Neon, Enum.PartType.Cylinder)
        end
    end
    -- beams
    if def.beams and def.beams > 0 then
        for i = 1, def.beams do
            local ang = (i-1) * math.pi * 2 / def.beams
            local dir = Vector3.new(math.cos(ang), 0.3, math.sin(ang))
            local len = (2.6 + (i % 3) * 0.4) * scale
            local mid = dir * (len * 0.5)
            fxPart(model, Vector3.new(0.09,0.09,len)*scale, CFrame.lookAt(mid, mid + dir), col2, 0.12, Enum.Material.Neon, Enum.PartType.Block)
            fxPart(model, Vector3.new(0.22,0.22,0.22)*scale, CFrame.new(dir * len), accent, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
        end
    end
    -- spikes
    for i = 1, 8 do
        local ang = (i-1) * math.pi / 4
        local up = (i % 2 == 0) and 0.5 or -0.35
        local dir = Vector3.new(math.cos(ang), up, math.sin(ang)).Unit
        local len = (1.1 + (i % 3) * 0.25) * scale
        local mid = dir * (len * 0.5)
        fxPart(model, Vector3.new(0.1,0.1,len)*scale, CFrame.lookAt(mid, mid + dir), col2, 0.18, Enum.Material.Neon, Enum.PartType.Block)
    end
    -- outer shell
    fxPart(model, Vector3.new(0.06, 3.6, 3.6)*scale, CFrame.new(0,0,0)*CFrame.Angles(0,0,math.rad(90)), col, 0.55, Enum.Material.Neon, Enum.PartType.Cylinder)
    -- particle emitter
    if Config.aura.particles ~= false then
        new("ParticleEmitter", {
            Name = "AuraParticles",
            Color = ColorSequence.new(col, col2),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.25 * scale),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(0.8, 1.8),
            Speed = NumberRange.new(1, 4),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 18,
            LightEmission = 1,
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
        }, core)
    end
    new("PointLight", {
        Brightness = (def.glow or 1) * 2.5,
        Range = 18 * scale,
        Color = col,
    }, core)
    new("Highlight", {
        Name = "AuraGlow",
        FillColor = col,
        OutlineColor = col2,
        FillTransparency = 0.55,
        OutlineTransparency = 0.2,
    }, model)
    model.PrimaryPart = core
    return model
end

--// ---- Orb V2 builder (standalone) ----
local function buildOrbV2(parent, color)
    local model = new("Model", { Name = "CosOrbV2" }, parent)
    local core = fxPart(model, Vector3.new(1.6,1.6,1.6), CFrame.new(0,0,0), color, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
    fxPart(model, Vector3.new(1.0,1.0,1.0), CFrame.new(0,0,0), Color3.new(1,1,1), 0.0, Enum.Material.Neon, Enum.PartType.Ball)
    for i = 1, 4 do
        fxPart(model, Vector3.new(0.06, (2.4+i*0.6), (2.4+i*0.6)), CFrame.new(0,0,0)*CFrame.Angles(0, i*0.9, math.rad(90)), color, 0.25 + i*0.06, Enum.Material.Neon, Enum.PartType.Cylinder)
    end
    for i = 1, 6 do
        local ang = (i-1)*math.pi/3
        local dir = Vector3.new(math.cos(ang), 0.25, math.sin(ang))
        local len = 2.2
        fxPart(model, Vector3.new(0.08,0.08,len), CFrame.lookAt(dir*len*0.5, dir*len*0.5+dir), color, 0.12, Enum.Material.Neon, Enum.PartType.Block)
        fxPart(model, Vector3.new(0.2,0.2,0.2), CFrame.new(dir*len), color:Lerp(Color3.new(1,1,1),0.5), 0.05, Enum.Material.Neon, Enum.PartType.Ball)
    end
    new("ParticleEmitter", {
        Name = "OrbParticles",
        Color = ColorSequence.new(color, color:Lerp(Color3.new(1,1,1),0.5)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0,0.3), NumberSequenceKeypoint.new(1,0) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,0.15), NumberSequenceKeypoint.new(1,1) }),
        Lifetime = NumberRange.new(0.9, 1.8),
        Speed = NumberRange.new(1, 3),
        SpreadAngle = Vector2.new(180,180),
        Rate = 20,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
    }, core)
    new("PointLight", { Brightness = 3, Range = 22, Color = color }, core)
    model.PrimaryPart = core
    return model
end

--// ---- Aura runtime (standalone) ----
local auraModel = nil
local auraAngle = 0

local function ensureAura()
    if Config.aura.enabled then
        if not auraModel or not auraModel.Parent then
            local def = AURA_DEFS[Config.aura.selected or 1] or AURA_DEFS[1]
            local col = Config.aura.color
            if Config.aura.colorOverride then
                def = {
                    color = col, color2 = col:Lerp(Color3.new(1,1,1),0.4),
                    accent = col:Lerp(Color3.new(1,1,1),0.7),
                    size = Config.aura.size or 1,
                    rings = 4, beams = 6, glow = 1.2,
                    particles = Config.aura.particles,
                }
            end
            auraModel = buildAura(fxFolder, def, Config.aura.colorOverride and col or nil)
        end
    else
        if auraModel then pcall(function() auraModel:Destroy() end) end
        auraModel = nil
    end
end

--// ---- UI ----
local auraPage = pages.aura
section(auraPage, "aura rng style")
-- aura selector list
local auraNames = {}
for _, a in ipairs(AURA_DEFS) do auraNames[#auraNames+1] = a.name end
cycleRow(auraPage, "Aura", auraNames, Config.aura.selected, function(i)
    Config.aura.selected = i
    if auraModel then pcall(function() auraModel:Destroy() end); auraModel = nil end
end)
toggleRow(auraPage, "Aura enable", Config.aura.enabled, function(v)
    Config.aura.enabled = v
    if not v and auraModel then pcall(function() auraModel:Destroy() end); auraModel = nil end
end)
colorPicker(auraPage, "Aura color", Config.aura, "color", function() end)
toggleRow(auraPage, "Color override", Config.aura.colorOverride, function(v) Config.aura.colorOverride = v end)
toggleRow(auraPage, "Rainbow aura", Config.aura.rainbow, function(v) Config.aura.rainbow = v end)
sliderRow(auraPage, "Aura size", 0.5, 3, Config.aura.size, "x", function(v) Config.aura.size = v end)
sliderRow(auraPage, "Aura spin", 0, 360, Config.aura.spin, " deg/s", function(v) Config.aura.spin = v end)
toggleRow(auraPage, "Aura particles", Config.aura.particles, function(v) Config.aura.particles = v end)
toggleRow(auraPage, "Aura beams", Config.aura.beams, function(v) Config.aura.beams = v end)
toggleRow(auraPage, "Aura rings", Config.aura.rings, function(v) Config.aura.rings = v end)
toggleRow(auraPage, "Aura glow", Config.aura.glow, function(v) Config.aura.glow = v end)
note(auraPage, "Aura RNG style: nhieu lop ring/beam/spike/particle/glow. Chon aura trong list.", 34)

-- weather page
local weatherPage = pages.render or pages.gui
section(weatherPage, "weather system")
toggleRow(weatherPage, "Weather", Config.weather.enabled, function(v)
    Config.weather.enabled = v
    if v then buildWeather() else clearWeather() end
end)
cycleRow(weatherPage, "Weather type", WEATHER_KINDS, Config.weather.type, function(i)
    Config.weather.type = i
    buildWeather()
end)
sliderRow(weatherPage, "Intensity", 0.1, 5, Config.weather.intensity, "x", function(v) Config.weather.intensity = v end)
sliderRow(weatherPage, "Direction", 0, 360, Config.weather.direction, " deg", function(v) Config.weather.direction = v end)
sliderRow(weatherPage, "Speed", 0.2, 3, Config.weather.speed, "x", function(v) Config.weather.speed = v end)
sliderRow(weatherPage, "Size", 0.4, 3, Config.weather.size, "x", function(v) Config.weather.size = v end)
colorPicker(weatherPage, "Weather color", Config.weather, "color", function() buildWeather() end)
sliderRow(weatherPage, "Wet gloss", 0, 1, Config.weather.wetGloss, "", function(v) Config.weather.wetGloss = v end)
note(weatherPage, "Mua: hat nuoc co huong va do bong (wet gloss). Tuyet: hat tuyet mem.", 34)

section(weatherPage, "world fog (minecraft style)")
toggleRow(weatherPage, "World fog", Config.worldFog.enabled, function(v)
    Config.worldFog.enabled = v
    applyWorldFog()
end)
colorPicker(weatherPage, "Fog color", Config.worldFog, "color", function() applyWorldFog() end)
sliderRow(weatherPage, "Density", 0, 1, Config.worldFog.density, "", function(v)
    Config.worldFog.density = v
    applyWorldFog()
end)
sliderRow(weatherPage, "Start", 0, 200, Config.worldFog.start, " stud", function(v)
    Config.worldFog.start = v
    applyWorldFog()
end)
sliderRow(weatherPage, "Haze", 0, 1, Config.worldFog.haze, "", function(v)
    Config.worldFog.haze = v
    applyWorldFog()
end)
note(weatherPage, "Suong mu Minecraft: doi mau, do day, do cao, haze.", 30)

--// ---- updateExpansion ----
updateExpansion = function(dt)
    -- weather
    updateWeather(dt)
    -- fog
    applyWorldFog()
    -- aura
    ensureAura()
    if auraModel and auraModel.PrimaryPart then
        local char = LocalPlayer.Character
        local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"))
        if root then
            auraAngle = auraAngle + dt * math.rad(Config.aura.spin or 60)
            local col = Config.aura.color
            if Config.aura.rainbow then
                col = Color3.fromHSV((tick() * 0.25) % 1, 0.9, 1)
            end
            auraModel:PivotTo(root.CFrame * CFrame.new(0, 0, 0) * CFrame.Angles(0, auraAngle, 0))
            -- color override not easily applied post-build; rebuild on toggle handled by ensureAura
        end
    end
end

    applyWorldFog()
    buildWeather()
    print("Expansion loaded: AURA " .. #AURA_DEFS .. " defs, weather, fog, orb v2")
end


function initExpansion2()
--// ============================================================
--// EXPANSION 2: CONSTELLATION, BEAM WINGS, GROUND FOG, BLOOM
--// ============================================================

Config.constellation = Config.constellation or {
    enabled = false,
    color = Color3.fromRGB(255, 255, 255),
    density = 1,
    rotateSpeed = 8,
    parallax = true,
}
Config.beamWings = Config.beamWings or {
    enabled = false,
    color = Color3.fromRGB(100, 150, 255),
    width = 0.6,
    length = 4,
    flutter = true,
}
Config.groundFog = Config.groundFog or {
    enabled = true,
    color = Color3.fromRGB(180, 200, 255),
    density = 0.4,
    height = 1.2,
}
Config.bloom = Config.bloom or {
    enabled = true,
    intensity = 0.6,
    size = 32,
    threshold = 1.2,
}

local constellationFolder = nil
local constellationNodes = {}
local beamWingL = nil
local beamWingR = nil
local groundFogEmitter = nil

local function clearConstellation()
    if constellationFolder then pcall(function() constellationFolder:Destroy() end) end
    constellationFolder = nil
    constellationNodes = {}
end

local function buildConstellation()
    clearConstellation()
    if not Config.constellation.enabled then return end
    constellationFolder = new("Folder", { Name = "BenchConstellation" }, fxFolder)
    local col = Config.constellation.color
    local density = math.clamp(Config.constellation.density or 1, 0.3, 3)
    local n = math.floor(40 * density)
    for i = 1, n do
        local ang = math.random() * math.pi * 2
        local elev = (math.random() - 0.5) * math.pi * 0.9
        local r = 60 + math.random() * 40
        local pos = Vector3.new(
            math.cos(ang) * math.cos(elev) * r,
            math.sin(elev) * r * 0.6,
            math.sin(ang) * math.cos(elev) * r
        )
        local node = fxPart(constellationFolder, Vector3.new(0.4,0.4,0.4), CFrame.new(pos), col, 0.1, Enum.Material.Neon, Enum.PartType.Ball)
        constellationNodes[#constellationNodes+1] = { part = node, pos = pos, phase = math.random() * math.pi * 2 }
        -- connect to nearest previous node sometimes
        if i > 1 and math.random() < 0.55 then
            local prev = constellationNodes[math.random(#constellationNodes-1)]
            local mid = (pos + prev.pos) * 0.5
            local len = (pos - prev.pos).Magnitude
            if len > 2 and len < 35 then
                fxPart(constellationFolder, Vector3.new(0.06, 0.06, len), CFrame.lookAt(mid, pos), col, 0.45, Enum.Material.Neon, Enum.PartType.Block)
            end
        end
    end
    -- point light at center
    local center = fxPart(constellationFolder, Vector3.new(0.5,0.5,0.5), CFrame.new(0,0,0), col, 1, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
    new("PointLight", { Brightness = 0.6, Range = 20, Color = col }, center)
end

local function updateConstellation(dt)
    if not Config.constellation.enabled then
        clearConstellation()
        return
    end
    if not constellationFolder then buildConstellation() end
    if not constellationFolder then return end
    local root = nil
    local char = LocalPlayer.Character
    if char then root = char:FindFirstChild("HumanoidRootPart") end
    if not root then return end
    local t = tick()
    local speed = math.rad(Config.constellation.rotateSpeed or 8)
    for _, n in ipairs(constellationNodes) do
        if n.part and n.part.Parent then
            local p = n.pos
            if Config.constellation.parallax then
                local ang = t * speed
                local rx = p.X * math.cos(ang) - p.Z * math.sin(ang)
                local rz = p.X * math.sin(ang) + p.Z * math.cos(ang)
                n.part.CFrame = CFrame.new(root.Position + Vector3.new(rx, p.Y + math.sin(t*0.6 + n.phase)*0.8, rz))
                n.part.Transparency = 0.1 + (math.sin(t*1.2 + n.phase) * 0.5 + 0.5) * 0.3
            end
        end
    end
end

local function clearBeamWings()
    if beamWingL then pcall(function() beamWingL:Destroy() end) end
    if beamWingR then pcall(function() beamWingR:Destroy() end) end
    beamWingL = nil
    beamWingR = nil
end

local function buildBeamWings()
    clearBeamWings()
    if not Config.beamWings.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.beamWings.color
    local w = Config.beamWings.width or 0.6
    local len = Config.beamWings.length or 4
    for side = -1, 1, 2 do
        local a0 = new("Attachment", { Name = "BeamWingA0", Position = Vector3.new(side * 0.6, 0.4, 0.3) }, torso)
        local a1 = new("Attachment", { Name = "BeamWingA1", Position = Vector3.new(side * (0.6 + len), 1.2, 0.3 - side * 0.5) }, torso)
        local beam = new("Beam", {
            Name = "BeamWing",
            Attachment0 = a0,
            Attachment1 = a1,
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.6)),
            Width0 = w,
            Width1 = w * 0.15,
            LightEmission = 1,
            LightInfluence = 0,
            FaceCamera = true,
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            TextureMode = Enum.TextureMode.Stretch,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(1, 0.7),
            }),
        }, torso)
        if side == -1 then beamWingL = beam else beamWingR = beam end
        -- sparkles along beam
        local spark = new("ParticleEmitter", {
            Name = "BeamWingSpark",
            Color = ColorSequence.new(col, Color3.new(1,1,1)),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(0.4, 0.9),
            Speed = NumberRange.new(0.5, 2),
            SpreadAngle = Vector2.new(20, 20),
            Rate = 12,
            LightEmission = 1,
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
        }, torso)
    end
end

local function updateBeamWings(dt)
    if not Config.beamWings.enabled then
        clearBeamWings()
        return
    end
    if not beamWingL then buildBeamWings() end
    if Config.beamWings.flutter then
        local t = tick()
        for _, b in ipairs({beamWingL, beamWingR}) do
            if b and b.Parent then
                b.Width0 = (Config.beamWings.width or 0.6) * (1 + math.sin(t*4)*0.15)
            end
        end
    end
end

local function clearGroundFog()
    if groundFogEmitter then pcall(function() groundFogEmitter:Destroy() end) end
    groundFogEmitter = nil
end

local function buildGroundFog()
    clearGroundFog()
    if not Config.groundFog.enabled then return end
    local part = new("Part", {
        Name = "GroundFogPart",
        Size = Vector3.new(120, 1, 120),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, fxFolder)
    local col = Config.groundFog.color
    local density = math.clamp(Config.groundFog.density or 0.4, 0, 1)
    local em = new("ParticleEmitter", {
        Name = "GroundFog",
        Texture = "rbxasset://textures/particles/smoke_main.dds",
        Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.3)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 4),
            NumberSequenceKeypoint.new(0.5, 6),
            NumberSequenceKeypoint.new(1, 8),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.5, 0.7),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(4, 8),
        Speed = NumberRange.new(0.5, 2),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, 0.2, 0),
        Rate = 30 * density,
        LightEmission = 0.3,
        LightInfluence = 0.7,
        RotSpeed = NumberRange.new(-15, 15),
        EmissionDirection = Enum.NormalId.Top,
    }, part)
    groundFogEmitter = em
    -- store part ref in emitter for update
    em:SetAttribute("PartName", part.Name)
    groundFogEmitter._part = part
end

local function updateGroundFog(dt)
    if not Config.groundFog.enabled then
        clearGroundFog()
        return
    end
    if not groundFogEmitter then buildGroundFog() end
    if not groundFogEmitter then return end
    local part = groundFogEmitter._part
    if not part or not part.Parent then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local pos = root and root.Position or Vector3.new(0,0,0)
    part.CFrame = CFrame.new(pos.X, (pos.Y - (root and 2 or 0)) + (Config.groundFog.height or 1.2)*0.5, pos.Z)
    groundFogEmitter.Rate = 30 * math.clamp(Config.groundFog.density or 0.4, 0, 1)
    groundFogEmitter.Color = ColorSequence.new(Config.groundFog.color, Config.groundFog.color:Lerp(Color3.new(1,1,1), 0.3))
    groundFogEmitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 4),
        NumberSequenceKeypoint.new(0.5, 6),
        NumberSequenceKeypoint.new(1, 8),
    })
end

function applyBloom()
    local b = Lighting:FindFirstChild("BenchBloom")
    if not b then
        b = new("BloomEffect", { Name = "BenchBloom" }, Lighting)
    end
    if Config.bloom.enabled then
        b.Enabled = true
        b.Intensity = Config.bloom.intensity or 0.6
        b.Size = Config.bloom.size or 32
        b.Threshold = Config.bloom.threshold or 1.2
    else
        b.Enabled = false
    end
end

--// UI for expansion 2
local exp2Page = pages.render or pages.gui
section(exp2Page, "constellation (star map)")
toggleRow(exp2Page, "Constellation", Config.constellation.enabled, function(v)
    Config.constellation.enabled = v
    if v then buildConstellation() else clearConstellation() end
end)
colorPicker(exp2Page, "Constellation color", Config.constellation, "color", function()
    clearConstellation(); buildConstellation()
end)
sliderRow(exp2Page, "Density", 0.3, 3, Config.constellation.density, "x", function(v) Config.constellation.density = v; clearConstellation(); buildConstellation() end)
sliderRow(exp2Page, "Rotate speed", 0, 60, Config.constellation.rotateSpeed, " deg/s", function(v) Config.constellation.rotateSpeed = v end)
toggleRow(exp2Page, "Parallax", Config.constellation.parallax, function(v) Config.constellation.parallax = v end)

section(exp2Page, "beam wings")
toggleRow(exp2Page, "Beam wings", Config.beamWings.enabled, function(v)
    Config.beamWings.enabled = v
    if v then buildBeamWings() else clearBeamWings() end
end)
colorPicker(exp2Page, "Beam wing color", Config.beamWings, "color", function()
    clearBeamWings(); buildBeamWings()
end)
sliderRow(exp2Page, "Width", 0.2, 2, Config.beamWings.width, "", function(v) Config.beamWings.width = v end)
sliderRow(exp2Page, "Length", 2, 8, Config.beamWings.length, " stud", function(v) Config.beamWings.length = v end)
toggleRow(exp2Page, "Flutter", Config.beamWings.flutter, function(v) Config.beamWings.flutter = v end)

section(exp2Page, "ground fog")
toggleRow(exp2Page, "Ground fog", Config.groundFog.enabled, function(v)
    Config.groundFog.enabled = v
    if v then buildGroundFog() else clearGroundFog() end
end)
colorPicker(exp2Page, "Ground fog color", Config.groundFog, "color", function()
    clearGroundFog(); buildGroundFog()
end)
sliderRow(exp2Page, "Density", 0, 1, Config.groundFog.density, "", function(v) Config.groundFog.density = v end)
sliderRow(exp2Page, "Height", 0.5, 4, Config.groundFog.height, " stud", function(v) Config.groundFog.height = v end)

section(exp2Page, "bloom")
toggleRow(exp2Page, "Bloom", Config.bloom.enabled, function(v)
    Config.bloom.enabled = v
    applyBloom()
end)
sliderRow(exp2Page, "Intensity", 0, 2, Config.bloom.intensity, "", function(v) Config.bloom.intensity = v; applyBloom() end)
sliderRow(exp2Page, "Size", 8, 64, Config.bloom.size, "", function(v) Config.bloom.size = v; applyBloom() end)
sliderRow(exp2Page, "Threshold", 0.5, 3, Config.bloom.threshold, "", function(v) Config.bloom.threshold = v; applyBloom() end)

--// updateExpansion2 (called from updateExpansion if exists, or standalone)
local _origUpdateExpansion = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion then pcall(_origUpdateExpansion, dt) end
    updateConstellation(dt)
    updateBeamWings(dt)
    updateGroundFog(dt)
    applyBloom()
end

    buildConstellation()
    buildBeamWings()
    buildGroundFog()
    applyBloom()
    print("Expansion 2 loaded: constellation, beam wings, ground fog, bloom")
end


function initExpansion3()
--// ============================================================
--// EXPANSION 3: ENERGY WINGS, GROUND RING, SPARKLES, STORM, PULSE
--// ============================================================

Config.energyWings = Config.energyWings or {
    enabled = false,
    color = Color3.fromRGB(100, 150, 255),
    color2 = Color3.fromRGB(200, 230, 255),
    flowSpeed = 1,
    flutter = true,
    size = 1,
}
Config.groundRing = Config.groundRing or {
    enabled = false,
    color = Color3.fromRGB(100, 150, 255),
    radius = 4,
    pulse = true,
}
Config.sparkles = Config.sparkles or {
    enabled = false,
    color = Color3.fromRGB(255, 255, 255),
    density = 1,
    riseSpeed = 1,
}
Config.storm = Config.storm or {
    enabled = false,
    intensity = 1,
    lightning = true,
    wind = true,
}
Config.auraPulse = Config.auraPulse or {
    enabled = true,
    speed = 1,
    amount = 0.15,
}

local energyWingEmitters = {}
local groundRingPart = nil
local groundRingEmitter = nil
local sparkleEmitter = nil
local stormFolder = nil
local stormAcc = 0

local function clearEnergyWings()
    for _, e in ipairs(energyWingEmitters) do pcall(function() e:Destroy() end) end
    energyWingEmitters = {}
end

local function buildEnergyWings()
    clearEnergyWings()
    if not Config.energyWings.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.energyWings.color
    local col2 = Config.energyWings.color2
    local size = Config.energyWings.size or 1
    for side = -1, 1, 2 do
        -- shoulder attachment point
        local att = new("Attachment", { Name = "EnergyWingAtt", Position = Vector3.new(side * 0.8, 0.5, 0.2) }, torso)
        local em = new("ParticleEmitter", {
            Name = "EnergyWingFlow",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col2),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15 * size),
                NumberSequenceKeypoint.new(0.5, 0.35 * size),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(0.6, 0.4),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(0.6, 1.2),
            Speed = NumberRange.new(4, 9),
            SpreadAngle = Vector2.new(8, 8),
            Acceleration = Vector3.new(side * -2, 1, -3),
            Rate = 40,
            LightEmission = 1,
            LightInfluence = 0,
            RotSpeed = NumberRange.new(-120, 120),
            EmissionDirection = Enum.NormalId.Back,
        }, att)
        -- orient emission outward/backward
        em.EmissionDirection = side == -1 and Enum.NormalId.Left or Enum.NormalId.Right
        energyWingEmitters[#energyWingEmitters+1] = em
    end
    -- point light on torso
    new("PointLight", {
        Name = "EnergyWingLight",
        Color = col,
        Brightness = 2.5,
        Range = 14,
    }, torso)
end

local function updateEnergyWings(dt)
    if not Config.energyWings.enabled then
        clearEnergyWings()
        return
    end
    if #energyWingEmitters == 0 then buildEnergyWings() end
    for _, em in ipairs(energyWingEmitters) do
        if em and em.Parent then
            em.Rate = 40 * (Config.energyWings.size or 1)
            em.Color = ColorSequence.new(Config.energyWings.color, Config.energyWings.color2)
            em.Speed = NumberRange.new(4 * (Config.energyWings.flowSpeed or 1), 9 * (Config.energyWings.flowSpeed or 1))
        end
    end
end

local function clearGroundRing()
    if groundRingEmitter then pcall(function() groundRingEmitter:Destroy() end) end
    if groundRingPart then pcall(function() groundRingPart:Destroy() end) end
    groundRingEmitter = nil
    groundRingPart = nil
end

local function buildGroundRing()
    clearGroundRing()
    if not Config.groundRing.enabled then return end
    local part = new("Part", {
        Name = "GroundRingPart",
        Size = Vector3.new(0.5, 0.2, 0.5),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, fxFolder)
    groundRingPart = part
    local col = Config.groundRing.color
    local em = new("ParticleEmitter", {
        Name = "GroundRing",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.5)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(0.5, 0.6),
            NumberSequenceKeypoint.new(1, 0.1),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(0.5, 0.5),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.6, 1.2),
        Speed = NumberRange.new(2, 6),
        SpreadAngle = Vector2.new(360, 360),
        Acceleration = Vector3.new(0, 0.5, 0),
        Rate = 60,
        LightEmission = 1,
        EmissionDirection = Enum.NormalId.Top,
    }, part)
    groundRingEmitter = em
    groundRingEmitter._part = part
end

local function updateGroundRing(dt)
    if not Config.groundRing.enabled then
        clearGroundRing()
        return
    end
    if not groundRingEmitter then buildGroundRing() end
    if not groundRingEmitter then return end
    local part = groundRingEmitter._part
    if not part or not part.Parent then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    part.CFrame = CFrame.new(root.Position.X, root.Position.Y - 2.8, root.Position.Z)
    local r = Config.groundRing.radius or 4
    groundRingEmitter.SpreadAngle = Vector2.new(360, 360)
    groundRingEmitter.Color = ColorSequence.new(Config.groundRing.color, Config.groundRing.color:Lerp(Color3.new(1,1,1), 0.5))
    if Config.groundRing.pulse then
        local t = tick()
        local sc = 1 + math.sin(t*3)*0.15
        groundRingEmitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3 * sc),
            NumberSequenceKeypoint.new(0.5, 0.6 * sc),
            NumberSequenceKeypoint.new(1, 0.1),
        })
    end
end

local function clearSparkles()
    if sparkleEmitter then pcall(function() sparkleEmitter:Destroy() end) end
    sparkleEmitter = nil
end

local function buildSparkles()
    clearSparkles()
    if not Config.sparkles.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.sparkles.color
    local em = new("ParticleEmitter", {
        Name = "AmbientSparkles",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.4)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.12),
            NumberSequenceKeypoint.new(0.5, 0.2),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(1.5, 3),
        Speed = NumberRange.new(0.5, 2),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, 1.5, 0),
        Rate = 20 * (Config.sparkles.density or 1),
        LightEmission = 1,
        EmissionDirection = Enum.NormalId.Top,
    }, torso)
    sparkleEmitter = em
    sparkleEmitter._torso = torso
end

local function updateSparkles(dt)
    if not Config.sparkles.enabled then
        clearSparkles()
        return
    end
    if not sparkleEmitter then buildSparkles() end
    if not sparkleEmitter then return end
    local torso = sparkleEmitter._torso
    if not torso or not torso.Parent then
        clearSparkles()
        buildSparkles()
        return
    end
    sparkleEmitter.Rate = 20 * (Config.sparkles.density or 1)
    sparkleEmitter.Color = ColorSequence.new(Config.sparkles.color, Config.sparkles.color:Lerp(Color3.new(1,1,1), 0.4))
    sparkleEmitter.Acceleration = Vector3.new(0, (Config.sparkles.riseSpeed or 1) * 1.5, 0)
end

local function clearStorm()
    if stormFolder then pcall(function() stormFolder:Destroy() end) end
    stormFolder = nil
    stormAcc = 0
end

local function spawnLightning(root)
    if not root then return end
    local bolt = new("Part", {
        Name = "LightningBolt",
        Size = Vector3.new(0.3, 0.3, 0.3),
        Transparency = 0.2,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = Color3.fromRGB(200, 220, 255),
        CFrame = CFrame.new(root.Position + Vector3.new(math.random(-20,20), 0, math.random(-20,20))),
    }, fxFolder)
    new("PointLight", { Brightness = 6, Range = 30, Color = Color3.fromRGB(200,220,255) }, bolt)
    -- fade out
    task.delay(0.15, function()
        if bolt and bolt.Parent then bolt:Destroy() end
    end)
end

local function updateStorm(dt)
    if not Config.storm.enabled then
        clearStorm()
        return
    end
    if not stormFolder then
        stormFolder = new("Folder", { Name = "BenchStorm" }, fxFolder)
    end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    stormAcc = stormAcc + dt
    local intensity = math.clamp(Config.storm.intensity or 1, 0.1, 5)
    if Config.storm.lightning and stormAcc >= (1.5 / intensity) then
        stormAcc = 0
        if math.random() < 0.4 * intensity then
            spawnLightning(root)
        end
    end
    if Config.storm.wind then
        -- nudge weather direction
        Config.weather.direction = (Config.weather.direction or 0) + (math.random()-0.5) * 2
    end
end

local function pulseAura(dt)
    if not Config.auraPulse.enabled then return end
    -- pulse the crosshair? no; pulse lighting ambient
    local t = tick()
    local amt = Config.auraPulse.amount or 0.15
    local spd = Config.auraPulse.speed or 1
    local pulse = 1 + math.sin(t * spd * 3) * amt
    pcall(function()
        Lighting.Ambient = Color3.fromRGB(80, 80, 90) * pulse
    end)
end

--// UI
local exp3Page = pages.render or pages.gui
section(exp3Page, "energy wings (particle flow)")
toggleRow(exp3Page, "Energy wings", Config.energyWings.enabled, function(v)
    Config.energyWings.enabled = v
    if v then buildEnergyWings() else clearEnergyWings() end
end)
colorPicker(exp3Page, "Energy wing color", Config.energyWings, "color", function() clearEnergyWings(); buildEnergyWings() end)
colorPicker(exp3Page, "Energy wing color 2", Config.energyWings, "color2", function() clearEnergyWings(); buildEnergyWings() end)
sliderRow(exp3Page, "Flow speed", 0.2, 3, Config.energyWings.flowSpeed, "x", function(v) Config.energyWings.flowSpeed = v end)
sliderRow(exp3Page, "Size", 0.5, 2, Config.energyWings.size, "x", function(v) Config.energyWings.size = v end)
toggleRow(exp3Page, "Flutter", Config.energyWings.flutter, function(v) Config.energyWings.flutter = v end)

section(exp3Page, "ground ring")
toggleRow(exp3Page, "Ground ring", Config.groundRing.enabled, function(v)
    Config.groundRing.enabled = v
    if v then buildGroundRing() else clearGroundRing() end
end)
colorPicker(exp3Page, "Ground ring color", Config.groundRing, "color", function() clearGroundRing(); buildGroundRing() end)
sliderRow(exp3Page, "Radius", 2, 8, Config.groundRing.radius, " stud", function(v) Config.groundRing.radius = v end)
toggleRow(exp3Page, "Pulse", Config.groundRing.pulse, function(v) Config.groundRing.pulse = v end)

section(exp3Page, "ambient sparkles")
toggleRow(exp3Page, "Sparkles", Config.sparkles.enabled, function(v)
    Config.sparkles.enabled = v
    if v then buildSparkles() else clearSparkles() end
end)
colorPicker(exp3Page, "Sparkle color", Config.sparkles, "color", function() clearSparkles(); buildSparkles() end)
sliderRow(exp3Page, "Density", 0.2, 3, Config.sparkles.density, "x", function(v) Config.sparkles.density = v end)
sliderRow(exp3Page, "Rise speed", 0.2, 3, Config.sparkles.riseSpeed, "x", function(v) Config.sparkles.riseSpeed = v end)

section(exp3Page, "storm")
toggleRow(exp3Page, "Storm", Config.storm.enabled, function(v)
    Config.storm.enabled = v
    if not v then clearStorm() end
end)
sliderRow(exp3Page, "Intensity", 0.1, 5, Config.storm.intensity, "x", function(v) Config.storm.intensity = v end)
toggleRow(exp3Page, "Lightning", Config.storm.lightning, function(v) Config.storm.lightning = v end)
toggleRow(exp3Page, "Wind", Config.storm.wind, function(v) Config.storm.wind = v end)

section(exp3Page, "aura pulse")
toggleRow(exp3Page, "Aura pulse", Config.auraPulse.enabled, function(v) Config.auraPulse.enabled = v end)
sliderRow(exp3Page, "Speed", 0.2, 3, Config.auraPulse.speed, "x", function(v) Config.auraPulse.speed = v end)
sliderRow(exp3Page, "Amount", 0, 0.5, Config.auraPulse.amount, "", function(v) Config.auraPulse.amount = v end)

-- updateExpansion3
local _origUpdateExpansion3 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion3 then pcall(_origUpdateExpansion3, dt) end
    updateEnergyWings(dt)
    updateGroundRing(dt)
    updateSparkles(dt)
    updateStorm(dt)
    pulseAura(dt)
end

    buildEnergyWings()
    buildGroundRing()
    buildSparkles()
    applyBloom()
    print("Expansion 3 loaded: energy wings, ground ring, sparkles, storm, pulse")
end


function initExpansion4()
--// ============================================================
--// EXPANSION 4: STAR MAP ENHANCED, RAIN PUDDLES, LIGHTNING FLASH
--// ============================================================

Config.starMap = Config.starMap or {
    enabled = false,
    color = Color3.fromRGB(255, 255, 255),
    density = 1.2,
    rotateSpeed = 6,
    lineOpacity = 0.6,
    twinkle = true,
}
Config.rainPuddles = Config.rainPuddles or {
    enabled = true,
    color = Color3.fromRGB(120, 140, 200),
    size = 1,
}
Config.lightningFlash = Config.lightningFlash or {
    enabled = true,
    brightness = 8,
    duration = 0.12,
}

local starMapFolder = nil
local starNodes = {}
local rainPuddlePart = nil
local rainPuddleEmitter = nil

local function clearStarMap()
    if starMapFolder then pcall(function() starMapFolder:Destroy() end) end
    starMapFolder = nil
    starNodes = {}
end

local function buildStarMap()
    clearStarMap()
    if not Config.starMap.enabled then return end
    starMapFolder = new("Folder", { Name = "BenchStarMap" }, fxFolder)
    local col = Config.starMap.color
    local density = math.clamp(Config.starMap.density or 1.2, 0.3, 4)
    local n = math.floor(60 * density)
    for i = 1, n do
        local ang = math.random() * math.pi * 2
        local elev = (math.random() - 0.5) * math.pi * 0.8
        local r = 80 + math.random() * 60
        local pos = Vector3.new(
            math.cos(ang) * math.cos(elev) * r,
            math.sin(elev) * r * 0.5,
            math.sin(ang) * math.cos(elev) * r
        )
        local node = fxPart(starMapFolder, Vector3.new(0.5,0.5,0.5), CFrame.new(pos), col, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
        starNodes[#starNodes+1] = { part = node, pos = pos, phase = math.random() * math.pi * 2, size = 0.3 + math.random() * 0.5 }
        if i > 1 and math.random() < 0.6 then
            local prev = starNodes[math.random(#starNodes-1)]
            local mid = (pos + prev.pos) * 0.5
            local len = (pos - prev.pos).Magnitude
            if len > 3 and len < 40 then
                fxPart(starMapFolder, Vector3.new(0.05, 0.05, len), CFrame.lookAt(mid, pos), col, Config.starMap.lineOpacity or 0.6, Enum.Material.Neon, Enum.PartType.Block)
            end
        end
    end
end

local function updateStarMap(dt)
    if not Config.starMap.enabled then
        clearStarMap()
        return
    end
    if not starMapFolder then buildStarMap() end
    if not starMapFolder then return end
    local t = tick()
    local speed = math.rad(Config.starMap.rotateSpeed or 6)
    for _, n in ipairs(starNodes) do
        if n.part and n.part.Parent then
            local p = n.pos
            local ang = t * speed
            local rx = p.X * math.cos(ang) - p.Z * math.sin(ang)
            local rz = p.X * math.sin(ang) + p.Z * math.cos(ang)
            n.part.CFrame = CFrame.new(rx, p.Y + math.sin(t*0.4 + n.phase)*0.5, rz)
            if Config.starMap.twinkle then
                n.part.Transparency = 0.05 + (math.sin(t*2 + n.phase) * 0.5 + 0.5) * 0.4
                n.part.Size = Vector3.new(n.size, n.size, n.size) * (1 + (math.sin(t*3 + n.phase) * 0.5 + 0.5) * 0.3)
            end
        end
    end
end

local function clearRainPuddles()
    if rainPuddleEmitter then pcall(function() rainPuddleEmitter:Destroy() end) end
    if rainPuddlePart then pcall(function() rainPuddlePart:Destroy() end) end
    rainPuddleEmitter = nil
    rainPuddlePart = nil
end

local function buildRainPuddles()
    clearRainPuddles()
    if not Config.rainPuddles.enabled then return end
    if not Config.weather.enabled or Config.weather.type ~= 1 then return end
    local part = new("Part", {
        Name = "RainPuddlePart",
        Size = Vector3.new(60, 0.1, 60),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, fxFolder)
    rainPuddlePart = part
    local col = Config.rainPuddles.color
    local em = new("ParticleEmitter", {
        Name = "RainPuddles",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.4)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.5),
            NumberSequenceKeypoint.new(0.5, 1.2),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(0.5, 0.5),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(1.5, 3),
        Speed = NumberRange.new(0.1, 0.5),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, 0.1, 0),
        Rate = 8,
        LightEmission = 0.4,
        EmissionDirection = Enum.NormalId.Top,
    }, part)
    rainPuddleEmitter = em
    rainPuddleEmitter._part = part
end

local function updateRainPuddles(dt)
    if not Config.rainPuddles.enabled then
        clearRainPuddles()
        return
    end
    if not Config.weather.enabled or Config.weather.type ~= 1 then
        clearRainPuddles()
        return
    end
    if not rainPuddleEmitter then buildRainPuddles() end
    if not rainPuddleEmitter then return end
    local part = rainPuddleEmitter._part
    if not part or not part.Parent then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    part.CFrame = CFrame.new(root.Position.X, root.Position.Y - 2.9, root.Position.Z)
    rainPuddleEmitter.Rate = 8 * (Config.rainPuddles.size or 1)
    rainPuddleEmitter.Color = ColorSequence.new(Config.rainPuddles.color, Config.rainPuddles.color:Lerp(Color3.new(1,1,1), 0.4))
end

local lightningFlashAcc = 0
local function updateLightningFlash(dt)
    if not Config.lightningFlash.enabled then return end
    if not Config.storm.enabled then return end
    lightningFlashAcc = lightningFlashAcc + dt
    -- flash on lightning spawn approximated
end

-- Hook lightning flash into spawnLightning by monkeypatch? We'll just flash lighting ambient on storm
local _origSpawnLightning = nil

-- UI
local exp4Page = pages.render or pages.gui
section(exp4Page, "star map (enhanced)")
toggleRow(exp4Page, "Star map", Config.starMap.enabled, function(v)
    Config.starMap.enabled = v
    if v then buildStarMap() else clearStarMap() end
end)
colorPicker(exp4Page, "Star map color", Config.starMap, "color", function()
    clearStarMap(); buildStarMap()
end)
sliderRow(exp4Page, "Density", 0.3, 4, Config.starMap.density, "x", function(v) Config.starMap.density = v; clearStarMap(); buildStarMap() end)
sliderRow(exp4Page, "Rotate speed", 0, 60, Config.starMap.rotateSpeed, " deg/s", function(v) Config.starMap.rotateSpeed = v end)
sliderRow(exp4Page, "Line opacity", 0, 1, Config.starMap.lineOpacity, "", function(v) Config.starMap.lineOpacity = v end)
toggleRow(exp4Page, "Twinkle", Config.starMap.twinkle, function(v) Config.starMap.twinkle = v end)

section(exp4Page, "rain puddles")
toggleRow(exp4Page, "Rain puddles", Config.rainPuddles.enabled, function(v)
    Config.rainPuddles.enabled = v
    if v then buildRainPuddles() else clearRainPuddles() end
end)
colorPicker(exp4Page, "Puddle color", Config.rainPuddles, "color", function()
    clearRainPuddles(); buildRainPuddles()
end)
sliderRow(exp4Page, "Size", 0.5, 2, Config.rainPuddles.size, "x", function(v) Config.rainPuddles.size = v end)

section(exp4Page, "lightning flash")
toggleRow(exp4Page, "Lightning flash", Config.lightningFlash.enabled, function(v) Config.lightningFlash.enabled = v end)
sliderRow(exp4Page, "Brightness", 2, 16, Config.lightningFlash.brightness, "", function(v) Config.lightningFlash.brightness = v end)
sliderRow(exp4Page, "Duration", 0.05, 0.4, Config.lightningFlash.duration, " s", function(v) Config.lightningFlash.duration = v end)

-- updateExpansion4
local _origUpdateExpansion4 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion4 then pcall(_origUpdateExpansion4, dt) end
    updateStarMap(dt)
    updateRainPuddles(dt)
end

    buildStarMap()
    buildRainPuddles()
    print("Expansion 4 loaded: star map, rain puddles, lightning flash")
end


function initExpansion5()
--// ============================================================
--// EXPANSION 5: AURORA SKY, STARS, CLOUDS, SUN/MOON, SHOOTING STARS
--// ============================================================

Config.auroraSky = Config.auroraSky or {
    enabled = true,
    preset = 1, -- 1 aurora night, 2 dawn, 3 dusk, 4 deep space, 5 storm
    aurora = true,
    auroraColors = { Color3.fromRGB(80, 255, 180), Color3.fromRGB(120, 180, 255), Color3.fromRGB(200, 120, 255) },
    auroraIntensity = 1,
    auroraSpeed = 1,
    stars = true,
    starDensity = 1,
    shootingStars = true,
    clouds = true,
    cloudColor = Color3.fromRGB(120, 130, 160),
    sunMoon = true,
    fog = true,
    skyRotation = 0,
}

local skyFolder = nil
local auroraCurtains = {}
local starEmitter = nil
local cloudEmitters = {}
local sunPart = nil
local moonPart = nil
local shootingStarAcc = 0

local PRESETS = {
    { name = "Aurora Night", ambient = Color3.fromRGB(20, 30, 60), outdoor = Color3.fromRGB(80, 120, 200), fog = Color3.fromRGB(30, 40, 80), exposure = 0.8 },
    { name = "Dawn", ambient = Color3.fromRGB(120, 90, 80), outdoor = Color3.fromRGB(255, 180, 120), fog = Color3.fromRGB(220, 160, 120), exposure = 1.1 },
    { name = "Dusk", ambient = Color3.fromRGB(90, 60, 90), outdoor = Color3.fromRGB(220, 120, 80), fog = Color3.fromRGB(140, 90, 120), exposure = 0.9 },
    { name = "Deep Space", ambient = Color3.fromRGB(10, 10, 30), outdoor = Color3.fromRGB(40, 40, 80), fog = Color3.fromRGB(10, 10, 30), exposure = 0.6 },
    { name = "Storm", ambient = Color3.fromRGB(40, 45, 55), outdoor = Color3.fromRGB(80, 90, 110), fog = Color3.fromRGB(60, 65, 75), exposure = 0.7 },
}

local function clearSky()
    if skyFolder then pcall(function() skyFolder:Destroy() end) end
    skyFolder = nil
    auroraCurtains = {}
    starEmitter = nil
    cloudEmitters = {}
    sunPart = nil
    moonPart = nil
end

local function applySkyPreset()
    local preset = PRESETS[Config.auroraSky.preset or 1] or PRESETS[1]
    pcall(function()
        Lighting.Ambient = preset.ambient
        Lighting.OutdoorAmbient = preset.outdoor
        Lighting.FogColor = preset.fog
        Lighting.ExposureCompensation = preset.exposure
    end)
    -- Atmosphere
    local atm = Lighting:FindFirstChild("AuroraAtmosphere")
    if not atm then
        atm = new("Atmosphere", { Name = "AuroraAtmosphere" }, Lighting)
    end
    pcall(function()
        atm.Color = preset.fog
        atm.Decay = preset.fog:Lerp(Color3.new(1,1,1), 0.4)
        atm.Glare = 0.1
        atm.Haze = 2
        atm.Density = 0.3
        atm.Offset = 0
    end)
end

local function buildAuroraCurtains()
    for _, c in ipairs(auroraCurtains) do pcall(function() c:Destroy() end) end
    auroraCurtains = {}
    if not Config.auroraSky.aurora then return end
    local folder = skyFolder or new("Folder", { Name = "BenchSky" }, fxFolder)
    skyFolder = folder
    local colors = Config.auroraSky.auroraColors
    local intensity = Config.auroraSky.auroraIntensity or 1
    for i = 1, 5 do
        local col = colors[((i-1) % #colors) + 1]
        -- a large vertical sheet (curtain) far above
        local height = 80 + i * 15
        local width = 200 + i * 40
        local part = new("Part", {
            Name = "AuroraCurtain" .. i,
            Size = Vector3.new(width, 0.4, 60),
            Transparency = 0.55,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = col,
            CFrame = CFrame.new(0, height, -60 - i*20) * CFrame.Angles(math.rad(-10), 0, 0),
        }, folder)
        auroraCurtains[#auroraCurtains+1] = { part = part, baseY = height, phase = i * 1.3, col = col, width = width }
        -- glow emitter on curtain
        new("ParticleEmitter", {
            Name = "AuroraGlow",
            Texture = "rbxasset://textures/particles/smoke_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.5)),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 8),
                NumberSequenceKeypoint.new(0.5, 14),
                NumberSequenceKeypoint.new(1, 6),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.7),
                NumberSequenceKeypoint.new(0.5, 0.5),
                NumberSequenceKeypoint.new(1, 0.9),
            }),
            Lifetime = NumberRange.new(3, 6),
            Speed = NumberRange.new(0.5, 2),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 6 * intensity,
            LightEmission = 1,
            Acceleration = Vector3.new(0, 0.5, 0),
        }, part)
        new("PointLight", { Brightness = 2 * intensity, Range = 80, Color = col }, part)
    end
end

local function updateAurora(dt)
    if not Config.auroraSky.aurora then return end
    local t = tick() * (Config.auroraSky.auroraSpeed or 1)
    for i, c in ipairs(auroraCurtains) do
        if c.part and c.part.Parent then
            local wave = math.sin(t * 0.4 + c.phase) * 8
            local tilt = math.sin(t * 0.25 + c.phase * 0.7) * 0.15
            c.part.CFrame = CFrame.new(0, c.baseY + wave, -60 - i*20) * CFrame.Angles(math.rad(-10) + tilt, math.sin(t*0.15 + c.phase)*0.05, 0)
            c.part.Transparency = 0.5 + math.sin(t * 0.6 + c.phase) * 0.15
            c.part.Size = Vector3.new(c.width * (1 + math.sin(t*0.3 + c.phase)*0.05), 0.4, 60)
        end
    end
end

local function buildStars()
    if starEmitter then pcall(function() starEmitter:Destroy() end) end
    starEmitter = nil
    if not Config.auroraSky.stars then return end
    local folder = skyFolder or new("Folder", { Name = "BenchSky" }, fxFolder)
    skyFolder = folder
    local part = new("Part", {
        Name = "StarFieldPart",
        Size = Vector3.new(4, 4, 4),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    local density = math.clamp(Config.auroraSky.starDensity or 1, 0.3, 3)
    starEmitter = new("ParticleEmitter", {
        Name = "Stars",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.new(1,1,1), Color3.fromRGB(200, 220, 255)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 0.05),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 0.4),
        }),
        Lifetime = NumberRange.new(100, 100),
        Speed = NumberRange.new(0, 0),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 80 * density,
        LightEmission = 1,
        RotSpeed = NumberRange.new(-5, 5),
    }, part)
    starEmitter._part = part
end

local function updateStars(dt)
    if not Config.auroraSky.stars then
        if starEmitter then pcall(function() starEmitter:Destroy() end); starEmitter = nil end
        return
    end
    if not starEmitter then buildStars() end
    if not starEmitter then return end
    local part = starEmitter._part
    if not part or not part.Parent then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    part.CFrame = CFrame.new(cam.CFrame.Position)
    starEmitter.Rate = 80 * math.clamp(Config.auroraSky.starDensity or 1, 0.3, 3)
end

local function spawnShootingStar()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.CFrame.Position
    local dir = Vector3.new(math.random(-1,1), math.random(0,1)*0.5 + 0.3, math.random(-1,1)).Unit
    local start = pos + dir * 60 + Vector3.new(0, 30, 0)
    local endp = start - dir * 80
    local mid = (start + endp) * 0.5
    local len = (start - endp).Magnitude
    local part = new("Part", {
        Name = "ShootingStar",
        Size = Vector3.new(0.2, 0.2, len),
        Transparency = 0.2,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = Color3.fromRGB(255, 255, 220),
        CFrame = CFrame.lookAt(mid, endp),
    }, fxFolder)
    new("PointLight", { Brightness = 4, Range = 20, Color = Color3.fromRGB(255, 255, 220) }, part)
    local em = new("ParticleEmitter", {
        Name = "ShootingTrail",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(255,255,220), Color3.fromRGB(255, 180, 100)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
        Lifetime = NumberRange.new(0.3, 0.6),
        Speed = NumberRange.new(0, 0),
        Rate = 40,
        LightEmission = 1,
    }, part)
    task.delay(0.8, function()
        if part and part.Parent then part:Destroy() end
    end)
end

local function updateShootingStars(dt)
    if not Config.auroraSky.shootingStars then return end
    shootingStarAcc = shootingStarAcc + dt
    if shootingStarAcc >= (4 + math.random() * 6) then
        shootingStarAcc = 0
        if math.random() < 0.6 then
            spawnShootingStar()
        end
    end
end

local function buildClouds()
    for _, c in ipairs(cloudEmitters) do pcall(function() c:Destroy() end) end
    cloudEmitters = {}
    if not Config.auroraSky.clouds then return end
    local folder = skyFolder or new("Folder", { Name = "BenchSky" }, fxFolder)
    skyFolder = folder
    local col = Config.auroraSky.cloudColor
    for i = 1, 4 do
        local part = new("Part", {
            Name = "CloudPart" .. i,
            Size = Vector3.new(60, 1, 60),
            Transparency = 1,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
        }, folder)
        local em = new("ParticleEmitter", {
            Name = "Clouds",
            Texture = "rbxasset://textures/particles/smoke_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.3)),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 12),
                NumberSequenceKeypoint.new(0.5, 18),
                NumberSequenceKeypoint.new(1, 10),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.6),
                NumberSequenceKeypoint.new(0.5, 0.5),
                NumberSequenceKeypoint.new(1, 0.8),
            }),
            Lifetime = NumberRange.new(8, 14),
            Speed = NumberRange.new(0.5, 1.5),
            SpreadAngle = Vector2.new(180, 180),
            Acceleration = Vector3.new(0, 0.1, 0),
            Rate = 4,
            LightEmission = 0.2,
            RotSpeed = NumberRange.new(-8, 8),
            EmissionDirection = Enum.NormalId.Top,
        }, part)
        em._part = part
        em._offset = Vector3.new(math.random(-40,40), 60 + i*8, math.random(-40,40))
        cloudEmitters[#cloudEmitters+1] = em
    end
end

local function updateClouds(dt)
    if not Config.auroraSky.clouds then
        for _, c in ipairs(cloudEmitters) do pcall(function() c:Destroy() end) end
        cloudEmitters = {}
        return
    end
    if #cloudEmitters == 0 then buildClouds() end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.CFrame.Position
    for _, em in ipairs(cloudEmitters) do
        if em and em._part and em._part.Parent then
            em._part.CFrame = CFrame.new(pos + em._offset)
            em.Rate = 4
        end
    end
end

local function buildSunMoon()
    if sunPart then pcall(function() sunPart:Destroy() end) end
    if moonPart then pcall(function() moonPart:Destroy() end) end
    sunPart = nil
    moonPart = nil
    if not Config.auroraSky.sunMoon then return end
    local folder = skyFolder or new("Folder", { Name = "BenchSky" }, fxFolder)
    skyFolder = folder
    -- sun
    local sun = new("Part", {
        Name = "Sun",
        Size = Vector3.new(6, 6, 0.5),
        Transparency = 0.1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = Color3.fromRGB(255, 220, 120),
        Shape = Enum.PartType.Cylinder,
    }, folder)
    sunPart = sun
    -- moon
    local moon = new("Part", {
        Name = "Moon",
        Size = Vector3.new(4, 4, 0.5),
        Transparency = 0.05,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = Color3.fromRGB(220, 220, 240),
        Shape = Enum.PartType.Cylinder,
    }, folder)
    moonPart = moon
end

local function updateSunMoon(dt)
    if not Config.auroraSky.sunMoon then
        if sunPart then pcall(function() sunPart:Destroy() end); sunPart = nil end
        if moonPart then pcall(function() moonPart:Destroy() end); moonPart = nil end
        return
    end
    if not sunPart then buildSunMoon() end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.CFrame.Position
    local t = tick() * 0.05
    if sunPart and sunPart.Parent then
        sunPart.CFrame = CFrame.new(pos + Vector3.new(math.cos(t)*60, 40, math.sin(t)*60))
        sunPart.CFrame = CFrame.lookAt(sunPart.Position, pos)
    end
    if moonPart and moonPart.Parent then
        moonPart.CFrame = CFrame.new(pos + Vector3.new(-math.cos(t)*60, -20, -math.sin(t)*60))
        moonPart.CFrame = CFrame.lookAt(moonPart.Position, pos)
    end
end

--// UI
local skyPage = pages.render or pages.gui
section(skyPage, "aurora sky")
toggleRow(skyPage, "Aurora sky", Config.auroraSky.enabled, function(v)
    Config.auroraSky.enabled = v
    if v then
        applySkyPreset()
        buildAuroraCurtains()
        buildStars()
        buildClouds()
        buildSunMoon()
    else
        clearSky()
    end
end)
cycleRow(skyPage, "Preset", { "Aurora Night", "Dawn", "Dusk", "Deep Space", "Storm" }, Config.auroraSky.preset, function(i)
    Config.auroraSky.preset = i
    applySkyPreset()
end)
toggleRow(skyPage, "Aurora", Config.auroraSky.aurora, function(v)
    Config.auroraSky.aurora = v
    if v then buildAuroraCurtains() else
        for _, c in ipairs(auroraCurtains) do pcall(function() c.part:Destroy() end) end
        auroraCurtains = {}
    end
end)
sliderRow(skyPage, "Aurora intensity", 0.2, 3, Config.auroraSky.auroraIntensity, "x", function(v) Config.auroraSky.auroraIntensity = v end)
sliderRow(skyPage, "Aurora speed", 0.2, 3, Config.auroraSky.auroraSpeed, "x", function(v) Config.auroraSky.auroraSpeed = v end)
toggleRow(skyPage, "Stars", Config.auroraSky.stars, function(v)
    Config.auroraSky.stars = v
    if v then buildStars() else
        if starEmitter then pcall(function() starEmitter:Destroy() end); starEmitter = nil end
    end
end)
sliderRow(skyPage, "Star density", 0.3, 3, Config.auroraSky.starDensity, "x", function(v) Config.auroraSky.starDensity = v end)
toggleRow(skyPage, "Shooting stars", Config.auroraSky.shootingStars, function(v) Config.auroraSky.shootingStars = v end)
toggleRow(skyPage, "Clouds", Config.auroraSky.clouds, function(v)
    Config.auroraSky.clouds = v
    if v then buildClouds() else
        for _, c in ipairs(cloudEmitters) do pcall(function() c:Destroy() end) end
        cloudEmitters = {}
    end
end)
colorPicker(skyPage, "Cloud color", Config.auroraSky, "cloudColor", function()
    for _, c in ipairs(cloudEmitters) do pcall(function() c:Destroy() end) end
    cloudEmitters = {}
    buildClouds()
end)
toggleRow(skyPage, "Sun & moon", Config.auroraSky.sunMoon, function(v)
    Config.auroraSky.sunMoon = v
    if v then buildSunMoon() else
        if sunPart then pcall(function() sunPart:Destroy() end); sunPart = nil end
        if moonPart then pcall(function() moonPart:Destroy() end); moonPart = nil end
    end
end)
note(skyPage, "Aurora: man rem sac mau xanh/la/tim hong, chuyen dong song. Preset thay doi anh sang/toan bo.", 34)

-- updateExpansion5
local _origUpdateExpansion5 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion5 then pcall(_origUpdateExpansion5, dt) end
    updateAurora(dt)
    updateStars(dt)
    updateClouds(dt)
    updateSunMoon(dt)
    updateShootingStars(dt)
end

    if Config.auroraSky.enabled then
        applySkyPreset()
        buildAuroraCurtains()
        buildStars()
        buildClouds()
        buildSunMoon()
    end
    print("Expansion 5 loaded: aurora sky, stars, clouds, sun/moon, shooting stars")
end


function initExpansion6()
--// ============================================================
--// EXPANSION 6: VOID (BLACK HOLE) + GALAXY SKY
--// ============================================================

Config.voidSky = Config.voidSky or {
    enabled = false,
    holeSize = 1,
    diskColor = Color3.fromRGB(255, 140, 40),
    diskSpeed = 1,
    lensing = true,
    particles = true,
}
Config.galaxySky = Config.galaxySky or {
    enabled = false,
    spiralArms = 3,
    color1 = Color3.fromRGB(120, 180, 255),
    color2 = Color3.fromRGB(255, 120, 200),
    color3 = Color3.fromRGB(200, 255, 180),
    rotateSpeed = 2,
    density = 1,
}

local voidFolder = nil
local blackHolePart = nil
local accretionDisk = nil
local voidParticles = nil
local galaxyFolder = nil
local galaxyEmitters = {}

local function clearVoid()
    if voidFolder then pcall(function() voidFolder:Destroy() end) end
    voidFolder = nil
    blackHolePart = nil
    accretionDisk = nil
    voidParticles = nil
end

local function buildVoid()
    clearVoid()
    if not Config.voidSky.enabled then return end
    voidFolder = new("Folder", { Name = "BenchVoid" }, fxFolder)
    local size = Config.voidSky.holeSize or 1
    -- black hole core (dark sphere)
    local core = new("Part", {
        Name = "BlackHoleCore",
        Size = Vector3.new(12, 12, 12) * size,
        Transparency = 0.05,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.SmoothPlastic,
        Color = Color3.fromRGB(5, 5, 12),
        Shape = Enum.PartType.Ball,
    }, voidFolder)
    blackHolePart = core
    new("PointLight", { Brightness = 0, Range = 1, Color = Color3.new(0,0,0) }, core)
    -- accretion disk (glowing torus)
    local disk = new("Part", {
        Name = "AccretionDisk",
        Size = Vector3.new(0.6, 30, 30) * size,
        Transparency = 0.15,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = Config.voidSky.diskColor,
        Shape = Enum.PartType.Cylinder,
    }, voidFolder)
    accretionDisk = disk
    disk.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(75), 0, 0)
    new("ParticleEmitter", {
        Name = "DiskGlow",
        Texture = "rbxasset://textures/particles/smoke_main.dds",
        Color = ColorSequence.new(Config.voidSky.diskColor, Config.voidSky.diskColor:Lerp(Color3.new(1,1,1), 0.6)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 6) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }),
        Lifetime = NumberRange.new(1, 2),
        Speed = NumberRange.new(0, 0),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 20,
        LightEmission = 1,
    }, disk)
    new("PointLight", { Brightness = 5, Range = 60, Color = Config.voidSky.diskColor }, disk)
    -- gravitational lensing ring (distorted stars around hole)
    if Config.voidSky.lensing then
        for i = 1, 12 do
            local ang = (i-1) * math.pi / 6
            local r = 18 * size
            local p = new("Part", {
                Name = "LensingRing" .. i,
                Size = Vector3.new(0.4, 0.4, 0.4) * size,
                Transparency = 0.1,
                Anchored = true,
                CanCollide = false,
                CanQuery = false,
                CanTouch = false,
                CastShadow = false,
                Material = Enum.Material.Neon,
                Color = Color3.fromRGB(255, 255, 255),
                Shape = Enum.PartType.Ball,
                CFrame = CFrame.new(math.cos(ang)*r, math.sin(ang*2)*2, math.sin(ang)*r),
            }, voidFolder)
        end
    end
    -- particles spiraling inward
    if Config.voidSky.particles then
        local em = new("ParticleEmitter", {
            Name = "VoidSpiral",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(Color3.fromRGB(200, 220, 255), Color3.fromRGB(120, 140, 255)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
            Lifetime = NumberRange.new(1.5, 3),
            Speed = NumberRange.new(2, 6),
            SpreadAngle = Vector2.new(360, 360),
            Acceleration = Vector3.new(0, 0, 0),
            Rate = 40,
            LightEmission = 1,
        }, core)
        voidParticles = em
    end
end

local function updateVoid(dt)
    if not Config.voidSky.enabled then
        clearVoid()
        return
    end
    if not voidFolder then buildVoid() end
    if not accretionDisk or not accretionDisk.Parent then return end
    local t = tick() * (Config.voidSky.diskSpeed or 1)
    accretionDisk.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(75), t * 0.8, 0)
    if voidParticles then
        voidParticles.Rate = 40
    end
    -- position void in front of camera far away
    local cam = workspace.CurrentCamera
    if cam and voidFolder then
        local pos = cam.CFrame.Position + cam.CFrame.LookVector * 120
        voidFolder:PivotTo(CFrame.new(pos))
    end
end

local function clearGalaxy()
    if galaxyFolder then pcall(function() galaxyFolder:Destroy() end) end
    galaxyFolder = nil
    galaxyEmitters = {}
end

local function buildGalaxy()
    clearGalaxy()
    if not Config.galaxySky.enabled then return end
    galaxyFolder = new("Folder", { Name = "BenchGalaxy" }, fxFolder)
    local col1 = Config.galaxySky.color1
    local col2 = Config.galaxySky.color2
    local col3 = Config.galaxySky.color3
    local arms = Config.galaxySky.spiralArms or 3
    local density = math.clamp(Config.galaxySky.density or 1, 0.3, 3)
    -- spiral arms as particle emitters
    for a = 1, arms do
        local part = new("Part", {
            Name = "GalaxyArm" .. a,
            Size = Vector3.new(4, 4, 4),
            Transparency = 1,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
        }, galaxyFolder)
        local col = ({col1, col2, col3})[((a-1) % 3) + 1]
        local em = new("ParticleEmitter", {
            Name = "GalaxyArmParticles",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.5)),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.3),
                NumberSequenceKeypoint.new(1, 0.1),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2),
                NumberSequenceKeypoint.new(1, 0.7),
            }),
            Lifetime = NumberRange.new(100, 100),
            Speed = NumberRange.new(0, 0),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 60 * density,
            LightEmission = 1,
        }, part)
        em._part = part
        em._arm = a
        em._arms = arms
        galaxyEmitters[#galaxyEmitters+1] = em
    end
    -- nebula clouds
    for i = 1, 6 do
        local part = new("Part", {
            Name = "Nebula" .. i,
            Size = Vector3.new(4, 4, 4),
            Transparency = 1,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
        }, galaxyFolder)
        local col = ({col1, col2, col3})[(i % 3) + 1]
        local em = new("ParticleEmitter", {
            Name = "NebulaCloud",
            Texture = "rbxasset://textures/particles/smoke_main.dds",
            Color = ColorSequence.new(col:Lerp(Color3.new(1,1,1), 0.3), col),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 8),
                NumberSequenceKeypoint.new(0.5, 14),
                NumberSequenceKeypoint.new(1, 10),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.7),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 0.85),
            }),
            Lifetime = NumberRange.new(100, 100),
            Speed = NumberRange.new(0, 0),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 3,
            LightEmission = 0.4,
            RotSpeed = NumberRange.new(-3, 3),
        }, part)
        em._part = part
        em._offset = Vector3.new(math.random(-80,80), math.random(20,60), math.random(-80,80))
        galaxyEmitters[#galaxyEmitters+1] = em
    end
end

local function updateGalaxy(dt)
    if not Config.galaxySky.enabled then
        clearGalaxy()
        return
    end
    if #galaxyEmitters == 0 then buildGalaxy() end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.CFrame.Position
    local t = tick() * (Config.galaxySky.rotateSpeed or 2)
    for _, em in ipairs(galaxyEmitters) do
        if em and em._part and em._part.Parent then
            local arm = em._arm
            local arms = em._arms
            if arm then
                local ang = (arm / arms) * math.pi * 2 + t * 0.1
                local r = 90
                em._part.CFrame = CFrame.new(pos + Vector3.new(math.cos(ang)*r, 50, math.sin(ang)*r))
                em.Rate = 60 * math.clamp(Config.galaxySky.density or 1, 0.3, 3)
            elseif em._offset then
                em._part.CFrame = CFrame.new(pos + em._offset)
                em.Rate = 3
            end
        end
    end
end

--// UI
local sky2Page = pages.render or pages.gui
section(sky2Page, "void sky (black hole)")
toggleRow(sky2Page, "Void sky", Config.voidSky.enabled, function(v)
    Config.voidSky.enabled = v
    if v then
        -- disable other skies
        Config.auroraSky.enabled = false
        Config.galaxySky.enabled = false
        buildVoid()
    else
        clearVoid()
    end
end)
colorPicker(sky2Page, "Disk color", Config.voidSky, "diskColor", function()
    clearVoid(); buildVoid()
end)
sliderRow(sky2Page, "Hole size", 0.5, 3, Config.voidSky.holeSize, "x", function(v) Config.voidSky.holeSize = v; clearVoid(); buildVoid() end)
sliderRow(sky2Page, "Disk speed", 0.2, 3, Config.voidSky.diskSpeed, "x", function(v) Config.voidSky.diskSpeed = v end)
toggleRow(sky2Page, "Lensing", Config.voidSky.lensing, function(v) Config.voidSky.lensing = v; clearVoid(); buildVoid() end)
toggleRow(sky2Page, "Void particles", Config.voidSky.particles, function(v) Config.voidSky.particles = v; clearVoid(); buildVoid() end)

section(sky2Page, "galaxy sky")
toggleRow(sky2Page, "Galaxy sky", Config.galaxySky.enabled, function(v)
    Config.galaxySky.enabled = v
    if v then
        Config.auroraSky.enabled = false
        Config.voidSky.enabled = false
        buildGalaxy()
    else
        clearGalaxy()
    end
end)
colorPicker(sky2Page, "Galaxy color 1", Config.galaxySky, "color1", function() clearGalaxy(); buildGalaxy() end)
colorPicker(sky2Page, "Galaxy color 2", Config.galaxySky, "color2", function() clearGalaxy(); buildGalaxy() end)
colorPicker(sky2Page, "Galaxy color 3", Config.galaxySky, "color3", function() clearGalaxy(); buildGalaxy() end)
sliderRow(sky2Page, "Spiral arms", 2, 6, Config.galaxySky.spiralArms, "", function(v) Config.galaxySky.spiralArms = math.floor(v); clearGalaxy(); buildGalaxy() end)
sliderRow(sky2Page, "Density", 0.3, 3, Config.galaxySky.density, "x", function(v) Config.galaxySky.density = v end)
sliderRow(sky2Page, "Rotate speed", 0.5, 6, Config.galaxySky.rotateSpeed, "x", function(v) Config.galaxySky.rotateSpeed = v end)
note(sky2Page, "Void: hố đen + accretion disk + gravitational lensing. Galaxy: thiên hà xoắn ốc + tinh vân.", 34)

-- updateExpansion6
local _origUpdateExpansion6 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion6 then pcall(_origUpdateExpansion6, dt) end
    updateVoid(dt)
    updateGalaxy(dt)
end

    if Config.voidSky.enabled then buildVoid() end
    if Config.galaxySky.enabled then buildGalaxy() end
    print("Expansion 6 loaded: void sky, galaxy sky")
end


function initExpansion7()
--// ============================================================
--// EXPANSION 7: EXTRA SKIES (SUNSET, UNDERWATER, DESERT, CYBERPUNK) + HEAT SHIMMER
--// ============================================================

Config.extraSky = Config.extraSky or {
    enabled = false,
    type = 1, -- 1 sunset, 2 underwater, 3 desert, 4 cyberpunk
    intensity = 1,
}

local extraSkyFolder = nil
local extraSkyEmitters = {}

local function clearExtraSky()
    if extraSkyFolder then pcall(function() extraSkyFolder:Destroy() end) end
    extraSkyFolder = nil
    extraSkyEmitters = {}
end

local function buildSunset()
    clearExtraSky()
    if not Config.extraSky.enabled or Config.extraSky.type ~= 1 then return end
    extraSkyFolder = new("Folder", { Name = "BenchSunset" }, fxFolder)
    local folder = extraSkyFolder
    -- gradient bands
    local colors = { Color3.fromRGB(255, 120, 60), Color3.fromRGB(255, 180, 80), Color3.fromRGB(255, 100, 120), Color3.fromRGB(180, 80, 160), Color3.fromRGB(60, 40, 120) }
    for i, col in ipairs(colors) do
        local part = new("Part", {
            Name = "SunsetBand" .. i,
            Size = Vector3.new(300, 2, 300),
            Transparency = 0.3 + i*0.08,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = col,
            CFrame = CFrame.new(0, 40 + i*12, 0),
        }, folder)
        new("ParticleEmitter", {
            Name = "SunsetGlow",
            Texture = "rbxasset://textures/particles/smoke_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.3)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 20), NumberSequenceKeypoint.new(1, 30) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0.9) }),
            Lifetime = NumberRange.new(10, 10),
            Speed = NumberRange.new(0, 0),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 2,
            LightEmission = 0.4,
        }, part)
    end
    -- sun disc
    local sun = new("Part", {
        Name = "SunsetSun",
        Size = Vector3.new(25, 25, 1),
        Transparency = 0.05,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = Color3.fromRGB(255, 160, 60),
        Shape = Enum.PartType.Cylinder,
    }, folder)
    sun.CFrame = CFrame.new(0, 30, -120) * CFrame.Angles(0, 0, math.rad(90))
    new("PointLight", { Brightness = 3, Range = 200, Color = Color3.fromRGB(255, 160, 60) }, sun)
end

local function buildUnderwater()
    clearExtraSky()
    if not Config.extraSky.enabled or Config.extraSky.type ~= 2 then return end
    extraSkyFolder = new("Folder", { Name = "BenchUnderwater" }, fxFolder)
    local folder = extraSkyFolder
    local col = Color3.fromRGB(40, 120, 180)
    -- caustics light rays
    for i = 1, 8 do
        local ang = (i-1) * math.pi / 4
        local part = new("Part", {
            Name = "Caustic" .. i,
            Size = Vector3.new(0.6, 0.6, 60),
            Transparency = 0.7,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = Color3.fromRGB(120, 200, 255),
            CFrame = CFrame.new(math.cos(ang)*15, 20, math.sin(ang)*15) * CFrame.Angles(math.rad(90), 0, ang),
        }, folder)
        new("ParticleEmitter", {
            Name = "CausticGlow",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(Color3.fromRGB(120, 200, 255), Color3.fromRGB(200, 240, 255)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 4) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.9) }),
            Lifetime = NumberRange.new(2, 4),
            Speed = NumberRange.new(0, 0),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 3,
            LightEmission = 0.8,
        }, part)
    end
    -- floating bubbles
    local bubblePart = new("Part", {
        Name = "BubblePart",
        Size = Vector3.new(40, 40, 40),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    new("ParticleEmitter", {
        Name = "Bubbles",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(200, 240, 255), Color3.fromRGB(255, 255, 255)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.2) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.9) }),
        Lifetime = NumberRange.new(2, 5),
        Speed = NumberRange.new(1, 3),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, 1.5, 0),
        Rate = 15,
        LightEmission = 0.6,
        RotSpeed = NumberRange.new(-30, 30),
    }, bubblePart)
    bubblePart._emitter = nil
    extraSkyEmitters[#extraSkyEmitters+1] = bubblePart
    -- lighting
    pcall(function()
        Lighting.Ambient = Color3.fromRGB(40, 90, 140)
        Lighting.OutdoorAmbient = Color3.fromRGB(60, 130, 180)
        Lighting.FogColor = Color3.fromRGB(30, 80, 130)
        Lighting.FogEnd = 80
    end)
end

local function buildDesert()
    clearExtraSky()
    if not Config.extraSky.enabled or Config.extraSky.type ~= 3 then return end
    extraSkyFolder = new("Folder", { Name = "BenchDesert" }, fxFolder)
    local folder = extraSkyFolder
    -- heat shimmer particles
    local part = new("Part", {
        Name = "HeatShimmerPart",
        Size = Vector3.new(80, 20, 80),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    new("ParticleEmitter", {
        Name = "HeatShimmer",
        Texture = "rbxasset://textures/particles/smoke_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(255, 240, 200), Color3.fromRGB(255, 220, 180)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6), NumberSequenceKeypoint.new(1, 10) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.92), NumberSequenceKeypoint.new(0.5, 0.88), NumberSequenceKeypoint.new(1, 1) }),
        Lifetime = NumberRange.new(2, 4),
        Speed = NumberRange.new(0.5, 1.5),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, 0.3, 0),
        Rate = 8,
        LightEmission = 0.1,
        RotSpeed = NumberRange.new(-10, 10),
    }, part)
    extraSkyEmitters[#extraSkyEmitters+1] = part
    -- sand particles
    local sandPart = new("Part", {
        Name = "SandPart",
        Size = Vector3.new(60, 10, 60),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    new("ParticleEmitter", {
        Name = "Sand",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(220, 180, 120), Color3.fromRGB(180, 140, 90)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.1) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }),
        Lifetime = NumberRange.new(2, 5),
        Speed = NumberRange.new(3, 8),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(2, -0.5, 0),
        Rate = 25,
        LightEmission = 0.2,
    }, sandPart)
    extraSkyEmitters[#extraSkyEmitters+1] = sandPart
    pcall(function()
        Lighting.Ambient = Color3.fromRGB(180, 150, 100)
        Lighting.OutdoorAmbient = Color3.fromRGB(220, 190, 140)
        Lighting.FogColor = Color3.fromRGB(230, 200, 150)
        Lighting.FogEnd = 200
        Lighting.ExposureCompensation = 1.2
    end)
end

local function buildCyberpunk()
    clearExtraSky()
    if not Config.extraSky.enabled or Config.extraSky.type ~= 4 then return end
    extraSkyFolder = new("Folder", { Name = "BenchCyberpunk" }, fxFolder)
    local folder = extraSkyFolder
    -- neon grid lines
    local neonColors = { Color3.fromRGB(255, 0, 200), Color3.fromRGB(0, 255, 255), Color3.fromRGB(255, 255, 0) }
    for i = 1, 8 do
        local ang = (i-1) * math.pi / 4
        local r = 60
        local part = new("Part", {
            Name = "NeonGrid" .. i,
            Size = Vector3.new(0.3, 0.3, 120),
            Transparency = 0.2,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = neonColors[(i % 3) + 1],
            CFrame = CFrame.new(math.cos(ang)*r/2, 30, math.sin(ang)*r/2) * CFrame.Angles(0, ang, 0),
        }, folder)
        new("ParticleEmitter", {
            Name = "NeonGlow",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(neonColors[(i % 3) + 1], neonColors[(i % 3) + 1]:Lerp(Color3.new(1,1,1), 0.5)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.2) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.8) }),
            Lifetime = NumberRange.new(2, 4),
            Speed = NumberRange.new(0, 0),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 4,
            LightEmission = 1,
        }, part)
        new("PointLight", { Brightness = 2, Range = 40, Color = neonColors[(i % 3) + 1] }, part)
    end
    -- holographic particles
    local holoPart = new("Part", {
        Name = "HoloPart",
        Size = Vector3.new(80, 40, 80),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    new("ParticleEmitter", {
        Name = "Holograms",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(0, 255, 255), Color3.fromRGB(255, 0, 255)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.1) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
        Lifetime = NumberRange.new(1, 2),
        Speed = NumberRange.new(0.5, 2),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, 0.5, 0),
        Rate = 20,
        LightEmission = 1,
        RotSpeed = NumberRange.new(-90, 90),
    }, holoPart)
    extraSkyEmitters[#extraSkyEmitters+1] = holoPart
    pcall(function()
        Lighting.Ambient = Color3.fromRGB(40, 20, 60)
        Lighting.OutdoorAmbient = Color3.fromRGB(80, 40, 120)
        Lighting.FogColor = Color3.fromRGB(20, 10, 40)
        Lighting.FogEnd = 120
        Lighting.ExposureCompensation = 1.0
    end)
end

local function buildExtraSky()
    clearExtraSky()
    if not Config.extraSky.enabled then return end
    local t = Config.extraSky.type
    if t == 1 then buildSunset()
    elseif t == 2 then buildUnderwater()
    elseif t == 3 then buildDesert()
    elseif t == 4 then buildCyberpunk()
    end
end

local function updateExtraSky(dt)
    if not Config.extraSky.enabled then
        clearExtraSky()
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    -- keep emitters near camera
    for _, part in ipairs(extraSkyEmitters) do
        if part and part.Parent then
            local pos = cam.CFrame.Position
            part.CFrame = CFrame.new(pos.X, pos.Y + 10, pos.Z)
        end
    end
end

--// UI
local extraPage = pages.render or pages.gui
section(extraPage, "extra skies")
toggleRow(extraPage, "Extra sky", Config.extraSky.enabled, function(v)
    Config.extraSky.enabled = v
    if v then buildExtraSky() else clearExtraSky() end
end)
cycleRow(extraPage, "Extra sky type", { "Sunset", "Underwater", "Desert", "Cyberpunk" }, Config.extraSky.type, function(i)
    Config.extraSky.type = i
    buildExtraSky()
end)
sliderRow(extraPage, "Intensity", 0.2, 2, Config.extraSky.intensity, "x", function(v) Config.extraSky.intensity = v end)
note(extraPage, "Sunset: hoang hon. Underwater: caustics + bubbles. Desert: heat shimmer + sand. Cyberpunk: neon grid + holograms.", 34)

-- updateExpansion7
local _origUpdateExpansion7 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion7 then pcall(_origUpdateExpansion7, dt) end
    updateExtraSky(dt)
end

    if Config.extraSky.enabled then buildExtraSky() end
    print("Expansion 7 loaded: sunset, underwater, desert, cyberpunk")
end


function initExpansion8()
--// ============================================================
--// EXPANSION 8: FLOATING ORBS, CAPE FLOW, CHARACTER GLOW, 3D PREVIEW ENHANCE
--// ============================================================

Config.floatingOrbs = Config.floatingOrbs or {
    enabled = false,
    color = Color3.fromRGB(100, 150, 255),
    count = 6,
    radius = 3,
    speed = 1,
    glow = true,
}
Config.capeFlow = Config.capeFlow or {
    enabled = false,
    color = Color3.fromRGB(100, 150, 255),
    color2 = Color3.fromRGB(200, 230, 255),
    length = 4,
    flowSpeed = 1,
}
Config.charGlow = Config.charGlow or {
    enabled = false,
    color = Color3.fromRGB(100, 150, 255),
    brightness = 2,
    range = 12,
    pulse = true,
}

local floatingOrbParts = {}
local floatingOrbEmitters = {}
local capeAtt = nil
local capeBeam = nil
local capeEmitter = nil
local charGlowLight = nil

local function clearFloatingOrbs()
    for _, p in ipairs(floatingOrbParts) do pcall(function() p:Destroy() end) end
    for _, e in ipairs(floatingOrbEmitters) do pcall(function() e:Destroy() end) end
    floatingOrbParts = {}
    floatingOrbEmitters = {}
end

local function buildFloatingOrbs()
    clearFloatingOrbs()
    if not Config.floatingOrbs.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.floatingOrbs.color
    local count = math.clamp(Config.floatingOrbs.count or 6, 2, 16)
    for i = 1, count do
        local ang = (i-1) * math.pi * 2 / count
        local orb = new("Part", {
            Name = "FloatingOrb" .. i,
            Size = Vector3.new(0.6, 0.6, 0.6),
            Transparency = 0.15,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = col,
            Shape = Enum.PartType.Ball,
        }, fxFolder)
        floatingOrbParts[#floatingOrbParts+1] = orb
        new("PointLight", { Brightness = 1.5, Range = 8, Color = col }, orb)
        local em = new("ParticleEmitter", {
            Name = "OrbSparkle",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1,1,1), 0.6)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
            Lifetime = NumberRange.new(0.5, 1),
            Speed = NumberRange.new(0.5, 1.5),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 6,
            LightEmission = 1,
        }, orb)
        floatingOrbEmitters[#floatingOrbEmitters+1] = em
        orb:SetAttribute("Angle", ang)
        orb:SetAttribute("Radius", Config.floatingOrbs.radius or 3)
        orb:SetAttribute("Height", 0.5 + (i % 3) * 0.4)
    end
end

local function updateFloatingOrbs(dt)
    if not Config.floatingOrbs.enabled then
        clearFloatingOrbs()
        return
    end
    if #floatingOrbParts == 0 then buildFloatingOrbs() end
    local char = LocalPlayer.Character
    local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
    if not torso then return end
    local t = tick() * (Config.floatingOrbs.speed or 1)
    local r = Config.floatingOrbs.radius or 3
    for i, orb in ipairs(floatingOrbParts) do
        if orb and orb.Parent then
            local ang = orb:GetAttribute("Angle") or 0
            local baseR = orb:GetAttribute("Radius") or r
            local h = orb:GetAttribute("Height") or 0.5
            local a = ang + t
            local pos = torso.Position + Vector3.new(math.cos(a) * baseR, h + math.sin(t*2 + i) * 0.3, math.sin(a) * baseR)
            orb.CFrame = CFrame.new(pos)
            orb.Color = Config.floatingOrbs.color
            orb.Transparency = 0.15
        end
    end
end

local function clearCapeFlow()
    if capeEmitter then pcall(function() capeEmitter:Destroy() end) end
    if capeBeam then pcall(function() capeBeam:Destroy() end) end
    if capeAtt then pcall(function() capeAtt:Destroy() end) end
    capeEmitter = nil
    capeBeam = nil
    capeAtt = nil
end

local function buildCapeFlow()
    clearCapeFlow()
    if not Config.capeFlow.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.capeFlow.color
    local col2 = Config.capeFlow.color2
    local len = Config.capeFlow.length or 4
    capeAtt = new("Attachment", { Name = "CapeAtt", Position = Vector3.new(0, 0.5, 0.4) }, torso)
    local att2 = new("Attachment", { Name = "CapeAtt2", Position = Vector3.new(0, -len, 0.4) }, torso)
    capeBeam = new("Beam", {
        Name = "CapeBeam",
        Attachment0 = capeAtt,
        Attachment1 = att2,
        Color = ColorSequence.new(col, col2),
        Width0 = 2.5,
        Width1 = 0.3,
        LightEmission = 1,
        LightInfluence = 0,
        FaceCamera = true,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        TextureMode = Enum.TextureMode.Stretch,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 0.6),
        }),
    }, torso)
    capeEmitter = new("ParticleEmitter", {
        Name = "CapeFlow",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(col, col2),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(0.5, 0.5),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.6, 1.2),
        Speed = NumberRange.new(3, 7),
        SpreadAngle = Vector2.new(15, 15),
        Acceleration = Vector3.new(0, -1, 2),
        Rate = 30,
        LightEmission = 1,
        EmissionDirection = Enum.NormalId.Back,
    }, torso)
end

local function updateCapeFlow(dt)
    if not Config.capeFlow.enabled then
        clearCapeFlow()
        return
    end
    if not capeBeam then buildCapeFlow() end
    if capeBeam and capeBeam.Parent then
        capeBeam.Width0 = 2.5 * (Config.capeFlow.length or 4) / 4
        capeBeam.Color = ColorSequence.new(Config.capeFlow.color, Config.capeFlow.color2)
    end
    if capeEmitter and capeEmitter.Parent then
        capeEmitter.Rate = 30
        capeEmitter.Speed = NumberRange.new(3 * (Config.capeFlow.flowSpeed or 1), 7 * (Config.capeFlow.flowSpeed or 1))
        capeEmitter.Color = ColorSequence.new(Config.capeFlow.color, Config.capeFlow.color2)
    end
end

local function clearCharGlow()
    if charGlowLight then pcall(function() charGlowLight:Destroy() end) end
    charGlowLight = nil
end

local function buildCharGlow()
    clearCharGlow()
    if not Config.charGlow.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.charGlow.color
    charGlowLight = new("PointLight", {
        Name = "CharGlow",
        Color = col,
        Brightness = Config.charGlow.brightness or 2,
        Range = Config.charGlow.range or 12,
    }, torso)
    -- highlight
    new("Highlight", {
        Name = "CharGlowHighlight",
        FillColor = col,
        OutlineColor = col:Lerp(Color3.new(1,1,1), 0.5),
        FillTransparency = 0.6,
        OutlineTransparency = 0.3,
    }, char)
end

local function updateCharGlow(dt)
    if not Config.charGlow.enabled then
        clearCharGlow()
        return
    end
    if not charGlowLight then buildCharGlow() end
    if charGlowLight and charGlowLight.Parent then
        charGlowLight.Color = Config.charGlow.color
        charGlowLight.Brightness = Config.charGlow.brightness or 2
        charGlowLight.Range = Config.charGlow.range or 12
        if Config.charGlow.pulse then
            local t = tick()
            charGlowLight.Brightness = (Config.charGlow.brightness or 2) * (1 + math.sin(t*2.5)*0.25)
        end
    end
end

--// UI
local exp8Page = pages.render or pages.gui
section(exp8Page, "floating orbs")
toggleRow(exp8Page, "Floating orbs", Config.floatingOrbs.enabled, function(v)
    Config.floatingOrbs.enabled = v
    if v then buildFloatingOrbs() else clearFloatingOrbs() end
end)
colorPicker(exp8Page, "Orb color", Config.floatingOrbs, "color", function() clearFloatingOrbs(); buildFloatingOrbs() end)
sliderRow(exp8Page, "Count", 2, 16, Config.floatingOrbs.count, "", function(v) Config.floatingOrbs.count = math.floor(v); clearFloatingOrbs(); buildFloatingOrbs() end)
sliderRow(exp8Page, "Radius", 1.5, 6, Config.floatingOrbs.radius, " stud", function(v) Config.floatingOrbs.radius = v end)
sliderRow(exp8Page, "Speed", 0.2, 3, Config.floatingOrbs.speed, "x", function(v) Config.floatingOrbs.speed = v end)
toggleRow(exp8Page, "Glow", Config.floatingOrbs.glow, function(v) Config.floatingOrbs.glow = v end)

section(exp8Page, "cape flow")
toggleRow(exp8Page, "Cape flow", Config.capeFlow.enabled, function(v)
    Config.capeFlow.enabled = v
    if v then buildCapeFlow() else clearCapeFlow() end
end)
colorPicker(exp8Page, "Cape color", Config.capeFlow, "color", function() clearCapeFlow(); buildCapeFlow() end)
colorPicker(exp8Page, "Cape color 2", Config.capeFlow, "color2", function() clearCapeFlow(); buildCapeFlow() end)
sliderRow(exp8Page, "Length", 2, 8, Config.capeFlow.length, " stud", function(v) Config.capeFlow.length = v end)
sliderRow(exp8Page, "Flow speed", 0.2, 3, Config.capeFlow.flowSpeed, "x", function(v) Config.capeFlow.flowSpeed = v end)

section(exp8Page, "character glow")
toggleRow(exp8Page, "Character glow", Config.charGlow.enabled, function(v)
    Config.charGlow.enabled = v
    if v then buildCharGlow() else clearCharGlow() end
end)
colorPicker(exp8Page, "Glow color", Config.charGlow, "color", function() clearCharGlow(); buildCharGlow() end)
sliderRow(exp8Page, "Brightness", 0.5, 5, Config.charGlow.brightness, "", function(v) Config.charGlow.brightness = v end)
sliderRow(exp8Page, "Range", 4, 24, Config.charGlow.range, " stud", function(v) Config.charGlow.range = v end)
toggleRow(exp8Page, "Pulse", Config.charGlow.pulse, function(v) Config.charGlow.pulse = v end)

-- updateExpansion8
local _origUpdateExpansion8 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion8 then pcall(_origUpdateExpansion8, dt) end
    updateFloatingOrbs(dt)
    updateCapeFlow(dt)
    updateCharGlow(dt)
end

    buildFloatingOrbs()
    buildCapeFlow()
    buildCharGlow()
    print("Expansion 8 loaded: floating orbs, cape flow, character glow")
end


function initExpansion9()
--// ============================================================
--// EXPANSION 9: TRAIL EFFECTS, HIT FLASH, SCREEN SHAKE, RAINBOW SKY
--// ============================================================

Config.trailFx = Config.trailFx or {
    enabled = false,
    type = 1, -- 1 fire, 2 ice, 3 lightning, 4 rainbow, 5 void
    color = Color3.fromRGB(255, 120, 30),
    length = 1.5,
    width = 0.4,
}
Config.hitFlash = Config.hitFlash or {
    enabled = true,
    color = Color3.fromRGB(255, 80, 80),
    duration = 0.15,
    shake = 0.3,
}
Config.screenShake = Config.screenShake or {
    enabled = false,
    intensity = 0.5,
    duration = 0.2,
}
Config.rainbowSky = Config.rainbowSky or {
    enabled = false,
    speed = 1,
    saturation = 0.8,
}

local trailPart = nil
local trailEmitter = nil
local trailAttachment0 = nil
local trailAttachment1 = nil
local trailBeam = nil
local hitFlashFrame = nil
local shakeAcc = 0
local shakeIntensity = 0

local TRAIL_COLORS = {
    [1] = { Color3.fromRGB(255, 120, 30), Color3.fromRGB(255, 40, 0) },
    [2] = { Color3.fromRGB(180, 230, 255), Color3.fromRGB(100, 180, 255) },
    [3] = { Color3.fromRGB(200, 220, 255), Color3.fromRGB(120, 160, 255) },
    [4] = { Color3.fromRGB(255, 0, 255), Color3.fromRGB(0, 255, 255) },
    [5] = { Color3.fromRGB(80, 0, 160), Color3.fromRGB(20, 0, 60) },
}

local function clearTrail()
    if trailBeam then pcall(function() trailBeam:Destroy() end) end
    if trailAttachment0 then pcall(function() trailAttachment0:Destroy() end) end
    if trailAttachment1 then pcall(function() trailAttachment1:Destroy() end) end
    if trailEmitter then pcall(function() trailEmitter:Destroy() end) end
    if trailPart then pcall(function() trailPart:Destroy() end) end
    trailBeam = nil
    trailAttachment0 = nil
    trailAttachment1 = nil
    trailEmitter = nil
    trailPart = nil
end

local function buildTrail()
    clearTrail()
    if not Config.trailFx.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local colors = TRAIL_COLORS[Config.trailFx.type or 1] or TRAIL_COLORS[1]
    local col = Config.trailFx.color or colors[1]
    local col2 = colors[2]
    local part = new("Part", {
        Name = "TrailPart",
        Size = Vector3.new(0.2, 0.2, 0.2),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, fxFolder)
    trailPart = part
    trailAttachment0 = new("Attachment", { Name = "Trail0", Position = Vector3.new(0, 0.5, 0) }, part)
    trailAttachment1 = new("Attachment", { Name = "Trail1", Position = Vector3.new(0, -0.5, 0) }, part)
    trailBeam = new("Beam", {
        Name = "TrailBeam",
        Attachment0 = trailAttachment0,
        Attachment1 = trailAttachment1,
        Color = ColorSequence.new(col, col2),
        Width0 = Config.trailFx.width or 0.4,
        Width1 = 0.05,
        LightEmission = 1,
        LightInfluence = 0,
        FaceCamera = true,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        TextureMode = Enum.TextureMode.Stretch,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 0.9),
        }),
    }, part)
    trailEmitter = new("ParticleEmitter", {
        Name = "TrailParticles",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(col, col2),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.4, 0.8),
        Speed = NumberRange.new(0.5, 2),
        SpreadAngle = Vector2.new(30, 30),
        Rate = 25,
        LightEmission = 1,
        Acceleration = Vector3.new(0, 1, 0),
    }, part)
end

local function updateTrail(dt)
    if not Config.trailFx.enabled then
        clearTrail()
        return
    end
    if not trailPart then buildTrail() end
    if not trailPart then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    trailPart.CFrame = root.CFrame
    if trailBeam then
        trailBeam.Width0 = Config.trailFx.width or 0.4
        local colors = TRAIL_COLORS[Config.trailFx.type or 1] or TRAIL_COLORS[1]
        trailBeam.Color = ColorSequence.new(colors[1], colors[2])
    end
    if trailEmitter then
        trailEmitter.Rate = 25
    end
end

local function doHitFlash()
    if not Config.hitFlash.enabled then return end
    if not hitFlashFrame then
        hitFlashFrame = new("Frame", {
            Name = "HitFlash",
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.fromScale(0, 0),
            BackgroundColor3 = Config.hitFlash.color,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 200,
        }, espGui)
    end
    hitFlashFrame.BackgroundColor3 = Config.hitFlash.color
    hitFlashFrame.BackgroundTransparency = 0.4
    -- fade out
    task.delay(Config.hitFlash.duration or 0.15, function()
        if hitFlashFrame and hitFlashFrame.Parent then
            -- animate fade
            for i = 1, 10 do
                task.delay(i * 0.015, function()
                    if hitFlashFrame and hitFlashFrame.Parent then
                        hitFlashFrame.BackgroundTransparency = 0.4 + i * 0.06
                    end
                end)
            end
        end
    end)
    -- screen shake
    if Config.screenShake.enabled then
        shakeIntensity = Config.screenShake.intensity or 0.5
        shakeAcc = Config.screenShake.duration or 0.2
    end
end

local function updateScreenShake(dt)
    if shakeAcc <= 0 then return end
    shakeAcc = shakeAcc - dt
    local cam = workspace.CurrentCamera
    if not cam then return end
    local intensity = shakeIntensity * (shakeAcc / (Config.screenShake.duration or 0.2))
    cam.CFrame = cam.CFrame * CFrame.new(
        (math.random() - 0.5) * intensity,
        (math.random() - 0.5) * intensity,
        0
    )
end

local function updateRainbowSky(dt)
    if not Config.rainbowSky.enabled then return end
    local t = tick() * (Config.rainbowSky.speed or 1)
    local sat = Config.rainbowSky.saturation or 0.8
    local col = Color3.fromHSV(t % 1, sat, 1)
    pcall(function()
        Lighting.Ambient = col
        Lighting.OutdoorAmbient = col:Lerp(Color3.new(1,1,1), 0.3)
        Lighting.FogColor = col
    end)
end

--// UI
local fxPage = pages.render or pages.gui
section(fxPage, "trail fx")
toggleRow(fxPage, "Trail FX", Config.trailFx.enabled, function(v)
    Config.trailFx.enabled = v
    if v then buildTrail() else clearTrail() end
end)
cycleRow(fxPage, "Trail type", { "Fire", "Ice", "Lightning", "Rainbow", "Void" }, Config.trailFx.type, function(i)
    Config.trailFx.type = i
    clearTrail(); buildTrail()
end)
colorPicker(fxPage, "Trail color", Config.trailFx, "color", function() clearTrail(); buildTrail() end)
sliderRow(fxPage, "Width", 0.1, 1.5, Config.trailFx.width, "", function(v) Config.trailFx.width = v end)

section(fxPage, "hit flash")
toggleRow(fxPage, "Hit flash", Config.hitFlash.enabled, function(v) Config.hitFlash.enabled = v end)
colorPicker(fxPage, "Flash color", Config.hitFlash, "color", function() end)
sliderRow(fxPage, "Duration", 0.05, 0.5, Config.hitFlash.duration, " s", function(v) Config.hitFlash.duration = v end)
sliderRow(fxPage, "Shake", 0, 1, Config.hitFlash.shake, "", function(v) Config.hitFlash.shake = v end)

section(fxPage, "screen shake")
toggleRow(fxPage, "Screen shake", Config.screenShake.enabled, function(v) Config.screenShake.enabled = v end)
sliderRow(fxPage, "Intensity", 0, 2, Config.screenShake.intensity, "", function(v) Config.screenShake.intensity = v end)
sliderRow(fxPage, "Duration", 0.1, 0.5, Config.screenShake.duration, " s", function(v) Config.screenShake.duration = v end)
-- test button
buttonRow(fxPage, "TEST HIT FLASH", Color3.fromRGB(200, 60, 60), function()
    doHitFlash()
end)

section(fxPage, "rainbow sky")
toggleRow(fxPage, "Rainbow sky", Config.rainbowSky.enabled, function(v) Config.rainbowSky.enabled = v end)
sliderRow(fxPage, "Speed", 0.2, 3, Config.rainbowSky.speed, "x", function(v) Config.rainbowSky.speed = v end)
sliderRow(fxPage, "Saturation", 0.3, 1, Config.rainbowSky.saturation, "", function(v) Config.rainbowSky.saturation = v end)

-- updateExpansion9
local _origUpdateExpansion9 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion9 then pcall(_origUpdateExpansion9, dt) end
    updateTrail(dt)
    updateScreenShake(dt)
    updateRainbowSky(dt)
end

    buildTrail()
    print("Expansion 9 loaded: trail fx, hit flash, screen shake, rainbow sky")
end


function initExpansion10()
--// ============================================================
--// EXPANSION 10: ICE/FIRE/LIGHTNING WINGS, CRYSTAL CROWN, VOID AURA, EXTRA COSMETICS
--// ============================================================

Config.iceWings = Config.iceWings or {
    enabled = false,
    color = Color3.fromRGB(180, 230, 255),
    color2 = Color3.fromRGB(100, 180, 255),
    size = 1,
    flutter = true,
}
Config.fireWings = Config.fireWings or {
    enabled = false,
    color = Color3.fromRGB(255, 120, 30),
    color2 = Color3.fromRGB(255, 40, 0),
    size = 1,
    flutter = true,
}
Config.lightningWings = Config.lightningWings or {
    enabled = false,
    color = Color3.fromRGB(200, 220, 255),
    color2 = Color3.fromRGB(120, 160, 255),
    size = 1,
    flutter = true,
}
Config.crystalCrown = Config.crystalCrown or {
    enabled = false,
    color = Color3.fromRGB(200, 120, 255),
    size = 1,
    spin = 40,
}
Config.voidAura = Config.voidAura or {
    enabled = false,
    color = Color3.fromRGB(80, 0, 160),
    size = 1,
    spin = 30,
}

local function makeWings(name, color, color2, size, folder_name)
    local char = LocalPlayer.Character
    if not char then return nil end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return nil end
    local model = new("Model", { Name = name }, fxFolder)
    local emitters = {}
    for side = -1, 1, 2 do
        local att = new("Attachment", { Name = name .. "Att", Position = Vector3.new(side * 0.7, 0.4, 0.2) }, torso)
        local em = new("ParticleEmitter", {
            Name = name .. "Flow",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(color, color2),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.12 * size),
                NumberSequenceKeypoint.new(0.5, 0.3 * size),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(0.6, 0.4),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(0.5, 1.0),
            Speed = NumberRange.new(3, 7),
            SpreadAngle = Vector2.new(10, 10),
            Acceleration = Vector3.new(side * -1.5, 0.5, -2.5),
            Rate = 35,
            LightEmission = 1,
            EmissionDirection = side == -1 and Enum.NormalId.Left or Enum.NormalId.Right,
        }, att)
        emitters[#emitters+1] = em
    end
    new("PointLight", { Brightness = 2, Range = 12, Color = color }, torso)
    return { model = model, emitters = emitters, torso = torso, color = color, color2 = color2, size = size }
end

local iceWingsData = nil
local fireWingsData = nil
local lightningWingsData = nil

local function clearIceWings()
    if iceWingsData then
        for _, e in ipairs(iceWingsData.emitters) do pcall(function() e:Destroy() end) end
        if iceWingsData.model then pcall(function() iceWingsData.model:Destroy() end) end
    end
    iceWingsData = nil
end
local function buildIceWings()
    clearIceWings()
    if not Config.iceWings.enabled then return end
    iceWingsData = makeWings("IceWings", Config.iceWings.color, Config.iceWings.color2, Config.iceWings.size or 1)
end
local function updateIceWings(dt)
    if not Config.iceWings.enabled then clearIceWings(); return end
    if not iceWingsData then buildIceWings() end
    if iceWingsData then
        for _, e in ipairs(iceWingsData.emitters) do
            if e and e.Parent then e.Rate = 35 * (Config.iceWings.size or 1) end
        end
    end
end

local function clearFireWings()
    if fireWingsData then
        for _, e in ipairs(fireWingsData.emitters) do pcall(function() e:Destroy() end) end
        if fireWingsData.model then pcall(function() fireWingsData.model:Destroy() end) end
    end
    fireWingsData = nil
end
local function buildFireWings()
    clearFireWings()
    if not Config.fireWings.enabled then return end
    fireWingsData = makeWings("FireWings", Config.fireWings.color, Config.fireWings.color2, Config.fireWings.size or 1)
end
local function updateFireWings(dt)
    if not Config.fireWings.enabled then clearFireWings(); return end
    if not fireWingsData then buildFireWings() end
    if fireWingsData then
        for _, e in ipairs(fireWingsData.emitters) do
            if e and e.Parent then e.Rate = 40 * (Config.fireWings.size or 1) end
        end
    end
end

local function clearLightningWings()
    if lightningWingsData then
        for _, e in ipairs(lightningWingsData.emitters) do pcall(function() e:Destroy() end) end
        if lightningWingsData.model then pcall(function() lightningWingsData.model:Destroy() end) end
    end
    lightningWingsData = nil
end
local function buildLightningWings()
    clearLightningWings()
    if not Config.lightningWings.enabled then return end
    lightningWingsData = makeWings("LightningWings", Config.lightningWings.color, Config.lightningWings.color2, Config.lightningWings.size or 1)
end
local function updateLightningWings(dt)
    if not Config.lightningWings.enabled then clearLightningWings(); return end
    if not lightningWingsData then buildLightningWings() end
    if lightningWingsData then
        for _, e in ipairs(lightningWingsData.emitters) do
            if e and e.Parent then e.Rate = 50 * (Config.lightningWings.size or 1) end
        end
    end
end

-- Crystal crown
local crystalCrownModel = nil
local function clearCrystalCrown()
    if crystalCrownModel then pcall(function() crystalCrownModel:Destroy() end) end
    crystalCrownModel = nil
end
local function buildCrystalCrown()
    clearCrystalCrown()
    if not Config.crystalCrown.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local model = new("Model", { Name = "CrystalCrown" }, fxFolder)
    crystalCrownModel = model
    local col = Config.crystalCrown.color
    local size = Config.crystalCrown.size or 1
    -- base ring
    local ring = new("Part", {
        Name = "CrownRing",
        Size = Vector3.new(0.15, 3.2, 3.2) * size,
        Transparency = 0.15,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = col,
        Shape = Enum.PartType.Cylinder,
    }, model)
    ring.CFrame = head.CFrame * CFrame.new(0, head.Size.Y * 0.5 + 0.3, 0) * CFrame.Angles(0, 0, math.rad(90))
    -- crystal spikes
    for i = 1, 8 do
        local a = (i-1) * math.pi / 4
        local r = 1.5 * size
        local spike = new("Part", {
            Name = "CrystalSpike" .. i,
            Size = Vector3.new(0.2, 0.8, 0.2) * size,
            Transparency = 0.1,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = col:Lerp(Color3.new(1,1,1), 0.3),
            Shape = Enum.PartType.Block,
        }, model)
        spike.CFrame = head.CFrame * CFrame.new(math.cos(a)*r, head.Size.Y * 0.5 + 0.3 + (i%2)*0.3, math.sin(a)*r) * CFrame.Angles(math.rad(-20), -a, 0)
        new("ParticleEmitter", {
            Name = "CrystalSpark",
            Color = ColorSequence.new(col, Color3.new(1,1,1)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
            Lifetime = NumberRange.new(0.5, 1),
            Speed = NumberRange.new(0.3, 1),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 3,
            LightEmission = 1,
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
        }, spike)
    end
    new("PointLight", { Brightness = 2, Range = 12, Color = col }, ring)
end

local function updateCrystalCrown(dt)
    if not Config.crystalCrown.enabled then
        clearCrystalCrown()
        return
    end
    if not crystalCrownModel then buildCrystalCrown() end
    if crystalCrownModel then
        local char = LocalPlayer.Character
        local head = char and char:FindFirstChild("Head")
        if head then
            -- rotate ring
            for _, p in ipairs(crystalCrownModel:GetChildren()) do
                if p:IsA("BasePart") and p.Name == "CrownRing" then
                    p.CFrame = head.CFrame * CFrame.new(0, head.Size.Y * 0.5 + 0.3, 0) * CFrame.Angles(0, tick() * math.rad(Config.crystalCrown.spin or 40), math.rad(90))
                end
            end
        end
    end
end

-- Void aura
local voidAuraPart = nil
local voidAuraEmitter = nil
local function clearVoidAura()
    if voidAuraEmitter then pcall(function() voidAuraEmitter:Destroy() end) end
    if voidAuraPart then pcall(function() voidAuraPart:Destroy() end) end
    voidAuraPart = nil
    voidAuraEmitter = nil
end
local function buildVoidAura()
    clearVoidAura()
    if not Config.voidAura.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.voidAura.color
    local size = Config.voidAura.size or 1
    voidAuraPart = new("Part", {
        Name = "VoidAuraPart",
        Size = Vector3.new(0.5, 0.5, 0.5),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, fxFolder)
    voidAuraEmitter = new("ParticleEmitter", {
        Name = "VoidAura",
        Texture = "rbxasset://textures/particles/smoke_main.dds",
        Color = ColorSequence.new(col, col:Lerp(Color3.new(0,0,0), 0.5)),
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1 * size),
            NumberSequenceKeypoint.new(0.5, 2.5 * size),
            NumberSequenceKeypoint.new(1, 0.5 * size),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(0.5, 0.6),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(1.5, 3),
        Speed = NumberRange.new(0.5, 2),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, -0.5, 0),
        Rate = 25,
        LightEmission = 0.6,
        RotSpeed = NumberRange.new(-20, 20),
    }, voidAuraPart)
    new("PointLight", { Brightness = 2, Range = 16, Color = col }, voidAuraPart)
end
local function updateVoidAura(dt)
    if not Config.voidAura.enabled then
        clearVoidAura()
        return
    end
    if not voidAuraPart then buildVoidAura() end
    if not voidAuraPart then return end
    local char = LocalPlayer.Character
    local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
    if not torso then return end
    voidAuraPart.CFrame = torso.CFrame
    if voidAuraEmitter then
        voidAuraEmitter.Rate = 25 * (Config.voidAura.size or 1)
        voidAuraEmitter.Color = ColorSequence.new(Config.voidAura.color, Config.voidAura.color:Lerp(Color3.new(0,0,0), 0.5))
    end
end

--// UI
local cos2Page = pages.aura or pages.cosmetic
section(cos2Page, "ice wings")
toggleRow(cos2Page, "Ice wings", Config.iceWings.enabled, function(v)
    Config.iceWings.enabled = v
    if v then buildIceWings() else clearIceWings() end
end)
colorPicker(cos2Page, "Ice wing color", Config.iceWings, "color", function() clearIceWings(); buildIceWings() end)
colorPicker(cos2Page, "Ice wing color 2", Config.iceWings, "color2", function() clearIceWings(); buildIceWings() end)
sliderRow(cos2Page, "Size", 0.5, 2, Config.iceWings.size, "x", function(v) Config.iceWings.size = v end)

section(cos2Page, "fire wings")
toggleRow(cos2Page, "Fire wings", Config.fireWings.enabled, function(v)
    Config.fireWings.enabled = v
    if v then buildFireWings() else clearFireWings() end
end)
colorPicker(cos2Page, "Fire wing color", Config.fireWings, "color", function() clearFireWings(); buildFireWings() end)
colorPicker(cos2Page, "Fire wing color 2", Config.fireWings, "color2", function() clearFireWings(); buildFireWings() end)
sliderRow(cos2Page, "Size", 0.5, 2, Config.fireWings.size, "x", function(v) Config.fireWings.size = v end)

section(cos2Page, "lightning wings")
toggleRow(cos2Page, "Lightning wings", Config.lightningWings.enabled, function(v)
    Config.lightningWings.enabled = v
    if v then buildLightningWings() else clearLightningWings() end
end)
colorPicker(cos2Page, "Lightning wing color", Config.lightningWings, "color", function() clearLightningWings(); buildLightningWings() end)
colorPicker(cos2Page, "Lightning wing color 2", Config.lightningWings, "color2", function() clearLightningWings(); buildLightningWings() end)
sliderRow(cos2Page, "Size", 0.5, 2, Config.lightningWings.size, "x", function(v) Config.lightningWings.size = v end)

section(cos2Page, "crystal crown")
toggleRow(cos2Page, "Crystal crown", Config.crystalCrown.enabled, function(v)
    Config.crystalCrown.enabled = v
    if v then buildCrystalCrown() else clearCrystalCrown() end
end)
colorPicker(cos2Page, "Crystal crown color", Config.crystalCrown, "color", function() clearCrystalCrown(); buildCrystalCrown() end)
sliderRow(cos2Page, "Size", 0.5, 2, Config.crystalCrown.size, "x", function(v) Config.crystalCrown.size = v end)
sliderRow(cos2Page, "Spin", 0, 180, Config.crystalCrown.spin, " deg/s", function(v) Config.crystalCrown.spin = v end)

section(cos2Page, "void aura")
toggleRow(cos2Page, "Void aura", Config.voidAura.enabled, function(v)
    Config.voidAura.enabled = v
    if v then buildVoidAura() else clearVoidAura() end
end)
colorPicker(cos2Page, "Void aura color", Config.voidAura, "color", function() clearVoidAura(); buildVoidAura() end)
sliderRow(cos2Page, "Size", 0.5, 2, Config.voidAura.size, "x", function(v) Config.voidAura.size = v end)

-- updateExpansion10
local _origUpdateExpansion10 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion10 then pcall(_origUpdateExpansion10, dt) end
    updateIceWings(dt)
    updateFireWings(dt)
    updateLightningWings(dt)
    updateCrystalCrown(dt)
    updateVoidAura(dt)
end

    buildIceWings()
    buildFireWings()
    buildLightningWings()
    buildCrystalCrown()
    buildVoidAura()
    print("Expansion 10 loaded: ice/fire/lightning wings, crystal crown, void aura")
end


function initExpansion11()
--// ============================================================
--// EXPANSION 11: ANGEL WINGS + ANGEL AURA
--// ============================================================

Config.angelWings = Config.angelWings or {
    enabled = false,
    color = Color3.fromRGB(255, 245, 220),
    color2 = Color3.fromRGB(255, 200, 120),
    size = 1,
    flutter = true,
    glow = true,
}
Config.angelAura = Config.angelAura or {
    enabled = false,
    color = Color3.fromRGB(255, 230, 120),
    size = 1,
    pulse = true,
    rays = 12,
    spin = 20,
}

local angelWingParts = {}
local angelWingEmitters = {}
local angelAuraPart = nil
local angelAuraEmitters = {}
local angelAuraRays = {}

local function clearAngelWings()
    for _, p in ipairs(angelWingParts) do pcall(function() p:Destroy() end) end
    for _, e in ipairs(angelWingEmitters) do pcall(function() e:Destroy() end) end
    angelWingParts = {}
    angelWingEmitters = {}
end

local function buildAngelWings()
    clearAngelWings()
    if not Config.angelWings.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.angelWings.color
    local col2 = Config.angelWings.color2
    local size = Config.angelWings.size or 1
    -- feather layers (3 per side)
    for side = -1, 1, 2 do
        for layer = 1, 3 do
            local span = (2.5 - layer * 0.3) * size
            local y = 0.2 + layer * 0.15
            local z = 0.3 + layer * 0.1
            for f = 1, 6 do
                local frac = f / 6
                local px = side * (0.4 + frac * span)
                local py = y - frac * 0.6
                local pz = z + frac * 0.2
                local feather = new("Part", {
                    Name = "AngelFeather" .. side .. "_" .. layer .. "_" .. f,
                    Size = Vector3.new(0.15 * size, 0.6 * size, 0.4 * size * (1 - frac * 0.3)),
                    Transparency = 0.1 + layer * 0.05,
                    Anchored = true,
                    CanCollide = false,
                    CanQuery = false,
                    CanTouch = false,
                    CastShadow = false,
                    Material = Enum.Material.Neon,
                    Color = col:Lerp(col2, frac),
                    CFrame = CFrame.new(torso.Position + Vector3.new(px, py, pz)) * CFrame.Angles(math.rad(-10 - frac * 20), side * math.rad(10), side * math.rad(15 + frac * 10)),
                }, fxFolder)
                angelWingParts[#angelWingParts+1] = feather
            end
        end
        -- glow emitter
        local att = new("Attachment", { Name = "AngelWingAtt", Position = Vector3.new(side * 0.6, 0.5, 0.2) }, torso)
        local em = new("ParticleEmitter", {
            Name = "AngelWingGlow",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col2),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15 * size),
                NumberSequenceKeypoint.new(0.5, 0.3 * size),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(0.8, 1.6),
            Speed = NumberRange.new(0.5, 2),
            SpreadAngle = Vector2.new(20, 20),
            Acceleration = Vector3.new(side * -0.5, 0.3, -1),
            Rate = 20,
            LightEmission = 1,
            EmissionDirection = side == -1 and Enum.NormalId.Left or Enum.NormalId.Right,
        }, att)
        angelWingEmitters[#angelWingEmitters+1] = em
    end
    new("PointLight", { Brightness = 2.5, Range = 16, Color = col }, torso)
    if Config.angelWings.glow then
        new("Highlight", {
            Name = "AngelWingHighlight",
            FillColor = col,
            OutlineColor = col2,
            FillTransparency = 0.7,
            OutlineTransparency = 0.3,
        }, torso)
    end
end

local function updateAngelWings(dt)
    if not Config.angelWings.enabled then
        clearAngelWings()
        return
    end
    if #angelWingParts == 0 then buildAngelWings() end
    -- animate feathers: gentle flutter
    local t = tick()
    local flutter = Config.angelWings.flutter
    for i, p in ipairs(angelWingParts) do
        if p and p.Parent then
            local base = p.CFrame
            if flutter then
                local off = math.sin(t * 2.5 + i * 0.3) * 0.03
                p.CFrame = base * CFrame.new(0, off, 0)
            end
        end
    end
    for _, e in ipairs(angelWingEmitters) do
        if e and e.Parent then
            e.Rate = 20 * (Config.angelWings.size or 1)
            e.Color = ColorSequence.new(Config.angelWings.color, Config.angelWings.color2)
        end
    end
end

local function clearAngelAura()
    if angelAuraPart then pcall(function() angelAuraPart:Destroy() end) end
    for _, r in ipairs(angelAuraRays) do pcall(function() r:Destroy() end) end
    for _, e in ipairs(angelAuraEmitters) do pcall(function() e:Destroy() end) end
    angelAuraPart = nil
    angelAuraRays = {}
    angelAuraEmitters = {}
end

local function buildAngelAura()
    clearAngelAura()
    if not Config.angelAura.enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if not torso then return end
    local col = Config.angelAura.color
    local size = Config.angelAura.size or 1
    local rays = Config.angelAura.rays or 12
    -- central core glow
    local core = new("Part", {
        Name = "AngelAuraCore",
        Size = Vector3.new(1.2, 1.2, 1.2) * size,
        Transparency = 0.2,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = col,
        Shape = Enum.PartType.Ball,
    }, fxFolder)
    angelAuraPart = core
    new("PointLight", { Brightness = 3, Range = 20, Color = col }, core)
    -- rays
    for i = 1, rays do
        local a = (i-1) * math.pi * 2 / rays
        local r = 3.5 * size
        local ray = new("Part", {
            Name = "AngelRay" .. i,
            Size = Vector3.new(0.12, 0.12, r),
            Transparency = 0.3,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
            CastShadow = false,
            Material = Enum.Material.Neon,
            Color = col:Lerp(Color3.new(1,1,1), 0.4),
            CFrame = CFrame.new(torso.Position + Vector3.new(math.cos(a)*r*0.5, 0.5, math.sin(a)*r*0.5)) * CFrame.Angles(0, -a, math.rad(90)),
        }, fxFolder)
        angelAuraRays[#angelAuraRays+1] = ray
        new("ParticleEmitter", {
            Name = "RaySpark",
            Color = ColorSequence.new(col, Color3.new(1,1,1)),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
            Lifetime = NumberRange.new(0.6, 1.2),
            Speed = NumberRange.new(1, 3),
            SpreadAngle = Vector2.new(180, 180),
            Rate = 4,
            LightEmission = 1,
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
        }, ray)
    end
    -- outer ring
    local ring = new("Part", {
        Name = "AngelAuraRing",
        Size = Vector3.new(0.1, 5, 5) * size,
        Transparency = 0.5,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
        Material = Enum.Material.Neon,
        Color = col,
        Shape = Enum.PartType.Cylinder,
    }, fxFolder)
    angelAuraRays[#angelAuraRays+1] = ring
    new("ParticleEmitter", {
        Name = "AuraSparkles",
        Color = ColorSequence.new(col, Color3.new(1,1,1)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
        Lifetime = NumberRange.new(0.8, 1.6),
        Speed = NumberRange.new(0.5, 2),
        SpreadAngle = Vector2.new(180, 180),
        Rate = 15,
        LightEmission = 1,
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
    }, core)
end

local function updateAngelAura(dt)
    if not Config.angelAura.enabled then
        clearAngelAura()
        return
    end
    if not angelAuraPart then buildAngelAura() end
    if not angelAuraPart then return end
    local char = LocalPlayer.Character
    local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
    if not torso then return end
    local t = tick() * (Config.angelAura.spin or 20) / 10
    angelAuraPart.CFrame = CFrame.new(torso.Position + Vector3.new(0, 0.5, 0))
    angelAuraPart.Color = Config.angelAura.color
    angelAuraPart.Size = Vector3.new(1.2, 1.2, 1.2) * (Config.angelAura.size or 1)
    if Config.angelAura.pulse then
        local pulse = 1 + math.sin(t * 2) * 0.15
        angelAuraPart.Size = angelAuraPart.Size * pulse
        angelAuraPart.Transparency = 0.2 + (1 - pulse) * 0.3
    end
    local r = Config.angelAura.size or 1
    for i, ray in ipairs(angelAuraRays) do
        if ray and ray.Parent and ray.Name:find("AngelRay") then
            local a = (i-1) * math.pi * 2 / (Config.angelAura.rays or 12) + t
            local radius = 3.5 * r
            ray.CFrame = CFrame.new(torso.Position + Vector3.new(math.cos(a)*radius*0.5, 0.5, math.sin(a)*radius*0.5)) * CFrame.Angles(0, -a, math.rad(90))
            ray.Color = Config.angelAura.color:Lerp(Color3.new(1,1,1), 0.4)
        elseif ray and ray.Parent and ray.Name == "AngelAuraRing" then
            ray.CFrame = CFrame.new(torso.Position + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, t * 2, math.rad(90))
            ray.Color = Config.angelAura.color
            ray.Size = Vector3.new(0.1, 5, 5) * r
        end
    end
end

--// UI
local angelPage = pages.aura or pages.cosmetic
section(angelPage, "angel wings")
toggleRow(angelPage, "Angel wings", Config.angelWings.enabled, function(v)
    Config.angelWings.enabled = v
    if v then buildAngelWings() else clearAngelWings() end
end)
colorPicker(angelPage, "Angel wing color", Config.angelWings, "color", function() clearAngelWings(); buildAngelWings() end)
colorPicker(angelPage, "Angel wing color 2", Config.angelWings, "color2", function() clearAngelWings(); buildAngelWings() end)
sliderRow(angelPage, "Size", 0.5, 2, Config.angelWings.size, "x", function(v) Config.angelWings.size = v end)
toggleRow(angelPage, "Flutter", Config.angelWings.flutter, function(v) Config.angelWings.flutter = v end)
toggleRow(angelPage, "Glow", Config.angelWings.glow, function(v) Config.angelWings.glow = v end)

section(angelPage, "angel aura")
toggleRow(angelPage, "Angel aura", Config.angelAura.enabled, function(v)
    Config.angelAura.enabled = v
    if v then buildAngelAura() else clearAngelAura() end
end)
colorPicker(angelPage, "Angel aura color", Config.angelAura, "color", function() clearAngelAura(); buildAngelAura() end)
sliderRow(angelPage, "Size", 0.5, 2, Config.angelAura.size, "x", function(v) Config.angelAura.size = v end)
sliderRow(angelPage, "Rays", 6, 24, Config.angelAura.rays, "", function(v) Config.angelAura.rays = math.floor(v) end)
sliderRow(angelPage, "Spin", 0, 90, Config.angelAura.spin, " deg/s", function(v) Config.angelAura.spin = v end)
toggleRow(angelPage, "Pulse", Config.angelAura.pulse, function(v) Config.angelAura.pulse = v end)

-- updateExpansion11
local _origUpdateExpansion11 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion11 then pcall(_origUpdateExpansion11, dt) end
    updateAngelWings(dt)
    updateAngelAura(dt)
end

    buildAngelWings()
    buildAngelAura()
    print("Expansion 11 loaded: angel wings, angel aura")
end


function initExpansion12()
--// ============================================================
--// EXPANSION 12: EXTRA WEATHER (BLIZZARD, SANDSTORM, CHERRY BLOSSOM, LEAVES)
--// ============================================================

Config.extraWeather = Config.extraWeather or {
    enabled = false,
    type = 1, -- 1 blizzard, 2 sandstorm, 3 cherry blossom, 4 leaves
    intensity = 1,
    color = Color3.fromRGB(220, 230, 255),
}

local extraWeatherFolder = nil
local extraWeatherEmitters = {}

local function clearExtraWeather()
    if extraWeatherFolder then pcall(function() extraWeatherFolder:Destroy() end) end
    extraWeatherFolder = nil
    extraWeatherEmitters = {}
end

local function buildBlizzard()
    clearExtraWeather()
    if not Config.extraWeather.enabled or Config.extraWeather.type ~= 1 then return end
    extraWeatherFolder = new("Folder", { Name = "BenchBlizzard" }, fxFolder)
    local folder = extraWeatherFolder
    local part = new("Part", {
        Name = "BlizzardPart",
        Size = Vector3.new(80, 1, 80),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    local em = new("ParticleEmitter", {
        Name = "Blizzard",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 220, 255)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0.08) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.6) }),
        Lifetime = NumberRange.new(1, 2.5),
        Speed = NumberRange.new(20, 40),
        SpreadAngle = Vector2.new(30, 30),
        Acceleration = Vector3.new(-5, -2, 0),
        Rate = 300 * (Config.extraWeather.intensity or 1),
        LightEmission = 0.5,
        RotSpeed = NumberRange.new(-120, 120),
        EmissionDirection = Enum.NormalId.Bottom,
    }, part)
    extraWeatherEmitters[#extraWeatherEmitters+1] = part
    part._emitter = em
    pcall(function()
        Lighting.FogColor = Color3.fromRGB(200, 210, 230)
        Lighting.FogEnd = 60
        Lighting.Ambient = Color3.fromRGB(180, 190, 210)
    end)
end

local function buildSandstorm()
    clearExtraWeather()
    if not Config.extraWeather.enabled or Config.extraWeather.type ~= 2 then return end
    extraWeatherFolder = new("Folder", { Name = "BenchSandstorm" }, fxFolder)
    local folder = extraWeatherFolder
    local part = new("Part", {
        Name = "SandstormPart",
        Size = Vector3.new(80, 1, 80),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    local em = new("ParticleEmitter", {
        Name = "Sandstorm",
        Texture = "rbxasset://textures/particles/smoke_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(220, 180, 120), Color3.fromRGB(180, 140, 90)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 4) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.8) }),
        Lifetime = NumberRange.new(2, 4),
        Speed = NumberRange.new(15, 30),
        SpreadAngle = Vector2.new(40, 40),
        Acceleration = Vector3.new(-8, -1, 0),
        Rate = 150 * (Config.extraWeather.intensity or 1),
        LightEmission = 0.1,
        RotSpeed = NumberRange.new(-20, 20),
        EmissionDirection = Enum.NormalId.Bottom,
    }, part)
    extraWeatherEmitters[#extraWeatherEmitters+1] = part
    part._emitter = em
    pcall(function()
        Lighting.FogColor = Color3.fromRGB(200, 170, 120)
        Lighting.FogEnd = 50
        Lighting.Ambient = Color3.fromRGB(180, 150, 100)
        Lighting.ExposureCompensation = 0.8
    end)
end

local function buildCherryBlossom()
    clearExtraWeather()
    if not Config.extraWeather.enabled or Config.extraWeather.type ~= 3 then return end
    extraWeatherFolder = new("Folder", { Name = "BenchCherry" }, fxFolder)
    local folder = extraWeatherFolder
    local part = new("Part", {
        Name = "CherryPart",
        Size = Vector3.new(80, 1, 80),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    local em = new("ParticleEmitter", {
        Name = "CherryBlossom",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(255, 180, 200), Color3.fromRGB(255, 120, 160)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0.15) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.6) }),
        Lifetime = NumberRange.new(3, 6),
        Speed = NumberRange.new(1, 3),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(1, -0.8, 0.5),
        Rate = 40 * (Config.extraWeather.intensity or 1),
        LightEmission = 0.4,
        RotSpeed = NumberRange.new(-60, 60),
        EmissionDirection = Enum.NormalId.Top,
    }, part)
    extraWeatherEmitters[#extraWeatherEmitters+1] = part
    part._emitter = em
    pcall(function()
        Lighting.Ambient = Color3.fromRGB(200, 180, 190)
        Lighting.OutdoorAmbient = Color3.fromRGB(230, 200, 210)
        Lighting.FogColor = Color3.fromRGB(240, 220, 225)
        Lighting.FogEnd = 200
    end)
end

local function buildLeaves()
    clearExtraWeather()
    if not Config.extraWeather.enabled or Config.extraWeather.type ~= 4 then return end
    extraWeatherFolder = new("Folder", { Name = "BenchLeaves" }, fxFolder)
    local folder = extraWeatherFolder
    local part = new("Part", {
        Name = "LeavesPart",
        Size = Vector3.new(80, 1, 80),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, folder)
    local em = new("ParticleEmitter", {
        Name = "Leaves",
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Color = ColorSequence.new(Color3.fromRGB(180, 120, 40), Color3.fromRGB(120, 80, 20)),
        Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.2) }),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.7) }),
        Lifetime = NumberRange.new(3, 6),
        Speed = NumberRange.new(1, 4),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(2, -1, 1),
        Rate = 30 * (Config.extraWeather.intensity or 1),
        LightEmission = 0.2,
        RotSpeed = NumberRange.new(-90, 90),
        EmissionDirection = Enum.NormalId.Top,
    }, part)
    extraWeatherEmitters[#extraWeatherEmitters+1] = part
    part._emitter = em
    pcall(function()
        Lighting.Ambient = Color3.fromRGB(160, 130, 90)
        Lighting.OutdoorAmbient = Color3.fromRGB(190, 160, 120)
        Lighting.FogColor = Color3.fromRGB(200, 180, 140)
        Lighting.FogEnd = 180
    end)
end

local function buildExtraWeather()
    clearExtraWeather()
    if not Config.extraWeather.enabled then return end
    local t = Config.extraWeather.type
    if t == 1 then buildBlizzard()
    elseif t == 2 then buildSandstorm()
    elseif t == 3 then buildCherryBlossom()
    elseif t == 4 then buildLeaves()
    end
end

local function updateExtraWeather(dt)
    if not Config.extraWeather.enabled then
        clearExtraWeather()
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    for _, part in ipairs(extraWeatherEmitters) do
        if part and part.Parent then
            part.CFrame = CFrame.new(cam.CFrame.Position.X, cam.CFrame.Position.Y + 20, cam.CFrame.Position.Z)
        end
    end
end

--// UI
local ewPage = pages.render or pages.gui
section(ewPage, "extra weather")
toggleRow(ewPage, "Extra weather", Config.extraWeather.enabled, function(v)
    Config.extraWeather.enabled = v
    if v then buildExtraWeather() else clearExtraWeather() end
end)
cycleRow(ewPage, "Extra weather type", { "Blizzard", "Sandstorm", "Cherry Blossom", "Leaves" }, Config.extraWeather.type, function(i)
    Config.extraWeather.type = i
    buildExtraWeather()
end)
sliderRow(ewPage, "Intensity", 0.2, 3, Config.extraWeather.intensity, "x", function(v) Config.extraWeather.intensity = v end)
colorPicker(ewPage, "Weather color", Config.extraWeather, "color", function() buildExtraWeather() end)
note(ewPage, "Blizzard: tuyet bao. Sandstorm: bao cat. Cherry blossom: hoa anh dao. Leaves: la roi.", 34)

-- updateExpansion12
local _origUpdateExpansion12 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion12 then pcall(_origUpdateExpansion12, dt) end
    updateExtraWeather(dt)
end

    if Config.extraWeather.enabled then buildExtraWeather() end
    print("Expansion 12 loaded: blizzard, sandstorm, cherry blossom, leaves")
end

function initExpansion13()

--// ============================================================
--// EXPANSION 13: COSMETIC PRESET CATALOG (300 presets) + GENERIC RENDERER
--// ============================================================

Config.presetSystem = Config.presetSystem or {
    enabled = false,
    selected = 1,
    size = 1,
    spin = 60,
    rainbow = false,
    color = Color3.fromRGB(200, 200, 255),
    glow = true,
    particles = true,
}

local COSMETIC_PRESETS = {
    [1] = {
        name = "Preset 1",
        category = 5,
        color = Color3.fromRGB(52, 226, 134),
        color2 = Color3.fromRGB(98, 57, 244),
        accent = Color3.fromRGB(253, 39, 127),
        rings = 4,
        beams = 5,
        spikes = 5,
        particles = 3,
        size = 0.9,
        spin = 172,
        glow = 1.21,
        trans = 0.58,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.43,
        rarity = 7,
        unlocked = false,
    },
    [2] = {
        name = "Preset 2",
        category = 3,
        color = Color3.fromRGB(144, 56, 41),
        color2 = Color3.fromRGB(53, 200, 66),
        accent = Color3.fromRGB(62, 232, 35),
        rings = 3,
        beams = 7,
        spikes = 4,
        particles = 30,
        size = 2.59,
        spin = 156,
        glow = 0.82,
        trans = 0.65,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 1.91,
        rarity = 6,
        unlocked = false,
    },
    [3] = {
        name = "Preset 3",
        category = 4,
        color = Color3.fromRGB(195, 161, 141),
        color2 = Color3.fromRGB(205, 167, 193),
        accent = Color3.fromRGB(233, 200, 182),
        rings = 4,
        beams = 6,
        spikes = 5,
        particles = 32,
        size = 0.58,
        spin = 330,
        glow = 0.53,
        trans = 0.67,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 1.34,
        rarity = 7,
        unlocked = true,
    },
    [4] = {
        name = "Preset 4",
        category = 6,
        color = Color3.fromRGB(129, 176, 229),
        color2 = Color3.fromRGB(116, 34, 78),
        accent = Color3.fromRGB(180, 52, 242),
        rings = 2,
        beams = 0,
        spikes = 5,
        particles = 14,
        size = 1.51,
        spin = 256,
        glow = 1.5,
        trans = 0.73,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.07,
        rarity = 4,
        unlocked = true,
    },
    [5] = {
        name = "Preset 5",
        category = 4,
        color = Color3.fromRGB(69, 167, 143),
        color2 = Color3.fromRGB(126, 222, 148),
        accent = Color3.fromRGB(41, 32, 64),
        rings = 1,
        beams = 0,
        spikes = 4,
        particles = 22,
        size = 2.21,
        spin = 222,
        glow = 1.34,
        trans = 0.05,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 0.72,
        rarity = 7,
        unlocked = true,
    },
    [6] = {
        name = "Preset 6",
        category = 4,
        color = Color3.fromRGB(126, 48, 169),
        color2 = Color3.fromRGB(207, 192, 133),
        accent = Color3.fromRGB(37, 112, 97),
        rings = 0,
        beams = 8,
        spikes = 5,
        particles = 26,
        size = 1.37,
        spin = 327,
        glow = 1.34,
        trans = 0.17,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 2.2,
        rarity = 6,
        unlocked = true,
    },
    [7] = {
        name = "Preset 7",
        category = 2,
        color = Color3.fromRGB(241, 255, 190),
        color2 = Color3.fromRGB(44, 224, 162),
        accent = Color3.fromRGB(129, 167, 108),
        rings = 5,
        beams = 4,
        spikes = 12,
        particles = 24,
        size = 1.42,
        spin = 273,
        glow = 1.95,
        trans = 0.44,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 0.66,
        rarity = 3,
        unlocked = true,
    },
    [8] = {
        name = "Preset 8",
        category = 4,
        color = Color3.fromRGB(145, 252, 219),
        color2 = Color3.fromRGB(219, 214, 212),
        accent = Color3.fromRGB(201, 145, 107),
        rings = 6,
        beams = 0,
        spikes = 2,
        particles = 33,
        size = 1.31,
        spin = 264,
        glow = 1.13,
        trans = 0.15,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 1.06,
        rarity = 6,
        unlocked = false,
    },
    [9] = {
        name = "Preset 9",
        category = 5,
        color = Color3.fromRGB(92, 82, 112),
        color2 = Color3.fromRGB(97, 131, 41),
        accent = Color3.fromRGB(158, 50, 80),
        rings = 1,
        beams = 0,
        spikes = 3,
        particles = 17,
        size = 1.91,
        spin = 43,
        glow = 1.28,
        trans = 0.11,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 2.75,
        rarity = 8,
        unlocked = true,
    },
    [10] = {
        name = "Preset 10",
        category = 2,
        color = Color3.fromRGB(95, 212, 243),
        color2 = Color3.fromRGB(242, 177, 251),
        accent = Color3.fromRGB(154, 117, 131),
        rings = 6,
        beams = 8,
        spikes = 2,
        particles = 39,
        size = 2.09,
        spin = 307,
        glow = 1.3,
        trans = 0.42,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 2.65,
        rarity = 6,
        unlocked = true,
    },
    [11] = {
        name = "Preset 11",
        category = 2,
        color = Color3.fromRGB(110, 121, 85),
        color2 = Color3.fromRGB(227, 144, 117),
        accent = Color3.fromRGB(237, 222, 79),
        rings = 3,
        beams = 0,
        spikes = 6,
        particles = 24,
        size = 1.75,
        spin = 89,
        glow = 1.74,
        trans = 0.33,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 1.16,
        rarity = 6,
        unlocked = false,
    },
    [12] = {
        name = "Preset 12",
        category = 2,
        color = Color3.fromRGB(180, 129, 106),
        color2 = Color3.fromRGB(57, 149, 176),
        accent = Color3.fromRGB(225, 210, 113),
        rings = 5,
        beams = 7,
        spikes = 4,
        particles = 28,
        size = 1.91,
        spin = 176,
        glow = 0.65,
        trans = 0.57,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 0.96,
        rarity = 1,
        unlocked = true,
    },
    [13] = {
        name = "Preset 13",
        category = 3,
        color = Color3.fromRGB(63, 152, 166),
        color2 = Color3.fromRGB(40, 150, 168),
        accent = Color3.fromRGB(66, 113, 252),
        rings = 1,
        beams = 0,
        spikes = 7,
        particles = 32,
        size = 2.75,
        spin = 307,
        glow = 1.59,
        trans = 0.27,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 1.07,
        rarity = 2,
        unlocked = true,
    },
    [14] = {
        name = "Preset 14",
        category = 2,
        color = Color3.fromRGB(136, 121, 138),
        color2 = Color3.fromRGB(41, 185, 33),
        accent = Color3.fromRGB(157, 202, 72),
        rings = 0,
        beams = 4,
        spikes = 8,
        particles = 10,
        size = 2.41,
        spin = 271,
        glow = 1.71,
        trans = 0.28,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 0.73,
        rarity = 8,
        unlocked = true,
    },
    [15] = {
        name = "Preset 15",
        category = 4,
        color = Color3.fromRGB(236, 79, 163),
        color2 = Color3.fromRGB(47, 192, 130),
        accent = Color3.fromRGB(134, 234, 232),
        rings = 0,
        beams = 0,
        spikes = 9,
        particles = 27,
        size = 2.4,
        spin = 223,
        glow = 1.13,
        trans = 0.17,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.94,
        rarity = 1,
        unlocked = false,
    },
    [16] = {
        name = "Preset 16",
        category = 2,
        color = Color3.fromRGB(133, 36, 32),
        color2 = Color3.fromRGB(135, 197, 112),
        accent = Color3.fromRGB(170, 37, 40),
        rings = 5,
        beams = 6,
        spikes = 11,
        particles = 18,
        size = 2.82,
        spin = 155,
        glow = 0.4,
        trans = 0.55,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 2.37,
        rarity = 3,
        unlocked = true,
    },
    [17] = {
        name = "Preset 17",
        category = 1,
        color = Color3.fromRGB(160, 199, 141),
        color2 = Color3.fromRGB(130, 173, 78),
        accent = Color3.fromRGB(129, 49, 157),
        rings = 2,
        beams = 2,
        spikes = 7,
        particles = 6,
        size = 0.81,
        spin = 235,
        glow = 1.87,
        trans = 0.31,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 1.22,
        rarity = 4,
        unlocked = true,
    },
    [18] = {
        name = "Preset 18",
        category = 6,
        color = Color3.fromRGB(160, 242, 222),
        color2 = Color3.fromRGB(54, 181, 200),
        accent = Color3.fromRGB(113, 218, 51),
        rings = 1,
        beams = 6,
        spikes = 2,
        particles = 26,
        size = 0.82,
        spin = 243,
        glow = 0.45,
        trans = 0.7,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 0.75,
        rarity = 4,
        unlocked = true,
    },
    [19] = {
        name = "Preset 19",
        category = 2,
        color = Color3.fromRGB(199, 133, 45),
        color2 = Color3.fromRGB(44, 68, 59),
        accent = Color3.fromRGB(148, 208, 53),
        rings = 5,
        beams = 0,
        spikes = 5,
        particles = 28,
        size = 2.89,
        spin = 105,
        glow = 1.67,
        trans = 0.23,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 0.72,
        rarity = 1,
        unlocked = false,
    },
    [20] = {
        name = "Preset 20",
        category = 2,
        color = Color3.fromRGB(118, 231, 88),
        color2 = Color3.fromRGB(238, 45, 44),
        accent = Color3.fromRGB(170, 46, 58),
        rings = 2,
        beams = 3,
        spikes = 2,
        particles = 35,
        size = 2.48,
        spin = 309,
        glow = 1.81,
        trans = 0.53,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 1.89,
        rarity = 6,
        unlocked = true,
    },
    [21] = {
        name = "Preset 21",
        category = 3,
        color = Color3.fromRGB(254, 38, 184),
        color2 = Color3.fromRGB(104, 119, 110),
        accent = Color3.fromRGB(206, 245, 30),
        rings = 4,
        beams = 0,
        spikes = 10,
        particles = 18,
        size = 0.7,
        spin = 94,
        glow = 1.3,
        trans = 0.38,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 2.36,
        rarity = 4,
        unlocked = true,
    },
    [22] = {
        name = "Preset 22",
        category = 5,
        color = Color3.fromRGB(79, 82, 214),
        color2 = Color3.fromRGB(121, 139, 229),
        accent = Color3.fromRGB(153, 102, 197),
        rings = 4,
        beams = 2,
        spikes = 6,
        particles = 1,
        size = 1.15,
        spin = 15,
        glow = 1.58,
        trans = 0.73,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 0.75,
        rarity = 2,
        unlocked = false,
    },
    [23] = {
        name = "Preset 23",
        category = 5,
        color = Color3.fromRGB(48, 122, 44),
        color2 = Color3.fromRGB(95, 122, 63),
        accent = Color3.fromRGB(94, 135, 53),
        rings = 2,
        beams = 8,
        spikes = 12,
        particles = 35,
        size = 2.66,
        spin = 341,
        glow = 1.16,
        trans = 0.78,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.09,
        rarity = 5,
        unlocked = true,
    },
    [24] = {
        name = "Preset 24",
        category = 3,
        color = Color3.fromRGB(53, 244, 58),
        color2 = Color3.fromRGB(188, 55, 226),
        accent = Color3.fromRGB(142, 244, 129),
        rings = 5,
        beams = 2,
        spikes = 2,
        particles = 24,
        size = 0.5,
        spin = 107,
        glow = 0.63,
        trans = 0.05,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 0.71,
        rarity = 5,
        unlocked = true,
    },
    [25] = {
        name = "Preset 25",
        category = 4,
        color = Color3.fromRGB(129, 241, 108),
        color2 = Color3.fromRGB(46, 253, 36),
        accent = Color3.fromRGB(61, 232, 175),
        rings = 2,
        beams = 0,
        spikes = 10,
        particles = 34,
        size = 2.29,
        spin = 158,
        glow = 0.76,
        trans = 0.46,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 1.27,
        rarity = 4,
        unlocked = true,
    },
    [26] = {
        name = "Preset 26",
        category = 5,
        color = Color3.fromRGB(138, 46, 251),
        color2 = Color3.fromRGB(234, 234, 69),
        accent = Color3.fromRGB(73, 200, 42),
        rings = 1,
        beams = 1,
        spikes = 7,
        particles = 37,
        size = 2.91,
        spin = 205,
        glow = 1.22,
        trans = 0.66,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 1.41,
        rarity = 4,
        unlocked = false,
    },
    [27] = {
        name = "Preset 27",
        category = 6,
        color = Color3.fromRGB(166, 109, 209),
        color2 = Color3.fromRGB(37, 83, 202),
        accent = Color3.fromRGB(39, 69, 248),
        rings = 4,
        beams = 1,
        spikes = 11,
        particles = 3,
        size = 2.59,
        spin = 241,
        glow = 1.31,
        trans = 0.3,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 2.94,
        rarity = 2,
        unlocked = false,
    },
    [28] = {
        name = "Preset 28",
        category = 3,
        color = Color3.fromRGB(198, 235, 194),
        color2 = Color3.fromRGB(64, 230, 210),
        accent = Color3.fromRGB(199, 179, 107),
        rings = 4,
        beams = 6,
        spikes = 11,
        particles = 16,
        size = 1.21,
        spin = 94,
        glow = 1.16,
        trans = 0.68,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.01,
        rarity = 3,
        unlocked = true,
    },
    [29] = {
        name = "Preset 29",
        category = 5,
        color = Color3.fromRGB(199, 183, 55),
        color2 = Color3.fromRGB(146, 197, 93),
        accent = Color3.fromRGB(190, 234, 241),
        rings = 3,
        beams = 0,
        spikes = 5,
        particles = 18,
        size = 2.52,
        spin = 238,
        glow = 0.87,
        trans = 0.61,
        material = 3,
        shape = 1,
        trail = false,
        pulse = 1.44,
        rarity = 2,
        unlocked = true,
    },
    [30] = {
        name = "Preset 30",
        category = 4,
        color = Color3.fromRGB(137, 199, 75),
        color2 = Color3.fromRGB(56, 198, 188),
        accent = Color3.fromRGB(48, 89, 176),
        rings = 1,
        beams = 8,
        spikes = 10,
        particles = 6,
        size = 2.41,
        spin = 249,
        glow = 1.88,
        trans = 0.62,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 2.01,
        rarity = 7,
        unlocked = true,
    },
    [31] = {
        name = "Preset 31",
        category = 6,
        color = Color3.fromRGB(196, 98, 116),
        color2 = Color3.fromRGB(203, 153, 75),
        accent = Color3.fromRGB(90, 56, 216),
        rings = 6,
        beams = 0,
        spikes = 11,
        particles = 33,
        size = 2.28,
        spin = 73,
        glow = 0.86,
        trans = 0.08,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 2.21,
        rarity = 3,
        unlocked = true,
    },
    [32] = {
        name = "Preset 32",
        category = 2,
        color = Color3.fromRGB(160, 197, 76),
        color2 = Color3.fromRGB(227, 154, 158),
        accent = Color3.fromRGB(201, 31, 150),
        rings = 2,
        beams = 5,
        spikes = 10,
        particles = 32,
        size = 2.1,
        spin = 115,
        glow = 0.32,
        trans = 0.61,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 2.09,
        rarity = 7,
        unlocked = true,
    },
    [33] = {
        name = "Preset 33",
        category = 2,
        color = Color3.fromRGB(143, 148, 33),
        color2 = Color3.fromRGB(58, 39, 212),
        accent = Color3.fromRGB(120, 123, 112),
        rings = 5,
        beams = 8,
        spikes = 11,
        particles = 35,
        size = 1.69,
        spin = 301,
        glow = 1.45,
        trans = 0.55,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 1.62,
        rarity = 8,
        unlocked = true,
    },
    [34] = {
        name = "Preset 34",
        category = 3,
        color = Color3.fromRGB(119, 196, 62),
        color2 = Color3.fromRGB(98, 121, 169),
        accent = Color3.fromRGB(109, 202, 48),
        rings = 1,
        beams = 0,
        spikes = 1,
        particles = 35,
        size = 0.82,
        spin = 264,
        glow = 0.22,
        trans = 0.41,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 0.66,
        rarity = 4,
        unlocked = false,
    },
    [35] = {
        name = "Preset 35",
        category = 4,
        color = Color3.fromRGB(208, 136, 218),
        color2 = Color3.fromRGB(155, 59, 131),
        accent = Color3.fromRGB(48, 121, 160),
        rings = 0,
        beams = 3,
        spikes = 4,
        particles = 5,
        size = 2.23,
        spin = 188,
        glow = 0.51,
        trans = 0.11,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 2.14,
        rarity = 8,
        unlocked = true,
    },
    [36] = {
        name = "Preset 36",
        category = 4,
        color = Color3.fromRGB(144, 212, 40),
        color2 = Color3.fromRGB(136, 43, 54),
        accent = Color3.fromRGB(106, 159, 130),
        rings = 6,
        beams = 5,
        spikes = 5,
        particles = 22,
        size = 0.66,
        spin = 310,
        glow = 0.53,
        trans = 0.07,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.56,
        rarity = 5,
        unlocked = true,
    },
    [37] = {
        name = "Preset 37",
        category = 5,
        color = Color3.fromRGB(111, 184, 150),
        color2 = Color3.fromRGB(122, 87, 166),
        accent = Color3.fromRGB(223, 251, 38),
        rings = 3,
        beams = 2,
        spikes = 3,
        particles = 21,
        size = 1.1,
        spin = 243,
        glow = 1.2,
        trans = 0.69,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 2.47,
        rarity = 8,
        unlocked = true,
    },
    [38] = {
        name = "Preset 38",
        category = 1,
        color = Color3.fromRGB(99, 141, 214),
        color2 = Color3.fromRGB(105, 50, 196),
        accent = Color3.fromRGB(130, 251, 149),
        rings = 6,
        beams = 5,
        spikes = 6,
        particles = 36,
        size = 1.91,
        spin = 271,
        glow = 0.43,
        trans = 0.63,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 1.77,
        rarity = 5,
        unlocked = true,
    },
    [39] = {
        name = "Preset 39",
        category = 4,
        color = Color3.fromRGB(74, 163, 90),
        color2 = Color3.fromRGB(208, 136, 236),
        accent = Color3.fromRGB(218, 51, 179),
        rings = 4,
        beams = 1,
        spikes = 5,
        particles = 29,
        size = 2.24,
        spin = 69,
        glow = 1.98,
        trans = 0.31,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.5,
        rarity = 7,
        unlocked = false,
    },
    [40] = {
        name = "Preset 40",
        category = 1,
        color = Color3.fromRGB(187, 89, 186),
        color2 = Color3.fromRGB(239, 80, 105),
        accent = Color3.fromRGB(78, 180, 182),
        rings = 6,
        beams = 4,
        spikes = 12,
        particles = 12,
        size = 2.03,
        spin = 13,
        glow = 0.53,
        trans = 0.63,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 1.11,
        rarity = 6,
        unlocked = false,
    },
    [41] = {
        name = "Preset 41",
        category = 2,
        color = Color3.fromRGB(148, 141, 74),
        color2 = Color3.fromRGB(54, 172, 164),
        accent = Color3.fromRGB(42, 185, 198),
        rings = 5,
        beams = 1,
        spikes = 6,
        particles = 9,
        size = 1.09,
        spin = 157,
        glow = 0.51,
        trans = 0.62,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 0.56,
        rarity = 8,
        unlocked = true,
    },
    [42] = {
        name = "Preset 42",
        category = 4,
        color = Color3.fromRGB(183, 70, 175),
        color2 = Color3.fromRGB(66, 79, 88),
        accent = Color3.fromRGB(106, 220, 202),
        rings = 4,
        beams = 2,
        spikes = 10,
        particles = 37,
        size = 2.26,
        spin = 101,
        glow = 0.49,
        trans = 0.18,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 1.26,
        rarity = 3,
        unlocked = true,
    },
    [43] = {
        name = "Preset 43",
        category = 5,
        color = Color3.fromRGB(226, 190, 201),
        color2 = Color3.fromRGB(133, 89, 171),
        accent = Color3.fromRGB(193, 234, 89),
        rings = 3,
        beams = 1,
        spikes = 12,
        particles = 17,
        size = 1.13,
        spin = 152,
        glow = 0.68,
        trans = 0.77,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 2.28,
        rarity = 2,
        unlocked = true,
    },
    [44] = {
        name = "Preset 44",
        category = 3,
        color = Color3.fromRGB(154, 48, 77),
        color2 = Color3.fromRGB(149, 112, 159),
        accent = Color3.fromRGB(48, 141, 169),
        rings = 0,
        beams = 7,
        spikes = 10,
        particles = 1,
        size = 0.85,
        spin = 171,
        glow = 0.43,
        trans = 0.66,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 1.74,
        rarity = 6,
        unlocked = true,
    },
    [45] = {
        name = "Preset 45",
        category = 6,
        color = Color3.fromRGB(121, 209, 95),
        color2 = Color3.fromRGB(98, 176, 164),
        accent = Color3.fromRGB(53, 56, 32),
        rings = 5,
        beams = 5,
        spikes = 5,
        particles = 28,
        size = 1.62,
        spin = 77,
        glow = 0.52,
        trans = 0.18,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 2.39,
        rarity = 4,
        unlocked = true,
    },
    [46] = {
        name = "Preset 46",
        category = 5,
        color = Color3.fromRGB(126, 71, 96),
        color2 = Color3.fromRGB(176, 123, 243),
        accent = Color3.fromRGB(255, 226, 131),
        rings = 5,
        beams = 6,
        spikes = 10,
        particles = 0,
        size = 2.27,
        spin = 118,
        glow = 1.97,
        trans = 0.22,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 1.36,
        rarity = 6,
        unlocked = true,
    },
    [47] = {
        name = "Preset 47",
        category = 3,
        color = Color3.fromRGB(149, 116, 146),
        color2 = Color3.fromRGB(201, 43, 90),
        accent = Color3.fromRGB(35, 96, 64),
        rings = 1,
        beams = 7,
        spikes = 2,
        particles = 10,
        size = 1.1,
        spin = 64,
        glow = 0.51,
        trans = 0.26,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 1.45,
        rarity = 7,
        unlocked = false,
    },
    [48] = {
        name = "Preset 48",
        category = 6,
        color = Color3.fromRGB(199, 113, 233),
        color2 = Color3.fromRGB(64, 49, 89),
        accent = Color3.fromRGB(219, 226, 142),
        rings = 2,
        beams = 1,
        spikes = 5,
        particles = 10,
        size = 2.91,
        spin = 142,
        glow = 1.89,
        trans = 0.39,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 1.1,
        rarity = 8,
        unlocked = true,
    },
    [49] = {
        name = "Preset 49",
        category = 2,
        color = Color3.fromRGB(162, 156, 40),
        color2 = Color3.fromRGB(249, 189, 244),
        accent = Color3.fromRGB(189, 231, 125),
        rings = 1,
        beams = 3,
        spikes = 0,
        particles = 4,
        size = 0.68,
        spin = 275,
        glow = 1.11,
        trans = 0.45,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 0.98,
        rarity = 7,
        unlocked = true,
    },
    [50] = {
        name = "Preset 50",
        category = 2,
        color = Color3.fromRGB(162, 189, 84),
        color2 = Color3.fromRGB(241, 79, 38),
        accent = Color3.fromRGB(199, 203, 162),
        rings = 5,
        beams = 4,
        spikes = 4,
        particles = 30,
        size = 1.22,
        spin = 275,
        glow = 1.67,
        trans = 0.29,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 1.43,
        rarity = 4,
        unlocked = true,
    },
    [51] = {
        name = "Preset 51",
        category = 5,
        color = Color3.fromRGB(142, 248, 44),
        color2 = Color3.fromRGB(212, 222, 35),
        accent = Color3.fromRGB(124, 187, 224),
        rings = 0,
        beams = 6,
        spikes = 11,
        particles = 21,
        size = 2.14,
        spin = 87,
        glow = 1.34,
        trans = 0.67,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.61,
        rarity = 5,
        unlocked = false,
    },
    [52] = {
        name = "Preset 52",
        category = 5,
        color = Color3.fromRGB(153, 179, 209),
        color2 = Color3.fromRGB(226, 203, 95),
        accent = Color3.fromRGB(190, 154, 124),
        rings = 4,
        beams = 5,
        spikes = 2,
        particles = 29,
        size = 1.74,
        spin = 33,
        glow = 1.36,
        trans = 0.16,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 1.4,
        rarity = 8,
        unlocked = true,
    },
    [53] = {
        name = "Preset 53",
        category = 2,
        color = Color3.fromRGB(36, 83, 196),
        color2 = Color3.fromRGB(88, 73, 253),
        accent = Color3.fromRGB(187, 62, 97),
        rings = 3,
        beams = 2,
        spikes = 9,
        particles = 32,
        size = 1.46,
        spin = 97,
        glow = 1.86,
        trans = 0.1,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 0.63,
        rarity = 8,
        unlocked = true,
    },
    [54] = {
        name = "Preset 54",
        category = 6,
        color = Color3.fromRGB(130, 131, 173),
        color2 = Color3.fromRGB(46, 167, 109),
        accent = Color3.fromRGB(196, 228, 127),
        rings = 1,
        beams = 6,
        spikes = 2,
        particles = 20,
        size = 1.06,
        spin = 274,
        glow = 1.5,
        trans = 0.49,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.1,
        rarity = 8,
        unlocked = true,
    },
    [55] = {
        name = "Preset 55",
        category = 6,
        color = Color3.fromRGB(34, 157, 34),
        color2 = Color3.fromRGB(189, 207, 44),
        accent = Color3.fromRGB(132, 46, 71),
        rings = 0,
        beams = 2,
        spikes = 5,
        particles = 12,
        size = 2.7,
        spin = 123,
        glow = 0.54,
        trans = 0.23,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 1.04,
        rarity = 6,
        unlocked = true,
    },
    [56] = {
        name = "Preset 56",
        category = 4,
        color = Color3.fromRGB(218, 157, 219),
        color2 = Color3.fromRGB(152, 178, 201),
        accent = Color3.fromRGB(189, 90, 59),
        rings = 0,
        beams = 7,
        spikes = 1,
        particles = 22,
        size = 2.62,
        spin = 338,
        glow = 1.78,
        trans = 0.16,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 2.55,
        rarity = 3,
        unlocked = false,
    },
    [57] = {
        name = "Preset 57",
        category = 1,
        color = Color3.fromRGB(51, 252, 98),
        color2 = Color3.fromRGB(226, 189, 108),
        accent = Color3.fromRGB(54, 91, 90),
        rings = 5,
        beams = 4,
        spikes = 5,
        particles = 23,
        size = 2.93,
        spin = 59,
        glow = 0.63,
        trans = 0.74,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.27,
        rarity = 2,
        unlocked = true,
    },
    [58] = {
        name = "Preset 58",
        category = 5,
        color = Color3.fromRGB(196, 232, 162),
        color2 = Color3.fromRGB(131, 92, 124),
        accent = Color3.fromRGB(247, 115, 149),
        rings = 1,
        beams = 8,
        spikes = 6,
        particles = 31,
        size = 0.6,
        spin = 28,
        glow = 1.71,
        trans = 0.13,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 2.6,
        rarity = 1,
        unlocked = true,
    },
    [59] = {
        name = "Preset 59",
        category = 2,
        color = Color3.fromRGB(82, 118, 216),
        color2 = Color3.fromRGB(69, 63, 208),
        accent = Color3.fromRGB(249, 255, 175),
        rings = 4,
        beams = 4,
        spikes = 4,
        particles = 4,
        size = 2.83,
        spin = 228,
        glow = 0.23,
        trans = 0.12,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 2.32,
        rarity = 8,
        unlocked = true,
    },
    [60] = {
        name = "Preset 60",
        category = 6,
        color = Color3.fromRGB(201, 65, 230),
        color2 = Color3.fromRGB(189, 167, 182),
        accent = Color3.fromRGB(187, 109, 166),
        rings = 4,
        beams = 5,
        spikes = 7,
        particles = 40,
        size = 2.11,
        spin = 294,
        glow = 1.89,
        trans = 0.18,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 0.68,
        rarity = 8,
        unlocked = true,
    },
    [61] = {
        name = "Preset 61",
        category = 6,
        color = Color3.fromRGB(131, 90, 209),
        color2 = Color3.fromRGB(129, 109, 112),
        accent = Color3.fromRGB(167, 224, 166),
        rings = 2,
        beams = 8,
        spikes = 9,
        particles = 35,
        size = 2.33,
        spin = 270,
        glow = 0.39,
        trans = 0.56,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 0.85,
        rarity = 8,
        unlocked = true,
    },
    [62] = {
        name = "Preset 62",
        category = 5,
        color = Color3.fromRGB(254, 100, 65),
        color2 = Color3.fromRGB(235, 93, 51),
        accent = Color3.fromRGB(55, 186, 244),
        rings = 2,
        beams = 5,
        spikes = 2,
        particles = 20,
        size = 2.82,
        spin = 223,
        glow = 0.73,
        trans = 0.24,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 1.56,
        rarity = 1,
        unlocked = false,
    },
    [63] = {
        name = "Preset 63",
        category = 6,
        color = Color3.fromRGB(105, 148, 201),
        color2 = Color3.fromRGB(168, 85, 146),
        accent = Color3.fromRGB(48, 83, 85),
        rings = 1,
        beams = 8,
        spikes = 10,
        particles = 19,
        size = 0.83,
        spin = 94,
        glow = 0.71,
        trans = 0.35,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 2.54,
        rarity = 3,
        unlocked = false,
    },
    [64] = {
        name = "Preset 64",
        category = 3,
        color = Color3.fromRGB(31, 249, 213),
        color2 = Color3.fromRGB(86, 142, 141),
        accent = Color3.fromRGB(73, 238, 105),
        rings = 2,
        beams = 0,
        spikes = 11,
        particles = 15,
        size = 2.95,
        spin = 226,
        glow = 0.61,
        trans = 0.69,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 0.86,
        rarity = 7,
        unlocked = true,
    },
    [65] = {
        name = "Preset 65",
        category = 5,
        color = Color3.fromRGB(242, 177, 46),
        color2 = Color3.fromRGB(79, 225, 147),
        accent = Color3.fromRGB(242, 73, 35),
        rings = 1,
        beams = 1,
        spikes = 2,
        particles = 11,
        size = 2.91,
        spin = 283,
        glow = 1.74,
        trans = 0.74,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.11,
        rarity = 8,
        unlocked = true,
    },
    [66] = {
        name = "Preset 66",
        category = 4,
        color = Color3.fromRGB(227, 244, 164),
        color2 = Color3.fromRGB(161, 121, 76),
        accent = Color3.fromRGB(207, 137, 253),
        rings = 0,
        beams = 0,
        spikes = 11,
        particles = 38,
        size = 1.14,
        spin = 325,
        glow = 0.89,
        trans = 0.52,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 1.0,
        rarity = 5,
        unlocked = true,
    },
    [67] = {
        name = "Preset 67",
        category = 6,
        color = Color3.fromRGB(133, 247, 65),
        color2 = Color3.fromRGB(110, 186, 157),
        accent = Color3.fromRGB(230, 167, 147),
        rings = 2,
        beams = 2,
        spikes = 12,
        particles = 7,
        size = 2.42,
        spin = 299,
        glow = 1.05,
        trans = 0.29,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 2.31,
        rarity = 4,
        unlocked = false,
    },
    [68] = {
        name = "Preset 68",
        category = 4,
        color = Color3.fromRGB(199, 134, 39),
        color2 = Color3.fromRGB(225, 247, 223),
        accent = Color3.fromRGB(210, 240, 182),
        rings = 3,
        beams = 3,
        spikes = 3,
        particles = 24,
        size = 0.8,
        spin = 282,
        glow = 1.29,
        trans = 0.31,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 1.81,
        rarity = 4,
        unlocked = false,
    },
    [69] = {
        name = "Preset 69",
        category = 5,
        color = Color3.fromRGB(223, 198, 221),
        color2 = Color3.fromRGB(203, 77, 179),
        accent = Color3.fromRGB(56, 31, 109),
        rings = 2,
        beams = 6,
        spikes = 10,
        particles = 5,
        size = 0.54,
        spin = 341,
        glow = 0.91,
        trans = 0.78,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.67,
        rarity = 8,
        unlocked = true,
    },
    [70] = {
        name = "Preset 70",
        category = 1,
        color = Color3.fromRGB(228, 76, 53),
        color2 = Color3.fromRGB(140, 202, 52),
        accent = Color3.fromRGB(122, 82, 217),
        rings = 5,
        beams = 0,
        spikes = 6,
        particles = 11,
        size = 2.02,
        spin = 51,
        glow = 0.6,
        trans = 0.55,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.84,
        rarity = 8,
        unlocked = true,
    },
    [71] = {
        name = "Preset 71",
        category = 3,
        color = Color3.fromRGB(107, 103, 102),
        color2 = Color3.fromRGB(129, 37, 197),
        accent = Color3.fromRGB(46, 168, 45),
        rings = 5,
        beams = 1,
        spikes = 4,
        particles = 4,
        size = 1.85,
        spin = 22,
        glow = 1.16,
        trans = 0.73,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 1.21,
        rarity = 6,
        unlocked = true,
    },
    [72] = {
        name = "Preset 72",
        category = 1,
        color = Color3.fromRGB(76, 172, 78),
        color2 = Color3.fromRGB(232, 85, 177),
        accent = Color3.fromRGB(147, 135, 92),
        rings = 1,
        beams = 4,
        spikes = 6,
        particles = 39,
        size = 1.75,
        spin = 173,
        glow = 0.71,
        trans = 0.59,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 2.07,
        rarity = 6,
        unlocked = true,
    },
    [73] = {
        name = "Preset 73",
        category = 5,
        color = Color3.fromRGB(123, 252, 183),
        color2 = Color3.fromRGB(217, 41, 59),
        accent = Color3.fromRGB(193, 202, 191),
        rings = 1,
        beams = 5,
        spikes = 4,
        particles = 12,
        size = 1.78,
        spin = 171,
        glow = 1.84,
        trans = 0.6,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 1.85,
        rarity = 4,
        unlocked = true,
    },
    [74] = {
        name = "Preset 74",
        category = 4,
        color = Color3.fromRGB(156, 225, 187),
        color2 = Color3.fromRGB(119, 250, 218),
        accent = Color3.fromRGB(138, 208, 121),
        rings = 3,
        beams = 0,
        spikes = 9,
        particles = 39,
        size = 2.11,
        spin = 194,
        glow = 1.2,
        trans = 0.45,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.22,
        rarity = 2,
        unlocked = false,
    },
    [75] = {
        name = "Preset 75",
        category = 2,
        color = Color3.fromRGB(66, 202, 190),
        color2 = Color3.fromRGB(122, 210, 47),
        accent = Color3.fromRGB(191, 233, 200),
        rings = 2,
        beams = 1,
        spikes = 6,
        particles = 7,
        size = 2.91,
        spin = 341,
        glow = 1.38,
        trans = 0.09,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.78,
        rarity = 4,
        unlocked = false,
    },
    [76] = {
        name = "Preset 76",
        category = 1,
        color = Color3.fromRGB(70, 75, 41),
        color2 = Color3.fromRGB(195, 206, 31),
        accent = Color3.fromRGB(170, 70, 229),
        rings = 1,
        beams = 5,
        spikes = 0,
        particles = 34,
        size = 2.32,
        spin = 120,
        glow = 1.06,
        trans = 0.34,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 1.57,
        rarity = 4,
        unlocked = true,
    },
    [77] = {
        name = "Preset 77",
        category = 5,
        color = Color3.fromRGB(99, 186, 252),
        color2 = Color3.fromRGB(46, 227, 192),
        accent = Color3.fromRGB(167, 47, 34),
        rings = 5,
        beams = 1,
        spikes = 5,
        particles = 9,
        size = 2.19,
        spin = 224,
        glow = 1.68,
        trans = 0.36,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 2.07,
        rarity = 1,
        unlocked = true,
    },
    [78] = {
        name = "Preset 78",
        category = 1,
        color = Color3.fromRGB(78, 83, 162),
        color2 = Color3.fromRGB(224, 250, 238),
        accent = Color3.fromRGB(51, 105, 183),
        rings = 3,
        beams = 7,
        spikes = 12,
        particles = 34,
        size = 2.74,
        spin = 247,
        glow = 0.76,
        trans = 0.12,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 1.09,
        rarity = 7,
        unlocked = true,
    },
    [79] = {
        name = "Preset 79",
        category = 4,
        color = Color3.fromRGB(113, 120, 64),
        color2 = Color3.fromRGB(120, 56, 193),
        accent = Color3.fromRGB(45, 222, 227),
        rings = 5,
        beams = 1,
        spikes = 7,
        particles = 33,
        size = 1.18,
        spin = 190,
        glow = 0.77,
        trans = 0.42,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 0.58,
        rarity = 7,
        unlocked = true,
    },
    [80] = {
        name = "Preset 80",
        category = 5,
        color = Color3.fromRGB(217, 145, 163),
        color2 = Color3.fromRGB(102, 108, 225),
        accent = Color3.fromRGB(227, 125, 238),
        rings = 3,
        beams = 3,
        spikes = 9,
        particles = 30,
        size = 1.34,
        spin = 193,
        glow = 0.35,
        trans = 0.29,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.27,
        rarity = 6,
        unlocked = true,
    },
    [81] = {
        name = "Preset 81",
        category = 3,
        color = Color3.fromRGB(209, 253, 139),
        color2 = Color3.fromRGB(215, 39, 152),
        accent = Color3.fromRGB(223, 77, 144),
        rings = 0,
        beams = 0,
        spikes = 7,
        particles = 2,
        size = 1.27,
        spin = 203,
        glow = 1.13,
        trans = 0.29,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 2.15,
        rarity = 2,
        unlocked = true,
    },
    [82] = {
        name = "Preset 82",
        category = 4,
        color = Color3.fromRGB(175, 48, 122),
        color2 = Color3.fromRGB(114, 162, 79),
        accent = Color3.fromRGB(186, 187, 127),
        rings = 2,
        beams = 3,
        spikes = 8,
        particles = 5,
        size = 1.23,
        spin = 132,
        glow = 0.45,
        trans = 0.63,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 2.99,
        rarity = 1,
        unlocked = false,
    },
    [83] = {
        name = "Preset 83",
        category = 6,
        color = Color3.fromRGB(148, 236, 234),
        color2 = Color3.fromRGB(43, 239, 227),
        accent = Color3.fromRGB(89, 62, 127),
        rings = 5,
        beams = 1,
        spikes = 12,
        particles = 20,
        size = 1.57,
        spin = 148,
        glow = 0.3,
        trans = 0.74,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 2.8,
        rarity = 5,
        unlocked = true,
    },
    [84] = {
        name = "Preset 84",
        category = 4,
        color = Color3.fromRGB(116, 137, 189),
        color2 = Color3.fromRGB(149, 98, 162),
        accent = Color3.fromRGB(47, 34, 230),
        rings = 2,
        beams = 0,
        spikes = 3,
        particles = 16,
        size = 1.55,
        spin = 173,
        glow = 0.82,
        trans = 0.15,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 1.27,
        rarity = 7,
        unlocked = true,
    },
    [85] = {
        name = "Preset 85",
        category = 3,
        color = Color3.fromRGB(250, 172, 169),
        color2 = Color3.fromRGB(245, 191, 162),
        accent = Color3.fromRGB(121, 95, 251),
        rings = 6,
        beams = 8,
        spikes = 3,
        particles = 3,
        size = 2.35,
        spin = 191,
        glow = 1.42,
        trans = 0.18,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 0.58,
        rarity = 3,
        unlocked = false,
    },
    [86] = {
        name = "Preset 86",
        category = 5,
        color = Color3.fromRGB(71, 54, 237),
        color2 = Color3.fromRGB(221, 89, 167),
        accent = Color3.fromRGB(159, 40, 33),
        rings = 4,
        beams = 2,
        spikes = 2,
        particles = 7,
        size = 1.49,
        spin = 303,
        glow = 0.6,
        trans = 0.2,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 1.69,
        rarity = 6,
        unlocked = true,
    },
    [87] = {
        name = "Preset 87",
        category = 3,
        color = Color3.fromRGB(210, 208, 53),
        color2 = Color3.fromRGB(199, 174, 223),
        accent = Color3.fromRGB(127, 242, 136),
        rings = 2,
        beams = 0,
        spikes = 0,
        particles = 1,
        size = 2.1,
        spin = 259,
        glow = 1.84,
        trans = 0.47,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 1.69,
        rarity = 6,
        unlocked = true,
    },
    [88] = {
        name = "Preset 88",
        category = 1,
        color = Color3.fromRGB(110, 123, 91),
        color2 = Color3.fromRGB(145, 96, 171),
        accent = Color3.fromRGB(124, 246, 62),
        rings = 3,
        beams = 0,
        spikes = 2,
        particles = 28,
        size = 0.52,
        spin = 333,
        glow = 1.02,
        trans = 0.43,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 1.48,
        rarity = 6,
        unlocked = true,
    },
    [89] = {
        name = "Preset 89",
        category = 5,
        color = Color3.fromRGB(151, 166, 122),
        color2 = Color3.fromRGB(231, 115, 125),
        accent = Color3.fromRGB(213, 186, 105),
        rings = 2,
        beams = 8,
        spikes = 5,
        particles = 33,
        size = 1.19,
        spin = 337,
        glow = 0.89,
        trans = 0.2,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 2.34,
        rarity = 3,
        unlocked = true,
    },
    [90] = {
        name = "Preset 90",
        category = 1,
        color = Color3.fromRGB(238, 54, 229),
        color2 = Color3.fromRGB(187, 233, 152),
        accent = Color3.fromRGB(211, 100, 246),
        rings = 2,
        beams = 5,
        spikes = 12,
        particles = 36,
        size = 0.76,
        spin = 315,
        glow = 1.96,
        trans = 0.17,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.15,
        rarity = 2,
        unlocked = true,
    },
    [91] = {
        name = "Preset 91",
        category = 4,
        color = Color3.fromRGB(67, 252, 134),
        color2 = Color3.fromRGB(218, 44, 252),
        accent = Color3.fromRGB(40, 219, 186),
        rings = 5,
        beams = 1,
        spikes = 8,
        particles = 39,
        size = 2.92,
        spin = 139,
        glow = 0.49,
        trans = 0.15,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 2.24,
        rarity = 1,
        unlocked = true,
    },
    [92] = {
        name = "Preset 92",
        category = 3,
        color = Color3.fromRGB(113, 155, 190),
        color2 = Color3.fromRGB(58, 179, 144),
        accent = Color3.fromRGB(183, 85, 195),
        rings = 1,
        beams = 5,
        spikes = 1,
        particles = 40,
        size = 2.83,
        spin = 304,
        glow = 1.53,
        trans = 0.36,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 0.75,
        rarity = 5,
        unlocked = false,
    },
    [93] = {
        name = "Preset 93",
        category = 2,
        color = Color3.fromRGB(102, 87, 111),
        color2 = Color3.fromRGB(51, 64, 153),
        accent = Color3.fromRGB(208, 55, 106),
        rings = 0,
        beams = 6,
        spikes = 1,
        particles = 31,
        size = 0.74,
        spin = 126,
        glow = 1.97,
        trans = 0.33,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.23,
        rarity = 7,
        unlocked = false,
    },
    [94] = {
        name = "Preset 94",
        category = 6,
        color = Color3.fromRGB(224, 147, 154),
        color2 = Color3.fromRGB(178, 221, 219),
        accent = Color3.fromRGB(156, 86, 139),
        rings = 2,
        beams = 6,
        spikes = 7,
        particles = 4,
        size = 2.34,
        spin = 246,
        glow = 0.72,
        trans = 0.14,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 1.8,
        rarity = 5,
        unlocked = true,
    },
    [95] = {
        name = "Preset 95",
        category = 1,
        color = Color3.fromRGB(185, 161, 103),
        color2 = Color3.fromRGB(154, 236, 175),
        accent = Color3.fromRGB(58, 115, 126),
        rings = 4,
        beams = 4,
        spikes = 0,
        particles = 3,
        size = 0.56,
        spin = 353,
        glow = 0.4,
        trans = 0.23,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.76,
        rarity = 4,
        unlocked = true,
    },
    [96] = {
        name = "Preset 96",
        category = 1,
        color = Color3.fromRGB(147, 112, 252),
        color2 = Color3.fromRGB(58, 239, 60),
        accent = Color3.fromRGB(124, 142, 74),
        rings = 0,
        beams = 3,
        spikes = 11,
        particles = 2,
        size = 2.34,
        spin = 87,
        glow = 1.55,
        trans = 0.25,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 1.23,
        rarity = 2,
        unlocked = false,
    },
    [97] = {
        name = "Preset 97",
        category = 1,
        color = Color3.fromRGB(115, 224, 221),
        color2 = Color3.fromRGB(131, 148, 186),
        accent = Color3.fromRGB(141, 80, 231),
        rings = 2,
        beams = 1,
        spikes = 3,
        particles = 39,
        size = 1.07,
        spin = 38,
        glow = 0.45,
        trans = 0.7,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 1.56,
        rarity = 3,
        unlocked = true,
    },
    [98] = {
        name = "Preset 98",
        category = 3,
        color = Color3.fromRGB(182, 116, 179),
        color2 = Color3.fromRGB(82, 227, 156),
        accent = Color3.fromRGB(77, 147, 224),
        rings = 3,
        beams = 5,
        spikes = 5,
        particles = 3,
        size = 1.48,
        spin = 190,
        glow = 1.41,
        trans = 0.49,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 1.77,
        rarity = 3,
        unlocked = false,
    },
    [99] = {
        name = "Preset 99",
        category = 2,
        color = Color3.fromRGB(253, 41, 65),
        color2 = Color3.fromRGB(166, 93, 73),
        accent = Color3.fromRGB(152, 117, 181),
        rings = 3,
        beams = 5,
        spikes = 4,
        particles = 31,
        size = 1.2,
        spin = 229,
        glow = 1.77,
        trans = 0.3,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 2.57,
        rarity = 4,
        unlocked = true,
    },
    [100] = {
        name = "Preset 100",
        category = 6,
        color = Color3.fromRGB(178, 224, 76),
        color2 = Color3.fromRGB(88, 88, 214),
        accent = Color3.fromRGB(137, 49, 216),
        rings = 3,
        beams = 0,
        spikes = 9,
        particles = 34,
        size = 1.85,
        spin = 324,
        glow = 0.79,
        trans = 0.15,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 2.3,
        rarity = 6,
        unlocked = false,
    },
    [101] = {
        name = "Preset 101",
        category = 3,
        color = Color3.fromRGB(135, 95, 191),
        color2 = Color3.fromRGB(100, 125, 85),
        accent = Color3.fromRGB(157, 41, 177),
        rings = 6,
        beams = 2,
        spikes = 2,
        particles = 16,
        size = 0.79,
        spin = 217,
        glow = 1.07,
        trans = 0.78,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 1.91,
        rarity = 4,
        unlocked = true,
    },
    [102] = {
        name = "Preset 102",
        category = 6,
        color = Color3.fromRGB(185, 225, 220),
        color2 = Color3.fromRGB(33, 178, 195),
        accent = Color3.fromRGB(33, 252, 204),
        rings = 1,
        beams = 6,
        spikes = 7,
        particles = 22,
        size = 0.57,
        spin = 226,
        glow = 0.34,
        trans = 0.27,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 1.12,
        rarity = 3,
        unlocked = true,
    },
    [103] = {
        name = "Preset 103",
        category = 4,
        color = Color3.fromRGB(192, 232, 56),
        color2 = Color3.fromRGB(241, 32, 112),
        accent = Color3.fromRGB(165, 47, 45),
        rings = 6,
        beams = 4,
        spikes = 9,
        particles = 0,
        size = 2.33,
        spin = 319,
        glow = 0.36,
        trans = 0.18,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.69,
        rarity = 5,
        unlocked = true,
    },
    [104] = {
        name = "Preset 104",
        category = 6,
        color = Color3.fromRGB(122, 45, 112),
        color2 = Color3.fromRGB(213, 167, 102),
        accent = Color3.fromRGB(232, 32, 237),
        rings = 6,
        beams = 2,
        spikes = 5,
        particles = 0,
        size = 2.67,
        spin = 112,
        glow = 1.75,
        trans = 0.67,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 1.39,
        rarity = 3,
        unlocked = true,
    },
    [105] = {
        name = "Preset 105",
        category = 1,
        color = Color3.fromRGB(227, 183, 162),
        color2 = Color3.fromRGB(187, 236, 128),
        accent = Color3.fromRGB(216, 226, 171),
        rings = 5,
        beams = 5,
        spikes = 11,
        particles = 2,
        size = 1.57,
        spin = 339,
        glow = 1.08,
        trans = 0.06,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 1.06,
        rarity = 5,
        unlocked = true,
    },
    [106] = {
        name = "Preset 106",
        category = 2,
        color = Color3.fromRGB(76, 230, 181),
        color2 = Color3.fromRGB(94, 236, 113),
        accent = Color3.fromRGB(193, 100, 199),
        rings = 6,
        beams = 4,
        spikes = 3,
        particles = 1,
        size = 2.66,
        spin = 237,
        glow = 0.37,
        trans = 0.58,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 0.57,
        rarity = 5,
        unlocked = true,
    },
    [107] = {
        name = "Preset 107",
        category = 2,
        color = Color3.fromRGB(77, 173, 41),
        color2 = Color3.fromRGB(193, 64, 236),
        accent = Color3.fromRGB(86, 155, 214),
        rings = 0,
        beams = 8,
        spikes = 10,
        particles = 8,
        size = 1.01,
        spin = 66,
        glow = 1.25,
        trans = 0.23,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 2.12,
        rarity = 1,
        unlocked = false,
    },
    [108] = {
        name = "Preset 108",
        category = 3,
        color = Color3.fromRGB(208, 215, 217),
        color2 = Color3.fromRGB(58, 185, 104),
        accent = Color3.fromRGB(37, 223, 68),
        rings = 1,
        beams = 3,
        spikes = 7,
        particles = 26,
        size = 1.7,
        spin = 278,
        glow = 1.43,
        trans = 0.07,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 2.5,
        rarity = 1,
        unlocked = false,
    },
    [109] = {
        name = "Preset 109",
        category = 2,
        color = Color3.fromRGB(248, 231, 161),
        color2 = Color3.fromRGB(212, 250, 31),
        accent = Color3.fromRGB(134, 222, 76),
        rings = 1,
        beams = 2,
        spikes = 1,
        particles = 32,
        size = 0.87,
        spin = 210,
        glow = 1.27,
        trans = 0.27,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.64,
        rarity = 4,
        unlocked = true,
    },
    [110] = {
        name = "Preset 110",
        category = 3,
        color = Color3.fromRGB(236, 72, 63),
        color2 = Color3.fromRGB(181, 60, 233),
        accent = Color3.fromRGB(175, 201, 244),
        rings = 3,
        beams = 3,
        spikes = 6,
        particles = 33,
        size = 0.56,
        spin = 226,
        glow = 0.44,
        trans = 0.16,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 2.67,
        rarity = 8,
        unlocked = false,
    },
    [111] = {
        name = "Preset 111",
        category = 5,
        color = Color3.fromRGB(86, 61, 133),
        color2 = Color3.fromRGB(44, 173, 214),
        accent = Color3.fromRGB(97, 47, 91),
        rings = 1,
        beams = 2,
        spikes = 11,
        particles = 37,
        size = 2.3,
        spin = 67,
        glow = 1.22,
        trans = 0.44,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 1.3,
        rarity = 4,
        unlocked = true,
    },
    [112] = {
        name = "Preset 112",
        category = 2,
        color = Color3.fromRGB(180, 176, 216),
        color2 = Color3.fromRGB(65, 34, 74),
        accent = Color3.fromRGB(54, 82, 84),
        rings = 0,
        beams = 1,
        spikes = 0,
        particles = 28,
        size = 2.07,
        spin = 84,
        glow = 1.1,
        trans = 0.36,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 1.55,
        rarity = 1,
        unlocked = false,
    },
    [113] = {
        name = "Preset 113",
        category = 2,
        color = Color3.fromRGB(121, 249, 216),
        color2 = Color3.fromRGB(157, 65, 70),
        accent = Color3.fromRGB(218, 230, 218),
        rings = 3,
        beams = 0,
        spikes = 8,
        particles = 20,
        size = 0.98,
        spin = 284,
        glow = 0.48,
        trans = 0.38,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.68,
        rarity = 2,
        unlocked = true,
    },
    [114] = {
        name = "Preset 114",
        category = 3,
        color = Color3.fromRGB(169, 241, 91),
        color2 = Color3.fromRGB(126, 106, 236),
        accent = Color3.fromRGB(108, 67, 131),
        rings = 6,
        beams = 0,
        spikes = 11,
        particles = 13,
        size = 1.28,
        spin = 326,
        glow = 0.74,
        trans = 0.29,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 0.59,
        rarity = 1,
        unlocked = true,
    },
    [115] = {
        name = "Preset 115",
        category = 3,
        color = Color3.fromRGB(127, 164, 124),
        color2 = Color3.fromRGB(51, 178, 65),
        accent = Color3.fromRGB(162, 49, 67),
        rings = 2,
        beams = 0,
        spikes = 4,
        particles = 13,
        size = 1.68,
        spin = 114,
        glow = 1.25,
        trans = 0.68,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 2.94,
        rarity = 8,
        unlocked = false,
    },
    [116] = {
        name = "Preset 116",
        category = 3,
        color = Color3.fromRGB(132, 55, 189),
        color2 = Color3.fromRGB(175, 237, 69),
        accent = Color3.fromRGB(223, 202, 243),
        rings = 2,
        beams = 1,
        spikes = 8,
        particles = 26,
        size = 1.2,
        spin = 62,
        glow = 1.29,
        trans = 0.26,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 1.56,
        rarity = 2,
        unlocked = false,
    },
    [117] = {
        name = "Preset 117",
        category = 4,
        color = Color3.fromRGB(252, 128, 155),
        color2 = Color3.fromRGB(127, 183, 111),
        accent = Color3.fromRGB(223, 147, 111),
        rings = 1,
        beams = 8,
        spikes = 3,
        particles = 40,
        size = 0.99,
        spin = 31,
        glow = 0.31,
        trans = 0.79,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 1.5,
        rarity = 6,
        unlocked = true,
    },
    [118] = {
        name = "Preset 118",
        category = 5,
        color = Color3.fromRGB(132, 221, 164),
        color2 = Color3.fromRGB(166, 108, 31),
        accent = Color3.fromRGB(184, 90, 68),
        rings = 1,
        beams = 2,
        spikes = 9,
        particles = 28,
        size = 1.9,
        spin = 2,
        glow = 0.26,
        trans = 0.67,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.28,
        rarity = 1,
        unlocked = true,
    },
    [119] = {
        name = "Preset 119",
        category = 5,
        color = Color3.fromRGB(171, 158, 182),
        color2 = Color3.fromRGB(219, 125, 145),
        accent = Color3.fromRGB(60, 233, 245),
        rings = 6,
        beams = 6,
        spikes = 6,
        particles = 17,
        size = 1.78,
        spin = 264,
        glow = 1.83,
        trans = 0.08,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.74,
        rarity = 6,
        unlocked = false,
    },
    [120] = {
        name = "Preset 120",
        category = 4,
        color = Color3.fromRGB(65, 53, 229),
        color2 = Color3.fromRGB(255, 138, 117),
        accent = Color3.fromRGB(56, 62, 228),
        rings = 6,
        beams = 4,
        spikes = 10,
        particles = 28,
        size = 0.54,
        spin = 235,
        glow = 0.76,
        trans = 0.49,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.3,
        rarity = 3,
        unlocked = true,
    },
    [121] = {
        name = "Preset 121",
        category = 1,
        color = Color3.fromRGB(86, 122, 52),
        color2 = Color3.fromRGB(108, 132, 87),
        accent = Color3.fromRGB(85, 131, 54),
        rings = 3,
        beams = 5,
        spikes = 1,
        particles = 27,
        size = 2.84,
        spin = 226,
        glow = 1.36,
        trans = 0.2,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.97,
        rarity = 1,
        unlocked = true,
    },
    [122] = {
        name = "Preset 122",
        category = 1,
        color = Color3.fromRGB(226, 255, 89),
        color2 = Color3.fromRGB(236, 50, 227),
        accent = Color3.fromRGB(213, 96, 39),
        rings = 1,
        beams = 4,
        spikes = 10,
        particles = 13,
        size = 1.05,
        spin = 156,
        glow = 1.18,
        trans = 0.46,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 0.9,
        rarity = 6,
        unlocked = true,
    },
    [123] = {
        name = "Preset 123",
        category = 1,
        color = Color3.fromRGB(83, 101, 136),
        color2 = Color3.fromRGB(39, 149, 167),
        accent = Color3.fromRGB(109, 205, 172),
        rings = 5,
        beams = 0,
        spikes = 9,
        particles = 21,
        size = 1.13,
        spin = 198,
        glow = 1.46,
        trans = 0.06,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 2.28,
        rarity = 3,
        unlocked = true,
    },
    [124] = {
        name = "Preset 124",
        category = 4,
        color = Color3.fromRGB(188, 37, 35),
        color2 = Color3.fromRGB(43, 156, 60),
        accent = Color3.fromRGB(99, 98, 34),
        rings = 0,
        beams = 7,
        spikes = 7,
        particles = 25,
        size = 2.47,
        spin = 7,
        glow = 0.97,
        trans = 0.71,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 0.89,
        rarity = 6,
        unlocked = true,
    },
    [125] = {
        name = "Preset 125",
        category = 2,
        color = Color3.fromRGB(115, 106, 232),
        color2 = Color3.fromRGB(67, 130, 235),
        accent = Color3.fromRGB(209, 114, 248),
        rings = 0,
        beams = 1,
        spikes = 0,
        particles = 26,
        size = 2.32,
        spin = 290,
        glow = 1.29,
        trans = 0.46,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 2.68,
        rarity = 7,
        unlocked = false,
    },
    [126] = {
        name = "Preset 126",
        category = 2,
        color = Color3.fromRGB(220, 86, 220),
        color2 = Color3.fromRGB(214, 35, 59),
        accent = Color3.fromRGB(126, 33, 89),
        rings = 2,
        beams = 6,
        spikes = 10,
        particles = 16,
        size = 1.34,
        spin = 238,
        glow = 1.49,
        trans = 0.76,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 2.74,
        rarity = 7,
        unlocked = true,
    },
    [127] = {
        name = "Preset 127",
        category = 1,
        color = Color3.fromRGB(250, 189, 183),
        color2 = Color3.fromRGB(145, 31, 70),
        accent = Color3.fromRGB(129, 74, 201),
        rings = 2,
        beams = 7,
        spikes = 12,
        particles = 6,
        size = 1.95,
        spin = 356,
        glow = 0.68,
        trans = 0.49,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 0.79,
        rarity = 4,
        unlocked = true,
    },
    [128] = {
        name = "Preset 128",
        category = 4,
        color = Color3.fromRGB(112, 119, 78),
        color2 = Color3.fromRGB(93, 154, 96),
        accent = Color3.fromRGB(243, 231, 53),
        rings = 6,
        beams = 3,
        spikes = 6,
        particles = 36,
        size = 0.77,
        spin = 250,
        glow = 0.51,
        trans = 0.18,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 1.52,
        rarity = 7,
        unlocked = true,
    },
    [129] = {
        name = "Preset 129",
        category = 1,
        color = Color3.fromRGB(201, 52, 79),
        color2 = Color3.fromRGB(183, 177, 127),
        accent = Color3.fromRGB(170, 98, 156),
        rings = 2,
        beams = 8,
        spikes = 7,
        particles = 40,
        size = 0.93,
        spin = 238,
        glow = 1.84,
        trans = 0.16,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 1.67,
        rarity = 5,
        unlocked = false,
    },
    [130] = {
        name = "Preset 130",
        category = 3,
        color = Color3.fromRGB(39, 89, 169),
        color2 = Color3.fromRGB(47, 80, 222),
        accent = Color3.fromRGB(98, 74, 211),
        rings = 3,
        beams = 4,
        spikes = 2,
        particles = 34,
        size = 0.5,
        spin = 157,
        glow = 1.15,
        trans = 0.72,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 1.53,
        rarity = 8,
        unlocked = true,
    },
    [131] = {
        name = "Preset 131",
        category = 1,
        color = Color3.fromRGB(55, 75, 234),
        color2 = Color3.fromRGB(202, 101, 254),
        accent = Color3.fromRGB(202, 62, 65),
        rings = 2,
        beams = 4,
        spikes = 5,
        particles = 11,
        size = 0.96,
        spin = 21,
        glow = 0.9,
        trans = 0.29,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.57,
        rarity = 5,
        unlocked = false,
    },
    [132] = {
        name = "Preset 132",
        category = 6,
        color = Color3.fromRGB(158, 56, 64),
        color2 = Color3.fromRGB(75, 128, 52),
        accent = Color3.fromRGB(199, 237, 154),
        rings = 1,
        beams = 7,
        spikes = 1,
        particles = 37,
        size = 2.44,
        spin = 217,
        glow = 1.55,
        trans = 0.09,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 0.99,
        rarity = 5,
        unlocked = true,
    },
    [133] = {
        name = "Preset 133",
        category = 4,
        color = Color3.fromRGB(179, 222, 239),
        color2 = Color3.fromRGB(172, 81, 151),
        accent = Color3.fromRGB(109, 48, 71),
        rings = 1,
        beams = 7,
        spikes = 5,
        particles = 9,
        size = 2.88,
        spin = 164,
        glow = 0.89,
        trans = 0.59,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 1.55,
        rarity = 8,
        unlocked = false,
    },
    [134] = {
        name = "Preset 134",
        category = 6,
        color = Color3.fromRGB(102, 115, 48),
        color2 = Color3.fromRGB(76, 109, 41),
        accent = Color3.fromRGB(102, 134, 195),
        rings = 1,
        beams = 5,
        spikes = 12,
        particles = 33,
        size = 2.27,
        spin = 57,
        glow = 0.48,
        trans = 0.22,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.45,
        rarity = 4,
        unlocked = true,
    },
    [135] = {
        name = "Preset 135",
        category = 1,
        color = Color3.fromRGB(39, 139, 75),
        color2 = Color3.fromRGB(182, 241, 74),
        accent = Color3.fromRGB(117, 254, 217),
        rings = 3,
        beams = 7,
        spikes = 1,
        particles = 25,
        size = 2.13,
        spin = 32,
        glow = 1.66,
        trans = 0.27,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 1.71,
        rarity = 8,
        unlocked = true,
    },
    [136] = {
        name = "Preset 136",
        category = 5,
        color = Color3.fromRGB(40, 167, 221),
        color2 = Color3.fromRGB(171, 206, 59),
        accent = Color3.fromRGB(109, 34, 34),
        rings = 4,
        beams = 2,
        spikes = 12,
        particles = 14,
        size = 2.99,
        spin = 293,
        glow = 1.32,
        trans = 0.31,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 1.95,
        rarity = 8,
        unlocked = true,
    },
    [137] = {
        name = "Preset 137",
        category = 5,
        color = Color3.fromRGB(213, 250, 102),
        color2 = Color3.fromRGB(83, 232, 180),
        accent = Color3.fromRGB(143, 244, 49),
        rings = 0,
        beams = 7,
        spikes = 7,
        particles = 21,
        size = 0.65,
        spin = 305,
        glow = 0.34,
        trans = 0.79,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 1.43,
        rarity = 5,
        unlocked = false,
    },
    [138] = {
        name = "Preset 138",
        category = 1,
        color = Color3.fromRGB(94, 226, 84),
        color2 = Color3.fromRGB(127, 180, 224),
        accent = Color3.fromRGB(148, 203, 203),
        rings = 1,
        beams = 2,
        spikes = 8,
        particles = 21,
        size = 2.34,
        spin = 36,
        glow = 1.27,
        trans = 0.61,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 0.94,
        rarity = 5,
        unlocked = true,
    },
    [139] = {
        name = "Preset 139",
        category = 4,
        color = Color3.fromRGB(75, 152, 42),
        color2 = Color3.fromRGB(221, 238, 122),
        accent = Color3.fromRGB(187, 165, 151),
        rings = 0,
        beams = 6,
        spikes = 0,
        particles = 0,
        size = 1.74,
        spin = 36,
        glow = 1.84,
        trans = 0.23,
        material = 3,
        shape = 1,
        trail = false,
        pulse = 1.53,
        rarity = 1,
        unlocked = true,
    },
    [140] = {
        name = "Preset 140",
        category = 3,
        color = Color3.fromRGB(246, 200, 49),
        color2 = Color3.fromRGB(165, 43, 152),
        accent = Color3.fromRGB(201, 174, 196),
        rings = 1,
        beams = 5,
        spikes = 7,
        particles = 33,
        size = 1.45,
        spin = 283,
        glow = 1.59,
        trans = 0.23,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 2.46,
        rarity = 1,
        unlocked = true,
    },
    [141] = {
        name = "Preset 141",
        category = 3,
        color = Color3.fromRGB(227, 76, 142),
        color2 = Color3.fromRGB(84, 76, 172),
        accent = Color3.fromRGB(72, 189, 48),
        rings = 0,
        beams = 4,
        spikes = 3,
        particles = 0,
        size = 0.88,
        spin = 12,
        glow = 1.61,
        trans = 0.42,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.62,
        rarity = 2,
        unlocked = false,
    },
    [142] = {
        name = "Preset 142",
        category = 1,
        color = Color3.fromRGB(137, 32, 235),
        color2 = Color3.fromRGB(197, 156, 238),
        accent = Color3.fromRGB(166, 99, 203),
        rings = 0,
        beams = 3,
        spikes = 1,
        particles = 21,
        size = 2.84,
        spin = 149,
        glow = 1.52,
        trans = 0.49,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 1.23,
        rarity = 2,
        unlocked = false,
    },
    [143] = {
        name = "Preset 143",
        category = 5,
        color = Color3.fromRGB(168, 151, 140),
        color2 = Color3.fromRGB(254, 176, 225),
        accent = Color3.fromRGB(56, 40, 183),
        rings = 1,
        beams = 8,
        spikes = 0,
        particles = 10,
        size = 1.6,
        spin = 271,
        glow = 1.99,
        trans = 0.74,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 2.16,
        rarity = 2,
        unlocked = true,
    },
    [144] = {
        name = "Preset 144",
        category = 6,
        color = Color3.fromRGB(167, 74, 62),
        color2 = Color3.fromRGB(127, 120, 120),
        accent = Color3.fromRGB(196, 34, 105),
        rings = 2,
        beams = 4,
        spikes = 1,
        particles = 39,
        size = 2.39,
        spin = 287,
        glow = 0.42,
        trans = 0.77,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 1.68,
        rarity = 1,
        unlocked = false,
    },
    [145] = {
        name = "Preset 145",
        category = 4,
        color = Color3.fromRGB(157, 139, 157),
        color2 = Color3.fromRGB(251, 83, 77),
        accent = Color3.fromRGB(110, 249, 73),
        rings = 0,
        beams = 2,
        spikes = 4,
        particles = 15,
        size = 2.38,
        spin = 123,
        glow = 1.32,
        trans = 0.21,
        material = 3,
        shape = 1,
        trail = false,
        pulse = 1.15,
        rarity = 5,
        unlocked = true,
    },
    [146] = {
        name = "Preset 146",
        category = 5,
        color = Color3.fromRGB(45, 175, 144),
        color2 = Color3.fromRGB(231, 225, 70),
        accent = Color3.fromRGB(108, 225, 250),
        rings = 2,
        beams = 4,
        spikes = 10,
        particles = 26,
        size = 0.86,
        spin = 237,
        glow = 1.54,
        trans = 0.18,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 2.37,
        rarity = 2,
        unlocked = true,
    },
    [147] = {
        name = "Preset 147",
        category = 1,
        color = Color3.fromRGB(105, 216, 77),
        color2 = Color3.fromRGB(145, 67, 205),
        accent = Color3.fromRGB(44, 63, 117),
        rings = 1,
        beams = 4,
        spikes = 2,
        particles = 30,
        size = 2.98,
        spin = 76,
        glow = 1.54,
        trans = 0.79,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 1.65,
        rarity = 8,
        unlocked = true,
    },
    [148] = {
        name = "Preset 148",
        category = 5,
        color = Color3.fromRGB(31, 245, 125),
        color2 = Color3.fromRGB(222, 76, 156),
        accent = Color3.fromRGB(221, 143, 185),
        rings = 3,
        beams = 0,
        spikes = 1,
        particles = 24,
        size = 1.12,
        spin = 167,
        glow = 0.98,
        trans = 0.68,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 2.84,
        rarity = 8,
        unlocked = true,
    },
    [149] = {
        name = "Preset 149",
        category = 6,
        color = Color3.fromRGB(213, 205, 148),
        color2 = Color3.fromRGB(231, 135, 46),
        accent = Color3.fromRGB(171, 111, 107),
        rings = 6,
        beams = 7,
        spikes = 2,
        particles = 33,
        size = 0.86,
        spin = 51,
        glow = 1.14,
        trans = 0.45,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.02,
        rarity = 6,
        unlocked = true,
    },
    [150] = {
        name = "Preset 150",
        category = 4,
        color = Color3.fromRGB(49, 151, 170),
        color2 = Color3.fromRGB(118, 35, 155),
        accent = Color3.fromRGB(75, 107, 142),
        rings = 0,
        beams = 7,
        spikes = 1,
        particles = 22,
        size = 2.21,
        spin = 97,
        glow = 1.58,
        trans = 0.79,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 1.46,
        rarity = 3,
        unlocked = false,
    },
    [151] = {
        name = "Preset 151",
        category = 4,
        color = Color3.fromRGB(70, 182, 129),
        color2 = Color3.fromRGB(149, 152, 144),
        accent = Color3.fromRGB(211, 155, 134),
        rings = 4,
        beams = 1,
        spikes = 0,
        particles = 18,
        size = 2.69,
        spin = 273,
        glow = 0.63,
        trans = 0.75,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 1.14,
        rarity = 5,
        unlocked = true,
    },
    [152] = {
        name = "Preset 152",
        category = 4,
        color = Color3.fromRGB(208, 209, 223),
        color2 = Color3.fromRGB(125, 205, 144),
        accent = Color3.fromRGB(51, 39, 109),
        rings = 4,
        beams = 6,
        spikes = 6,
        particles = 2,
        size = 1.08,
        spin = 166,
        glow = 1.77,
        trans = 0.34,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 2.06,
        rarity = 5,
        unlocked = false,
    },
    [153] = {
        name = "Preset 153",
        category = 6,
        color = Color3.fromRGB(102, 70, 71),
        color2 = Color3.fromRGB(171, 35, 63),
        accent = Color3.fromRGB(241, 107, 46),
        rings = 1,
        beams = 2,
        spikes = 0,
        particles = 25,
        size = 1.19,
        spin = 357,
        glow = 0.43,
        trans = 0.23,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 1.12,
        rarity = 3,
        unlocked = false,
    },
    [154] = {
        name = "Preset 154",
        category = 3,
        color = Color3.fromRGB(179, 194, 51),
        color2 = Color3.fromRGB(208, 32, 183),
        accent = Color3.fromRGB(255, 136, 180),
        rings = 3,
        beams = 1,
        spikes = 0,
        particles = 9,
        size = 2.77,
        spin = 55,
        glow = 1.42,
        trans = 0.54,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 1.22,
        rarity = 4,
        unlocked = false,
    },
    [155] = {
        name = "Preset 155",
        category = 1,
        color = Color3.fromRGB(248, 69, 253),
        color2 = Color3.fromRGB(75, 212, 39),
        accent = Color3.fromRGB(76, 215, 120),
        rings = 0,
        beams = 1,
        spikes = 8,
        particles = 8,
        size = 2.36,
        spin = 80,
        glow = 1.16,
        trans = 0.72,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 1.87,
        rarity = 6,
        unlocked = true,
    },
    [156] = {
        name = "Preset 156",
        category = 3,
        color = Color3.fromRGB(65, 84, 58),
        color2 = Color3.fromRGB(182, 86, 145),
        accent = Color3.fromRGB(210, 66, 138),
        rings = 4,
        beams = 1,
        spikes = 7,
        particles = 29,
        size = 0.76,
        spin = 342,
        glow = 0.57,
        trans = 0.16,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 2.73,
        rarity = 4,
        unlocked = true,
    },
    [157] = {
        name = "Preset 157",
        category = 2,
        color = Color3.fromRGB(242, 213, 92),
        color2 = Color3.fromRGB(128, 146, 132),
        accent = Color3.fromRGB(235, 138, 208),
        rings = 1,
        beams = 3,
        spikes = 3,
        particles = 23,
        size = 2.43,
        spin = 55,
        glow = 1.36,
        trans = 0.1,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 0.95,
        rarity = 8,
        unlocked = true,
    },
    [158] = {
        name = "Preset 158",
        category = 3,
        color = Color3.fromRGB(82, 170, 159),
        color2 = Color3.fromRGB(172, 160, 182),
        accent = Color3.fromRGB(55, 148, 151),
        rings = 5,
        beams = 1,
        spikes = 0,
        particles = 22,
        size = 2.65,
        spin = 132,
        glow = 1.24,
        trans = 0.22,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 0.74,
        rarity = 1,
        unlocked = false,
    },
    [159] = {
        name = "Preset 159",
        category = 5,
        color = Color3.fromRGB(178, 254, 166),
        color2 = Color3.fromRGB(230, 115, 113),
        accent = Color3.fromRGB(227, 50, 223),
        rings = 6,
        beams = 8,
        spikes = 7,
        particles = 26,
        size = 2.37,
        spin = 173,
        glow = 1.16,
        trans = 0.67,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 1.11,
        rarity = 2,
        unlocked = false,
    },
    [160] = {
        name = "Preset 160",
        category = 3,
        color = Color3.fromRGB(184, 214, 208),
        color2 = Color3.fromRGB(139, 34, 102),
        accent = Color3.fromRGB(192, 232, 96),
        rings = 6,
        beams = 1,
        spikes = 3,
        particles = 25,
        size = 2.85,
        spin = 94,
        glow = 0.87,
        trans = 0.47,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.5,
        rarity = 7,
        unlocked = true,
    },
    [161] = {
        name = "Preset 161",
        category = 5,
        color = Color3.fromRGB(133, 212, 245),
        color2 = Color3.fromRGB(138, 104, 164),
        accent = Color3.fromRGB(112, 123, 103),
        rings = 1,
        beams = 7,
        spikes = 2,
        particles = 1,
        size = 0.85,
        spin = 246,
        glow = 1.98,
        trans = 0.46,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 2.64,
        rarity = 7,
        unlocked = true,
    },
    [162] = {
        name = "Preset 162",
        category = 4,
        color = Color3.fromRGB(112, 54, 142),
        color2 = Color3.fromRGB(202, 210, 173),
        accent = Color3.fromRGB(102, 129, 108),
        rings = 0,
        beams = 4,
        spikes = 9,
        particles = 31,
        size = 1.02,
        spin = 134,
        glow = 1.58,
        trans = 0.61,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 2.46,
        rarity = 6,
        unlocked = true,
    },
    [163] = {
        name = "Preset 163",
        category = 2,
        color = Color3.fromRGB(61, 50, 216),
        color2 = Color3.fromRGB(84, 39, 222),
        accent = Color3.fromRGB(210, 176, 56),
        rings = 0,
        beams = 1,
        spikes = 4,
        particles = 30,
        size = 0.65,
        spin = 359,
        glow = 1.63,
        trans = 0.23,
        material = 3,
        shape = 1,
        trail = false,
        pulse = 2.48,
        rarity = 7,
        unlocked = true,
    },
    [164] = {
        name = "Preset 164",
        category = 5,
        color = Color3.fromRGB(41, 220, 48),
        color2 = Color3.fromRGB(30, 170, 144),
        accent = Color3.fromRGB(116, 229, 102),
        rings = 0,
        beams = 5,
        spikes = 4,
        particles = 21,
        size = 1.33,
        spin = 283,
        glow = 1.75,
        trans = 0.42,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 1.7,
        rarity = 2,
        unlocked = true,
    },
    [165] = {
        name = "Preset 165",
        category = 2,
        color = Color3.fromRGB(36, 204, 168),
        color2 = Color3.fromRGB(222, 94, 173),
        accent = Color3.fromRGB(109, 151, 44),
        rings = 5,
        beams = 0,
        spikes = 4,
        particles = 6,
        size = 1.89,
        spin = 60,
        glow = 1.19,
        trans = 0.68,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 2.51,
        rarity = 5,
        unlocked = true,
    },
    [166] = {
        name = "Preset 166",
        category = 4,
        color = Color3.fromRGB(174, 186, 141),
        color2 = Color3.fromRGB(38, 249, 131),
        accent = Color3.fromRGB(169, 151, 249),
        rings = 5,
        beams = 4,
        spikes = 9,
        particles = 37,
        size = 1.61,
        spin = 229,
        glow = 1.29,
        trans = 0.45,
        material = 3,
        shape = 1,
        trail = false,
        pulse = 2.45,
        rarity = 2,
        unlocked = true,
    },
    [167] = {
        name = "Preset 167",
        category = 1,
        color = Color3.fromRGB(160, 244, 139),
        color2 = Color3.fromRGB(93, 246, 94),
        accent = Color3.fromRGB(140, 238, 89),
        rings = 1,
        beams = 3,
        spikes = 7,
        particles = 37,
        size = 1.14,
        spin = 239,
        glow = 0.71,
        trans = 0.4,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.62,
        rarity = 7,
        unlocked = true,
    },
    [168] = {
        name = "Preset 168",
        category = 1,
        color = Color3.fromRGB(104, 78, 47),
        color2 = Color3.fromRGB(167, 182, 35),
        accent = Color3.fromRGB(142, 224, 114),
        rings = 1,
        beams = 0,
        spikes = 0,
        particles = 8,
        size = 2.47,
        spin = 272,
        glow = 1.02,
        trans = 0.25,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.86,
        rarity = 6,
        unlocked = false,
    },
    [169] = {
        name = "Preset 169",
        category = 3,
        color = Color3.fromRGB(55, 69, 145),
        color2 = Color3.fromRGB(75, 164, 30),
        accent = Color3.fromRGB(138, 134, 226),
        rings = 5,
        beams = 4,
        spikes = 2,
        particles = 35,
        size = 0.52,
        spin = 29,
        glow = 0.87,
        trans = 0.3,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 1.58,
        rarity = 2,
        unlocked = true,
    },
    [170] = {
        name = "Preset 170",
        category = 5,
        color = Color3.fromRGB(122, 250, 251),
        color2 = Color3.fromRGB(250, 236, 205),
        accent = Color3.fromRGB(71, 38, 127),
        rings = 5,
        beams = 6,
        spikes = 12,
        particles = 4,
        size = 0.67,
        spin = 229,
        glow = 1.95,
        trans = 0.39,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 2.26,
        rarity = 6,
        unlocked = true,
    },
    [171] = {
        name = "Preset 171",
        category = 4,
        color = Color3.fromRGB(170, 143, 247),
        color2 = Color3.fromRGB(77, 79, 129),
        accent = Color3.fromRGB(97, 242, 90),
        rings = 1,
        beams = 5,
        spikes = 0,
        particles = 36,
        size = 3.0,
        spin = 154,
        glow = 0.55,
        trans = 0.76,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 1.83,
        rarity = 5,
        unlocked = true,
    },
    [172] = {
        name = "Preset 172",
        category = 3,
        color = Color3.fromRGB(118, 117, 74),
        color2 = Color3.fromRGB(130, 215, 55),
        accent = Color3.fromRGB(227, 70, 90),
        rings = 0,
        beams = 8,
        spikes = 8,
        particles = 18,
        size = 2.89,
        spin = 150,
        glow = 0.4,
        trans = 0.12,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 2.91,
        rarity = 1,
        unlocked = true,
    },
    [173] = {
        name = "Preset 173",
        category = 2,
        color = Color3.fromRGB(233, 243, 56),
        color2 = Color3.fromRGB(88, 156, 250),
        accent = Color3.fromRGB(161, 248, 150),
        rings = 3,
        beams = 4,
        spikes = 7,
        particles = 16,
        size = 0.51,
        spin = 88,
        glow = 1.89,
        trans = 0.11,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 1.72,
        rarity = 6,
        unlocked = true,
    },
    [174] = {
        name = "Preset 174",
        category = 5,
        color = Color3.fromRGB(40, 136, 89),
        color2 = Color3.fromRGB(96, 137, 254),
        accent = Color3.fromRGB(187, 35, 81),
        rings = 0,
        beams = 4,
        spikes = 3,
        particles = 8,
        size = 2.19,
        spin = 63,
        glow = 0.49,
        trans = 0.34,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 2.89,
        rarity = 4,
        unlocked = true,
    },
    [175] = {
        name = "Preset 175",
        category = 2,
        color = Color3.fromRGB(30, 133, 30),
        color2 = Color3.fromRGB(118, 171, 213),
        accent = Color3.fromRGB(125, 66, 223),
        rings = 6,
        beams = 4,
        spikes = 10,
        particles = 12,
        size = 2.15,
        spin = 324,
        glow = 1.95,
        trans = 0.46,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 2.91,
        rarity = 5,
        unlocked = true,
    },
    [176] = {
        name = "Preset 176",
        category = 1,
        color = Color3.fromRGB(156, 130, 180),
        color2 = Color3.fromRGB(87, 237, 80),
        accent = Color3.fromRGB(49, 181, 145),
        rings = 0,
        beams = 1,
        spikes = 4,
        particles = 20,
        size = 1.32,
        spin = 314,
        glow = 1.6,
        trans = 0.08,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 0.64,
        rarity = 6,
        unlocked = true,
    },
    [177] = {
        name = "Preset 177",
        category = 3,
        color = Color3.fromRGB(219, 110, 50),
        color2 = Color3.fromRGB(198, 181, 136),
        accent = Color3.fromRGB(228, 125, 118),
        rings = 6,
        beams = 2,
        spikes = 11,
        particles = 0,
        size = 2.18,
        spin = 240,
        glow = 1.17,
        trans = 0.66,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.53,
        rarity = 1,
        unlocked = true,
    },
    [178] = {
        name = "Preset 178",
        category = 5,
        color = Color3.fromRGB(192, 36, 89),
        color2 = Color3.fromRGB(108, 157, 253),
        accent = Color3.fromRGB(52, 189, 192),
        rings = 1,
        beams = 5,
        spikes = 2,
        particles = 6,
        size = 0.56,
        spin = 355,
        glow = 0.47,
        trans = 0.6,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 0.55,
        rarity = 4,
        unlocked = true,
    },
    [179] = {
        name = "Preset 179",
        category = 1,
        color = Color3.fromRGB(235, 101, 244),
        color2 = Color3.fromRGB(252, 255, 158),
        accent = Color3.fromRGB(39, 70, 102),
        rings = 6,
        beams = 7,
        spikes = 0,
        particles = 15,
        size = 2.88,
        spin = 79,
        glow = 1.97,
        trans = 0.1,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 1.22,
        rarity = 5,
        unlocked = false,
    },
    [180] = {
        name = "Preset 180",
        category = 6,
        color = Color3.fromRGB(117, 67, 66),
        color2 = Color3.fromRGB(216, 125, 111),
        accent = Color3.fromRGB(202, 205, 212),
        rings = 1,
        beams = 8,
        spikes = 3,
        particles = 14,
        size = 2.41,
        spin = 329,
        glow = 1.58,
        trans = 0.4,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 1.33,
        rarity = 5,
        unlocked = true,
    },
    [181] = {
        name = "Preset 181",
        category = 5,
        color = Color3.fromRGB(94, 248, 77),
        color2 = Color3.fromRGB(85, 46, 132),
        accent = Color3.fromRGB(120, 232, 83),
        rings = 5,
        beams = 5,
        spikes = 10,
        particles = 8,
        size = 1.92,
        spin = 79,
        glow = 0.77,
        trans = 0.75,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 1.11,
        rarity = 5,
        unlocked = true,
    },
    [182] = {
        name = "Preset 182",
        category = 4,
        color = Color3.fromRGB(216, 132, 123),
        color2 = Color3.fromRGB(153, 102, 66),
        accent = Color3.fromRGB(250, 142, 117),
        rings = 1,
        beams = 0,
        spikes = 1,
        particles = 18,
        size = 2.74,
        spin = 140,
        glow = 1.2,
        trans = 0.79,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 2.41,
        rarity = 8,
        unlocked = true,
    },
    [183] = {
        name = "Preset 183",
        category = 4,
        color = Color3.fromRGB(85, 212, 254),
        color2 = Color3.fromRGB(220, 150, 65),
        accent = Color3.fromRGB(249, 44, 229),
        rings = 6,
        beams = 5,
        spikes = 10,
        particles = 20,
        size = 1.44,
        spin = 296,
        glow = 0.91,
        trans = 0.19,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 2.11,
        rarity = 3,
        unlocked = true,
    },
    [184] = {
        name = "Preset 184",
        category = 3,
        color = Color3.fromRGB(57, 162, 43),
        color2 = Color3.fromRGB(155, 226, 103),
        accent = Color3.fromRGB(84, 211, 115),
        rings = 2,
        beams = 5,
        spikes = 5,
        particles = 22,
        size = 1.65,
        spin = 193,
        glow = 1.04,
        trans = 0.38,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 1.71,
        rarity = 2,
        unlocked = true,
    },
    [185] = {
        name = "Preset 185",
        category = 4,
        color = Color3.fromRGB(181, 41, 39),
        color2 = Color3.fromRGB(44, 132, 106),
        accent = Color3.fromRGB(121, 183, 229),
        rings = 6,
        beams = 3,
        spikes = 7,
        particles = 34,
        size = 2.06,
        spin = 340,
        glow = 1.08,
        trans = 0.05,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 2.33,
        rarity = 3,
        unlocked = true,
    },
    [186] = {
        name = "Preset 186",
        category = 2,
        color = Color3.fromRGB(79, 216, 250),
        color2 = Color3.fromRGB(146, 239, 128),
        accent = Color3.fromRGB(231, 142, 140),
        rings = 6,
        beams = 3,
        spikes = 4,
        particles = 16,
        size = 2.9,
        spin = 180,
        glow = 1.09,
        trans = 0.71,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.32,
        rarity = 6,
        unlocked = true,
    },
    [187] = {
        name = "Preset 187",
        category = 5,
        color = Color3.fromRGB(176, 92, 129),
        color2 = Color3.fromRGB(109, 247, 243),
        accent = Color3.fromRGB(172, 202, 96),
        rings = 4,
        beams = 4,
        spikes = 10,
        particles = 30,
        size = 1.01,
        spin = 290,
        glow = 1.97,
        trans = 0.61,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 2.93,
        rarity = 1,
        unlocked = false,
    },
    [188] = {
        name = "Preset 188",
        category = 6,
        color = Color3.fromRGB(39, 73, 205),
        color2 = Color3.fromRGB(185, 39, 81),
        accent = Color3.fromRGB(253, 52, 198),
        rings = 1,
        beams = 4,
        spikes = 6,
        particles = 2,
        size = 1.47,
        spin = 242,
        glow = 1.42,
        trans = 0.76,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 2.44,
        rarity = 8,
        unlocked = true,
    },
    [189] = {
        name = "Preset 189",
        category = 6,
        color = Color3.fromRGB(154, 179, 162),
        color2 = Color3.fromRGB(124, 224, 135),
        accent = Color3.fromRGB(237, 97, 96),
        rings = 5,
        beams = 1,
        spikes = 5,
        particles = 40,
        size = 2.87,
        spin = 238,
        glow = 1.19,
        trans = 0.19,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 0.91,
        rarity = 3,
        unlocked = false,
    },
    [190] = {
        name = "Preset 190",
        category = 1,
        color = Color3.fromRGB(50, 32, 142),
        color2 = Color3.fromRGB(98, 138, 241),
        accent = Color3.fromRGB(131, 60, 243),
        rings = 0,
        beams = 5,
        spikes = 2,
        particles = 37,
        size = 0.87,
        spin = 157,
        glow = 1.79,
        trans = 0.65,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.42,
        rarity = 2,
        unlocked = true,
    },
    [191] = {
        name = "Preset 191",
        category = 4,
        color = Color3.fromRGB(128, 145, 244),
        color2 = Color3.fromRGB(58, 69, 76),
        accent = Color3.fromRGB(59, 230, 81),
        rings = 5,
        beams = 6,
        spikes = 4,
        particles = 2,
        size = 2.27,
        spin = 154,
        glow = 0.88,
        trans = 0.4,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.48,
        rarity = 4,
        unlocked = true,
    },
    [192] = {
        name = "Preset 192",
        category = 4,
        color = Color3.fromRGB(73, 148, 146),
        color2 = Color3.fromRGB(251, 197, 242),
        accent = Color3.fromRGB(83, 180, 99),
        rings = 5,
        beams = 4,
        spikes = 8,
        particles = 33,
        size = 1.03,
        spin = 64,
        glow = 0.63,
        trans = 0.46,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.99,
        rarity = 4,
        unlocked = true,
    },
    [193] = {
        name = "Preset 193",
        category = 6,
        color = Color3.fromRGB(249, 206, 241),
        color2 = Color3.fromRGB(122, 37, 168),
        accent = Color3.fromRGB(30, 238, 99),
        rings = 4,
        beams = 2,
        spikes = 9,
        particles = 32,
        size = 2.81,
        spin = 67,
        glow = 0.27,
        trans = 0.09,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 2.45,
        rarity = 8,
        unlocked = true,
    },
    [194] = {
        name = "Preset 194",
        category = 5,
        color = Color3.fromRGB(242, 144, 192),
        color2 = Color3.fromRGB(251, 124, 79),
        accent = Color3.fromRGB(192, 177, 172),
        rings = 0,
        beams = 4,
        spikes = 3,
        particles = 36,
        size = 1.62,
        spin = 323,
        glow = 0.69,
        trans = 0.6,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 2.19,
        rarity = 2,
        unlocked = true,
    },
    [195] = {
        name = "Preset 195",
        category = 3,
        color = Color3.fromRGB(149, 218, 251),
        color2 = Color3.fromRGB(144, 31, 234),
        accent = Color3.fromRGB(73, 132, 54),
        rings = 1,
        beams = 4,
        spikes = 7,
        particles = 17,
        size = 2.19,
        spin = 287,
        glow = 0.41,
        trans = 0.34,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 2.16,
        rarity = 8,
        unlocked = true,
    },
    [196] = {
        name = "Preset 196",
        category = 5,
        color = Color3.fromRGB(115, 69, 210),
        color2 = Color3.fromRGB(140, 225, 238),
        accent = Color3.fromRGB(219, 217, 211),
        rings = 2,
        beams = 1,
        spikes = 7,
        particles = 13,
        size = 2.23,
        spin = 150,
        glow = 1.31,
        trans = 0.15,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.77,
        rarity = 6,
        unlocked = true,
    },
    [197] = {
        name = "Preset 197",
        category = 2,
        color = Color3.fromRGB(193, 52, 44),
        color2 = Color3.fromRGB(177, 85, 171),
        accent = Color3.fromRGB(242, 231, 117),
        rings = 3,
        beams = 1,
        spikes = 9,
        particles = 22,
        size = 0.91,
        spin = 241,
        glow = 1.66,
        trans = 0.69,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 1.21,
        rarity = 8,
        unlocked = true,
    },
    [198] = {
        name = "Preset 198",
        category = 2,
        color = Color3.fromRGB(66, 61, 250),
        color2 = Color3.fromRGB(237, 69, 53),
        accent = Color3.fromRGB(54, 208, 63),
        rings = 0,
        beams = 6,
        spikes = 0,
        particles = 19,
        size = 1.08,
        spin = 63,
        glow = 1.14,
        trans = 0.13,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 2.94,
        rarity = 5,
        unlocked = false,
    },
    [199] = {
        name = "Preset 199",
        category = 3,
        color = Color3.fromRGB(203, 111, 245),
        color2 = Color3.fromRGB(182, 59, 211),
        accent = Color3.fromRGB(112, 32, 108),
        rings = 6,
        beams = 8,
        spikes = 12,
        particles = 7,
        size = 0.94,
        spin = 100,
        glow = 1.37,
        trans = 0.78,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 2.52,
        rarity = 3,
        unlocked = false,
    },
    [200] = {
        name = "Preset 200",
        category = 1,
        color = Color3.fromRGB(240, 225, 158),
        color2 = Color3.fromRGB(229, 175, 213),
        accent = Color3.fromRGB(233, 239, 65),
        rings = 4,
        beams = 0,
        spikes = 2,
        particles = 12,
        size = 1.2,
        spin = 245,
        glow = 0.6,
        trans = 0.5,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 2.85,
        rarity = 1,
        unlocked = false,
    },
    [201] = {
        name = "Preset 201",
        category = 2,
        color = Color3.fromRGB(75, 244, 121),
        color2 = Color3.fromRGB(172, 152, 33),
        accent = Color3.fromRGB(230, 44, 81),
        rings = 3,
        beams = 2,
        spikes = 2,
        particles = 38,
        size = 1.44,
        spin = 26,
        glow = 1.98,
        trans = 0.42,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 2.35,
        rarity = 1,
        unlocked = true,
    },
    [202] = {
        name = "Preset 202",
        category = 5,
        color = Color3.fromRGB(105, 152, 117),
        color2 = Color3.fromRGB(113, 30, 223),
        accent = Color3.fromRGB(116, 202, 71),
        rings = 4,
        beams = 2,
        spikes = 11,
        particles = 34,
        size = 2.21,
        spin = 304,
        glow = 1.97,
        trans = 0.18,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 2.37,
        rarity = 2,
        unlocked = false,
    },
    [203] = {
        name = "Preset 203",
        category = 2,
        color = Color3.fromRGB(39, 47, 188),
        color2 = Color3.fromRGB(149, 248, 106),
        accent = Color3.fromRGB(152, 69, 86),
        rings = 2,
        beams = 8,
        spikes = 11,
        particles = 29,
        size = 1.97,
        spin = 101,
        glow = 1.41,
        trans = 0.2,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 0.7,
        rarity = 2,
        unlocked = true,
    },
    [204] = {
        name = "Preset 204",
        category = 5,
        color = Color3.fromRGB(185, 182, 176),
        color2 = Color3.fromRGB(181, 36, 119),
        accent = Color3.fromRGB(173, 76, 233),
        rings = 2,
        beams = 5,
        spikes = 7,
        particles = 15,
        size = 0.91,
        spin = 290,
        glow = 0.7,
        trans = 0.78,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 1.55,
        rarity = 8,
        unlocked = false,
    },
    [205] = {
        name = "Preset 205",
        category = 2,
        color = Color3.fromRGB(129, 253, 202),
        color2 = Color3.fromRGB(204, 184, 57),
        accent = Color3.fromRGB(76, 132, 239),
        rings = 5,
        beams = 5,
        spikes = 12,
        particles = 11,
        size = 2.89,
        spin = 117,
        glow = 0.73,
        trans = 0.35,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.65,
        rarity = 3,
        unlocked = true,
    },
    [206] = {
        name = "Preset 206",
        category = 4,
        color = Color3.fromRGB(82, 173, 45),
        color2 = Color3.fromRGB(106, 200, 147),
        accent = Color3.fromRGB(67, 122, 35),
        rings = 5,
        beams = 5,
        spikes = 12,
        particles = 26,
        size = 2.22,
        spin = 222,
        glow = 0.33,
        trans = 0.48,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 2.23,
        rarity = 6,
        unlocked = true,
    },
    [207] = {
        name = "Preset 207",
        category = 3,
        color = Color3.fromRGB(146, 155, 176),
        color2 = Color3.fromRGB(155, 162, 157),
        accent = Color3.fromRGB(243, 188, 238),
        rings = 5,
        beams = 6,
        spikes = 2,
        particles = 32,
        size = 1.97,
        spin = 330,
        glow = 1.93,
        trans = 0.56,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 0.83,
        rarity = 7,
        unlocked = false,
    },
    [208] = {
        name = "Preset 208",
        category = 6,
        color = Color3.fromRGB(184, 202, 218),
        color2 = Color3.fromRGB(83, 168, 112),
        accent = Color3.fromRGB(146, 238, 152),
        rings = 0,
        beams = 7,
        spikes = 1,
        particles = 13,
        size = 2.5,
        spin = 13,
        glow = 1.96,
        trans = 0.39,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.18,
        rarity = 4,
        unlocked = true,
    },
    [209] = {
        name = "Preset 209",
        category = 6,
        color = Color3.fromRGB(174, 47, 225),
        color2 = Color3.fromRGB(229, 125, 74),
        accent = Color3.fromRGB(197, 173, 145),
        rings = 3,
        beams = 2,
        spikes = 10,
        particles = 7,
        size = 1.39,
        spin = 283,
        glow = 0.37,
        trans = 0.54,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 2.0,
        rarity = 1,
        unlocked = true,
    },
    [210] = {
        name = "Preset 210",
        category = 6,
        color = Color3.fromRGB(168, 137, 114),
        color2 = Color3.fromRGB(50, 247, 34),
        accent = Color3.fromRGB(151, 248, 124),
        rings = 5,
        beams = 7,
        spikes = 7,
        particles = 27,
        size = 2.23,
        spin = 5,
        glow = 0.48,
        trans = 0.25,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 2.6,
        rarity = 4,
        unlocked = true,
    },
    [211] = {
        name = "Preset 211",
        category = 1,
        color = Color3.fromRGB(242, 180, 131),
        color2 = Color3.fromRGB(155, 245, 33),
        accent = Color3.fromRGB(212, 97, 251),
        rings = 2,
        beams = 6,
        spikes = 12,
        particles = 19,
        size = 1.77,
        spin = 20,
        glow = 1.26,
        trans = 0.43,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.19,
        rarity = 6,
        unlocked = true,
    },
    [212] = {
        name = "Preset 212",
        category = 3,
        color = Color3.fromRGB(109, 141, 44),
        color2 = Color3.fromRGB(159, 231, 157),
        accent = Color3.fromRGB(151, 94, 176),
        rings = 0,
        beams = 4,
        spikes = 8,
        particles = 5,
        size = 1.72,
        spin = 15,
        glow = 1.96,
        trans = 0.21,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 0.92,
        rarity = 4,
        unlocked = true,
    },
    [213] = {
        name = "Preset 213",
        category = 6,
        color = Color3.fromRGB(226, 196, 247),
        color2 = Color3.fromRGB(231, 124, 145),
        accent = Color3.fromRGB(137, 215, 189),
        rings = 2,
        beams = 8,
        spikes = 10,
        particles = 33,
        size = 2.66,
        spin = 154,
        glow = 0.33,
        trans = 0.73,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.68,
        rarity = 4,
        unlocked = true,
    },
    [214] = {
        name = "Preset 214",
        category = 5,
        color = Color3.fromRGB(214, 39, 164),
        color2 = Color3.fromRGB(234, 161, 175),
        accent = Color3.fromRGB(196, 57, 35),
        rings = 6,
        beams = 8,
        spikes = 4,
        particles = 6,
        size = 0.63,
        spin = 343,
        glow = 1.14,
        trans = 0.2,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.08,
        rarity = 2,
        unlocked = false,
    },
    [215] = {
        name = "Preset 215",
        category = 4,
        color = Color3.fromRGB(248, 122, 107),
        color2 = Color3.fromRGB(241, 74, 208),
        accent = Color3.fromRGB(63, 68, 208),
        rings = 6,
        beams = 2,
        spikes = 5,
        particles = 2,
        size = 2.92,
        spin = 267,
        glow = 0.27,
        trans = 0.05,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 2.63,
        rarity = 6,
        unlocked = true,
    },
    [216] = {
        name = "Preset 216",
        category = 4,
        color = Color3.fromRGB(223, 195, 102),
        color2 = Color3.fromRGB(45, 215, 246),
        accent = Color3.fromRGB(192, 168, 136),
        rings = 3,
        beams = 3,
        spikes = 5,
        particles = 31,
        size = 2.21,
        spin = 100,
        glow = 1.37,
        trans = 0.33,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.13,
        rarity = 2,
        unlocked = true,
    },
    [217] = {
        name = "Preset 217",
        category = 3,
        color = Color3.fromRGB(32, 42, 86),
        color2 = Color3.fromRGB(192, 223, 92),
        accent = Color3.fromRGB(70, 130, 76),
        rings = 0,
        beams = 1,
        spikes = 0,
        particles = 17,
        size = 2.66,
        spin = 141,
        glow = 1.59,
        trans = 0.63,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 0.59,
        rarity = 1,
        unlocked = true,
    },
    [218] = {
        name = "Preset 218",
        category = 1,
        color = Color3.fromRGB(234, 230, 203),
        color2 = Color3.fromRGB(60, 155, 117),
        accent = Color3.fromRGB(172, 164, 107),
        rings = 6,
        beams = 0,
        spikes = 12,
        particles = 8,
        size = 2.34,
        spin = 240,
        glow = 1.22,
        trans = 0.5,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 2.76,
        rarity = 4,
        unlocked = true,
    },
    [219] = {
        name = "Preset 219",
        category = 5,
        color = Color3.fromRGB(163, 94, 209),
        color2 = Color3.fromRGB(209, 105, 177),
        accent = Color3.fromRGB(65, 195, 193),
        rings = 6,
        beams = 5,
        spikes = 9,
        particles = 8,
        size = 1.11,
        spin = 330,
        glow = 1.72,
        trans = 0.27,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 2.22,
        rarity = 3,
        unlocked = true,
    },
    [220] = {
        name = "Preset 220",
        category = 5,
        color = Color3.fromRGB(153, 158, 192),
        color2 = Color3.fromRGB(82, 180, 200),
        accent = Color3.fromRGB(72, 186, 147),
        rings = 2,
        beams = 0,
        spikes = 7,
        particles = 40,
        size = 2.5,
        spin = 186,
        glow = 1.94,
        trans = 0.55,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 2.8,
        rarity = 3,
        unlocked = true,
    },
    [221] = {
        name = "Preset 221",
        category = 3,
        color = Color3.fromRGB(59, 242, 174),
        color2 = Color3.fromRGB(59, 183, 81),
        accent = Color3.fromRGB(207, 153, 64),
        rings = 6,
        beams = 0,
        spikes = 0,
        particles = 23,
        size = 0.75,
        spin = 352,
        glow = 1.15,
        trans = 0.17,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 1.3,
        rarity = 1,
        unlocked = false,
    },
    [222] = {
        name = "Preset 222",
        category = 5,
        color = Color3.fromRGB(125, 121, 194),
        color2 = Color3.fromRGB(174, 60, 249),
        accent = Color3.fromRGB(154, 215, 228),
        rings = 6,
        beams = 3,
        spikes = 7,
        particles = 31,
        size = 0.72,
        spin = 134,
        glow = 0.48,
        trans = 0.59,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 2.25,
        rarity = 1,
        unlocked = false,
    },
    [223] = {
        name = "Preset 223",
        category = 4,
        color = Color3.fromRGB(200, 233, 70),
        color2 = Color3.fromRGB(169, 190, 219),
        accent = Color3.fromRGB(113, 224, 161),
        rings = 4,
        beams = 2,
        spikes = 3,
        particles = 40,
        size = 2.08,
        spin = 105,
        glow = 0.7,
        trans = 0.12,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 2.39,
        rarity = 8,
        unlocked = false,
    },
    [224] = {
        name = "Preset 224",
        category = 2,
        color = Color3.fromRGB(49, 211, 238),
        color2 = Color3.fromRGB(107, 50, 142),
        accent = Color3.fromRGB(155, 116, 95),
        rings = 0,
        beams = 1,
        spikes = 12,
        particles = 27,
        size = 2.36,
        spin = 184,
        glow = 1.29,
        trans = 0.73,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 2.77,
        rarity = 2,
        unlocked = true,
    },
    [225] = {
        name = "Preset 225",
        category = 6,
        color = Color3.fromRGB(58, 223, 94),
        color2 = Color3.fromRGB(50, 183, 143),
        accent = Color3.fromRGB(248, 202, 151),
        rings = 2,
        beams = 0,
        spikes = 3,
        particles = 1,
        size = 1.06,
        spin = 219,
        glow = 1.83,
        trans = 0.41,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 2.68,
        rarity = 5,
        unlocked = true,
    },
    [226] = {
        name = "Preset 226",
        category = 4,
        color = Color3.fromRGB(194, 138, 35),
        color2 = Color3.fromRGB(243, 56, 115),
        accent = Color3.fromRGB(47, 51, 127),
        rings = 1,
        beams = 2,
        spikes = 2,
        particles = 35,
        size = 1.19,
        spin = 302,
        glow = 1.12,
        trans = 0.8,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 2.7,
        rarity = 3,
        unlocked = true,
    },
    [227] = {
        name = "Preset 227",
        category = 5,
        color = Color3.fromRGB(196, 164, 231),
        color2 = Color3.fromRGB(182, 197, 159),
        accent = Color3.fromRGB(126, 185, 121),
        rings = 0,
        beams = 3,
        spikes = 3,
        particles = 0,
        size = 1.96,
        spin = 243,
        glow = 1.82,
        trans = 0.73,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 2.56,
        rarity = 3,
        unlocked = false,
    },
    [228] = {
        name = "Preset 228",
        category = 2,
        color = Color3.fromRGB(102, 189, 77),
        color2 = Color3.fromRGB(246, 224, 209),
        accent = Color3.fromRGB(92, 112, 142),
        rings = 5,
        beams = 3,
        spikes = 12,
        particles = 11,
        size = 0.91,
        spin = 317,
        glow = 0.64,
        trans = 0.69,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.02,
        rarity = 2,
        unlocked = true,
    },
    [229] = {
        name = "Preset 229",
        category = 3,
        color = Color3.fromRGB(151, 181, 152),
        color2 = Color3.fromRGB(231, 34, 49),
        accent = Color3.fromRGB(223, 87, 215),
        rings = 1,
        beams = 0,
        spikes = 8,
        particles = 8,
        size = 0.61,
        spin = 65,
        glow = 0.49,
        trans = 0.36,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 2.65,
        rarity = 8,
        unlocked = false,
    },
    [230] = {
        name = "Preset 230",
        category = 2,
        color = Color3.fromRGB(190, 78, 176),
        color2 = Color3.fromRGB(224, 215, 207),
        accent = Color3.fromRGB(80, 128, 249),
        rings = 4,
        beams = 0,
        spikes = 8,
        particles = 36,
        size = 2.79,
        spin = 72,
        glow = 1.49,
        trans = 0.61,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 1.01,
        rarity = 6,
        unlocked = true,
    },
    [231] = {
        name = "Preset 231",
        category = 5,
        color = Color3.fromRGB(123, 117, 76),
        color2 = Color3.fromRGB(57, 141, 134),
        accent = Color3.fromRGB(43, 227, 195),
        rings = 6,
        beams = 2,
        spikes = 7,
        particles = 0,
        size = 2.81,
        spin = 10,
        glow = 1.63,
        trans = 0.73,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.53,
        rarity = 7,
        unlocked = true,
    },
    [232] = {
        name = "Preset 232",
        category = 6,
        color = Color3.fromRGB(92, 68, 108),
        color2 = Color3.fromRGB(63, 215, 86),
        accent = Color3.fromRGB(255, 105, 130),
        rings = 0,
        beams = 2,
        spikes = 11,
        particles = 21,
        size = 2.33,
        spin = 50,
        glow = 1.11,
        trans = 0.25,
        material = 3,
        shape = 1,
        trail = true,
        pulse = 1.42,
        rarity = 3,
        unlocked = true,
    },
    [233] = {
        name = "Preset 233",
        category = 4,
        color = Color3.fromRGB(71, 226, 216),
        color2 = Color3.fromRGB(199, 35, 246),
        accent = Color3.fromRGB(206, 175, 116),
        rings = 6,
        beams = 0,
        spikes = 1,
        particles = 40,
        size = 2.21,
        spin = 175,
        glow = 1.17,
        trans = 0.23,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 1.01,
        rarity = 6,
        unlocked = true,
    },
    [234] = {
        name = "Preset 234",
        category = 4,
        color = Color3.fromRGB(250, 187, 190),
        color2 = Color3.fromRGB(153, 165, 122),
        accent = Color3.fromRGB(208, 156, 72),
        rings = 4,
        beams = 1,
        spikes = 9,
        particles = 22,
        size = 1.39,
        spin = 321,
        glow = 0.62,
        trans = 0.72,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 2.96,
        rarity = 6,
        unlocked = true,
    },
    [235] = {
        name = "Preset 235",
        category = 4,
        color = Color3.fromRGB(158, 111, 237),
        color2 = Color3.fromRGB(30, 114, 243),
        accent = Color3.fromRGB(146, 164, 239),
        rings = 0,
        beams = 2,
        spikes = 11,
        particles = 0,
        size = 2.23,
        spin = 216,
        glow = 0.62,
        trans = 0.44,
        material = 2,
        shape = 1,
        trail = false,
        pulse = 1.83,
        rarity = 2,
        unlocked = false,
    },
    [236] = {
        name = "Preset 236",
        category = 4,
        color = Color3.fromRGB(82, 42, 98),
        color2 = Color3.fromRGB(111, 244, 190),
        accent = Color3.fromRGB(209, 232, 131),
        rings = 2,
        beams = 8,
        spikes = 0,
        particles = 30,
        size = 2.73,
        spin = 196,
        glow = 0.94,
        trans = 0.34,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.41,
        rarity = 1,
        unlocked = true,
    },
    [237] = {
        name = "Preset 237",
        category = 1,
        color = Color3.fromRGB(237, 95, 99),
        color2 = Color3.fromRGB(169, 92, 143),
        accent = Color3.fromRGB(31, 125, 132),
        rings = 5,
        beams = 5,
        spikes = 10,
        particles = 30,
        size = 2.86,
        spin = 108,
        glow = 1.79,
        trans = 0.56,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 2.99,
        rarity = 5,
        unlocked = true,
    },
    [238] = {
        name = "Preset 238",
        category = 6,
        color = Color3.fromRGB(162, 107, 92),
        color2 = Color3.fromRGB(144, 81, 90),
        accent = Color3.fromRGB(222, 186, 152),
        rings = 1,
        beams = 2,
        spikes = 1,
        particles = 19,
        size = 1.57,
        spin = 127,
        glow = 1.72,
        trans = 0.06,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 2.93,
        rarity = 3,
        unlocked = false,
    },
    [239] = {
        name = "Preset 239",
        category = 1,
        color = Color3.fromRGB(221, 180, 223),
        color2 = Color3.fromRGB(114, 233, 121),
        accent = Color3.fromRGB(208, 52, 190),
        rings = 3,
        beams = 6,
        spikes = 11,
        particles = 40,
        size = 1.47,
        spin = 201,
        glow = 0.33,
        trans = 0.48,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 2.24,
        rarity = 4,
        unlocked = true,
    },
    [240] = {
        name = "Preset 240",
        category = 3,
        color = Color3.fromRGB(38, 157, 158),
        color2 = Color3.fromRGB(157, 44, 250),
        accent = Color3.fromRGB(149, 121, 178),
        rings = 0,
        beams = 7,
        spikes = 3,
        particles = 32,
        size = 0.88,
        spin = 40,
        glow = 1.71,
        trans = 0.51,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 2.89,
        rarity = 6,
        unlocked = true,
    },
    [241] = {
        name = "Preset 241",
        category = 5,
        color = Color3.fromRGB(69, 46, 116),
        color2 = Color3.fromRGB(244, 41, 167),
        accent = Color3.fromRGB(81, 145, 185),
        rings = 6,
        beams = 0,
        spikes = 2,
        particles = 31,
        size = 1.14,
        spin = 248,
        glow = 0.74,
        trans = 0.26,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 2.92,
        rarity = 1,
        unlocked = false,
    },
    [242] = {
        name = "Preset 242",
        category = 1,
        color = Color3.fromRGB(60, 169, 173),
        color2 = Color3.fromRGB(86, 92, 83),
        accent = Color3.fromRGB(136, 243, 42),
        rings = 1,
        beams = 7,
        spikes = 6,
        particles = 27,
        size = 2.34,
        spin = 218,
        glow = 0.67,
        trans = 0.2,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 2.23,
        rarity = 7,
        unlocked = true,
    },
    [243] = {
        name = "Preset 243",
        category = 2,
        color = Color3.fromRGB(161, 204, 173),
        color2 = Color3.fromRGB(220, 120, 62),
        accent = Color3.fromRGB(242, 252, 250),
        rings = 5,
        beams = 5,
        spikes = 8,
        particles = 38,
        size = 1.97,
        spin = 355,
        glow = 1.32,
        trans = 0.28,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 1.48,
        rarity = 4,
        unlocked = true,
    },
    [244] = {
        name = "Preset 244",
        category = 2,
        color = Color3.fromRGB(211, 155, 125),
        color2 = Color3.fromRGB(215, 177, 181),
        accent = Color3.fromRGB(253, 51, 155),
        rings = 0,
        beams = 6,
        spikes = 1,
        particles = 2,
        size = 1.21,
        spin = 24,
        glow = 0.48,
        trans = 0.29,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 2.66,
        rarity = 7,
        unlocked = false,
    },
    [245] = {
        name = "Preset 245",
        category = 6,
        color = Color3.fromRGB(56, 231, 56),
        color2 = Color3.fromRGB(203, 150, 208),
        accent = Color3.fromRGB(89, 199, 135),
        rings = 0,
        beams = 2,
        spikes = 5,
        particles = 24,
        size = 2.38,
        spin = 336,
        glow = 1.75,
        trans = 0.45,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.66,
        rarity = 7,
        unlocked = true,
    },
    [246] = {
        name = "Preset 246",
        category = 6,
        color = Color3.fromRGB(86, 213, 244),
        color2 = Color3.fromRGB(111, 224, 192),
        accent = Color3.fromRGB(251, 79, 61),
        rings = 0,
        beams = 3,
        spikes = 2,
        particles = 39,
        size = 1.31,
        spin = 96,
        glow = 1.38,
        trans = 0.49,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 2.54,
        rarity = 4,
        unlocked = true,
    },
    [247] = {
        name = "Preset 247",
        category = 6,
        color = Color3.fromRGB(202, 179, 74),
        color2 = Color3.fromRGB(113, 37, 212),
        accent = Color3.fromRGB(247, 130, 226),
        rings = 0,
        beams = 6,
        spikes = 6,
        particles = 18,
        size = 2.82,
        spin = 117,
        glow = 0.62,
        trans = 0.12,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 1.04,
        rarity = 1,
        unlocked = true,
    },
    [248] = {
        name = "Preset 248",
        category = 2,
        color = Color3.fromRGB(122, 92, 46),
        color2 = Color3.fromRGB(35, 237, 209),
        accent = Color3.fromRGB(50, 236, 167),
        rings = 6,
        beams = 4,
        spikes = 8,
        particles = 13,
        size = 2.69,
        spin = 181,
        glow = 0.43,
        trans = 0.48,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 1.61,
        rarity = 2,
        unlocked = true,
    },
    [249] = {
        name = "Preset 249",
        category = 3,
        color = Color3.fromRGB(32, 233, 106),
        color2 = Color3.fromRGB(195, 37, 187),
        accent = Color3.fromRGB(169, 198, 183),
        rings = 1,
        beams = 0,
        spikes = 5,
        particles = 21,
        size = 1.23,
        spin = 327,
        glow = 1.36,
        trans = 0.65,
        material = 2,
        shape = 3,
        trail = false,
        pulse = 0.86,
        rarity = 5,
        unlocked = true,
    },
    [250] = {
        name = "Preset 250",
        category = 5,
        color = Color3.fromRGB(148, 239, 224),
        color2 = Color3.fromRGB(83, 235, 89),
        accent = Color3.fromRGB(210, 147, 222),
        rings = 5,
        beams = 4,
        spikes = 12,
        particles = 36,
        size = 0.65,
        spin = 80,
        glow = 0.65,
        trans = 0.71,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 2.14,
        rarity = 3,
        unlocked = true,
    },
    [251] = {
        name = "Preset 251",
        category = 1,
        color = Color3.fromRGB(166, 141, 223),
        color2 = Color3.fromRGB(227, 250, 31),
        accent = Color3.fromRGB(197, 198, 246),
        rings = 2,
        beams = 6,
        spikes = 7,
        particles = 13,
        size = 2.46,
        spin = 151,
        glow = 1.93,
        trans = 0.49,
        material = 2,
        shape = 2,
        trail = true,
        pulse = 0.51,
        rarity = 8,
        unlocked = false,
    },
    [252] = {
        name = "Preset 252",
        category = 2,
        color = Color3.fromRGB(232, 239, 174),
        color2 = Color3.fromRGB(55, 162, 248),
        accent = Color3.fromRGB(173, 68, 212),
        rings = 1,
        beams = 0,
        spikes = 2,
        particles = 4,
        size = 1.42,
        spin = 119,
        glow = 1.67,
        trans = 0.39,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 2.3,
        rarity = 3,
        unlocked = false,
    },
    [253] = {
        name = "Preset 253",
        category = 5,
        color = Color3.fromRGB(166, 227, 45),
        color2 = Color3.fromRGB(105, 232, 166),
        accent = Color3.fromRGB(87, 72, 124),
        rings = 4,
        beams = 8,
        spikes = 7,
        particles = 21,
        size = 0.9,
        spin = 327,
        glow = 0.47,
        trans = 0.21,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.83,
        rarity = 8,
        unlocked = true,
    },
    [254] = {
        name = "Preset 254",
        category = 5,
        color = Color3.fromRGB(180, 181, 47),
        color2 = Color3.fromRGB(78, 239, 178),
        accent = Color3.fromRGB(164, 166, 167),
        rings = 5,
        beams = 4,
        spikes = 11,
        particles = 32,
        size = 2.55,
        spin = 291,
        glow = 0.44,
        trans = 0.12,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 1.72,
        rarity = 4,
        unlocked = true,
    },
    [255] = {
        name = "Preset 255",
        category = 4,
        color = Color3.fromRGB(92, 161, 76),
        color2 = Color3.fromRGB(46, 230, 34),
        accent = Color3.fromRGB(218, 254, 251),
        rings = 2,
        beams = 5,
        spikes = 10,
        particles = 1,
        size = 0.72,
        spin = 1,
        glow = 1.14,
        trans = 0.48,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.3,
        rarity = 2,
        unlocked = true,
    },
    [256] = {
        name = "Preset 256",
        category = 4,
        color = Color3.fromRGB(136, 49, 228),
        color2 = Color3.fromRGB(142, 37, 219),
        accent = Color3.fromRGB(176, 69, 84),
        rings = 5,
        beams = 0,
        spikes = 7,
        particles = 23,
        size = 1.94,
        spin = 0,
        glow = 1.93,
        trans = 0.59,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 0.89,
        rarity = 1,
        unlocked = true,
    },
    [257] = {
        name = "Preset 257",
        category = 6,
        color = Color3.fromRGB(200, 43, 253),
        color2 = Color3.fromRGB(204, 224, 217),
        accent = Color3.fromRGB(152, 147, 221),
        rings = 2,
        beams = 5,
        spikes = 5,
        particles = 31,
        size = 1.82,
        spin = 36,
        glow = 1.78,
        trans = 0.64,
        material = 3,
        shape = 3,
        trail = true,
        pulse = 1.11,
        rarity = 6,
        unlocked = false,
    },
    [258] = {
        name = "Preset 258",
        category = 5,
        color = Color3.fromRGB(141, 188, 176),
        color2 = Color3.fromRGB(77, 113, 167),
        accent = Color3.fromRGB(218, 227, 176),
        rings = 0,
        beams = 8,
        spikes = 0,
        particles = 30,
        size = 2.48,
        spin = 146,
        glow = 1.59,
        trans = 0.26,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 1.77,
        rarity = 2,
        unlocked = true,
    },
    [259] = {
        name = "Preset 259",
        category = 2,
        color = Color3.fromRGB(84, 183, 166),
        color2 = Color3.fromRGB(106, 187, 71),
        accent = Color3.fromRGB(176, 80, 178),
        rings = 1,
        beams = 4,
        spikes = 11,
        particles = 13,
        size = 1.54,
        spin = 292,
        glow = 0.64,
        trans = 0.12,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 2.87,
        rarity = 5,
        unlocked = true,
    },
    [260] = {
        name = "Preset 260",
        category = 3,
        color = Color3.fromRGB(88, 115, 255),
        color2 = Color3.fromRGB(255, 224, 143),
        accent = Color3.fromRGB(87, 231, 231),
        rings = 6,
        beams = 0,
        spikes = 3,
        particles = 32,
        size = 2.42,
        spin = 175,
        glow = 1.78,
        trans = 0.06,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 2.9,
        rarity = 4,
        unlocked = true,
    },
    [261] = {
        name = "Preset 261",
        category = 3,
        color = Color3.fromRGB(101, 82, 145),
        color2 = Color3.fromRGB(248, 211, 115),
        accent = Color3.fromRGB(73, 180, 173),
        rings = 3,
        beams = 7,
        spikes = 7,
        particles = 2,
        size = 2.76,
        spin = 137,
        glow = 1.88,
        trans = 0.7,
        material = 4,
        shape = 1,
        trail = true,
        pulse = 1.88,
        rarity = 8,
        unlocked = false,
    },
    [262] = {
        name = "Preset 262",
        category = 3,
        color = Color3.fromRGB(40, 170, 103),
        color2 = Color3.fromRGB(43, 52, 96),
        accent = Color3.fromRGB(215, 208, 238),
        rings = 1,
        beams = 0,
        spikes = 8,
        particles = 22,
        size = 1.87,
        spin = 34,
        glow = 0.45,
        trans = 0.74,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 2.04,
        rarity = 3,
        unlocked = true,
    },
    [263] = {
        name = "Preset 263",
        category = 5,
        color = Color3.fromRGB(88, 158, 226),
        color2 = Color3.fromRGB(125, 247, 210),
        accent = Color3.fromRGB(187, 215, 177),
        rings = 3,
        beams = 1,
        spikes = 12,
        particles = 39,
        size = 2.47,
        spin = 1,
        glow = 0.66,
        trans = 0.57,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 1.0,
        rarity = 7,
        unlocked = false,
    },
    [264] = {
        name = "Preset 264",
        category = 2,
        color = Color3.fromRGB(128, 202, 252),
        color2 = Color3.fromRGB(254, 196, 182),
        accent = Color3.fromRGB(231, 207, 117),
        rings = 5,
        beams = 2,
        spikes = 2,
        particles = 12,
        size = 2.37,
        spin = 236,
        glow = 1.5,
        trans = 0.29,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 0.57,
        rarity = 8,
        unlocked = true,
    },
    [265] = {
        name = "Preset 265",
        category = 4,
        color = Color3.fromRGB(105, 239, 182),
        color2 = Color3.fromRGB(72, 101, 117),
        accent = Color3.fromRGB(189, 111, 132),
        rings = 3,
        beams = 4,
        spikes = 9,
        particles = 4,
        size = 1.7,
        spin = 22,
        glow = 1.29,
        trans = 0.65,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 1.64,
        rarity = 3,
        unlocked = false,
    },
    [266] = {
        name = "Preset 266",
        category = 5,
        color = Color3.fromRGB(134, 59, 211),
        color2 = Color3.fromRGB(151, 111, 195),
        accent = Color3.fromRGB(111, 76, 64),
        rings = 2,
        beams = 4,
        spikes = 8,
        particles = 7,
        size = 0.72,
        spin = 23,
        glow = 0.43,
        trans = 0.8,
        material = 3,
        shape = 3,
        trail = false,
        pulse = 0.69,
        rarity = 4,
        unlocked = true,
    },
    [267] = {
        name = "Preset 267",
        category = 1,
        color = Color3.fromRGB(84, 52, 242),
        color2 = Color3.fromRGB(158, 229, 229),
        accent = Color3.fromRGB(49, 177, 63),
        rings = 0,
        beams = 0,
        spikes = 2,
        particles = 0,
        size = 1.31,
        spin = 287,
        glow = 0.54,
        trans = 0.28,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.68,
        rarity = 8,
        unlocked = true,
    },
    [268] = {
        name = "Preset 268",
        category = 4,
        color = Color3.fromRGB(203, 113, 248),
        color2 = Color3.fromRGB(82, 116, 221),
        accent = Color3.fromRGB(89, 86, 226),
        rings = 0,
        beams = 2,
        spikes = 5,
        particles = 20,
        size = 0.99,
        spin = 327,
        glow = 1.83,
        trans = 0.54,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.61,
        rarity = 2,
        unlocked = true,
    },
    [269] = {
        name = "Preset 269",
        category = 1,
        color = Color3.fromRGB(57, 195, 143),
        color2 = Color3.fromRGB(44, 126, 79),
        accent = Color3.fromRGB(229, 53, 184),
        rings = 6,
        beams = 3,
        spikes = 8,
        particles = 26,
        size = 2.17,
        spin = 246,
        glow = 1.86,
        trans = 0.42,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.25,
        rarity = 2,
        unlocked = true,
    },
    [270] = {
        name = "Preset 270",
        category = 5,
        color = Color3.fromRGB(141, 177, 122),
        color2 = Color3.fromRGB(172, 89, 75),
        accent = Color3.fromRGB(235, 196, 186),
        rings = 3,
        beams = 1,
        spikes = 7,
        particles = 34,
        size = 1.69,
        spin = 122,
        glow = 0.64,
        trans = 0.26,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.39,
        rarity = 5,
        unlocked = true,
    },
    [271] = {
        name = "Preset 271",
        category = 5,
        color = Color3.fromRGB(158, 40, 130),
        color2 = Color3.fromRGB(116, 43, 176),
        accent = Color3.fromRGB(244, 203, 200),
        rings = 4,
        beams = 6,
        spikes = 12,
        particles = 38,
        size = 0.96,
        spin = 315,
        glow = 1.18,
        trans = 0.54,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 0.94,
        rarity = 4,
        unlocked = true,
    },
    [272] = {
        name = "Preset 272",
        category = 5,
        color = Color3.fromRGB(236, 43, 212),
        color2 = Color3.fromRGB(191, 89, 120),
        accent = Color3.fromRGB(168, 110, 134),
        rings = 4,
        beams = 8,
        spikes = 10,
        particles = 40,
        size = 2.92,
        spin = 39,
        glow = 1.87,
        trans = 0.19,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 2.37,
        rarity = 1,
        unlocked = true,
    },
    [273] = {
        name = "Preset 273",
        category = 3,
        color = Color3.fromRGB(254, 236, 206),
        color2 = Color3.fromRGB(51, 116, 132),
        accent = Color3.fromRGB(202, 174, 182),
        rings = 5,
        beams = 7,
        spikes = 4,
        particles = 31,
        size = 0.53,
        spin = 38,
        glow = 0.7,
        trans = 0.38,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 0.72,
        rarity = 5,
        unlocked = true,
    },
    [274] = {
        name = "Preset 274",
        category = 4,
        color = Color3.fromRGB(238, 43, 221),
        color2 = Color3.fromRGB(236, 131, 126),
        accent = Color3.fromRGB(141, 153, 219),
        rings = 1,
        beams = 6,
        spikes = 0,
        particles = 32,
        size = 2.9,
        spin = 71,
        glow = 0.31,
        trans = 0.16,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 1.97,
        rarity = 3,
        unlocked = true,
    },
    [275] = {
        name = "Preset 275",
        category = 2,
        color = Color3.fromRGB(248, 179, 219),
        color2 = Color3.fromRGB(189, 220, 52),
        accent = Color3.fromRGB(108, 96, 187),
        rings = 0,
        beams = 5,
        spikes = 4,
        particles = 11,
        size = 2.69,
        spin = 130,
        glow = 0.8,
        trans = 0.13,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.02,
        rarity = 7,
        unlocked = true,
    },
    [276] = {
        name = "Preset 276",
        category = 3,
        color = Color3.fromRGB(97, 134, 154),
        color2 = Color3.fromRGB(148, 217, 132),
        accent = Color3.fromRGB(43, 151, 249),
        rings = 3,
        beams = 0,
        spikes = 0,
        particles = 10,
        size = 2.36,
        spin = 109,
        glow = 1.76,
        trans = 0.55,
        material = 4,
        shape = 3,
        trail = false,
        pulse = 2.17,
        rarity = 5,
        unlocked = true,
    },
    [277] = {
        name = "Preset 277",
        category = 4,
        color = Color3.fromRGB(56, 149, 186),
        color2 = Color3.fromRGB(255, 243, 245),
        accent = Color3.fromRGB(114, 180, 132),
        rings = 2,
        beams = 1,
        spikes = 0,
        particles = 0,
        size = 1.11,
        spin = 20,
        glow = 1.91,
        trans = 0.78,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 1.95,
        rarity = 5,
        unlocked = true,
    },
    [278] = {
        name = "Preset 278",
        category = 2,
        color = Color3.fromRGB(199, 220, 250),
        color2 = Color3.fromRGB(105, 126, 193),
        accent = Color3.fromRGB(78, 228, 210),
        rings = 1,
        beams = 6,
        spikes = 0,
        particles = 29,
        size = 2.29,
        spin = 300,
        glow = 1.77,
        trans = 0.39,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 2.58,
        rarity = 3,
        unlocked = true,
    },
    [279] = {
        name = "Preset 279",
        category = 4,
        color = Color3.fromRGB(208, 131, 109),
        color2 = Color3.fromRGB(67, 181, 133),
        accent = Color3.fromRGB(65, 213, 116),
        rings = 2,
        beams = 6,
        spikes = 11,
        particles = 36,
        size = 2.45,
        spin = 146,
        glow = 0.28,
        trans = 0.18,
        material = 4,
        shape = 2,
        trail = true,
        pulse = 2.01,
        rarity = 3,
        unlocked = true,
    },
    [280] = {
        name = "Preset 280",
        category = 2,
        color = Color3.fromRGB(177, 240, 34),
        color2 = Color3.fromRGB(212, 61, 139),
        accent = Color3.fromRGB(37, 132, 53),
        rings = 4,
        beams = 6,
        spikes = 6,
        particles = 40,
        size = 0.58,
        spin = 111,
        glow = 0.21,
        trans = 0.44,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 2.06,
        rarity = 2,
        unlocked = true,
    },
    [281] = {
        name = "Preset 281",
        category = 5,
        color = Color3.fromRGB(119, 243, 149),
        color2 = Color3.fromRGB(229, 120, 161),
        accent = Color3.fromRGB(216, 43, 70),
        rings = 4,
        beams = 1,
        spikes = 6,
        particles = 9,
        size = 1.34,
        spin = 352,
        glow = 0.8,
        trans = 0.14,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 2.14,
        rarity = 8,
        unlocked = false,
    },
    [282] = {
        name = "Preset 282",
        category = 5,
        color = Color3.fromRGB(225, 203, 107),
        color2 = Color3.fromRGB(205, 244, 160),
        accent = Color3.fromRGB(130, 227, 234),
        rings = 2,
        beams = 7,
        spikes = 5,
        particles = 21,
        size = 0.54,
        spin = 189,
        glow = 0.78,
        trans = 0.7,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 2.23,
        rarity = 6,
        unlocked = true,
    },
    [283] = {
        name = "Preset 283",
        category = 6,
        color = Color3.fromRGB(169, 163, 208),
        color2 = Color3.fromRGB(87, 238, 50),
        accent = Color3.fromRGB(195, 191, 192),
        rings = 1,
        beams = 7,
        spikes = 0,
        particles = 37,
        size = 1.17,
        spin = 271,
        glow = 1.17,
        trans = 0.23,
        material = 2,
        shape = 2,
        trail = false,
        pulse = 0.65,
        rarity = 6,
        unlocked = true,
    },
    [284] = {
        name = "Preset 284",
        category = 3,
        color = Color3.fromRGB(41, 106, 201),
        color2 = Color3.fromRGB(93, 160, 202),
        accent = Color3.fromRGB(214, 86, 45),
        rings = 4,
        beams = 7,
        spikes = 10,
        particles = 4,
        size = 0.81,
        spin = 53,
        glow = 0.72,
        trans = 0.6,
        material = 1,
        shape = 3,
        trail = false,
        pulse = 2.22,
        rarity = 8,
        unlocked = true,
    },
    [285] = {
        name = "Preset 285",
        category = 5,
        color = Color3.fromRGB(192, 114, 32),
        color2 = Color3.fromRGB(185, 94, 157),
        accent = Color3.fromRGB(81, 42, 226),
        rings = 6,
        beams = 1,
        spikes = 4,
        particles = 8,
        size = 1.25,
        spin = 152,
        glow = 0.88,
        trans = 0.53,
        material = 1,
        shape = 1,
        trail = true,
        pulse = 0.75,
        rarity = 5,
        unlocked = true,
    },
    [286] = {
        name = "Preset 286",
        category = 4,
        color = Color3.fromRGB(85, 176, 140),
        color2 = Color3.fromRGB(118, 78, 122),
        accent = Color3.fromRGB(33, 60, 218),
        rings = 4,
        beams = 4,
        spikes = 0,
        particles = 35,
        size = 0.82,
        spin = 32,
        glow = 0.48,
        trans = 0.28,
        material = 3,
        shape = 2,
        trail = true,
        pulse = 1.74,
        rarity = 2,
        unlocked = true,
    },
    [287] = {
        name = "Preset 287",
        category = 5,
        color = Color3.fromRGB(98, 250, 215),
        color2 = Color3.fromRGB(85, 177, 51),
        accent = Color3.fromRGB(52, 55, 122),
        rings = 3,
        beams = 8,
        spikes = 6,
        particles = 32,
        size = 1.13,
        spin = 163,
        glow = 1.98,
        trans = 0.38,
        material = 3,
        shape = 1,
        trail = false,
        pulse = 1.89,
        rarity = 8,
        unlocked = true,
    },
    [288] = {
        name = "Preset 288",
        category = 1,
        color = Color3.fromRGB(112, 207, 217),
        color2 = Color3.fromRGB(237, 165, 63),
        accent = Color3.fromRGB(248, 245, 190),
        rings = 0,
        beams = 4,
        spikes = 12,
        particles = 8,
        size = 2.03,
        spin = 286,
        glow = 0.76,
        trans = 0.48,
        material = 1,
        shape = 2,
        trail = false,
        pulse = 1.51,
        rarity = 8,
        unlocked = false,
    },
    [289] = {
        name = "Preset 289",
        category = 5,
        color = Color3.fromRGB(63, 204, 156),
        color2 = Color3.fromRGB(147, 104, 206),
        accent = Color3.fromRGB(189, 106, 218),
        rings = 1,
        beams = 3,
        spikes = 6,
        particles = 32,
        size = 1.75,
        spin = 13,
        glow = 0.21,
        trans = 0.41,
        material = 1,
        shape = 2,
        trail = true,
        pulse = 1.78,
        rarity = 6,
        unlocked = true,
    },
    [290] = {
        name = "Preset 290",
        category = 1,
        color = Color3.fromRGB(127, 195, 192),
        color2 = Color3.fromRGB(177, 35, 79),
        accent = Color3.fromRGB(193, 248, 205),
        rings = 0,
        beams = 5,
        spikes = 11,
        particles = 18,
        size = 1.13,
        spin = 239,
        glow = 0.49,
        trans = 0.39,
        material = 2,
        shape = 1,
        trail = true,
        pulse = 0.5,
        rarity = 2,
        unlocked = false,
    },
    [291] = {
        name = "Preset 291",
        category = 5,
        color = Color3.fromRGB(79, 176, 98),
        color2 = Color3.fromRGB(82, 30, 33),
        accent = Color3.fromRGB(123, 56, 152),
        rings = 2,
        beams = 1,
        spikes = 3,
        particles = 34,
        size = 2.08,
        spin = 259,
        glow = 1.27,
        trans = 0.24,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 2.87,
        rarity = 2,
        unlocked = true,
    },
    [292] = {
        name = "Preset 292",
        category = 3,
        color = Color3.fromRGB(177, 100, 162),
        color2 = Color3.fromRGB(213, 190, 181),
        accent = Color3.fromRGB(45, 135, 190),
        rings = 6,
        beams = 0,
        spikes = 4,
        particles = 5,
        size = 0.84,
        spin = 121,
        glow = 0.21,
        trans = 0.26,
        material = 4,
        shape = 1,
        trail = false,
        pulse = 0.56,
        rarity = 8,
        unlocked = false,
    },
    [293] = {
        name = "Preset 293",
        category = 2,
        color = Color3.fromRGB(46, 110, 148),
        color2 = Color3.fromRGB(181, 110, 91),
        accent = Color3.fromRGB(143, 235, 43),
        rings = 6,
        beams = 7,
        spikes = 10,
        particles = 14,
        size = 2.68,
        spin = 135,
        glow = 0.78,
        trans = 0.75,
        material = 4,
        shape = 2,
        trail = false,
        pulse = 2.69,
        rarity = 7,
        unlocked = true,
    },
    [294] = {
        name = "Preset 294",
        category = 5,
        color = Color3.fromRGB(175, 120, 52),
        color2 = Color3.fromRGB(101, 68, 69),
        accent = Color3.fromRGB(43, 189, 165),
        rings = 4,
        beams = 1,
        spikes = 4,
        particles = 0,
        size = 1.31,
        spin = 136,
        glow = 1.08,
        trans = 0.78,
        material = 1,
        shape = 1,
        trail = false,
        pulse = 1.91,
        rarity = 3,
        unlocked = true,
    },
    [295] = {
        name = "Preset 295",
        category = 6,
        color = Color3.fromRGB(115, 246, 252),
        color2 = Color3.fromRGB(184, 72, 70),
        accent = Color3.fromRGB(88, 252, 237),
        rings = 5,
        beams = 6,
        spikes = 7,
        particles = 1,
        size = 1.33,
        spin = 344,
        glow = 1.28,
        trans = 0.56,
        material = 3,
        shape = 2,
        trail = false,
        pulse = 1.65,
        rarity = 1,
        unlocked = true,
    },
    [296] = {
        name = "Preset 296",
        category = 1,
        color = Color3.fromRGB(31, 100, 154),
        color2 = Color3.fromRGB(105, 158, 217),
        accent = Color3.fromRGB(125, 157, 31),
        rings = 6,
        beams = 1,
        spikes = 4,
        particles = 6,
        size = 1.13,
        spin = 346,
        glow = 1.46,
        trans = 0.23,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 0.77,
        rarity = 6,
        unlocked = true,
    },
    [297] = {
        name = "Preset 297",
        category = 1,
        color = Color3.fromRGB(214, 83, 32),
        color2 = Color3.fromRGB(56, 33, 175),
        accent = Color3.fromRGB(192, 164, 138),
        rings = 1,
        beams = 6,
        spikes = 9,
        particles = 15,
        size = 2.98,
        spin = 324,
        glow = 1.49,
        trans = 0.78,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 1.74,
        rarity = 8,
        unlocked = true,
    },
    [298] = {
        name = "Preset 298",
        category = 3,
        color = Color3.fromRGB(45, 45, 103),
        color2 = Color3.fromRGB(109, 195, 164),
        accent = Color3.fromRGB(194, 134, 126),
        rings = 1,
        beams = 7,
        spikes = 5,
        particles = 6,
        size = 1.36,
        spin = 51,
        glow = 0.7,
        trans = 0.48,
        material = 2,
        shape = 3,
        trail = true,
        pulse = 0.91,
        rarity = 5,
        unlocked = true,
    },
    [299] = {
        name = "Preset 299",
        category = 2,
        color = Color3.fromRGB(146, 40, 83),
        color2 = Color3.fromRGB(236, 225, 187),
        accent = Color3.fromRGB(81, 103, 120),
        rings = 4,
        beams = 0,
        spikes = 6,
        particles = 5,
        size = 0.93,
        spin = 259,
        glow = 1.65,
        trans = 0.2,
        material = 4,
        shape = 3,
        trail = true,
        pulse = 2.71,
        rarity = 7,
        unlocked = false,
    },
    [300] = {
        name = "Preset 300",
        category = 6,
        color = Color3.fromRGB(46, 196, 123),
        color2 = Color3.fromRGB(165, 218, 230),
        accent = Color3.fromRGB(151, 117, 232),
        rings = 5,
        beams = 8,
        spikes = 7,
        particles = 22,
        size = 2.33,
        spin = 349,
        glow = 0.9,
        trans = 0.73,
        material = 1,
        shape = 3,
        trail = true,
        pulse = 1.5,
        rarity = 2,
        unlocked = false,
    },
}

local presetModel = nil
local presetParts = {}
local presetEmitters = {}

local function clearPreset()
    if presetModel then pcall(function() presetModel:Destroy() end) end
    presetModel = nil
    presetParts = {}
    presetEmitters = {}
end

local function buildPreset()
    clearPreset()
    if not Config.presetSystem.enabled then return end
    local def = COSMETIC_PRESETS[Config.presetSystem.selected or 1] or COSMETIC_PRESETS[1]
    if not def then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local model = new("Model", { Name = "PresetCosmetic" }, fxFolder)
    presetModel = model
    local col = Config.presetSystem.rainbow
        and Color3.fromHSV((tick()*0.2)%1, 0.8, 1)
        or Config.presetSystem.color
    local scale = def.size * (Config.presetSystem.size or 1)
    local mats = { Enum.Material.Neon, Enum.Material.ForceField, Enum.Material.SmoothPlastic, Enum.Material.Glass }
    local mat = mats[def.material] or Enum.Material.Neon
    -- core
    local core = fxPart(model, Vector3.new(0.8,0.8,0.8)*scale, CFrame.new(0,0,0), col, def.trans, mat, Enum.PartType.Ball)
    presetParts[#presetParts+1] = core
    -- rings
    for i = 1, def.rings do
        local r = (1 + i*0.5)*scale
        fxPart(model, Vector3.new(0.08, r*2, r*2)*scale, CFrame.new(0,0,0)*CFrame.Angles(0,i*0.8,math.rad(90)), col, def.trans+0.1, mat, Enum.PartType.Cylinder)
    end
    -- beams
    for i = 1, def.beams do
        local a = (i-1)*math.pi*2/math.max(def.beams,1)
        local dir = Vector3.new(math.cos(a), 0.2, math.sin(a))
        local len = (1.5 + (i%3)*0.5)*scale
        fxPart(model, Vector3.new(0.1,0.1,len)*scale, CFrame.lookAt(dir*len*0.5, dir*len*0.5+dir), col:Lerp(def.color2, i%2), def.trans+0.1, mat, Enum.PartType.Block)
    end
    -- spikes
    for i = 1, def.spikes do
        local a = (i-1)*math.pi*2/math.max(def.spikes,1)
        local dir = Vector3.new(math.cos(a), (i%2==0) and 0.4 or -0.3, math.sin(a)).Unit
        local len = (0.8 + (i%4)*0.2)*scale
        fxPart(model, Vector3.new(0.1,0.1,len)*scale, CFrame.lookAt(dir*len*0.5, dir*len*0.5+dir), col:Lerp(def.accent, i%3), def.trans+0.15, mat, Enum.PartType.Block)
    end
    -- particles
    if Config.presetSystem.particles and def.particles > 0 then
        local em = new("ParticleEmitter", {
            Name = "PresetParticles",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, def.color2),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2*scale), NumberSequenceKeypoint.new(1, 0) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,0.15), NumberSequenceKeypoint.new(1,1) }),
            Lifetime = NumberRange.new(0.8, 1.6),
            Speed = NumberRange.new(1, 4),
            SpreadAngle = Vector2.new(180,180),
            Rate = def.particles,
            LightEmission = 1,
        }, core)
        presetEmitters[#presetEmitters+1] = em
    end
    if Config.presetSystem.glow then
        new("PointLight", { Brightness = def.glow*2, Range = 18*scale, Color = col }, core)
        new("Highlight", { FillColor = col, OutlineColor = def.color2, FillTransparency = 0.6, OutlineTransparency = 0.25 }, model)
    end
end

local function updatePreset(dt)
    if not Config.presetSystem.enabled then
        clearPreset()
        return
    end
    if not presetModel then buildPreset() end
    if not presetModel then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local t = tick()
    local col = Config.presetSystem.rainbow and Color3.fromHSV((t*0.2)%1,0.8,1) or Config.presetSystem.color
    local def = COSMETIC_PRESETS[Config.presetSystem.selected or 1] or COSMETIC_PRESETS[1]
    local scale = def and def.size or 1
    if def then
        scale = def.size * (Config.presetSystem.size or 1)
        local pulse = 1 + math.sin(t*def.pulse)*0.08
        for _, p in ipairs(presetParts) do
            if p and p.Parent then
                p.Color = col
                p.CFrame = p.CFrame * CFrame.Angles(0, math.rad(Config.presetSystem.spin or 60)*dt, 0)
            end
        end
        for _, e in ipairs(presetEmitters) do
            if e and e.Parent then e.Color = ColorSequence.new(col, def.color2) end
        end
    end
end

--// UI
local presetPage = pages.cosmetic
section(presetPage, "preset system (300 presets)")
toggleRow(presetPage, "Preset system", Config.presetSystem.enabled, function(v)
    Config.presetSystem.enabled = v
    if v then buildPreset() else clearPreset() end
end)
cycleRow(presetPage, "Preset", (function()
    local t = {}
    for _, d in ipairs(COSMETIC_PRESETS) do t[#t+1] = d.name end
    return t
end)(), Config.presetSystem.selected, function(i)
    Config.presetSystem.selected = i
    clearPreset()
end)
colorPicker(presetPage, "Preset color", Config.presetSystem, "color", function() clearPreset() end)
toggleRow(presetPage, "Rainbow", Config.presetSystem.rainbow, function(v) Config.presetSystem.rainbow = v end)
sliderRow(presetPage, "Size", 0.4, 3, Config.presetSystem.size, "x", function(v) Config.presetSystem.size = v end)
sliderRow(presetPage, "Spin", 0, 360, Config.presetSystem.spin, " deg/s", function(v) Config.presetSystem.spin = v end)
toggleRow(presetPage, "Glow", Config.presetSystem.glow, function(v) Config.presetSystem.glow = v end)
toggleRow(presetPage, "Particles", Config.presetSystem.particles, function(v) Config.presetSystem.particles = v end)

local _origUpdateExpansion13 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion13 then pcall(_origUpdateExpansion13, dt) end
    updatePreset(dt)
end

    print("Expansion 13 loaded: 300 cosmetic presets")
end
function initExpansion14()

--// ============================================================
--// EXPANSION 14: SKY / WEATHER / AURA PRESET CATALOGS
--// ============================================================

Config.presetSky = Config.presetSky or { enabled=false, selected=1 }
Config.presetWeather = Config.presetWeather or { enabled=false, selected=1 }
Config.presetAura = Config.presetAura or { enabled=false, selected=1 }

local SKY_PRESETS = {
    [1] = {
        name = "SKY_PRESETS 1",
        ambient = Color3.fromRGB(135, 139, 131),
        fog = Color3.fromRGB(119, 185, 30),
        exposure = 1.12,
        fogEnd = 471,
        stars = 66,
        clouds = 1,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.47,
        density = 0.26,
        rotation = 64,
        presetType = 4,
    },
    [2] = {
        name = "SKY_PRESETS 2",
        ambient = Color3.fromRGB(67, 119, 153),
        fog = Color3.fromRGB(177, 157, 187),
        exposure = 1.08,
        fogEnd = 407,
        stars = 86,
        clouds = 7,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.99,
        density = 0.72,
        rotation = 331,
        presetType = 7,
    },
    [3] = {
        name = "SKY_PRESETS 3",
        ambient = Color3.fromRGB(71, 110, 53),
        fog = Color3.fromRGB(78, 134, 54),
        exposure = 1.18,
        fogEnd = 239,
        stars = 40,
        clouds = 0,
        aurora = false,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.69,
        density = 0.78,
        rotation = 202,
        presetType = 8,
    },
    [4] = {
        name = "SKY_PRESETS 4",
        ambient = Color3.fromRGB(163, 171, 138),
        fog = Color3.fromRGB(180, 29, 136),
        exposure = 0.74,
        fogEnd = 329,
        stars = 15,
        clouds = 2,
        aurora = false,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.64,
        density = 0.89,
        rotation = 265,
        presetType = 3,
    },
    [5] = {
        name = "SKY_PRESETS 5",
        ambient = Color3.fromRGB(158, 102, 198),
        fog = Color3.fromRGB(56, 163, 65),
        exposure = 1.4,
        fogEnd = 188,
        stars = 74,
        clouds = 4,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.02,
        density = 0.27,
        rotation = 87,
        presetType = 4,
    },
    [6] = {
        name = "SKY_PRESETS 6",
        ambient = Color3.fromRGB(106, 108, 51),
        fog = Color3.fromRGB(184, 38, 146),
        exposure = 0.89,
        fogEnd = 189,
        stars = 29,
        clouds = 4,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.07,
        density = 0.88,
        rotation = 25,
        presetType = 1,
    },
    [7] = {
        name = "SKY_PRESETS 7",
        ambient = Color3.fromRGB(74, 114, 151),
        fog = Color3.fromRGB(62, 124, 25),
        exposure = 1.08,
        fogEnd = 331,
        stars = 32,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.85,
        density = 0.62,
        rotation = 275,
        presetType = 5,
    },
    [8] = {
        name = "SKY_PRESETS 8",
        ambient = Color3.fromRGB(25, 160, 186),
        fog = Color3.fromRGB(168, 144, 50),
        exposure = 1.08,
        fogEnd = 134,
        stars = 9,
        clouds = 7,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.27,
        density = 0.48,
        rotation = 247,
        presetType = 4,
    },
    [9] = {
        name = "SKY_PRESETS 9",
        ambient = Color3.fromRGB(57, 137, 144),
        fog = Color3.fromRGB(115, 148, 40),
        exposure = 1.16,
        fogEnd = 381,
        stars = 34,
        clouds = 1,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.42,
        density = 0.48,
        rotation = 21,
        presetType = 5,
    },
    [10] = {
        name = "SKY_PRESETS 10",
        ambient = Color3.fromRGB(65, 189, 197),
        fog = Color3.fromRGB(29, 78, 194),
        exposure = 0.52,
        fogEnd = 379,
        stars = 18,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.97,
        density = 0.48,
        rotation = 285,
        presetType = 1,
    },
    [11] = {
        name = "SKY_PRESETS 11",
        ambient = Color3.fromRGB(65, 71, 67),
        fog = Color3.fromRGB(185, 168, 117),
        exposure = 0.61,
        fogEnd = 177,
        stars = 84,
        clouds = 9,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.82,
        density = 0.89,
        rotation = 319,
        presetType = 6,
    },
    [12] = {
        name = "SKY_PRESETS 12",
        ambient = Color3.fromRGB(61, 36, 197),
        fog = Color3.fromRGB(27, 115, 119),
        exposure = 0.54,
        fogEnd = 424,
        stars = 19,
        clouds = 10,
        aurora = false,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.87,
        density = 0.44,
        rotation = 242,
        presetType = 4,
    },
    [13] = {
        name = "SKY_PRESETS 13",
        ambient = Color3.fromRGB(161, 31, 123),
        fog = Color3.fromRGB(174, 132, 121),
        exposure = 1.43,
        fogEnd = 240,
        stars = 34,
        clouds = 8,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.01,
        density = 0.54,
        rotation = 69,
        presetType = 2,
    },
    [14] = {
        name = "SKY_PRESETS 14",
        ambient = Color3.fromRGB(46, 130, 145),
        fog = Color3.fromRGB(86, 187, 166),
        exposure = 0.59,
        fogEnd = 232,
        stars = 40,
        clouds = 4,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.55,
        density = 0.67,
        rotation = 324,
        presetType = 8,
    },
    [15] = {
        name = "SKY_PRESETS 15",
        ambient = Color3.fromRGB(133, 84, 114),
        fog = Color3.fromRGB(112, 158, 119),
        exposure = 1.44,
        fogEnd = 208,
        stars = 53,
        clouds = 0,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.7,
        density = 0.73,
        rotation = 354,
        presetType = 7,
    },
    [16] = {
        name = "SKY_PRESETS 16",
        ambient = Color3.fromRGB(165, 162, 47),
        fog = Color3.fromRGB(95, 36, 128),
        exposure = 1.13,
        fogEnd = 229,
        stars = 47,
        clouds = 10,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.94,
        density = 0.75,
        rotation = 228,
        presetType = 8,
    },
    [17] = {
        name = "SKY_PRESETS 17",
        ambient = Color3.fromRGB(46, 166, 163),
        fog = Color3.fromRGB(88, 94, 173),
        exposure = 0.95,
        fogEnd = 500,
        stars = 42,
        clouds = 0,
        aurora = false,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.75,
        density = 0.99,
        rotation = 174,
        presetType = 3,
    },
    [18] = {
        name = "SKY_PRESETS 18",
        ambient = Color3.fromRGB(22, 87, 121),
        fog = Color3.fromRGB(84, 181, 97),
        exposure = 0.51,
        fogEnd = 457,
        stars = 72,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.1,
        density = 0.04,
        rotation = 177,
        presetType = 2,
    },
    [19] = {
        name = "SKY_PRESETS 19",
        ambient = Color3.fromRGB(172, 111, 22),
        fog = Color3.fromRGB(148, 144, 143),
        exposure = 1.04,
        fogEnd = 211,
        stars = 53,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 1.0,
        density = 0.24,
        rotation = 309,
        presetType = 3,
    },
    [20] = {
        name = "SKY_PRESETS 20",
        ambient = Color3.fromRGB(123, 31, 67),
        fog = Color3.fromRGB(134, 107, 39),
        exposure = 0.71,
        fogEnd = 470,
        stars = 69,
        clouds = 2,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.55,
        density = 0.73,
        rotation = 101,
        presetType = 6,
    },
    [21] = {
        name = "SKY_PRESETS 21",
        ambient = Color3.fromRGB(44, 53, 176),
        fog = Color3.fromRGB(177, 149, 142),
        exposure = 0.52,
        fogEnd = 86,
        stars = 40,
        clouds = 2,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.3,
        density = 0.17,
        rotation = 250,
        presetType = 8,
    },
    [22] = {
        name = "SKY_PRESETS 22",
        ambient = Color3.fromRGB(44, 157, 158),
        fog = Color3.fromRGB(61, 103, 65),
        exposure = 0.83,
        fogEnd = 339,
        stars = 61,
        clouds = 10,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.75,
        density = 0.02,
        rotation = 219,
        presetType = 2,
    },
    [23] = {
        name = "SKY_PRESETS 23",
        ambient = Color3.fromRGB(191, 68, 123),
        fog = Color3.fromRGB(23, 87, 100),
        exposure = 1.23,
        fogEnd = 70,
        stars = 57,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.49,
        density = 0.54,
        rotation = 126,
        presetType = 1,
    },
    [24] = {
        name = "SKY_PRESETS 24",
        ambient = Color3.fromRGB(76, 84, 100),
        fog = Color3.fromRGB(166, 41, 197),
        exposure = 0.89,
        fogEnd = 166,
        stars = 77,
        clouds = 9,
        aurora = false,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.76,
        density = 0.45,
        rotation = 329,
        presetType = 3,
    },
    [25] = {
        name = "SKY_PRESETS 25",
        ambient = Color3.fromRGB(121, 196, 46),
        fog = Color3.fromRGB(151, 102, 149),
        exposure = 1.07,
        fogEnd = 289,
        stars = 89,
        clouds = 0,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.58,
        density = 0.98,
        rotation = 43,
        presetType = 4,
    },
    [26] = {
        name = "SKY_PRESETS 26",
        ambient = Color3.fromRGB(94, 56, 188),
        fog = Color3.fromRGB(158, 53, 198),
        exposure = 0.75,
        fogEnd = 451,
        stars = 72,
        clouds = 4,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.34,
        density = 0.53,
        rotation = 293,
        presetType = 3,
    },
    [27] = {
        name = "SKY_PRESETS 27",
        ambient = Color3.fromRGB(146, 145, 87),
        fog = Color3.fromRGB(103, 84, 175),
        exposure = 0.95,
        fogEnd = 443,
        stars = 34,
        clouds = 1,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.41,
        density = 0.35,
        rotation = 105,
        presetType = 7,
    },
    [28] = {
        name = "SKY_PRESETS 28",
        ambient = Color3.fromRGB(59, 20, 56),
        fog = Color3.fromRGB(93, 83, 80),
        exposure = 1.28,
        fogEnd = 228,
        stars = 44,
        clouds = 0,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.68,
        density = 0.27,
        rotation = 157,
        presetType = 5,
    },
    [29] = {
        name = "SKY_PRESETS 29",
        ambient = Color3.fromRGB(78, 194, 171),
        fog = Color3.fromRGB(22, 193, 198),
        exposure = 1.45,
        fogEnd = 473,
        stars = 85,
        clouds = 5,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.89,
        density = 0.97,
        rotation = 130,
        presetType = 8,
    },
    [30] = {
        name = "SKY_PRESETS 30",
        ambient = Color3.fromRGB(107, 173, 89),
        fog = Color3.fromRGB(190, 182, 90),
        exposure = 0.85,
        fogEnd = 147,
        stars = 78,
        clouds = 9,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.16,
        density = 0.99,
        rotation = 240,
        presetType = 6,
    },
    [31] = {
        name = "SKY_PRESETS 31",
        ambient = Color3.fromRGB(113, 104, 24),
        fog = Color3.fromRGB(147, 64, 110),
        exposure = 1.12,
        fogEnd = 326,
        stars = 65,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.12,
        density = 0.65,
        rotation = 1,
        presetType = 2,
    },
    [32] = {
        name = "SKY_PRESETS 32",
        ambient = Color3.fromRGB(148, 165, 96),
        fog = Color3.fromRGB(122, 97, 121),
        exposure = 1.38,
        fogEnd = 210,
        stars = 18,
        clouds = 6,
        aurora = false,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.53,
        density = 0.92,
        rotation = 99,
        presetType = 6,
    },
    [33] = {
        name = "SKY_PRESETS 33",
        ambient = Color3.fromRGB(180, 93, 99),
        fog = Color3.fromRGB(167, 111, 65),
        exposure = 0.59,
        fogEnd = 456,
        stars = 83,
        clouds = 2,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.48,
        density = 0.44,
        rotation = 86,
        presetType = 5,
    },
    [34] = {
        name = "SKY_PRESETS 34",
        ambient = Color3.fromRGB(31, 113, 20),
        fog = Color3.fromRGB(30, 137, 156),
        exposure = 1.21,
        fogEnd = 157,
        stars = 25,
        clouds = 5,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.93,
        density = 0.89,
        rotation = 242,
        presetType = 1,
    },
    [35] = {
        name = "SKY_PRESETS 35",
        ambient = Color3.fromRGB(100, 185, 59),
        fog = Color3.fromRGB(41, 81, 195),
        exposure = 1.33,
        fogEnd = 179,
        stars = 80,
        clouds = 8,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.83,
        density = 0.12,
        rotation = 105,
        presetType = 6,
    },
    [36] = {
        name = "SKY_PRESETS 36",
        ambient = Color3.fromRGB(100, 52, 100),
        fog = Color3.fromRGB(35, 192, 64),
        exposure = 1.39,
        fogEnd = 145,
        stars = 38,
        clouds = 6,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.82,
        density = 0.17,
        rotation = 1,
        presetType = 1,
    },
    [37] = {
        name = "SKY_PRESETS 37",
        ambient = Color3.fromRGB(74, 103, 121),
        fog = Color3.fromRGB(96, 52, 88),
        exposure = 1.37,
        fogEnd = 97,
        stars = 51,
        clouds = 5,
        aurora = true,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.51,
        density = 0.78,
        rotation = 202,
        presetType = 7,
    },
    [38] = {
        name = "SKY_PRESETS 38",
        ambient = Color3.fromRGB(153, 95, 123),
        fog = Color3.fromRGB(73, 183, 131),
        exposure = 0.57,
        fogEnd = 470,
        stars = 58,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.65,
        density = 0.6,
        rotation = 4,
        presetType = 1,
    },
    [39] = {
        name = "SKY_PRESETS 39",
        ambient = Color3.fromRGB(52, 176, 131),
        fog = Color3.fromRGB(69, 103, 93),
        exposure = 1.02,
        fogEnd = 490,
        stars = 40,
        clouds = 6,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.91,
        density = 0.62,
        rotation = 234,
        presetType = 2,
    },
    [40] = {
        name = "SKY_PRESETS 40",
        ambient = Color3.fromRGB(27, 71, 72),
        fog = Color3.fromRGB(114, 140, 48),
        exposure = 1.15,
        fogEnd = 303,
        stars = 79,
        clouds = 0,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.24,
        density = 0.28,
        rotation = 30,
        presetType = 8,
    },
    [41] = {
        name = "SKY_PRESETS 41",
        ambient = Color3.fromRGB(81, 45, 199),
        fog = Color3.fromRGB(64, 112, 103),
        exposure = 1.35,
        fogEnd = 285,
        stars = 56,
        clouds = 9,
        aurora = false,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.52,
        density = 0.02,
        rotation = 149,
        presetType = 5,
    },
    [42] = {
        name = "SKY_PRESETS 42",
        ambient = Color3.fromRGB(104, 96, 134),
        fog = Color3.fromRGB(57, 155, 197),
        exposure = 0.96,
        fogEnd = 418,
        stars = 59,
        clouds = 6,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.96,
        density = 0.85,
        rotation = 262,
        presetType = 3,
    },
    [43] = {
        name = "SKY_PRESETS 43",
        ambient = Color3.fromRGB(140, 65, 28),
        fog = Color3.fromRGB(150, 183, 174),
        exposure = 1.23,
        fogEnd = 364,
        stars = 67,
        clouds = 6,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.52,
        density = 0.05,
        rotation = 282,
        presetType = 7,
    },
    [44] = {
        name = "SKY_PRESETS 44",
        ambient = Color3.fromRGB(177, 26, 86),
        fog = Color3.fromRGB(137, 55, 115),
        exposure = 0.86,
        fogEnd = 494,
        stars = 98,
        clouds = 7,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.1,
        density = 0.35,
        rotation = 76,
        presetType = 4,
    },
    [45] = {
        name = "SKY_PRESETS 45",
        ambient = Color3.fromRGB(48, 155, 68),
        fog = Color3.fromRGB(117, 41, 80),
        exposure = 1.11,
        fogEnd = 362,
        stars = 40,
        clouds = 0,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.7,
        density = 0.52,
        rotation = 305,
        presetType = 1,
    },
    [46] = {
        name = "SKY_PRESETS 46",
        ambient = Color3.fromRGB(197, 142, 24),
        fog = Color3.fromRGB(170, 149, 146),
        exposure = 1.35,
        fogEnd = 106,
        stars = 22,
        clouds = 5,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.15,
        density = 0.33,
        rotation = 233,
        presetType = 3,
    },
    [47] = {
        name = "SKY_PRESETS 47",
        ambient = Color3.fromRGB(165, 128, 48),
        fog = Color3.fromRGB(137, 109, 140),
        exposure = 0.62,
        fogEnd = 492,
        stars = 43,
        clouds = 3,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.61,
        density = 0.61,
        rotation = 153,
        presetType = 8,
    },
    [48] = {
        name = "SKY_PRESETS 48",
        ambient = Color3.fromRGB(71, 91, 72),
        fog = Color3.fromRGB(128, 154, 198),
        exposure = 0.86,
        fogEnd = 426,
        stars = 4,
        clouds = 7,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.23,
        density = 0.86,
        rotation = 0,
        presetType = 5,
    },
    [49] = {
        name = "SKY_PRESETS 49",
        ambient = Color3.fromRGB(61, 137, 116),
        fog = Color3.fromRGB(109, 175, 28),
        exposure = 0.62,
        fogEnd = 488,
        stars = 33,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.89,
        density = 0.9,
        rotation = 206,
        presetType = 8,
    },
    [50] = {
        name = "SKY_PRESETS 50",
        ambient = Color3.fromRGB(148, 121, 155),
        fog = Color3.fromRGB(113, 93, 93),
        exposure = 1.2,
        fogEnd = 219,
        stars = 46,
        clouds = 7,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.79,
        density = 0.78,
        rotation = 167,
        presetType = 4,
    },
    [51] = {
        name = "SKY_PRESETS 51",
        ambient = Color3.fromRGB(134, 128, 124),
        fog = Color3.fromRGB(123, 101, 124),
        exposure = 1.16,
        fogEnd = 294,
        stars = 6,
        clouds = 8,
        aurora = false,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.62,
        density = 0.21,
        rotation = 4,
        presetType = 1,
    },
    [52] = {
        name = "SKY_PRESETS 52",
        ambient = Color3.fromRGB(162, 131, 83),
        fog = Color3.fromRGB(79, 106, 102),
        exposure = 0.54,
        fogEnd = 467,
        stars = 35,
        clouds = 1,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.56,
        density = 0.75,
        rotation = 244,
        presetType = 7,
    },
    [53] = {
        name = "SKY_PRESETS 53",
        ambient = Color3.fromRGB(117, 51, 104),
        fog = Color3.fromRGB(114, 200, 138),
        exposure = 1.22,
        fogEnd = 122,
        stars = 49,
        clouds = 10,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.86,
        density = 0.83,
        rotation = 84,
        presetType = 4,
    },
    [54] = {
        name = "SKY_PRESETS 54",
        ambient = Color3.fromRGB(40, 125, 148),
        fog = Color3.fromRGB(76, 200, 175),
        exposure = 0.91,
        fogEnd = 315,
        stars = 5,
        clouds = 3,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.82,
        density = 0.65,
        rotation = 294,
        presetType = 7,
    },
    [55] = {
        name = "SKY_PRESETS 55",
        ambient = Color3.fromRGB(28, 70, 53),
        fog = Color3.fromRGB(30, 79, 135),
        exposure = 0.87,
        fogEnd = 307,
        stars = 40,
        clouds = 10,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.45,
        density = 0.23,
        rotation = 267,
        presetType = 5,
    },
    [56] = {
        name = "SKY_PRESETS 56",
        ambient = Color3.fromRGB(53, 116, 181),
        fog = Color3.fromRGB(80, 88, 85),
        exposure = 0.88,
        fogEnd = 209,
        stars = 39,
        clouds = 5,
        aurora = false,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.67,
        density = 0.46,
        rotation = 263,
        presetType = 5,
    },
    [57] = {
        name = "SKY_PRESETS 57",
        ambient = Color3.fromRGB(102, 30, 191),
        fog = Color3.fromRGB(149, 191, 108),
        exposure = 1.18,
        fogEnd = 287,
        stars = 66,
        clouds = 5,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.2,
        density = 0.02,
        rotation = 268,
        presetType = 1,
    },
    [58] = {
        name = "SKY_PRESETS 58",
        ambient = Color3.fromRGB(108, 31, 148),
        fog = Color3.fromRGB(85, 150, 115),
        exposure = 0.75,
        fogEnd = 71,
        stars = 49,
        clouds = 1,
        aurora = true,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.79,
        density = 0.01,
        rotation = 342,
        presetType = 2,
    },
    [59] = {
        name = "SKY_PRESETS 59",
        ambient = Color3.fromRGB(24, 186, 184),
        fog = Color3.fromRGB(109, 73, 174),
        exposure = 0.75,
        fogEnd = 324,
        stars = 48,
        clouds = 2,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.43,
        density = 0.17,
        rotation = 35,
        presetType = 1,
    },
    [60] = {
        name = "SKY_PRESETS 60",
        ambient = Color3.fromRGB(113, 170, 29),
        fog = Color3.fromRGB(140, 44, 63),
        exposure = 1.25,
        fogEnd = 476,
        stars = 61,
        clouds = 9,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.53,
        density = 0.84,
        rotation = 271,
        presetType = 4,
    },
    [61] = {
        name = "SKY_PRESETS 61",
        ambient = Color3.fromRGB(20, 128, 104),
        fog = Color3.fromRGB(92, 138, 119),
        exposure = 1.49,
        fogEnd = 387,
        stars = 54,
        clouds = 9,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.65,
        density = 0.77,
        rotation = 155,
        presetType = 3,
    },
    [62] = {
        name = "SKY_PRESETS 62",
        ambient = Color3.fromRGB(28, 158, 102),
        fog = Color3.fromRGB(80, 116, 118),
        exposure = 0.73,
        fogEnd = 473,
        stars = 52,
        clouds = 4,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.45,
        density = 0.54,
        rotation = 70,
        presetType = 8,
    },
    [63] = {
        name = "SKY_PRESETS 63",
        ambient = Color3.fromRGB(192, 185, 88),
        fog = Color3.fromRGB(77, 139, 25),
        exposure = 1.1,
        fogEnd = 303,
        stars = 18,
        clouds = 5,
        aurora = false,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.94,
        density = 0.37,
        rotation = 283,
        presetType = 8,
    },
    [64] = {
        name = "SKY_PRESETS 64",
        ambient = Color3.fromRGB(141, 158, 170),
        fog = Color3.fromRGB(64, 72, 139),
        exposure = 1.34,
        fogEnd = 164,
        stars = 17,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.2,
        density = 0.63,
        rotation = 17,
        presetType = 7,
    },
    [65] = {
        name = "SKY_PRESETS 65",
        ambient = Color3.fromRGB(100, 39, 47),
        fog = Color3.fromRGB(121, 148, 151),
        exposure = 0.91,
        fogEnd = 409,
        stars = 31,
        clouds = 8,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.38,
        density = 0.61,
        rotation = 35,
        presetType = 5,
    },
    [66] = {
        name = "SKY_PRESETS 66",
        ambient = Color3.fromRGB(133, 155, 102),
        fog = Color3.fromRGB(46, 175, 149),
        exposure = 1.17,
        fogEnd = 298,
        stars = 61,
        clouds = 2,
        aurora = true,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.31,
        density = 0.98,
        rotation = 354,
        presetType = 7,
    },
    [67] = {
        name = "SKY_PRESETS 67",
        ambient = Color3.fromRGB(141, 190, 170),
        fog = Color3.fromRGB(169, 105, 25),
        exposure = 1.48,
        fogEnd = 68,
        stars = 84,
        clouds = 9,
        aurora = false,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.92,
        density = 0.23,
        rotation = 63,
        presetType = 6,
    },
    [68] = {
        name = "SKY_PRESETS 68",
        ambient = Color3.fromRGB(153, 28, 59),
        fog = Color3.fromRGB(144, 184, 50),
        exposure = 0.72,
        fogEnd = 333,
        stars = 28,
        clouds = 6,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.1,
        density = 0.58,
        rotation = 291,
        presetType = 3,
    },
    [69] = {
        name = "SKY_PRESETS 69",
        ambient = Color3.fromRGB(90, 197, 175),
        fog = Color3.fromRGB(70, 59, 57),
        exposure = 0.91,
        fogEnd = 358,
        stars = 83,
        clouds = 10,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.71,
        density = 0.74,
        rotation = 2,
        presetType = 4,
    },
    [70] = {
        name = "SKY_PRESETS 70",
        ambient = Color3.fromRGB(80, 79, 76),
        fog = Color3.fromRGB(167, 180, 141),
        exposure = 1.45,
        fogEnd = 427,
        stars = 69,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.32,
        density = 0.73,
        rotation = 86,
        presetType = 2,
    },
    [71] = {
        name = "SKY_PRESETS 71",
        ambient = Color3.fromRGB(65, 33, 118),
        fog = Color3.fromRGB(140, 104, 61),
        exposure = 0.5,
        fogEnd = 224,
        stars = 39,
        clouds = 8,
        aurora = true,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.78,
        density = 0.92,
        rotation = 254,
        presetType = 2,
    },
    [72] = {
        name = "SKY_PRESETS 72",
        ambient = Color3.fromRGB(163, 38, 184),
        fog = Color3.fromRGB(190, 56, 177),
        exposure = 1.34,
        fogEnd = 59,
        stars = 93,
        clouds = 4,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.71,
        density = 0.58,
        rotation = 136,
        presetType = 7,
    },
    [73] = {
        name = "SKY_PRESETS 73",
        ambient = Color3.fromRGB(159, 113, 154),
        fog = Color3.fromRGB(91, 86, 141),
        exposure = 0.68,
        fogEnd = 354,
        stars = 12,
        clouds = 0,
        aurora = false,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.75,
        density = 0.9,
        rotation = 35,
        presetType = 4,
    },
    [74] = {
        name = "SKY_PRESETS 74",
        ambient = Color3.fromRGB(79, 112, 51),
        fog = Color3.fromRGB(63, 74, 154),
        exposure = 0.72,
        fogEnd = 340,
        stars = 60,
        clouds = 9,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.13,
        density = 0.4,
        rotation = 199,
        presetType = 8,
    },
    [75] = {
        name = "SKY_PRESETS 75",
        ambient = Color3.fromRGB(151, 114, 148),
        fog = Color3.fromRGB(189, 92, 158),
        exposure = 0.84,
        fogEnd = 157,
        stars = 36,
        clouds = 5,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 1.0,
        density = 0.33,
        rotation = 316,
        presetType = 1,
    },
    [76] = {
        name = "SKY_PRESETS 76",
        ambient = Color3.fromRGB(45, 120, 139),
        fog = Color3.fromRGB(30, 92, 82),
        exposure = 1.06,
        fogEnd = 272,
        stars = 88,
        clouds = 2,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.97,
        density = 0.01,
        rotation = 248,
        presetType = 8,
    },
    [77] = {
        name = "SKY_PRESETS 77",
        ambient = Color3.fromRGB(65, 80, 132),
        fog = Color3.fromRGB(59, 150, 78),
        exposure = 1.17,
        fogEnd = 120,
        stars = 45,
        clouds = 7,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.79,
        density = 0.78,
        rotation = 4,
        presetType = 1,
    },
    [78] = {
        name = "SKY_PRESETS 78",
        ambient = Color3.fromRGB(127, 47, 195),
        fog = Color3.fromRGB(62, 123, 116),
        exposure = 0.62,
        fogEnd = 141,
        stars = 59,
        clouds = 4,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.22,
        density = 0.02,
        rotation = 167,
        presetType = 7,
    },
    [79] = {
        name = "SKY_PRESETS 79",
        ambient = Color3.fromRGB(44, 125, 160),
        fog = Color3.fromRGB(67, 141, 110),
        exposure = 0.97,
        fogEnd = 61,
        stars = 85,
        clouds = 7,
        aurora = true,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.17,
        density = 0.53,
        rotation = 223,
        presetType = 5,
    },
    [80] = {
        name = "SKY_PRESETS 80",
        ambient = Color3.fromRGB(166, 196, 108),
        fog = Color3.fromRGB(175, 164, 135),
        exposure = 0.72,
        fogEnd = 129,
        stars = 98,
        clouds = 8,
        aurora = false,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.79,
        density = 0.16,
        rotation = 59,
        presetType = 5,
    },
    [81] = {
        name = "SKY_PRESETS 81",
        ambient = Color3.fromRGB(46, 168, 180),
        fog = Color3.fromRGB(32, 27, 94),
        exposure = 0.79,
        fogEnd = 351,
        stars = 53,
        clouds = 8,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.72,
        density = 0.17,
        rotation = 342,
        presetType = 7,
    },
    [82] = {
        name = "SKY_PRESETS 82",
        ambient = Color3.fromRGB(43, 112, 96),
        fog = Color3.fromRGB(42, 109, 94),
        exposure = 1.2,
        fogEnd = 91,
        stars = 100,
        clouds = 10,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.18,
        density = 0.02,
        rotation = 259,
        presetType = 5,
    },
    [83] = {
        name = "SKY_PRESETS 83",
        ambient = Color3.fromRGB(165, 46, 168),
        fog = Color3.fromRGB(89, 62, 95),
        exposure = 0.83,
        fogEnd = 460,
        stars = 89,
        clouds = 4,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.57,
        density = 0.66,
        rotation = 9,
        presetType = 1,
    },
    [84] = {
        name = "SKY_PRESETS 84",
        ambient = Color3.fromRGB(189, 34, 32),
        fog = Color3.fromRGB(68, 151, 76),
        exposure = 0.77,
        fogEnd = 324,
        stars = 73,
        clouds = 9,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.22,
        density = 0.3,
        rotation = 271,
        presetType = 1,
    },
    [85] = {
        name = "SKY_PRESETS 85",
        ambient = Color3.fromRGB(67, 109, 127),
        fog = Color3.fromRGB(84, 139, 56),
        exposure = 0.74,
        fogEnd = 293,
        stars = 62,
        clouds = 7,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.23,
        density = 0.29,
        rotation = 246,
        presetType = 2,
    },
    [86] = {
        name = "SKY_PRESETS 86",
        ambient = Color3.fromRGB(197, 166, 146),
        fog = Color3.fromRGB(27, 130, 121),
        exposure = 1.23,
        fogEnd = 344,
        stars = 24,
        clouds = 2,
        aurora = true,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.12,
        density = 0.2,
        rotation = 209,
        presetType = 5,
    },
    [87] = {
        name = "SKY_PRESETS 87",
        ambient = Color3.fromRGB(97, 182, 40),
        fog = Color3.fromRGB(104, 32, 64),
        exposure = 1.05,
        fogEnd = 413,
        stars = 23,
        clouds = 2,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.76,
        density = 0.68,
        rotation = 340,
        presetType = 2,
    },
    [88] = {
        name = "SKY_PRESETS 88",
        ambient = Color3.fromRGB(132, 31, 187),
        fog = Color3.fromRGB(175, 159, 93),
        exposure = 0.53,
        fogEnd = 465,
        stars = 74,
        clouds = 6,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.67,
        density = 0.08,
        rotation = 126,
        presetType = 5,
    },
    [89] = {
        name = "SKY_PRESETS 89",
        ambient = Color3.fromRGB(94, 114, 117),
        fog = Color3.fromRGB(113, 57, 22),
        exposure = 0.66,
        fogEnd = 340,
        stars = 61,
        clouds = 1,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.47,
        density = 0.13,
        rotation = 227,
        presetType = 6,
    },
    [90] = {
        name = "SKY_PRESETS 90",
        ambient = Color3.fromRGB(175, 127, 84),
        fog = Color3.fromRGB(168, 36, 100),
        exposure = 1.11,
        fogEnd = 279,
        stars = 28,
        clouds = 4,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.38,
        density = 0.68,
        rotation = 168,
        presetType = 7,
    },
    [91] = {
        name = "SKY_PRESETS 91",
        ambient = Color3.fromRGB(158, 200, 49),
        fog = Color3.fromRGB(63, 45, 54),
        exposure = 1.3,
        fogEnd = 90,
        stars = 97,
        clouds = 1,
        aurora = true,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.17,
        density = 0.97,
        rotation = 281,
        presetType = 7,
    },
    [92] = {
        name = "SKY_PRESETS 92",
        ambient = Color3.fromRGB(175, 68, 193),
        fog = Color3.fromRGB(179, 198, 72),
        exposure = 1.17,
        fogEnd = 170,
        stars = 71,
        clouds = 7,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.27,
        density = 0.69,
        rotation = 250,
        presetType = 3,
    },
    [93] = {
        name = "SKY_PRESETS 93",
        ambient = Color3.fromRGB(90, 135, 164),
        fog = Color3.fromRGB(131, 148, 54),
        exposure = 0.81,
        fogEnd = 274,
        stars = 77,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.85,
        density = 0.83,
        rotation = 164,
        presetType = 1,
    },
    [94] = {
        name = "SKY_PRESETS 94",
        ambient = Color3.fromRGB(182, 103, 192),
        fog = Color3.fromRGB(191, 195, 89),
        exposure = 1.36,
        fogEnd = 288,
        stars = 29,
        clouds = 5,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.79,
        density = 0.57,
        rotation = 2,
        presetType = 4,
    },
    [95] = {
        name = "SKY_PRESETS 95",
        ambient = Color3.fromRGB(44, 136, 195),
        fog = Color3.fromRGB(114, 109, 52),
        exposure = 0.64,
        fogEnd = 106,
        stars = 81,
        clouds = 0,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.45,
        density = 0.66,
        rotation = 116,
        presetType = 8,
    },
    [96] = {
        name = "SKY_PRESETS 96",
        ambient = Color3.fromRGB(138, 155, 173),
        fog = Color3.fromRGB(111, 122, 101),
        exposure = 0.95,
        fogEnd = 300,
        stars = 6,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.72,
        density = 0.4,
        rotation = 254,
        presetType = 1,
    },
    [97] = {
        name = "SKY_PRESETS 97",
        ambient = Color3.fromRGB(39, 83, 187),
        fog = Color3.fromRGB(66, 104, 172),
        exposure = 0.58,
        fogEnd = 84,
        stars = 22,
        clouds = 1,
        aurora = false,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.92,
        density = 0.31,
        rotation = 298,
        presetType = 5,
    },
    [98] = {
        name = "SKY_PRESETS 98",
        ambient = Color3.fromRGB(129, 66, 55),
        fog = Color3.fromRGB(75, 64, 90),
        exposure = 0.6,
        fogEnd = 245,
        stars = 70,
        clouds = 10,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.12,
        density = 0.69,
        rotation = 99,
        presetType = 1,
    },
    [99] = {
        name = "SKY_PRESETS 99",
        ambient = Color3.fromRGB(55, 137, 87),
        fog = Color3.fromRGB(128, 35, 57),
        exposure = 0.78,
        fogEnd = 140,
        stars = 81,
        clouds = 8,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.47,
        density = 0.21,
        rotation = 171,
        presetType = 8,
    },
    [100] = {
        name = "SKY_PRESETS 100",
        ambient = Color3.fromRGB(105, 115, 91),
        fog = Color3.fromRGB(57, 112, 117),
        exposure = 1.47,
        fogEnd = 289,
        stars = 98,
        clouds = 8,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.31,
        density = 0.46,
        rotation = 330,
        presetType = 4,
    },
    [101] = {
        name = "SKY_PRESETS 101",
        ambient = Color3.fromRGB(27, 178, 168),
        fog = Color3.fromRGB(93, 55, 36),
        exposure = 0.71,
        fogEnd = 191,
        stars = 1,
        clouds = 10,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.04,
        density = 0.34,
        rotation = 212,
        presetType = 7,
    },
    [102] = {
        name = "SKY_PRESETS 102",
        ambient = Color3.fromRGB(92, 46, 112),
        fog = Color3.fromRGB(46, 59, 142),
        exposure = 0.54,
        fogEnd = 77,
        stars = 40,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.06,
        density = 0.88,
        rotation = 343,
        presetType = 5,
    },
    [103] = {
        name = "SKY_PRESETS 103",
        ambient = Color3.fromRGB(200, 94, 118),
        fog = Color3.fromRGB(41, 66, 159),
        exposure = 1.33,
        fogEnd = 445,
        stars = 73,
        clouds = 10,
        aurora = true,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.27,
        density = 0.96,
        rotation = 115,
        presetType = 5,
    },
    [104] = {
        name = "SKY_PRESETS 104",
        ambient = Color3.fromRGB(138, 144, 190),
        fog = Color3.fromRGB(58, 174, 157),
        exposure = 1.03,
        fogEnd = 239,
        stars = 98,
        clouds = 10,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.46,
        density = 0.98,
        rotation = 304,
        presetType = 6,
    },
    [105] = {
        name = "SKY_PRESETS 105",
        ambient = Color3.fromRGB(174, 136, 40),
        fog = Color3.fromRGB(39, 71, 127),
        exposure = 1.38,
        fogEnd = 204,
        stars = 85,
        clouds = 9,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.76,
        density = 0.21,
        rotation = 205,
        presetType = 3,
    },
    [106] = {
        name = "SKY_PRESETS 106",
        ambient = Color3.fromRGB(173, 145, 193),
        fog = Color3.fromRGB(184, 69, 139),
        exposure = 1.44,
        fogEnd = 296,
        stars = 62,
        clouds = 0,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.66,
        density = 0.6,
        rotation = 249,
        presetType = 4,
    },
    [107] = {
        name = "SKY_PRESETS 107",
        ambient = Color3.fromRGB(174, 165, 190),
        fog = Color3.fromRGB(129, 167, 102),
        exposure = 0.57,
        fogEnd = 273,
        stars = 3,
        clouds = 8,
        aurora = false,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.04,
        density = 0.68,
        rotation = 359,
        presetType = 7,
    },
    [108] = {
        name = "SKY_PRESETS 108",
        ambient = Color3.fromRGB(161, 71, 165),
        fog = Color3.fromRGB(96, 129, 125),
        exposure = 1.48,
        fogEnd = 83,
        stars = 68,
        clouds = 0,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.13,
        density = 0.45,
        rotation = 161,
        presetType = 4,
    },
    [109] = {
        name = "SKY_PRESETS 109",
        ambient = Color3.fromRGB(158, 152, 153),
        fog = Color3.fromRGB(153, 194, 155),
        exposure = 1.35,
        fogEnd = 84,
        stars = 5,
        clouds = 8,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.42,
        density = 0.66,
        rotation = 0,
        presetType = 1,
    },
    [110] = {
        name = "SKY_PRESETS 110",
        ambient = Color3.fromRGB(102, 123, 152),
        fog = Color3.fromRGB(109, 144, 198),
        exposure = 0.92,
        fogEnd = 181,
        stars = 86,
        clouds = 2,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.1,
        density = 0.83,
        rotation = 301,
        presetType = 7,
    },
    [111] = {
        name = "SKY_PRESETS 111",
        ambient = Color3.fromRGB(85, 181, 102),
        fog = Color3.fromRGB(133, 90, 160),
        exposure = 1.04,
        fogEnd = 254,
        stars = 2,
        clouds = 8,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.81,
        density = 0.64,
        rotation = 309,
        presetType = 5,
    },
    [112] = {
        name = "SKY_PRESETS 112",
        ambient = Color3.fromRGB(183, 69, 155),
        fog = Color3.fromRGB(156, 63, 130),
        exposure = 1.22,
        fogEnd = 376,
        stars = 57,
        clouds = 2,
        aurora = true,
        nebula = true,
        sun = false,
        moon = true,
        haze = 0.75,
        density = 0.54,
        rotation = 263,
        presetType = 4,
    },
    [113] = {
        name = "SKY_PRESETS 113",
        ambient = Color3.fromRGB(141, 142, 161),
        fog = Color3.fromRGB(37, 181, 116),
        exposure = 1.24,
        fogEnd = 428,
        stars = 6,
        clouds = 7,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.17,
        density = 0.23,
        rotation = 319,
        presetType = 3,
    },
    [114] = {
        name = "SKY_PRESETS 114",
        ambient = Color3.fromRGB(75, 35, 27),
        fog = Color3.fromRGB(108, 132, 177),
        exposure = 0.61,
        fogEnd = 322,
        stars = 8,
        clouds = 6,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.09,
        density = 0.1,
        rotation = 174,
        presetType = 7,
    },
    [115] = {
        name = "SKY_PRESETS 115",
        ambient = Color3.fromRGB(163, 128, 34),
        fog = Color3.fromRGB(161, 65, 184),
        exposure = 0.78,
        fogEnd = 88,
        stars = 82,
        clouds = 1,
        aurora = false,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.18,
        density = 0.01,
        rotation = 12,
        presetType = 4,
    },
    [116] = {
        name = "SKY_PRESETS 116",
        ambient = Color3.fromRGB(25, 179, 47),
        fog = Color3.fromRGB(154, 58, 75),
        exposure = 0.89,
        fogEnd = 134,
        stars = 39,
        clouds = 7,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.58,
        density = 0.51,
        rotation = 358,
        presetType = 4,
    },
    [117] = {
        name = "SKY_PRESETS 117",
        ambient = Color3.fromRGB(89, 20, 86),
        fog = Color3.fromRGB(154, 150, 28),
        exposure = 1.17,
        fogEnd = 309,
        stars = 87,
        clouds = 2,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.25,
        density = 0.97,
        rotation = 200,
        presetType = 7,
    },
    [118] = {
        name = "SKY_PRESETS 118",
        ambient = Color3.fromRGB(197, 152, 193),
        fog = Color3.fromRGB(174, 142, 97),
        exposure = 1.39,
        fogEnd = 345,
        stars = 36,
        clouds = 9,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.4,
        density = 0.22,
        rotation = 18,
        presetType = 7,
    },
    [119] = {
        name = "SKY_PRESETS 119",
        ambient = Color3.fromRGB(181, 128, 151),
        fog = Color3.fromRGB(25, 36, 179),
        exposure = 1.2,
        fogEnd = 238,
        stars = 26,
        clouds = 9,
        aurora = false,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.3,
        density = 0.48,
        rotation = 118,
        presetType = 1,
    },
    [120] = {
        name = "SKY_PRESETS 120",
        ambient = Color3.fromRGB(151, 49, 64),
        fog = Color3.fromRGB(183, 174, 38),
        exposure = 0.96,
        fogEnd = 103,
        stars = 84,
        clouds = 8,
        aurora = true,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.15,
        density = 0.99,
        rotation = 280,
        presetType = 6,
    },
    [121] = {
        name = "SKY_PRESETS 121",
        ambient = Color3.fromRGB(48, 86, 117),
        fog = Color3.fromRGB(175, 152, 189),
        exposure = 0.99,
        fogEnd = 337,
        stars = 84,
        clouds = 0,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.21,
        density = 0.86,
        rotation = 171,
        presetType = 1,
    },
    [122] = {
        name = "SKY_PRESETS 122",
        ambient = Color3.fromRGB(118, 88, 181),
        fog = Color3.fromRGB(171, 141, 57),
        exposure = 0.71,
        fogEnd = 443,
        stars = 68,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.89,
        density = 0.69,
        rotation = 10,
        presetType = 7,
    },
    [123] = {
        name = "SKY_PRESETS 123",
        ambient = Color3.fromRGB(119, 161, 114),
        fog = Color3.fromRGB(101, 83, 79),
        exposure = 1.39,
        fogEnd = 237,
        stars = 87,
        clouds = 6,
        aurora = false,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.5,
        density = 0.72,
        rotation = 189,
        presetType = 2,
    },
    [124] = {
        name = "SKY_PRESETS 124",
        ambient = Color3.fromRGB(138, 96, 159),
        fog = Color3.fromRGB(35, 117, 140),
        exposure = 1.13,
        fogEnd = 144,
        stars = 71,
        clouds = 1,
        aurora = true,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.2,
        density = 0.58,
        rotation = 316,
        presetType = 8,
    },
    [125] = {
        name = "SKY_PRESETS 125",
        ambient = Color3.fromRGB(111, 25, 186),
        fog = Color3.fromRGB(93, 47, 110),
        exposure = 0.94,
        fogEnd = 309,
        stars = 60,
        clouds = 8,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.21,
        density = 0.38,
        rotation = 98,
        presetType = 3,
    },
    [126] = {
        name = "SKY_PRESETS 126",
        ambient = Color3.fromRGB(172, 54, 65),
        fog = Color3.fromRGB(137, 126, 125),
        exposure = 1.48,
        fogEnd = 393,
        stars = 14,
        clouds = 3,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.4,
        density = 0.94,
        rotation = 289,
        presetType = 8,
    },
    [127] = {
        name = "SKY_PRESETS 127",
        ambient = Color3.fromRGB(136, 100, 175),
        fog = Color3.fromRGB(93, 191, 184),
        exposure = 1.03,
        fogEnd = 495,
        stars = 36,
        clouds = 0,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.71,
        density = 0.81,
        rotation = 29,
        presetType = 2,
    },
    [128] = {
        name = "SKY_PRESETS 128",
        ambient = Color3.fromRGB(200, 100, 78),
        fog = Color3.fromRGB(28, 173, 40),
        exposure = 1.04,
        fogEnd = 294,
        stars = 68,
        clouds = 0,
        aurora = true,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.24,
        density = 0.26,
        rotation = 320,
        presetType = 5,
    },
    [129] = {
        name = "SKY_PRESETS 129",
        ambient = Color3.fromRGB(152, 162, 88),
        fog = Color3.fromRGB(122, 47, 57),
        exposure = 1.18,
        fogEnd = 272,
        stars = 1,
        clouds = 0,
        aurora = false,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.15,
        density = 0.77,
        rotation = 130,
        presetType = 7,
    },
    [130] = {
        name = "SKY_PRESETS 130",
        ambient = Color3.fromRGB(87, 94, 148),
        fog = Color3.fromRGB(90, 144, 124),
        exposure = 0.75,
        fogEnd = 284,
        stars = 100,
        clouds = 3,
        aurora = true,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.93,
        density = 0.67,
        rotation = 40,
        presetType = 5,
    },
    [131] = {
        name = "SKY_PRESETS 131",
        ambient = Color3.fromRGB(132, 157, 50),
        fog = Color3.fromRGB(195, 164, 122),
        exposure = 0.74,
        fogEnd = 133,
        stars = 5,
        clouds = 9,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.81,
        density = 0.51,
        rotation = 194,
        presetType = 3,
    },
    [132] = {
        name = "SKY_PRESETS 132",
        ambient = Color3.fromRGB(136, 179, 187),
        fog = Color3.fromRGB(96, 44, 62),
        exposure = 0.65,
        fogEnd = 175,
        stars = 44,
        clouds = 5,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.26,
        density = 0.99,
        rotation = 105,
        presetType = 5,
    },
    [133] = {
        name = "SKY_PRESETS 133",
        ambient = Color3.fromRGB(126, 48, 136),
        fog = Color3.fromRGB(126, 52, 91),
        exposure = 0.66,
        fogEnd = 104,
        stars = 85,
        clouds = 9,
        aurora = true,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.36,
        density = 0.61,
        rotation = 137,
        presetType = 5,
    },
    [134] = {
        name = "SKY_PRESETS 134",
        ambient = Color3.fromRGB(75, 36, 188),
        fog = Color3.fromRGB(167, 168, 104),
        exposure = 0.54,
        fogEnd = 110,
        stars = 44,
        clouds = 10,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.11,
        density = 0.18,
        rotation = 136,
        presetType = 5,
    },
    [135] = {
        name = "SKY_PRESETS 135",
        ambient = Color3.fromRGB(21, 185, 198),
        fog = Color3.fromRGB(97, 79, 159),
        exposure = 1.23,
        fogEnd = 376,
        stars = 45,
        clouds = 5,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.28,
        density = 0.84,
        rotation = 62,
        presetType = 6,
    },
    [136] = {
        name = "SKY_PRESETS 136",
        ambient = Color3.fromRGB(141, 157, 28),
        fog = Color3.fromRGB(116, 89, 126),
        exposure = 0.67,
        fogEnd = 333,
        stars = 12,
        clouds = 7,
        aurora = false,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.09,
        density = 0.11,
        rotation = 156,
        presetType = 3,
    },
    [137] = {
        name = "SKY_PRESETS 137",
        ambient = Color3.fromRGB(171, 78, 23),
        fog = Color3.fromRGB(21, 42, 35),
        exposure = 0.99,
        fogEnd = 67,
        stars = 88,
        clouds = 0,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.46,
        density = 0.93,
        rotation = 268,
        presetType = 7,
    },
    [138] = {
        name = "SKY_PRESETS 138",
        ambient = Color3.fromRGB(83, 76, 153),
        fog = Color3.fromRGB(102, 193, 28),
        exposure = 1.08,
        fogEnd = 158,
        stars = 43,
        clouds = 9,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.79,
        density = 0.47,
        rotation = 323,
        presetType = 6,
    },
    [139] = {
        name = "SKY_PRESETS 139",
        ambient = Color3.fromRGB(34, 31, 173),
        fog = Color3.fromRGB(103, 76, 180),
        exposure = 0.71,
        fogEnd = 421,
        stars = 90,
        clouds = 0,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.8,
        density = 0.04,
        rotation = 99,
        presetType = 8,
    },
    [140] = {
        name = "SKY_PRESETS 140",
        ambient = Color3.fromRGB(26, 59, 117),
        fog = Color3.fromRGB(90, 103, 195),
        exposure = 0.51,
        fogEnd = 153,
        stars = 36,
        clouds = 5,
        aurora = true,
        nebula = false,
        sun = true,
        moon = false,
        haze = 0.26,
        density = 0.23,
        rotation = 25,
        presetType = 7,
    },
    [141] = {
        name = "SKY_PRESETS 141",
        ambient = Color3.fromRGB(88, 48, 94),
        fog = Color3.fromRGB(84, 62, 30),
        exposure = 0.91,
        fogEnd = 222,
        stars = 5,
        clouds = 0,
        aurora = true,
        nebula = true,
        sun = true,
        moon = true,
        haze = 0.3,
        density = 0.56,
        rotation = 21,
        presetType = 8,
    },
    [142] = {
        name = "SKY_PRESETS 142",
        ambient = Color3.fromRGB(71, 140, 93),
        fog = Color3.fromRGB(69, 136, 61),
        exposure = 1.08,
        fogEnd = 300,
        stars = 11,
        clouds = 4,
        aurora = false,
        nebula = false,
        sun = false,
        moon = false,
        haze = 0.97,
        density = 0.02,
        rotation = 311,
        presetType = 5,
    },
    [143] = {
        name = "SKY_PRESETS 143",
        ambient = Color3.fromRGB(39, 151, 39),
        fog = Color3.fromRGB(97, 23, 89),
        exposure = 1.2,
        fogEnd = 115,
        stars = 22,
        clouds = 1,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.99,
        density = 0.08,
        rotation = 310,
        presetType = 3,
    },
    [144] = {
        name = "SKY_PRESETS 144",
        ambient = Color3.fromRGB(162, 193, 173),
        fog = Color3.fromRGB(180, 173, 123),
        exposure = 1.37,
        fogEnd = 300,
        stars = 82,
        clouds = 7,
        aurora = false,
        nebula = true,
        sun = true,
        moon = false,
        haze = 0.16,
        density = 0.85,
        rotation = 125,
        presetType = 3,
    },
    [145] = {
        name = "SKY_PRESETS 145",
        ambient = Color3.fromRGB(159, 36, 64),
        fog = Color3.fromRGB(151, 109, 125),
        exposure = 1.0,
        fogEnd = 65,
        stars = 95,
        clouds = 1,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.5,
        density = 0.84,
        rotation = 18,
        presetType = 1,
    },
    [146] = {
        name = "SKY_PRESETS 146",
        ambient = Color3.fromRGB(166, 21, 82),
        fog = Color3.fromRGB(46, 91, 52),
        exposure = 0.86,
        fogEnd = 260,
        stars = 40,
        clouds = 5,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.65,
        density = 0.99,
        rotation = 136,
        presetType = 8,
    },
    [147] = {
        name = "SKY_PRESETS 147",
        ambient = Color3.fromRGB(99, 22, 29),
        fog = Color3.fromRGB(28, 119, 47),
        exposure = 1.1,
        fogEnd = 213,
        stars = 36,
        clouds = 10,
        aurora = true,
        nebula = false,
        sun = false,
        moon = true,
        haze = 0.86,
        density = 0.79,
        rotation = 333,
        presetType = 3,
    },
    [148] = {
        name = "SKY_PRESETS 148",
        ambient = Color3.fromRGB(36, 128, 79),
        fog = Color3.fromRGB(116, 85, 53),
        exposure = 0.71,
        fogEnd = 366,
        stars = 1,
        clouds = 3,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.48,
        density = 0.65,
        rotation = 144,
        presetType = 2,
    },
    [149] = {
        name = "SKY_PRESETS 149",
        ambient = Color3.fromRGB(109, 192, 200),
        fog = Color3.fromRGB(82, 118, 53),
        exposure = 1.25,
        fogEnd = 496,
        stars = 26,
        clouds = 1,
        aurora = true,
        nebula = false,
        sun = true,
        moon = true,
        haze = 0.88,
        density = 0.7,
        rotation = 323,
        presetType = 4,
    },
    [150] = {
        name = "SKY_PRESETS 150",
        ambient = Color3.fromRGB(88, 129, 194),
        fog = Color3.fromRGB(54, 150, 94),
        exposure = 1.06,
        fogEnd = 63,
        stars = 57,
        clouds = 5,
        aurora = false,
        nebula = true,
        sun = false,
        moon = false,
        haze = 0.7,
        density = 0.41,
        rotation = 252,
        presetType = 2,
    },
}

local WEATHER_PRESETS = {
    [1] = {
        name = "WEATHER_PRESETS 1",
        color = Color3.fromRGB(53, 123, 123),
        kind = 10,
        rate = 240,
        speed = 39.09,
        size = 2.4,
        lifetime = 4.15,
        direction = 181,
        wind = 7.75,
        opacity = 0.12,
        glow = 0.93,
        lightning = false,
        thunder = false,
    },
    [2] = {
        name = "WEATHER_PRESETS 2",
        color = Color3.fromRGB(93, 113, 120),
        kind = 9,
        rate = 191,
        speed = 6.47,
        size = 1.38,
        lifetime = 4.51,
        direction = 87,
        wind = 5.46,
        opacity = 0.66,
        glow = 0.85,
        lightning = false,
        thunder = false,
    },
    [3] = {
        name = "WEATHER_PRESETS 3",
        color = Color3.fromRGB(184, 233, 74),
        kind = 1,
        rate = 87,
        speed = 9.54,
        size = 2.76,
        lifetime = 0.61,
        direction = 252,
        wind = 6.83,
        opacity = 0.74,
        glow = 0.83,
        lightning = false,
        thunder = false,
    },
    [4] = {
        name = "WEATHER_PRESETS 4",
        color = Color3.fromRGB(213, 64, 234),
        kind = 10,
        rate = 280,
        speed = 26.25,
        size = 2.04,
        lifetime = 6.8,
        direction = 345,
        wind = 1.99,
        opacity = 0.19,
        glow = 0.4,
        lightning = true,
        thunder = false,
    },
    [5] = {
        name = "WEATHER_PRESETS 5",
        color = Color3.fromRGB(57, 76, 161),
        kind = 1,
        rate = 178,
        speed = 4.82,
        size = 1.92,
        lifetime = 5.17,
        direction = 202,
        wind = 0.48,
        opacity = 0.3,
        glow = 0.4,
        lightning = false,
        thunder = false,
    },
    [6] = {
        name = "WEATHER_PRESETS 6",
        color = Color3.fromRGB(120, 172, 64),
        kind = 7,
        rate = 254,
        speed = 31.15,
        size = 0.18,
        lifetime = 5.0,
        direction = 337,
        wind = 3.92,
        opacity = 0.31,
        glow = 0.73,
        lightning = false,
        thunder = false,
    },
    [7] = {
        name = "WEATHER_PRESETS 7",
        color = Color3.fromRGB(99, 144, 177),
        kind = 4,
        rate = 256,
        speed = 8.48,
        size = 2.85,
        lifetime = 7.72,
        direction = 180,
        wind = -1.44,
        opacity = 0.64,
        glow = 0.48,
        lightning = false,
        thunder = false,
    },
    [8] = {
        name = "WEATHER_PRESETS 8",
        color = Color3.fromRGB(165, 83, 220),
        kind = 5,
        rate = 295,
        speed = 28.36,
        size = 0.12,
        lifetime = 1.09,
        direction = 298,
        wind = 5.14,
        opacity = 0.25,
        glow = 0.09,
        lightning = false,
        thunder = false,
    },
    [9] = {
        name = "WEATHER_PRESETS 9",
        color = Color3.fromRGB(73, 208, 183),
        kind = 4,
        rate = 113,
        speed = 32.66,
        size = 2.67,
        lifetime = 4.71,
        direction = 278,
        wind = 0.33,
        opacity = 0.79,
        glow = 0.37,
        lightning = false,
        thunder = false,
    },
    [10] = {
        name = "WEATHER_PRESETS 10",
        color = Color3.fromRGB(108, 101, 216),
        kind = 10,
        rate = 216,
        speed = 38.18,
        size = 0.55,
        lifetime = 6.59,
        direction = 306,
        wind = -7.29,
        opacity = 0.9,
        glow = 0.28,
        lightning = true,
        thunder = false,
    },
    [11] = {
        name = "WEATHER_PRESETS 11",
        color = Color3.fromRGB(107, 61, 187),
        kind = 8,
        rate = 50,
        speed = 30.16,
        size = 0.97,
        lifetime = 4.47,
        direction = 77,
        wind = -5.05,
        opacity = 0.7,
        glow = 0.26,
        lightning = false,
        thunder = false,
    },
    [12] = {
        name = "WEATHER_PRESETS 12",
        color = Color3.fromRGB(224, 252, 116),
        kind = 8,
        rate = 175,
        speed = 16.35,
        size = 2.78,
        lifetime = 7.91,
        direction = 28,
        wind = 8.4,
        opacity = 0.15,
        glow = 0.97,
        lightning = false,
        thunder = false,
    },
    [13] = {
        name = "WEATHER_PRESETS 13",
        color = Color3.fromRGB(98, 76, 168),
        kind = 5,
        rate = 279,
        speed = 1.92,
        size = 0.57,
        lifetime = 1.41,
        direction = 39,
        wind = 6.05,
        opacity = 0.27,
        glow = 0.68,
        lightning = false,
        thunder = false,
    },
    [14] = {
        name = "WEATHER_PRESETS 14",
        color = Color3.fromRGB(135, 254, 128),
        kind = 1,
        rate = 260,
        speed = 27.99,
        size = 2.25,
        lifetime = 5.52,
        direction = 335,
        wind = -6.38,
        opacity = 0.43,
        glow = 0.34,
        lightning = false,
        thunder = false,
    },
    [15] = {
        name = "WEATHER_PRESETS 15",
        color = Color3.fromRGB(110, 50, 66),
        kind = 2,
        rate = 142,
        speed = 36.26,
        size = 2.98,
        lifetime = 5.06,
        direction = 263,
        wind = 3.29,
        opacity = 0.33,
        glow = 0.82,
        lightning = false,
        thunder = true,
    },
    [16] = {
        name = "WEATHER_PRESETS 16",
        color = Color3.fromRGB(253, 87, 246),
        kind = 9,
        rate = 278,
        speed = 28.39,
        size = 2.99,
        lifetime = 6.93,
        direction = 36,
        wind = 6.5,
        opacity = 0.3,
        glow = 0.81,
        lightning = false,
        thunder = true,
    },
    [17] = {
        name = "WEATHER_PRESETS 17",
        color = Color3.fromRGB(96, 218, 164),
        kind = 3,
        rate = 94,
        speed = 5.02,
        size = 0.13,
        lifetime = 3.69,
        direction = 216,
        wind = 1.59,
        opacity = 0.37,
        glow = 0.99,
        lightning = true,
        thunder = false,
    },
    [18] = {
        name = "WEATHER_PRESETS 18",
        color = Color3.fromRGB(154, 148, 56),
        kind = 10,
        rate = 222,
        speed = 18.06,
        size = 2.33,
        lifetime = 3.92,
        direction = 167,
        wind = -5.72,
        opacity = 0.61,
        glow = 0.24,
        lightning = false,
        thunder = false,
    },
    [19] = {
        name = "WEATHER_PRESETS 19",
        color = Color3.fromRGB(159, 73, 59),
        kind = 10,
        rate = 201,
        speed = 1.73,
        size = 0.13,
        lifetime = 5.58,
        direction = 251,
        wind = 6.04,
        opacity = 0.57,
        glow = 0.37,
        lightning = false,
        thunder = false,
    },
    [20] = {
        name = "WEATHER_PRESETS 20",
        color = Color3.fromRGB(133, 91, 170),
        kind = 9,
        rate = 104,
        speed = 39.22,
        size = 0.47,
        lifetime = 4.52,
        direction = 247,
        wind = 6.81,
        opacity = 0.72,
        glow = 0.77,
        lightning = false,
        thunder = false,
    },
    [21] = {
        name = "WEATHER_PRESETS 21",
        color = Color3.fromRGB(182, 79, 109),
        kind = 1,
        rate = 110,
        speed = 14.22,
        size = 2.0,
        lifetime = 0.86,
        direction = 197,
        wind = -3.1,
        opacity = 0.8,
        glow = 0.14,
        lightning = false,
        thunder = false,
    },
    [22] = {
        name = "WEATHER_PRESETS 22",
        color = Color3.fromRGB(55, 201, 86),
        kind = 4,
        rate = 134,
        speed = 2.92,
        size = 2.24,
        lifetime = 3.31,
        direction = 348,
        wind = -8.64,
        opacity = 0.48,
        glow = 0.34,
        lightning = true,
        thunder = true,
    },
    [23] = {
        name = "WEATHER_PRESETS 23",
        color = Color3.fromRGB(183, 64, 150),
        kind = 1,
        rate = 123,
        speed = 14.18,
        size = 2.9,
        lifetime = 2.16,
        direction = 311,
        wind = -2.86,
        opacity = 0.93,
        glow = 0.3,
        lightning = false,
        thunder = false,
    },
    [24] = {
        name = "WEATHER_PRESETS 24",
        color = Color3.fromRGB(56, 186, 227),
        kind = 2,
        rate = 131,
        speed = 28.07,
        size = 0.74,
        lifetime = 6.21,
        direction = 254,
        wind = 1.04,
        opacity = 0.71,
        glow = 0.02,
        lightning = true,
        thunder = false,
    },
    [25] = {
        name = "WEATHER_PRESETS 25",
        color = Color3.fromRGB(252, 216, 250),
        kind = 10,
        rate = 248,
        speed = 30.47,
        size = 2.85,
        lifetime = 4.34,
        direction = 168,
        wind = -2.2,
        opacity = 0.7,
        glow = 0.96,
        lightning = false,
        thunder = false,
    },
    [26] = {
        name = "WEATHER_PRESETS 26",
        color = Color3.fromRGB(50, 233, 50),
        kind = 2,
        rate = 51,
        speed = 6.93,
        size = 1.07,
        lifetime = 6.51,
        direction = 66,
        wind = -2.33,
        opacity = 0.48,
        glow = 0.95,
        lightning = false,
        thunder = false,
    },
    [27] = {
        name = "WEATHER_PRESETS 27",
        color = Color3.fromRGB(163, 55, 153),
        kind = 7,
        rate = 146,
        speed = 3.04,
        size = 0.48,
        lifetime = 7.7,
        direction = 200,
        wind = -3.99,
        opacity = 0.28,
        glow = 0.55,
        lightning = false,
        thunder = false,
    },
    [28] = {
        name = "WEATHER_PRESETS 28",
        color = Color3.fromRGB(145, 101, 115),
        kind = 4,
        rate = 226,
        speed = 24.62,
        size = 0.77,
        lifetime = 2.88,
        direction = 269,
        wind = 2.27,
        opacity = 0.57,
        glow = 0.16,
        lightning = false,
        thunder = false,
    },
    [29] = {
        name = "WEATHER_PRESETS 29",
        color = Color3.fromRGB(83, 126, 123),
        kind = 8,
        rate = 262,
        speed = 7.15,
        size = 1.84,
        lifetime = 5.52,
        direction = 245,
        wind = 2.66,
        opacity = 0.12,
        glow = 0.23,
        lightning = false,
        thunder = false,
    },
    [30] = {
        name = "WEATHER_PRESETS 30",
        color = Color3.fromRGB(74, 232, 135),
        kind = 5,
        rate = 149,
        speed = 13.52,
        size = 1.27,
        lifetime = 1.69,
        direction = 356,
        wind = 1.0,
        opacity = 0.11,
        glow = 0.36,
        lightning = true,
        thunder = false,
    },
    [31] = {
        name = "WEATHER_PRESETS 31",
        color = Color3.fromRGB(203, 131, 88),
        kind = 8,
        rate = 198,
        speed = 20.14,
        size = 1.06,
        lifetime = 3.55,
        direction = 71,
        wind = -7.29,
        opacity = 0.48,
        glow = 0.84,
        lightning = false,
        thunder = false,
    },
    [32] = {
        name = "WEATHER_PRESETS 32",
        color = Color3.fromRGB(247, 125, 73),
        kind = 8,
        rate = 69,
        speed = 25.16,
        size = 0.57,
        lifetime = 6.87,
        direction = 286,
        wind = 1.12,
        opacity = 0.85,
        glow = 0.32,
        lightning = false,
        thunder = true,
    },
    [33] = {
        name = "WEATHER_PRESETS 33",
        color = Color3.fromRGB(70, 178, 69),
        kind = 2,
        rate = 210,
        speed = 0.77,
        size = 2.72,
        lifetime = 2.53,
        direction = 49,
        wind = -0.32,
        opacity = 0.36,
        glow = 0.16,
        lightning = false,
        thunder = false,
    },
    [34] = {
        name = "WEATHER_PRESETS 34",
        color = Color3.fromRGB(251, 78, 119),
        kind = 5,
        rate = 239,
        speed = 26.67,
        size = 2.66,
        lifetime = 1.75,
        direction = 212,
        wind = -6.91,
        opacity = 0.73,
        glow = 0.58,
        lightning = false,
        thunder = false,
    },
    [35] = {
        name = "WEATHER_PRESETS 35",
        color = Color3.fromRGB(123, 209, 168),
        kind = 3,
        rate = 267,
        speed = 17.29,
        size = 0.14,
        lifetime = 5.28,
        direction = 112,
        wind = -2.47,
        opacity = 0.38,
        glow = 0.9,
        lightning = true,
        thunder = false,
    },
    [36] = {
        name = "WEATHER_PRESETS 36",
        color = Color3.fromRGB(173, 205, 219),
        kind = 6,
        rate = 256,
        speed = 39.32,
        size = 2.26,
        lifetime = 0.58,
        direction = 176,
        wind = 8.67,
        opacity = 0.49,
        glow = 0.87,
        lightning = false,
        thunder = false,
    },
    [37] = {
        name = "WEATHER_PRESETS 37",
        color = Color3.fromRGB(51, 80, 143),
        kind = 2,
        rate = 237,
        speed = 17.82,
        size = 1.76,
        lifetime = 3.51,
        direction = 135,
        wind = -5.82,
        opacity = 0.69,
        glow = 0.37,
        lightning = true,
        thunder = true,
    },
    [38] = {
        name = "WEATHER_PRESETS 38",
        color = Color3.fromRGB(202, 124, 197),
        kind = 1,
        rate = 164,
        speed = 9.31,
        size = 0.96,
        lifetime = 3.36,
        direction = 259,
        wind = 6.24,
        opacity = 0.69,
        glow = 0.36,
        lightning = false,
        thunder = false,
    },
    [39] = {
        name = "WEATHER_PRESETS 39",
        color = Color3.fromRGB(138, 148, 141),
        kind = 8,
        rate = 252,
        speed = 28.71,
        size = 1.95,
        lifetime = 7.1,
        direction = 198,
        wind = 9.58,
        opacity = 0.91,
        glow = 0.9,
        lightning = true,
        thunder = false,
    },
    [40] = {
        name = "WEATHER_PRESETS 40",
        color = Color3.fromRGB(202, 252, 255),
        kind = 2,
        rate = 293,
        speed = 25.95,
        size = 2.41,
        lifetime = 6.3,
        direction = 163,
        wind = -5.97,
        opacity = 0.18,
        glow = 0.98,
        lightning = true,
        thunder = true,
    },
    [41] = {
        name = "WEATHER_PRESETS 41",
        color = Color3.fromRGB(191, 242, 166),
        kind = 2,
        rate = 120,
        speed = 10.5,
        size = 1.28,
        lifetime = 5.92,
        direction = 224,
        wind = -5.35,
        opacity = 0.38,
        glow = 0.38,
        lightning = false,
        thunder = false,
    },
    [42] = {
        name = "WEATHER_PRESETS 42",
        color = Color3.fromRGB(245, 53, 135),
        kind = 6,
        rate = 106,
        speed = 16.54,
        size = 0.82,
        lifetime = 1.28,
        direction = 141,
        wind = -6.1,
        opacity = 0.7,
        glow = 0.87,
        lightning = false,
        thunder = false,
    },
    [43] = {
        name = "WEATHER_PRESETS 43",
        color = Color3.fromRGB(234, 94, 119),
        kind = 4,
        rate = 231,
        speed = 2.47,
        size = 0.89,
        lifetime = 2.73,
        direction = 217,
        wind = 0.1,
        opacity = 0.62,
        glow = 0.37,
        lightning = false,
        thunder = false,
    },
    [44] = {
        name = "WEATHER_PRESETS 44",
        color = Color3.fromRGB(244, 230, 158),
        kind = 9,
        rate = 255,
        speed = 32.61,
        size = 0.49,
        lifetime = 3.6,
        direction = 16,
        wind = 8.2,
        opacity = 0.42,
        glow = 0.69,
        lightning = false,
        thunder = false,
    },
    [45] = {
        name = "WEATHER_PRESETS 45",
        color = Color3.fromRGB(238, 68, 214),
        kind = 2,
        rate = 153,
        speed = 5.27,
        size = 0.29,
        lifetime = 5.48,
        direction = 247,
        wind = -1.65,
        opacity = 0.53,
        glow = 0.74,
        lightning = false,
        thunder = true,
    },
    [46] = {
        name = "WEATHER_PRESETS 46",
        color = Color3.fromRGB(69, 80, 253),
        kind = 9,
        rate = 158,
        speed = 19.81,
        size = 2.07,
        lifetime = 4.42,
        direction = 235,
        wind = 0.79,
        opacity = 0.5,
        glow = 0.31,
        lightning = true,
        thunder = true,
    },
    [47] = {
        name = "WEATHER_PRESETS 47",
        color = Color3.fromRGB(229, 107, 176),
        kind = 3,
        rate = 35,
        speed = 21.39,
        size = 1.61,
        lifetime = 5.21,
        direction = 322,
        wind = -3.34,
        opacity = 0.98,
        glow = 0.53,
        lightning = false,
        thunder = false,
    },
    [48] = {
        name = "WEATHER_PRESETS 48",
        color = Color3.fromRGB(73, 224, 56),
        kind = 3,
        rate = 248,
        speed = 4.33,
        size = 2.59,
        lifetime = 2.13,
        direction = 332,
        wind = 8.94,
        opacity = 0.8,
        glow = 0.63,
        lightning = false,
        thunder = false,
    },
    [49] = {
        name = "WEATHER_PRESETS 49",
        color = Color3.fromRGB(230, 85, 251),
        kind = 8,
        rate = 93,
        speed = 2.38,
        size = 1.42,
        lifetime = 2.56,
        direction = 125,
        wind = -3.35,
        opacity = 0.37,
        glow = 0.67,
        lightning = true,
        thunder = false,
    },
    [50] = {
        name = "WEATHER_PRESETS 50",
        color = Color3.fromRGB(153, 210, 63),
        kind = 7,
        rate = 35,
        speed = 15.43,
        size = 1.04,
        lifetime = 5.06,
        direction = 194,
        wind = 9.14,
        opacity = 0.63,
        glow = 0.02,
        lightning = false,
        thunder = true,
    },
    [51] = {
        name = "WEATHER_PRESETS 51",
        color = Color3.fromRGB(83, 181, 209),
        kind = 5,
        rate = 263,
        speed = 39.38,
        size = 0.55,
        lifetime = 4.49,
        direction = 289,
        wind = -6.87,
        opacity = 0.22,
        glow = 0.19,
        lightning = true,
        thunder = true,
    },
    [52] = {
        name = "WEATHER_PRESETS 52",
        color = Color3.fromRGB(97, 89, 152),
        kind = 6,
        rate = 74,
        speed = 25.07,
        size = 1.6,
        lifetime = 2.91,
        direction = 265,
        wind = 0.22,
        opacity = 0.87,
        glow = 0.25,
        lightning = false,
        thunder = false,
    },
    [53] = {
        name = "WEATHER_PRESETS 53",
        color = Color3.fromRGB(204, 96, 193),
        kind = 8,
        rate = 264,
        speed = 14.0,
        size = 0.74,
        lifetime = 4.3,
        direction = 297,
        wind = 0.89,
        opacity = 0.54,
        glow = 0.94,
        lightning = true,
        thunder = false,
    },
    [54] = {
        name = "WEATHER_PRESETS 54",
        color = Color3.fromRGB(225, 211, 181),
        kind = 3,
        rate = 138,
        speed = 10.46,
        size = 1.48,
        lifetime = 4.98,
        direction = 158,
        wind = 1.08,
        opacity = 0.48,
        glow = 0.47,
        lightning = false,
        thunder = false,
    },
    [55] = {
        name = "WEATHER_PRESETS 55",
        color = Color3.fromRGB(241, 239, 213),
        kind = 7,
        rate = 189,
        speed = 23.9,
        size = 0.93,
        lifetime = 6.46,
        direction = 192,
        wind = -8.53,
        opacity = 0.45,
        glow = 0.76,
        lightning = true,
        thunder = false,
    },
    [56] = {
        name = "WEATHER_PRESETS 56",
        color = Color3.fromRGB(198, 209, 50),
        kind = 8,
        rate = 167,
        speed = 3.21,
        size = 1.39,
        lifetime = 6.85,
        direction = 114,
        wind = 6.22,
        opacity = 0.32,
        glow = 0.76,
        lightning = false,
        thunder = true,
    },
    [57] = {
        name = "WEATHER_PRESETS 57",
        color = Color3.fromRGB(110, 165, 103),
        kind = 6,
        rate = 170,
        speed = 0.6,
        size = 1.11,
        lifetime = 3.73,
        direction = 20,
        wind = 9.77,
        opacity = 0.22,
        glow = 0.86,
        lightning = false,
        thunder = false,
    },
    [58] = {
        name = "WEATHER_PRESETS 58",
        color = Color3.fromRGB(148, 74, 92),
        kind = 5,
        rate = 138,
        speed = 18.53,
        size = 0.45,
        lifetime = 7.61,
        direction = 24,
        wind = -2.26,
        opacity = 0.7,
        glow = 0.14,
        lightning = false,
        thunder = false,
    },
    [59] = {
        name = "WEATHER_PRESETS 59",
        color = Color3.fromRGB(139, 56, 150),
        kind = 8,
        rate = 102,
        speed = 6.05,
        size = 2.3,
        lifetime = 5.82,
        direction = 337,
        wind = -6.23,
        opacity = 0.93,
        glow = 0.4,
        lightning = true,
        thunder = false,
    },
    [60] = {
        name = "WEATHER_PRESETS 60",
        color = Color3.fromRGB(208, 119, 140),
        kind = 2,
        rate = 61,
        speed = 10.16,
        size = 0.67,
        lifetime = 2.54,
        direction = 85,
        wind = -8.08,
        opacity = 0.9,
        glow = 0.72,
        lightning = false,
        thunder = false,
    },
    [61] = {
        name = "WEATHER_PRESETS 61",
        color = Color3.fromRGB(60, 218, 163),
        kind = 1,
        rate = 290,
        speed = 25.33,
        size = 1.33,
        lifetime = 0.71,
        direction = 300,
        wind = 8.06,
        opacity = 0.24,
        glow = 0.87,
        lightning = false,
        thunder = false,
    },
    [62] = {
        name = "WEATHER_PRESETS 62",
        color = Color3.fromRGB(108, 115, 209),
        kind = 7,
        rate = 58,
        speed = 4.22,
        size = 1.81,
        lifetime = 7.82,
        direction = 90,
        wind = -1.32,
        opacity = 0.26,
        glow = 0.64,
        lightning = false,
        thunder = false,
    },
    [63] = {
        name = "WEATHER_PRESETS 63",
        color = Color3.fromRGB(238, 159, 80),
        kind = 1,
        rate = 114,
        speed = 31.01,
        size = 0.7,
        lifetime = 4.36,
        direction = 142,
        wind = 5.65,
        opacity = 0.83,
        glow = 0.47,
        lightning = false,
        thunder = false,
    },
    [64] = {
        name = "WEATHER_PRESETS 64",
        color = Color3.fromRGB(62, 197, 217),
        kind = 3,
        rate = 270,
        speed = 12.63,
        size = 0.6,
        lifetime = 1.93,
        direction = 260,
        wind = 6.3,
        opacity = 0.47,
        glow = 0.71,
        lightning = false,
        thunder = false,
    },
    [65] = {
        name = "WEATHER_PRESETS 65",
        color = Color3.fromRGB(254, 235, 208),
        kind = 4,
        rate = 39,
        speed = 28.36,
        size = 1.61,
        lifetime = 2.47,
        direction = 150,
        wind = -2.44,
        opacity = 0.28,
        glow = 0.77,
        lightning = true,
        thunder = false,
    },
    [66] = {
        name = "WEATHER_PRESETS 66",
        color = Color3.fromRGB(153, 124, 156),
        kind = 6,
        rate = 100,
        speed = 38.24,
        size = 2.35,
        lifetime = 2.66,
        direction = 264,
        wind = 2.97,
        opacity = 0.97,
        glow = 0.51,
        lightning = false,
        thunder = false,
    },
    [67] = {
        name = "WEATHER_PRESETS 67",
        color = Color3.fromRGB(207, 125, 119),
        kind = 4,
        rate = 156,
        speed = 35.51,
        size = 0.61,
        lifetime = 7.55,
        direction = 220,
        wind = 7.7,
        opacity = 0.26,
        glow = 0.58,
        lightning = false,
        thunder = false,
    },
    [68] = {
        name = "WEATHER_PRESETS 68",
        color = Color3.fromRGB(116, 219, 108),
        kind = 3,
        rate = 85,
        speed = 1.89,
        size = 1.52,
        lifetime = 3.98,
        direction = 152,
        wind = -6.02,
        opacity = 0.68,
        glow = 0.78,
        lightning = false,
        thunder = true,
    },
    [69] = {
        name = "WEATHER_PRESETS 69",
        color = Color3.fromRGB(126, 142, 50),
        kind = 6,
        rate = 193,
        speed = 25.17,
        size = 2.43,
        lifetime = 1.69,
        direction = 169,
        wind = 2.56,
        opacity = 0.12,
        glow = 0.78,
        lightning = false,
        thunder = true,
    },
    [70] = {
        name = "WEATHER_PRESETS 70",
        color = Color3.fromRGB(89, 165, 193),
        kind = 3,
        rate = 30,
        speed = 34.89,
        size = 2.89,
        lifetime = 2.45,
        direction = 133,
        wind = -6.97,
        opacity = 0.7,
        glow = 0.55,
        lightning = false,
        thunder = false,
    },
    [71] = {
        name = "WEATHER_PRESETS 71",
        color = Color3.fromRGB(191, 251, 75),
        kind = 8,
        rate = 83,
        speed = 32.56,
        size = 0.76,
        lifetime = 6.95,
        direction = 10,
        wind = -5.39,
        opacity = 0.25,
        glow = 0.64,
        lightning = false,
        thunder = false,
    },
    [72] = {
        name = "WEATHER_PRESETS 72",
        color = Color3.fromRGB(166, 146, 142),
        kind = 5,
        rate = 182,
        speed = 22.16,
        size = 1.64,
        lifetime = 0.84,
        direction = 308,
        wind = -3.49,
        opacity = 0.86,
        glow = 0.81,
        lightning = false,
        thunder = false,
    },
    [73] = {
        name = "WEATHER_PRESETS 73",
        color = Color3.fromRGB(230, 77, 139),
        kind = 1,
        rate = 225,
        speed = 34.97,
        size = 2.18,
        lifetime = 3.13,
        direction = 8,
        wind = -5.07,
        opacity = 0.22,
        glow = 0.45,
        lightning = false,
        thunder = true,
    },
    [74] = {
        name = "WEATHER_PRESETS 74",
        color = Color3.fromRGB(187, 58, 105),
        kind = 6,
        rate = 296,
        speed = 1.14,
        size = 0.31,
        lifetime = 0.89,
        direction = 58,
        wind = 5.34,
        opacity = 0.91,
        glow = 0.11,
        lightning = false,
        thunder = false,
    },
    [75] = {
        name = "WEATHER_PRESETS 75",
        color = Color3.fromRGB(216, 120, 189),
        kind = 8,
        rate = 82,
        speed = 31.16,
        size = 0.36,
        lifetime = 2.61,
        direction = 26,
        wind = 8.72,
        opacity = 0.27,
        glow = 0.13,
        lightning = true,
        thunder = true,
    },
    [76] = {
        name = "WEATHER_PRESETS 76",
        color = Color3.fromRGB(128, 149, 195),
        kind = 9,
        rate = 83,
        speed = 35.46,
        size = 1.3,
        lifetime = 6.93,
        direction = 185,
        wind = 9.0,
        opacity = 0.35,
        glow = 0.55,
        lightning = false,
        thunder = false,
    },
    [77] = {
        name = "WEATHER_PRESETS 77",
        color = Color3.fromRGB(177, 154, 55),
        kind = 7,
        rate = 278,
        speed = 10.26,
        size = 0.62,
        lifetime = 2.37,
        direction = 200,
        wind = 0.25,
        opacity = 0.78,
        glow = 0.21,
        lightning = false,
        thunder = false,
    },
    [78] = {
        name = "WEATHER_PRESETS 78",
        color = Color3.fromRGB(126, 196, 241),
        kind = 6,
        rate = 43,
        speed = 37.67,
        size = 2.26,
        lifetime = 0.7,
        direction = 277,
        wind = 6.97,
        opacity = 0.84,
        glow = 0.3,
        lightning = true,
        thunder = false,
    },
    [79] = {
        name = "WEATHER_PRESETS 79",
        color = Color3.fromRGB(161, 52, 93),
        kind = 7,
        rate = 7,
        speed = 24.65,
        size = 2.2,
        lifetime = 1.48,
        direction = 13,
        wind = 7.24,
        opacity = 0.35,
        glow = 0.47,
        lightning = false,
        thunder = false,
    },
    [80] = {
        name = "WEATHER_PRESETS 80",
        color = Color3.fromRGB(147, 172, 252),
        kind = 5,
        rate = 17,
        speed = 23.68,
        size = 0.54,
        lifetime = 6.31,
        direction = 264,
        wind = -3.3,
        opacity = 0.41,
        glow = 0.16,
        lightning = true,
        thunder = false,
    },
    [81] = {
        name = "WEATHER_PRESETS 81",
        color = Color3.fromRGB(54, 163, 108),
        kind = 2,
        rate = 186,
        speed = 18.1,
        size = 1.38,
        lifetime = 4.8,
        direction = 237,
        wind = 3.88,
        opacity = 0.93,
        glow = 0.69,
        lightning = false,
        thunder = true,
    },
    [82] = {
        name = "WEATHER_PRESETS 82",
        color = Color3.fromRGB(205, 70, 211),
        kind = 6,
        rate = 224,
        speed = 31.67,
        size = 0.37,
        lifetime = 2.02,
        direction = 284,
        wind = -0.29,
        opacity = 0.19,
        glow = 0.3,
        lightning = true,
        thunder = false,
    },
    [83] = {
        name = "WEATHER_PRESETS 83",
        color = Color3.fromRGB(243, 240, 168),
        kind = 9,
        rate = 193,
        speed = 18.83,
        size = 1.84,
        lifetime = 1.71,
        direction = 286,
        wind = 7.33,
        opacity = 0.82,
        glow = 0.96,
        lightning = true,
        thunder = true,
    },
    [84] = {
        name = "WEATHER_PRESETS 84",
        color = Color3.fromRGB(184, 93, 167),
        kind = 5,
        rate = 148,
        speed = 33.05,
        size = 2.59,
        lifetime = 3.7,
        direction = 210,
        wind = -5.05,
        opacity = 0.64,
        glow = 0.99,
        lightning = false,
        thunder = false,
    },
    [85] = {
        name = "WEATHER_PRESETS 85",
        color = Color3.fromRGB(145, 161, 116),
        kind = 10,
        rate = 86,
        speed = 10.82,
        size = 0.56,
        lifetime = 5.7,
        direction = 13,
        wind = 5.35,
        opacity = 0.9,
        glow = 0.16,
        lightning = false,
        thunder = false,
    },
    [86] = {
        name = "WEATHER_PRESETS 86",
        color = Color3.fromRGB(127, 122, 166),
        kind = 8,
        rate = 214,
        speed = 39.09,
        size = 0.78,
        lifetime = 4.12,
        direction = 181,
        wind = 1.69,
        opacity = 0.52,
        glow = 0.92,
        lightning = false,
        thunder = false,
    },
    [87] = {
        name = "WEATHER_PRESETS 87",
        color = Color3.fromRGB(203, 142, 66),
        kind = 10,
        rate = 282,
        speed = 35.71,
        size = 0.29,
        lifetime = 5.19,
        direction = 143,
        wind = 7.61,
        opacity = 0.27,
        glow = 0.55,
        lightning = false,
        thunder = true,
    },
    [88] = {
        name = "WEATHER_PRESETS 88",
        color = Color3.fromRGB(89, 192, 78),
        kind = 5,
        rate = 100,
        speed = 2.62,
        size = 1.21,
        lifetime = 6.46,
        direction = 216,
        wind = -0.43,
        opacity = 0.8,
        glow = 0.62,
        lightning = false,
        thunder = false,
    },
    [89] = {
        name = "WEATHER_PRESETS 89",
        color = Color3.fromRGB(89, 254, 119),
        kind = 7,
        rate = 7,
        speed = 11.08,
        size = 0.61,
        lifetime = 0.89,
        direction = 67,
        wind = 8.37,
        opacity = 0.13,
        glow = 0.85,
        lightning = false,
        thunder = true,
    },
    [90] = {
        name = "WEATHER_PRESETS 90",
        color = Color3.fromRGB(149, 236, 149),
        kind = 4,
        rate = 183,
        speed = 28.74,
        size = 1.25,
        lifetime = 4.2,
        direction = 217,
        wind = -7.25,
        opacity = 0.45,
        glow = 0.17,
        lightning = false,
        thunder = false,
    },
    [91] = {
        name = "WEATHER_PRESETS 91",
        color = Color3.fromRGB(82, 155, 93),
        kind = 9,
        rate = 300,
        speed = 25.03,
        size = 2.32,
        lifetime = 7.73,
        direction = 312,
        wind = -2.02,
        opacity = 0.62,
        glow = 0.98,
        lightning = false,
        thunder = false,
    },
    [92] = {
        name = "WEATHER_PRESETS 92",
        color = Color3.fromRGB(216, 250, 237),
        kind = 7,
        rate = 204,
        speed = 36.03,
        size = 0.52,
        lifetime = 1.19,
        direction = 15,
        wind = 2.47,
        opacity = 0.13,
        glow = 0.84,
        lightning = false,
        thunder = false,
    },
    [93] = {
        name = "WEATHER_PRESETS 93",
        color = Color3.fromRGB(101, 123, 79),
        kind = 7,
        rate = 88,
        speed = 8.33,
        size = 2.44,
        lifetime = 3.34,
        direction = 197,
        wind = -5.61,
        opacity = 0.57,
        glow = 0.62,
        lightning = false,
        thunder = false,
    },
    [94] = {
        name = "WEATHER_PRESETS 94",
        color = Color3.fromRGB(117, 186, 113),
        kind = 6,
        rate = 79,
        speed = 32.35,
        size = 2.9,
        lifetime = 7.13,
        direction = 309,
        wind = 9.45,
        opacity = 0.84,
        glow = 0.11,
        lightning = false,
        thunder = false,
    },
    [95] = {
        name = "WEATHER_PRESETS 95",
        color = Color3.fromRGB(87, 76, 230),
        kind = 2,
        rate = 213,
        speed = 22.13,
        size = 1.13,
        lifetime = 2.74,
        direction = 302,
        wind = -9.97,
        opacity = 0.93,
        glow = 0.02,
        lightning = false,
        thunder = false,
    },
    [96] = {
        name = "WEATHER_PRESETS 96",
        color = Color3.fromRGB(120, 215, 161),
        kind = 3,
        rate = 254,
        speed = 15.98,
        size = 0.5,
        lifetime = 1.18,
        direction = 150,
        wind = 9.39,
        opacity = 0.51,
        glow = 0.47,
        lightning = false,
        thunder = false,
    },
    [97] = {
        name = "WEATHER_PRESETS 97",
        color = Color3.fromRGB(239, 119, 80),
        kind = 1,
        rate = 221,
        speed = 27.94,
        size = 0.43,
        lifetime = 7.92,
        direction = 276,
        wind = 3.64,
        opacity = 0.98,
        glow = 0.21,
        lightning = false,
        thunder = false,
    },
    [98] = {
        name = "WEATHER_PRESETS 98",
        color = Color3.fromRGB(230, 255, 245),
        kind = 10,
        rate = 74,
        speed = 33.57,
        size = 0.48,
        lifetime = 5.99,
        direction = 268,
        wind = -7.97,
        opacity = 0.96,
        glow = 0.31,
        lightning = false,
        thunder = true,
    },
    [99] = {
        name = "WEATHER_PRESETS 99",
        color = Color3.fromRGB(104, 199, 142),
        kind = 5,
        rate = 281,
        speed = 6.25,
        size = 0.73,
        lifetime = 7.56,
        direction = 107,
        wind = 9.91,
        opacity = 0.85,
        glow = 0.57,
        lightning = false,
        thunder = true,
    },
    [100] = {
        name = "WEATHER_PRESETS 100",
        color = Color3.fromRGB(199, 211, 213),
        kind = 3,
        rate = 249,
        speed = 29.28,
        size = 1.17,
        lifetime = 5.96,
        direction = 149,
        wind = 5.59,
        opacity = 0.23,
        glow = 0.03,
        lightning = false,
        thunder = false,
    },
}

local AURA_PRESETS = {
    [1] = {
        name = "AURA_PRESETS 1",
        color = Color3.fromRGB(91, 218, 152),
        color2 = Color3.fromRGB(235, 71, 88),
        rings = 0,
        beams = 0,
        spikes = 11,
        particles = 16,
        size = 1.64,
        spin = 108,
        pulse = 0.4,
        glow = 1.88,
        trail = true,
        rarity = 3,
    },
    [2] = {
        name = "AURA_PRESETS 2",
        color = Color3.fromRGB(188, 30, 56),
        color2 = Color3.fromRGB(103, 131, 144),
        rings = 0,
        beams = 0,
        spikes = 2,
        particles = 37,
        size = 3.58,
        spin = 203,
        pulse = 1.49,
        glow = 1.44,
        trail = false,
        rarity = 8,
    },
    [3] = {
        name = "AURA_PRESETS 3",
        color = Color3.fromRGB(135, 90, 182),
        color2 = Color3.fromRGB(101, 114, 80),
        rings = 8,
        beams = 0,
        spikes = 5,
        particles = 45,
        size = 2.78,
        spin = 291,
        pulse = 1.37,
        glow = 2.02,
        trail = false,
        rarity = 10,
    },
    [4] = {
        name = "AURA_PRESETS 4",
        color = Color3.fromRGB(121, 90, 221),
        color2 = Color3.fromRGB(127, 217, 39),
        rings = 5,
        beams = 0,
        spikes = 2,
        particles = 29,
        size = 3.9,
        spin = 275,
        pulse = 0.71,
        glow = 2.28,
        trail = false,
        rarity = 10,
    },
    [5] = {
        name = "AURA_PRESETS 5",
        color = Color3.fromRGB(247, 101, 86),
        color2 = Color3.fromRGB(254, 45, 84),
        rings = 7,
        beams = 7,
        spikes = 16,
        particles = 33,
        size = 2.9,
        spin = 124,
        pulse = 2.11,
        glow = 2.82,
        trail = true,
        rarity = 1,
    },
    [6] = {
        name = "AURA_PRESETS 6",
        color = Color3.fromRGB(96, 43, 88),
        color2 = Color3.fromRGB(95, 182, 251),
        rings = 7,
        beams = 0,
        spikes = 2,
        particles = 20,
        size = 0.79,
        spin = 121,
        pulse = 0.31,
        glow = 1.98,
        trail = false,
        rarity = 1,
    },
    [7] = {
        name = "AURA_PRESETS 7",
        color = Color3.fromRGB(137, 112, 85),
        color2 = Color3.fromRGB(218, 235, 145),
        rings = 5,
        beams = 7,
        spikes = 15,
        particles = 32,
        size = 1.8,
        spin = 148,
        pulse = 2.5,
        glow = 2.73,
        trail = true,
        rarity = 9,
    },
    [8] = {
        name = "AURA_PRESETS 8",
        color = Color3.fromRGB(59, 213, 239),
        color2 = Color3.fromRGB(95, 99, 203),
        rings = 5,
        beams = 4,
        spikes = 12,
        particles = 50,
        size = 3.24,
        spin = 269,
        pulse = 2.39,
        glow = 2.57,
        trail = false,
        rarity = 2,
    },
    [9] = {
        name = "AURA_PRESETS 9",
        color = Color3.fromRGB(150, 173, 177),
        color2 = Color3.fromRGB(161, 157, 114),
        rings = 2,
        beams = 8,
        spikes = 3,
        particles = 2,
        size = 1.49,
        spin = 273,
        pulse = 2.07,
        glow = 0.86,
        trail = false,
        rarity = 4,
    },
    [10] = {
        name = "AURA_PRESETS 10",
        color = Color3.fromRGB(225, 167, 57),
        color2 = Color3.fromRGB(232, 215, 152),
        rings = 2,
        beams = 2,
        spikes = 6,
        particles = 22,
        size = 1.74,
        spin = 212,
        pulse = 2.29,
        glow = 2.31,
        trail = false,
        rarity = 8,
    },
    [11] = {
        name = "AURA_PRESETS 11",
        color = Color3.fromRGB(157, 236, 170),
        color2 = Color3.fromRGB(159, 175, 169),
        rings = 0,
        beams = 0,
        spikes = 15,
        particles = 23,
        size = 2.79,
        spin = 43,
        pulse = 1.2,
        glow = 2.13,
        trail = true,
        rarity = 6,
    },
    [12] = {
        name = "AURA_PRESETS 12",
        color = Color3.fromRGB(130, 52, 244),
        color2 = Color3.fromRGB(57, 212, 114),
        rings = 7,
        beams = 2,
        spikes = 7,
        particles = 21,
        size = 2.25,
        spin = 216,
        pulse = 2.72,
        glow = 0.6,
        trail = false,
        rarity = 6,
    },
    [13] = {
        name = "AURA_PRESETS 13",
        color = Color3.fromRGB(196, 171, 50),
        color2 = Color3.fromRGB(222, 35, 243),
        rings = 1,
        beams = 9,
        spikes = 12,
        particles = 5,
        size = 2.07,
        spin = 262,
        pulse = 1.62,
        glow = 1.58,
        trail = false,
        rarity = 5,
    },
    [14] = {
        name = "AURA_PRESETS 14",
        color = Color3.fromRGB(132, 245, 44),
        color2 = Color3.fromRGB(121, 60, 157),
        rings = 8,
        beams = 3,
        spikes = 6,
        particles = 49,
        size = 0.55,
        spin = 203,
        pulse = 2.36,
        glow = 1.08,
        trail = false,
        rarity = 1,
    },
    [15] = {
        name = "AURA_PRESETS 15",
        color = Color3.fromRGB(155, 171, 246),
        color2 = Color3.fromRGB(73, 207, 197),
        rings = 5,
        beams = 5,
        spikes = 11,
        particles = 19,
        size = 1.42,
        spin = 323,
        pulse = 1.71,
        glow = 2.83,
        trail = true,
        rarity = 6,
    },
    [16] = {
        name = "AURA_PRESETS 16",
        color = Color3.fromRGB(252, 42, 110),
        color2 = Color3.fromRGB(184, 162, 86),
        rings = 1,
        beams = 5,
        spikes = 9,
        particles = 38,
        size = 2.71,
        spin = 330,
        pulse = 1.01,
        glow = 1.69,
        trail = false,
        rarity = 5,
    },
    [17] = {
        name = "AURA_PRESETS 17",
        color = Color3.fromRGB(90, 234, 88),
        color2 = Color3.fromRGB(246, 229, 59),
        rings = 0,
        beams = 8,
        spikes = 14,
        particles = 34,
        size = 0.89,
        spin = 173,
        pulse = 1.17,
        glow = 1.25,
        trail = false,
        rarity = 5,
    },
    [18] = {
        name = "AURA_PRESETS 18",
        color = Color3.fromRGB(111, 125, 249),
        color2 = Color3.fromRGB(235, 164, 175),
        rings = 7,
        beams = 9,
        spikes = 2,
        particles = 35,
        size = 1.34,
        spin = 67,
        pulse = 0.3,
        glow = 1.38,
        trail = true,
        rarity = 6,
    },
    [19] = {
        name = "AURA_PRESETS 19",
        color = Color3.fromRGB(187, 133, 51),
        color2 = Color3.fromRGB(91, 138, 184),
        rings = 0,
        beams = 5,
        spikes = 1,
        particles = 18,
        size = 3.57,
        spin = 12,
        pulse = 2.38,
        glow = 1.84,
        trail = false,
        rarity = 3,
    },
    [20] = {
        name = "AURA_PRESETS 20",
        color = Color3.fromRGB(219, 66, 164),
        color2 = Color3.fromRGB(96, 186, 96),
        rings = 2,
        beams = 7,
        spikes = 7,
        particles = 5,
        size = 2.66,
        spin = 85,
        pulse = 1.81,
        glow = 3.0,
        trail = true,
        rarity = 7,
    },
    [21] = {
        name = "AURA_PRESETS 21",
        color = Color3.fromRGB(99, 254, 58),
        color2 = Color3.fromRGB(204, 253, 124),
        rings = 8,
        beams = 6,
        spikes = 13,
        particles = 12,
        size = 0.7,
        spin = 223,
        pulse = 1.67,
        glow = 2.75,
        trail = false,
        rarity = 4,
    },
    [22] = {
        name = "AURA_PRESETS 22",
        color = Color3.fromRGB(211, 93, 236),
        color2 = Color3.fromRGB(177, 223, 169),
        rings = 4,
        beams = 10,
        spikes = 6,
        particles = 16,
        size = 1.6,
        spin = 127,
        pulse = 0.73,
        glow = 1.52,
        trail = false,
        rarity = 10,
    },
    [23] = {
        name = "AURA_PRESETS 23",
        color = Color3.fromRGB(200, 139, 79),
        color2 = Color3.fromRGB(163, 65, 93),
        rings = 8,
        beams = 3,
        spikes = 3,
        particles = 44,
        size = 0.78,
        spin = 136,
        pulse = 1.19,
        glow = 2.02,
        trail = false,
        rarity = 8,
    },
    [24] = {
        name = "AURA_PRESETS 24",
        color = Color3.fromRGB(85, 37, 50),
        color2 = Color3.fromRGB(215, 130, 218),
        rings = 7,
        beams = 2,
        spikes = 3,
        particles = 26,
        size = 2.03,
        spin = 250,
        pulse = 1.41,
        glow = 2.74,
        trail = true,
        rarity = 2,
    },
    [25] = {
        name = "AURA_PRESETS 25",
        color = Color3.fromRGB(120, 89, 71),
        color2 = Color3.fromRGB(72, 157, 203),
        rings = 1,
        beams = 10,
        spikes = 9,
        particles = 52,
        size = 0.99,
        spin = 51,
        pulse = 1.83,
        glow = 0.9,
        trail = false,
        rarity = 2,
    },
    [26] = {
        name = "AURA_PRESETS 26",
        color = Color3.fromRGB(185, 124, 240),
        color2 = Color3.fromRGB(245, 75, 108),
        rings = 1,
        beams = 4,
        spikes = 13,
        particles = 35,
        size = 2.63,
        spin = 286,
        pulse = 2.91,
        glow = 2.01,
        trail = false,
        rarity = 1,
    },
    [27] = {
        name = "AURA_PRESETS 27",
        color = Color3.fromRGB(44, 92, 167),
        color2 = Color3.fromRGB(166, 164, 226),
        rings = 5,
        beams = 0,
        spikes = 12,
        particles = 37,
        size = 2.04,
        spin = 189,
        pulse = 1.46,
        glow = 1.91,
        trail = false,
        rarity = 9,
    },
    [28] = {
        name = "AURA_PRESETS 28",
        color = Color3.fromRGB(243, 38, 45),
        color2 = Color3.fromRGB(247, 242, 72),
        rings = 2,
        beams = 4,
        spikes = 6,
        particles = 29,
        size = 2.89,
        spin = 157,
        pulse = 1.6,
        glow = 0.65,
        trail = false,
        rarity = 8,
    },
    [29] = {
        name = "AURA_PRESETS 29",
        color = Color3.fromRGB(244, 81, 157),
        color2 = Color3.fromRGB(156, 86, 167),
        rings = 8,
        beams = 9,
        spikes = 6,
        particles = 56,
        size = 2.86,
        spin = 58,
        pulse = 2.02,
        glow = 2.15,
        trail = false,
        rarity = 9,
    },
    [30] = {
        name = "AURA_PRESETS 30",
        color = Color3.fromRGB(39, 82, 190),
        color2 = Color3.fromRGB(218, 103, 148),
        rings = 2,
        beams = 3,
        spikes = 11,
        particles = 28,
        size = 2.73,
        spin = 146,
        pulse = 1.27,
        glow = 2.12,
        trail = false,
        rarity = 6,
    },
    [31] = {
        name = "AURA_PRESETS 31",
        color = Color3.fromRGB(173, 159, 110),
        color2 = Color3.fromRGB(173, 32, 182),
        rings = 7,
        beams = 10,
        spikes = 16,
        particles = 34,
        size = 3.78,
        spin = 139,
        pulse = 1.82,
        glow = 1.94,
        trail = true,
        rarity = 5,
    },
    [32] = {
        name = "AURA_PRESETS 32",
        color = Color3.fromRGB(36, 179, 60),
        color2 = Color3.fromRGB(114, 108, 202),
        rings = 3,
        beams = 2,
        spikes = 3,
        particles = 48,
        size = 2.15,
        spin = 53,
        pulse = 2.26,
        glow = 1.16,
        trail = false,
        rarity = 8,
    },
    [33] = {
        name = "AURA_PRESETS 33",
        color = Color3.fromRGB(88, 92, 246),
        color2 = Color3.fromRGB(50, 124, 252),
        rings = 5,
        beams = 7,
        spikes = 14,
        particles = 49,
        size = 2.54,
        spin = 71,
        pulse = 0.4,
        glow = 2.04,
        trail = false,
        rarity = 9,
    },
    [34] = {
        name = "AURA_PRESETS 34",
        color = Color3.fromRGB(92, 231, 194),
        color2 = Color3.fromRGB(251, 58, 186),
        rings = 5,
        beams = 1,
        spikes = 2,
        particles = 20,
        size = 1.9,
        spin = 46,
        pulse = 2.09,
        glow = 0.38,
        trail = true,
        rarity = 2,
    },
    [35] = {
        name = "AURA_PRESETS 35",
        color = Color3.fromRGB(213, 131, 250),
        color2 = Color3.fromRGB(242, 169, 87),
        rings = 5,
        beams = 4,
        spikes = 2,
        particles = 29,
        size = 3.32,
        spin = 115,
        pulse = 0.68,
        glow = 0.36,
        trail = false,
        rarity = 7,
    },
    [36] = {
        name = "AURA_PRESETS 36",
        color = Color3.fromRGB(226, 158, 75),
        color2 = Color3.fromRGB(215, 199, 91),
        rings = 1,
        beams = 1,
        spikes = 15,
        particles = 35,
        size = 2.56,
        spin = 61,
        pulse = 2.48,
        glow = 2.41,
        trail = false,
        rarity = 3,
    },
    [37] = {
        name = "AURA_PRESETS 37",
        color = Color3.fromRGB(104, 108, 31),
        color2 = Color3.fromRGB(231, 90, 218),
        rings = 1,
        beams = 5,
        spikes = 15,
        particles = 41,
        size = 1.28,
        spin = 329,
        pulse = 0.46,
        glow = 1.0,
        trail = false,
        rarity = 2,
    },
    [38] = {
        name = "AURA_PRESETS 38",
        color = Color3.fromRGB(206, 135, 83),
        color2 = Color3.fromRGB(55, 250, 72),
        rings = 5,
        beams = 9,
        spikes = 1,
        particles = 59,
        size = 2.49,
        spin = 86,
        pulse = 1.05,
        glow = 0.36,
        trail = false,
        rarity = 5,
    },
    [39] = {
        name = "AURA_PRESETS 39",
        color = Color3.fromRGB(253, 67, 77),
        color2 = Color3.fromRGB(214, 238, 189),
        rings = 2,
        beams = 0,
        spikes = 13,
        particles = 42,
        size = 3.81,
        spin = 327,
        pulse = 0.68,
        glow = 2.09,
        trail = false,
        rarity = 5,
    },
    [40] = {
        name = "AURA_PRESETS 40",
        color = Color3.fromRGB(32, 69, 163),
        color2 = Color3.fromRGB(132, 45, 63),
        rings = 1,
        beams = 5,
        spikes = 15,
        particles = 10,
        size = 3.79,
        spin = 16,
        pulse = 1.47,
        glow = 1.89,
        trail = true,
        rarity = 4,
    },
    [41] = {
        name = "AURA_PRESETS 41",
        color = Color3.fromRGB(178, 250, 110),
        color2 = Color3.fromRGB(69, 71, 166),
        rings = 6,
        beams = 0,
        spikes = 7,
        particles = 18,
        size = 2.04,
        spin = 8,
        pulse = 1.62,
        glow = 1.27,
        trail = true,
        rarity = 7,
    },
    [42] = {
        name = "AURA_PRESETS 42",
        color = Color3.fromRGB(60, 63, 113),
        color2 = Color3.fromRGB(226, 166, 193),
        rings = 7,
        beams = 9,
        spikes = 9,
        particles = 42,
        size = 3.87,
        spin = 221,
        pulse = 2.53,
        glow = 2.16,
        trail = true,
        rarity = 1,
    },
    [43] = {
        name = "AURA_PRESETS 43",
        color = Color3.fromRGB(226, 173, 170),
        color2 = Color3.fromRGB(138, 105, 161),
        rings = 0,
        beams = 10,
        spikes = 13,
        particles = 3,
        size = 1.16,
        spin = 322,
        pulse = 0.62,
        glow = 2.81,
        trail = false,
        rarity = 10,
    },
    [44] = {
        name = "AURA_PRESETS 44",
        color = Color3.fromRGB(249, 120, 242),
        color2 = Color3.fromRGB(200, 237, 61),
        rings = 4,
        beams = 6,
        spikes = 5,
        particles = 31,
        size = 1.64,
        spin = 103,
        pulse = 2.89,
        glow = 1.33,
        trail = false,
        rarity = 3,
    },
    [45] = {
        name = "AURA_PRESETS 45",
        color = Color3.fromRGB(119, 138, 84),
        color2 = Color3.fromRGB(248, 110, 208),
        rings = 1,
        beams = 9,
        spikes = 5,
        particles = 0,
        size = 1.74,
        spin = 227,
        pulse = 2.78,
        glow = 0.51,
        trail = false,
        rarity = 2,
    },
    [46] = {
        name = "AURA_PRESETS 46",
        color = Color3.fromRGB(215, 55, 137),
        color2 = Color3.fromRGB(189, 178, 105),
        rings = 2,
        beams = 2,
        spikes = 11,
        particles = 21,
        size = 2.35,
        spin = 281,
        pulse = 0.93,
        glow = 2.19,
        trail = true,
        rarity = 8,
    },
    [47] = {
        name = "AURA_PRESETS 47",
        color = Color3.fromRGB(239, 72, 81),
        color2 = Color3.fromRGB(71, 243, 210),
        rings = 3,
        beams = 1,
        spikes = 6,
        particles = 13,
        size = 3.12,
        spin = 320,
        pulse = 2.94,
        glow = 2.13,
        trail = false,
        rarity = 10,
    },
    [48] = {
        name = "AURA_PRESETS 48",
        color = Color3.fromRGB(87, 90, 151),
        color2 = Color3.fromRGB(72, 62, 132),
        rings = 3,
        beams = 7,
        spikes = 1,
        particles = 46,
        size = 2.87,
        spin = 131,
        pulse = 2.41,
        glow = 0.79,
        trail = true,
        rarity = 5,
    },
    [49] = {
        name = "AURA_PRESETS 49",
        color = Color3.fromRGB(199, 220, 49),
        color2 = Color3.fromRGB(207, 164, 198),
        rings = 5,
        beams = 5,
        spikes = 2,
        particles = 21,
        size = 2.51,
        spin = 296,
        pulse = 0.83,
        glow = 1.96,
        trail = false,
        rarity = 8,
    },
    [50] = {
        name = "AURA_PRESETS 50",
        color = Color3.fromRGB(137, 252, 105),
        color2 = Color3.fromRGB(170, 135, 86),
        rings = 7,
        beams = 6,
        spikes = 8,
        particles = 37,
        size = 2.69,
        spin = 303,
        pulse = 1.05,
        glow = 1.22,
        trail = true,
        rarity = 3,
    },
    [51] = {
        name = "AURA_PRESETS 51",
        color = Color3.fromRGB(197, 85, 124),
        color2 = Color3.fromRGB(203, 227, 167),
        rings = 2,
        beams = 5,
        spikes = 15,
        particles = 14,
        size = 2.35,
        spin = 210,
        pulse = 2.28,
        glow = 0.62,
        trail = false,
        rarity = 4,
    },
    [52] = {
        name = "AURA_PRESETS 52",
        color = Color3.fromRGB(192, 86, 98),
        color2 = Color3.fromRGB(238, 234, 222),
        rings = 1,
        beams = 10,
        spikes = 12,
        particles = 35,
        size = 3.81,
        spin = 45,
        pulse = 0.52,
        glow = 0.35,
        trail = false,
        rarity = 5,
    },
    [53] = {
        name = "AURA_PRESETS 53",
        color = Color3.fromRGB(109, 75, 224),
        color2 = Color3.fromRGB(197, 243, 116),
        rings = 2,
        beams = 9,
        spikes = 3,
        particles = 1,
        size = 0.55,
        spin = 229,
        pulse = 2.28,
        glow = 1.83,
        trail = true,
        rarity = 4,
    },
    [54] = {
        name = "AURA_PRESETS 54",
        color = Color3.fromRGB(132, 33, 187),
        color2 = Color3.fromRGB(208, 186, 187),
        rings = 1,
        beams = 8,
        spikes = 0,
        particles = 46,
        size = 2.92,
        spin = 357,
        pulse = 1.56,
        glow = 1.72,
        trail = false,
        rarity = 7,
    },
    [55] = {
        name = "AURA_PRESETS 55",
        color = Color3.fromRGB(190, 41, 198),
        color2 = Color3.fromRGB(229, 34, 190),
        rings = 5,
        beams = 7,
        spikes = 12,
        particles = 1,
        size = 2.44,
        spin = 176,
        pulse = 2.9,
        glow = 1.04,
        trail = false,
        rarity = 2,
    },
    [56] = {
        name = "AURA_PRESETS 56",
        color = Color3.fromRGB(90, 113, 54),
        color2 = Color3.fromRGB(246, 114, 120),
        rings = 5,
        beams = 9,
        spikes = 10,
        particles = 36,
        size = 0.54,
        spin = 341,
        pulse = 0.72,
        glow = 1.99,
        trail = true,
        rarity = 2,
    },
    [57] = {
        name = "AURA_PRESETS 57",
        color = Color3.fromRGB(107, 108, 126),
        color2 = Color3.fromRGB(107, 99, 140),
        rings = 4,
        beams = 4,
        spikes = 7,
        particles = 45,
        size = 1.83,
        spin = 256,
        pulse = 2.28,
        glow = 1.54,
        trail = true,
        rarity = 4,
    },
    [58] = {
        name = "AURA_PRESETS 58",
        color = Color3.fromRGB(233, 170, 45),
        color2 = Color3.fromRGB(199, 122, 124),
        rings = 5,
        beams = 8,
        spikes = 12,
        particles = 47,
        size = 1.64,
        spin = 156,
        pulse = 0.7,
        glow = 2.05,
        trail = true,
        rarity = 5,
    },
    [59] = {
        name = "AURA_PRESETS 59",
        color = Color3.fromRGB(236, 112, 187),
        color2 = Color3.fromRGB(170, 195, 236),
        rings = 1,
        beams = 3,
        spikes = 10,
        particles = 45,
        size = 3.87,
        spin = 42,
        pulse = 2.56,
        glow = 1.69,
        trail = true,
        rarity = 6,
    },
    [60] = {
        name = "AURA_PRESETS 60",
        color = Color3.fromRGB(80, 248, 241),
        color2 = Color3.fromRGB(164, 61, 60),
        rings = 7,
        beams = 8,
        spikes = 13,
        particles = 5,
        size = 2.88,
        spin = 143,
        pulse = 1.61,
        glow = 0.51,
        trail = false,
        rarity = 9,
    },
    [61] = {
        name = "AURA_PRESETS 61",
        color = Color3.fromRGB(145, 78, 236),
        color2 = Color3.fromRGB(163, 178, 51),
        rings = 1,
        beams = 0,
        spikes = 7,
        particles = 21,
        size = 3.76,
        spin = 183,
        pulse = 0.95,
        glow = 2.67,
        trail = true,
        rarity = 9,
    },
    [62] = {
        name = "AURA_PRESETS 62",
        color = Color3.fromRGB(230, 136, 203),
        color2 = Color3.fromRGB(135, 51, 141),
        rings = 5,
        beams = 7,
        spikes = 7,
        particles = 54,
        size = 3.42,
        spin = 267,
        pulse = 2.35,
        glow = 1.76,
        trail = false,
        rarity = 3,
    },
    [63] = {
        name = "AURA_PRESETS 63",
        color = Color3.fromRGB(138, 181, 218),
        color2 = Color3.fromRGB(235, 183, 232),
        rings = 5,
        beams = 1,
        spikes = 14,
        particles = 31,
        size = 2.84,
        spin = 55,
        pulse = 1.43,
        glow = 0.99,
        trail = false,
        rarity = 3,
    },
    [64] = {
        name = "AURA_PRESETS 64",
        color = Color3.fromRGB(214, 33, 69),
        color2 = Color3.fromRGB(73, 75, 115),
        rings = 4,
        beams = 3,
        spikes = 12,
        particles = 20,
        size = 1.03,
        spin = 276,
        pulse = 1.91,
        glow = 1.16,
        trail = false,
        rarity = 10,
    },
    [65] = {
        name = "AURA_PRESETS 65",
        color = Color3.fromRGB(206, 71, 197),
        color2 = Color3.fromRGB(254, 90, 126),
        rings = 4,
        beams = 0,
        spikes = 12,
        particles = 12,
        size = 1.73,
        spin = 313,
        pulse = 2.76,
        glow = 1.27,
        trail = true,
        rarity = 1,
    },
    [66] = {
        name = "AURA_PRESETS 66",
        color = Color3.fromRGB(169, 123, 154),
        color2 = Color3.fromRGB(35, 65, 108),
        rings = 0,
        beams = 5,
        spikes = 0,
        particles = 30,
        size = 2.23,
        spin = 234,
        pulse = 2.25,
        glow = 0.21,
        trail = true,
        rarity = 1,
    },
    [67] = {
        name = "AURA_PRESETS 67",
        color = Color3.fromRGB(182, 205, 250),
        color2 = Color3.fromRGB(102, 84, 159),
        rings = 8,
        beams = 2,
        spikes = 7,
        particles = 34,
        size = 2.54,
        spin = 59,
        pulse = 2.25,
        glow = 2.26,
        trail = false,
        rarity = 10,
    },
    [68] = {
        name = "AURA_PRESETS 68",
        color = Color3.fromRGB(151, 221, 66),
        color2 = Color3.fromRGB(79, 143, 246),
        rings = 4,
        beams = 7,
        spikes = 15,
        particles = 27,
        size = 1.74,
        spin = 241,
        pulse = 1.72,
        glow = 0.3,
        trail = false,
        rarity = 1,
    },
    [69] = {
        name = "AURA_PRESETS 69",
        color = Color3.fromRGB(39, 106, 159),
        color2 = Color3.fromRGB(33, 156, 141),
        rings = 0,
        beams = 7,
        spikes = 5,
        particles = 21,
        size = 3.13,
        spin = 151,
        pulse = 1.54,
        glow = 1.18,
        trail = false,
        rarity = 9,
    },
    [70] = {
        name = "AURA_PRESETS 70",
        color = Color3.fromRGB(129, 108, 136),
        color2 = Color3.fromRGB(190, 219, 48),
        rings = 5,
        beams = 1,
        spikes = 8,
        particles = 51,
        size = 3.77,
        spin = 82,
        pulse = 0.83,
        glow = 2.93,
        trail = true,
        rarity = 8,
    },
    [71] = {
        name = "AURA_PRESETS 71",
        color = Color3.fromRGB(130, 170, 241),
        color2 = Color3.fromRGB(168, 162, 52),
        rings = 6,
        beams = 7,
        spikes = 13,
        particles = 6,
        size = 0.57,
        spin = 142,
        pulse = 2.98,
        glow = 0.44,
        trail = true,
        rarity = 6,
    },
    [72] = {
        name = "AURA_PRESETS 72",
        color = Color3.fromRGB(118, 162, 159),
        color2 = Color3.fromRGB(215, 30, 177),
        rings = 7,
        beams = 8,
        spikes = 2,
        particles = 40,
        size = 3.17,
        spin = 214,
        pulse = 0.5,
        glow = 1.52,
        trail = false,
        rarity = 5,
    },
    [73] = {
        name = "AURA_PRESETS 73",
        color = Color3.fromRGB(180, 50, 174),
        color2 = Color3.fromRGB(134, 141, 196),
        rings = 2,
        beams = 7,
        spikes = 0,
        particles = 50,
        size = 3.62,
        spin = 97,
        pulse = 2.23,
        glow = 2.85,
        trail = false,
        rarity = 7,
    },
    [74] = {
        name = "AURA_PRESETS 74",
        color = Color3.fromRGB(179, 186, 178),
        color2 = Color3.fromRGB(132, 246, 170),
        rings = 4,
        beams = 6,
        spikes = 9,
        particles = 16,
        size = 2.24,
        spin = 309,
        pulse = 2.02,
        glow = 1.54,
        trail = true,
        rarity = 4,
    },
    [75] = {
        name = "AURA_PRESETS 75",
        color = Color3.fromRGB(44, 108, 108),
        color2 = Color3.fromRGB(187, 50, 214),
        rings = 3,
        beams = 0,
        spikes = 4,
        particles = 42,
        size = 1.05,
        spin = 125,
        pulse = 0.81,
        glow = 1.87,
        trail = true,
        rarity = 10,
    },
    [76] = {
        name = "AURA_PRESETS 76",
        color = Color3.fromRGB(54, 241, 119),
        color2 = Color3.fromRGB(81, 113, 81),
        rings = 2,
        beams = 4,
        spikes = 3,
        particles = 54,
        size = 2.38,
        spin = 346,
        pulse = 2.88,
        glow = 1.7,
        trail = true,
        rarity = 1,
    },
    [77] = {
        name = "AURA_PRESETS 77",
        color = Color3.fromRGB(206, 90, 73),
        color2 = Color3.fromRGB(48, 205, 105),
        rings = 2,
        beams = 1,
        spikes = 1,
        particles = 48,
        size = 2.89,
        spin = 276,
        pulse = 2.37,
        glow = 1.51,
        trail = true,
        rarity = 10,
    },
    [78] = {
        name = "AURA_PRESETS 78",
        color = Color3.fromRGB(124, 137, 75),
        color2 = Color3.fromRGB(126, 208, 189),
        rings = 0,
        beams = 7,
        spikes = 14,
        particles = 26,
        size = 1.73,
        spin = 18,
        pulse = 2.8,
        glow = 2.96,
        trail = false,
        rarity = 1,
    },
    [79] = {
        name = "AURA_PRESETS 79",
        color = Color3.fromRGB(203, 165, 132),
        color2 = Color3.fromRGB(58, 95, 252),
        rings = 2,
        beams = 3,
        spikes = 12,
        particles = 3,
        size = 0.61,
        spin = 60,
        pulse = 0.49,
        glow = 2.93,
        trail = true,
        rarity = 7,
    },
    [80] = {
        name = "AURA_PRESETS 80",
        color = Color3.fromRGB(159, 56, 59),
        color2 = Color3.fromRGB(138, 108, 184),
        rings = 1,
        beams = 8,
        spikes = 11,
        particles = 47,
        size = 2.78,
        spin = 306,
        pulse = 0.39,
        glow = 0.26,
        trail = false,
        rarity = 1,
    },
    [81] = {
        name = "AURA_PRESETS 81",
        color = Color3.fromRGB(240, 163, 171),
        color2 = Color3.fromRGB(206, 137, 227),
        rings = 5,
        beams = 5,
        spikes = 5,
        particles = 48,
        size = 3.07,
        spin = 62,
        pulse = 1.4,
        glow = 0.76,
        trail = true,
        rarity = 1,
    },
    [82] = {
        name = "AURA_PRESETS 82",
        color = Color3.fromRGB(125, 230, 238),
        color2 = Color3.fromRGB(152, 180, 69),
        rings = 2,
        beams = 1,
        spikes = 8,
        particles = 52,
        size = 0.6,
        spin = 156,
        pulse = 2.29,
        glow = 1.95,
        trail = true,
        rarity = 6,
    },
    [83] = {
        name = "AURA_PRESETS 83",
        color = Color3.fromRGB(137, 195, 74),
        color2 = Color3.fromRGB(225, 82, 150),
        rings = 4,
        beams = 9,
        spikes = 2,
        particles = 45,
        size = 1.27,
        spin = 219,
        pulse = 2.67,
        glow = 2.92,
        trail = false,
        rarity = 7,
    },
    [84] = {
        name = "AURA_PRESETS 84",
        color = Color3.fromRGB(32, 142, 247),
        color2 = Color3.fromRGB(224, 67, 149),
        rings = 5,
        beams = 3,
        spikes = 5,
        particles = 16,
        size = 0.82,
        spin = 82,
        pulse = 2.87,
        glow = 0.74,
        trail = true,
        rarity = 4,
    },
    [85] = {
        name = "AURA_PRESETS 85",
        color = Color3.fromRGB(86, 118, 80),
        color2 = Color3.fromRGB(135, 42, 104),
        rings = 1,
        beams = 4,
        spikes = 10,
        particles = 32,
        size = 2.71,
        spin = 262,
        pulse = 1.16,
        glow = 2.93,
        trail = false,
        rarity = 10,
    },
    [86] = {
        name = "AURA_PRESETS 86",
        color = Color3.fromRGB(239, 146, 129),
        color2 = Color3.fromRGB(174, 183, 169),
        rings = 0,
        beams = 0,
        spikes = 2,
        particles = 43,
        size = 1.36,
        spin = 192,
        pulse = 1.49,
        glow = 2.33,
        trail = true,
        rarity = 5,
    },
    [87] = {
        name = "AURA_PRESETS 87",
        color = Color3.fromRGB(113, 68, 128),
        color2 = Color3.fromRGB(218, 140, 136),
        rings = 7,
        beams = 7,
        spikes = 2,
        particles = 26,
        size = 1.06,
        spin = 319,
        pulse = 2.5,
        glow = 2.37,
        trail = false,
        rarity = 6,
    },
    [88] = {
        name = "AURA_PRESETS 88",
        color = Color3.fromRGB(108, 108, 126),
        color2 = Color3.fromRGB(223, 141, 112),
        rings = 5,
        beams = 1,
        spikes = 9,
        particles = 22,
        size = 3.27,
        spin = 103,
        pulse = 1.78,
        glow = 1.45,
        trail = true,
        rarity = 6,
    },
    [89] = {
        name = "AURA_PRESETS 89",
        color = Color3.fromRGB(204, 157, 223),
        color2 = Color3.fromRGB(144, 49, 220),
        rings = 8,
        beams = 3,
        spikes = 13,
        particles = 0,
        size = 3.99,
        spin = 310,
        pulse = 1.87,
        glow = 1.01,
        trail = false,
        rarity = 3,
    },
    [90] = {
        name = "AURA_PRESETS 90",
        color = Color3.fromRGB(43, 221, 83),
        color2 = Color3.fromRGB(38, 92, 98),
        rings = 0,
        beams = 1,
        spikes = 7,
        particles = 42,
        size = 3.28,
        spin = 106,
        pulse = 0.72,
        glow = 2.56,
        trail = true,
        rarity = 7,
    },
    [91] = {
        name = "AURA_PRESETS 91",
        color = Color3.fromRGB(220, 38, 162),
        color2 = Color3.fromRGB(212, 176, 105),
        rings = 8,
        beams = 3,
        spikes = 1,
        particles = 34,
        size = 2.75,
        spin = 112,
        pulse = 0.4,
        glow = 1.5,
        trail = true,
        rarity = 4,
    },
    [92] = {
        name = "AURA_PRESETS 92",
        color = Color3.fromRGB(163, 153, 129),
        color2 = Color3.fromRGB(149, 50, 165),
        rings = 7,
        beams = 2,
        spikes = 14,
        particles = 47,
        size = 0.54,
        spin = 143,
        pulse = 1.12,
        glow = 1.38,
        trail = true,
        rarity = 5,
    },
    [93] = {
        name = "AURA_PRESETS 93",
        color = Color3.fromRGB(198, 213, 199),
        color2 = Color3.fromRGB(99, 208, 198),
        rings = 4,
        beams = 2,
        spikes = 16,
        particles = 31,
        size = 2.66,
        spin = 224,
        pulse = 2.43,
        glow = 2.68,
        trail = true,
        rarity = 2,
    },
    [94] = {
        name = "AURA_PRESETS 94",
        color = Color3.fromRGB(238, 110, 154),
        color2 = Color3.fromRGB(210, 76, 194),
        rings = 4,
        beams = 10,
        spikes = 11,
        particles = 54,
        size = 1.56,
        spin = 72,
        pulse = 2.14,
        glow = 2.85,
        trail = false,
        rarity = 1,
    },
    [95] = {
        name = "AURA_PRESETS 95",
        color = Color3.fromRGB(168, 150, 194),
        color2 = Color3.fromRGB(152, 73, 118),
        rings = 4,
        beams = 0,
        spikes = 13,
        particles = 2,
        size = 1.28,
        spin = 18,
        pulse = 2.81,
        glow = 1.05,
        trail = false,
        rarity = 7,
    },
    [96] = {
        name = "AURA_PRESETS 96",
        color = Color3.fromRGB(163, 157, 238),
        color2 = Color3.fromRGB(174, 123, 233),
        rings = 6,
        beams = 6,
        spikes = 3,
        particles = 36,
        size = 0.66,
        spin = 322,
        pulse = 1.09,
        glow = 1.63,
        trail = false,
        rarity = 9,
    },
    [97] = {
        name = "AURA_PRESETS 97",
        color = Color3.fromRGB(200, 227, 66),
        color2 = Color3.fromRGB(189, 37, 53),
        rings = 5,
        beams = 2,
        spikes = 15,
        particles = 0,
        size = 1.71,
        spin = 135,
        pulse = 1.03,
        glow = 1.43,
        trail = true,
        rarity = 10,
    },
    [98] = {
        name = "AURA_PRESETS 98",
        color = Color3.fromRGB(110, 160, 235),
        color2 = Color3.fromRGB(107, 103, 209),
        rings = 7,
        beams = 6,
        spikes = 6,
        particles = 32,
        size = 3.75,
        spin = 225,
        pulse = 2.11,
        glow = 2.5,
        trail = true,
        rarity = 5,
    },
    [99] = {
        name = "AURA_PRESETS 99",
        color = Color3.fromRGB(55, 64, 130),
        color2 = Color3.fromRGB(225, 31, 224),
        rings = 5,
        beams = 7,
        spikes = 16,
        particles = 13,
        size = 3.07,
        spin = 276,
        pulse = 0.35,
        glow = 2.18,
        trail = true,
        rarity = 10,
    },
    [100] = {
        name = "AURA_PRESETS 100",
        color = Color3.fromRGB(196, 159, 191),
        color2 = Color3.fromRGB(72, 92, 147),
        rings = 1,
        beams = 2,
        spikes = 1,
        particles = 29,
        size = 0.92,
        spin = 114,
        pulse = 2.97,
        glow = 0.24,
        trail = true,
        rarity = 1,
    },
}

local function applyPresetSky()
    if not Config.presetSky.enabled then return end
    local d = SKY_PRESETS[Config.presetSky.selected or 1]
    if not d then return end
    pcall(function()
        Lighting.Ambient = d.ambient
        Lighting.FogColor = d.fog
        Lighting.ExposureCompensation = d.exposure
        Lighting.FogEnd = d.fogEnd
    end)
    local atm = Lighting:FindFirstChild("PresetAtmosphere")
    if not atm then atm = new("Atmosphere", { Name="PresetAtmosphere" }, Lighting) end
    pcall(function()
        atm.Color = d.fog
        atm.Haze = d.haze*10
        atm.Density = d.density
    end)
end

local presetWeatherPart = nil
local presetWeatherEmitter = nil
local function clearPresetWeather()
    if presetWeatherEmitter then pcall(function() presetWeatherEmitter:Destroy() end) end
    if presetWeatherPart then pcall(function() presetWeatherPart:Destroy() end) end
    presetWeatherPart = nil
    presetWeatherEmitter = nil
end
local function buildPresetWeather()
    clearPresetWeather()
    if not Config.presetWeather.enabled then return end
    local d = WEATHER_PRESETS[Config.presetWeather.selected or 1]
    if not d then return end
    local part = new("Part", { Name="PresetWeatherPart", Size=Vector3.new(80,1,80), Transparency=1, Anchored=true, CanCollide=false, CanQuery=false, CanTouch=false, CastShadow=false }, fxFolder)
    presetWeatherPart = part
    presetWeatherEmitter = new("ParticleEmitter", {
        Name="PresetWeather",
        Texture="rbxasset://textures/particles/sparkles_main.dds",
        Color=ColorSequence.new(d.color, d.color:Lerp(Color3.new(1,1,1),0.4)),
        Size=NumberSequence.new({NumberSequenceKeypoint.new(0,d.size),NumberSequenceKeypoint.new(1,0)}),
        Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1-d.opacity),NumberSequenceKeypoint.new(1,1)}),
        Lifetime=NumberRange.new(d.lifetime*0.5,d.lifetime),
        Speed=NumberRange.new(d.speed*0.5,d.speed),
        SpreadAngle=Vector2.new(d.direction%180,d.direction%180),
        Acceleration=Vector3.new(d.wind,-2,0),
        Rate=d.rate,
        LightEmission=d.glow,
    }, part)
end
local function updatePresetWeather(dt)
    if not Config.presetWeather.enabled then clearPresetWeather(); return end
    if not presetWeatherPart then buildPresetWeather() end
    if not presetWeatherPart then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    presetWeatherPart.CFrame = CFrame.new(cam.CFrame.Position.X, cam.CFrame.Position.Y+20, cam.CFrame.Position.Z)
end

local presetAuraModel = nil
local function clearPresetAura()
    if presetAuraModel then pcall(function() presetAuraModel:Destroy() end) end
    presetAuraModel = nil
end
local function buildPresetAura()
    clearPresetAura()
    if not Config.presetAura.enabled then return end
    local d = AURA_PRESETS[Config.presetAura.selected or 1]
    if not d then return end
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local model = new("Model", {Name="PresetAura"}, fxFolder)
    presetAuraModel = model
    local col = d.color
    local scale = d.size
    local core = fxPart(model, Vector3.new(0.8,0.8,0.8)*scale, CFrame.new(0,0,0), col, 0.1, Enum.Material.Neon, Enum.PartType.Ball)
    for i=1,d.rings do
        local r=(1+i*0.5)*scale
        fxPart(model, Vector3.new(0.08,r*2,r*2)*scale, CFrame.new(0,0,0)*CFrame.Angles(0,i,math.rad(90)), col, 0.3, Enum.Material.Neon, Enum.PartType.Cylinder)
    end
    for i=1,d.beams do
        local a=(i-1)*math.pi*2/math.max(d.beams,1)
        local dir=Vector3.new(math.cos(a),0.2,math.sin(a))
        local len=(1.5+(i%3)*0.5)*scale
        fxPart(model, Vector3.new(0.1,0.1,len)*scale, CFrame.lookAt(dir*len*0.5,dir*len*0.5+dir), d.color2, 0.3, Enum.Material.Neon, Enum.PartType.Block)
    end
    for i=1,d.spikes do
        local a=(i-1)*math.pi*2/math.max(d.spikes,1)
        local dir=Vector3.new(math.cos(a),(i%2==0) and 0.4 or -0.3,math.sin(a)).Unit
        local len=(0.8+(i%4)*0.2)*scale
        fxPart(model, Vector3.new(0.1,0.1,len)*scale, CFrame.lookAt(dir*len*0.5,dir*len*0.5+dir), col, 0.3, Enum.Material.Neon, Enum.PartType.Block)
    end
    new("ParticleEmitter",{Name="PresetAuraParticles",Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(col,d.color2),Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2*scale),NumberSequenceKeypoint.new(1,0)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2),NumberSequenceKeypoint.new(1,1)}),Lifetime=NumberRange.new(0.8,1.6),Speed=NumberRange.new(1,4),SpreadAngle=Vector2.new(180,180),Rate=d.particles,LightEmission=1},core)
    new("PointLight",{Brightness=d.glow*2,Range=18*scale,Color=col},core)
end
local function updatePresetAura(dt)
    if not Config.presetAura.enabled then clearPresetAura(); return end
    if not presetAuraModel then buildPresetAura() end
    if not presetAuraModel then return end
    local char=LocalPlayer.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local d=AURA_PRESETS[Config.presetAura.selected or 1]
    if not d then return end
    presetAuraModel:PivotTo(root.CFrame*CFrame.Angles(0,tick()*math.rad(d.spin),0))
end

--// UI
local presetPage2 = pages.cosmetic
section(presetPage2, "preset catalogs")
toggleRow(presetPage2,"Preset sky",Config.presetSky.enabled,function(v) Config.presetSky.enabled=v; applyPresetSky() end)
cycleRow(presetPage2,"Sky preset",(function() local t={} for _,d in ipairs(SKY_PRESETS) do t[#t+1]=d.name end return t end)(),Config.presetSky.selected,function(i) Config.presetSky.selected=i; applyPresetSky() end)
toggleRow(presetPage2,"Preset weather",Config.presetWeather.enabled,function(v) Config.presetWeather.enabled=v; if v then buildPresetWeather() else clearPresetWeather() end end)
cycleRow(presetPage2,"Weather preset",(function() local t={} for _,d in ipairs(WEATHER_PRESETS) do t[#t+1]=d.name end return t end)(),Config.presetWeather.selected,function(i) Config.presetWeather.selected=i; buildPresetWeather() end)
toggleRow(presetPage2,"Preset aura",Config.presetAura.enabled,function(v) Config.presetAura.enabled=v; if v then buildPresetAura() else clearPresetAura() end end)
cycleRow(presetPage2,"Aura preset",(function() local t={} for _,d in ipairs(AURA_PRESETS) do t[#t+1]=d.name end return t end)(),Config.presetAura.selected,function(i) Config.presetAura.selected=i; buildPresetAura() end)

local _origUpdateExpansion14=updateExpansion
updateExpansion=function(dt)
    if _origUpdateExpansion14 then pcall(_origUpdateExpansion14,dt) end
    applyPresetSky()
    updatePresetWeather(dt)
    updatePresetAura(dt)
end

    applyPresetSky()
    print("Expansion 14 loaded: sky/weather/aura preset catalogs")
end
function initExpansion15()

--// ============================================================
--// EXPANSION 15: ELITE COSMETIC PRESETS V2 (150 entries)
--// ============================================================
Config.elitePreset = Config.elitePreset or { enabled=false, selected=1, size=1, spin=60 }
local COSMETIC_PRESETS_V2 = {
    [1] = {
        name = "Elite Preset 1",
        tier = 8,
        color = Color3.fromRGB(210, 193, 39),
        color2 = Color3.fromRGB(155, 64, 130),
        accent = Color3.fromRGB(166, 109, 164),
        rings = 5,
        beams = 10,
        spikes = 7,
        particles = 43,
        size = 1.67,
        spin = 155,
        glow = 1.27,
        trans = 0.28,
        pulse = 1.41,
        flutter = false,
        trail = true,
        aura = false,
        wings = false,
        halo = false,
    },
    [2] = {
        name = "Elite Preset 2",
        tier = 9,
        color = Color3.fromRGB(219, 74, 240),
        color2 = Color3.fromRGB(200, 243, 214),
        accent = Color3.fromRGB(137, 51, 245),
        rings = 8,
        beams = 2,
        spikes = 7,
        particles = 33,
        size = 2.02,
        spin = 121,
        glow = 0.82,
        trans = 0.31,
        pulse = 2.02,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = true,
    },
    [3] = {
        name = "Elite Preset 3",
        tier = 8,
        color = Color3.fromRGB(254, 254, 115),
        color2 = Color3.fromRGB(49, 163, 40),
        accent = Color3.fromRGB(103, 228, 109),
        rings = 2,
        beams = 6,
        spikes = 5,
        particles = 17,
        size = 2.21,
        spin = 63,
        glow = 2.97,
        trans = 0.29,
        pulse = 2.96,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [4] = {
        name = "Elite Preset 4",
        tier = 8,
        color = Color3.fromRGB(165, 81, 211),
        color2 = Color3.fromRGB(237, 71, 157),
        accent = Color3.fromRGB(41, 207, 164),
        rings = 7,
        beams = 7,
        spikes = 1,
        particles = 47,
        size = 2.31,
        spin = 220,
        glow = 2.64,
        trans = 0.42,
        pulse = 2.57,
        flutter = false,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [5] = {
        name = "Elite Preset 5",
        tier = 5,
        color = Color3.fromRGB(52, 102, 170),
        color2 = Color3.fromRGB(78, 85, 40),
        accent = Color3.fromRGB(238, 183, 228),
        rings = 3,
        beams = 2,
        spikes = 15,
        particles = 45,
        size = 1.01,
        spin = 339,
        glow = 3.0,
        trans = 0.07,
        pulse = 2.3,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [6] = {
        name = "Elite Preset 6",
        tier = 10,
        color = Color3.fromRGB(95, 43, 221),
        color2 = Color3.fromRGB(95, 252, 156),
        accent = Color3.fromRGB(143, 178, 70),
        rings = 6,
        beams = 5,
        spikes = 13,
        particles = 16,
        size = 1.16,
        spin = 62,
        glow = 1.1,
        trans = 0.42,
        pulse = 1.32,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [7] = {
        name = "Elite Preset 7",
        tier = 5,
        color = Color3.fromRGB(65, 141, 54),
        color2 = Color3.fromRGB(127, 58, 57),
        accent = Color3.fromRGB(253, 93, 74),
        rings = 2,
        beams = 6,
        spikes = 8,
        particles = 25,
        size = 0.99,
        spin = 341,
        glow = 2.02,
        trans = 0.76,
        pulse = 1.34,
        flutter = true,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [8] = {
        name = "Elite Preset 8",
        tier = 8,
        color = Color3.fromRGB(181, 232, 224),
        color2 = Color3.fromRGB(213, 82, 205),
        accent = Color3.fromRGB(129, 61, 151),
        rings = 5,
        beams = 8,
        spikes = 15,
        particles = 34,
        size = 2.08,
        spin = 151,
        glow = 1.37,
        trans = 0.56,
        pulse = 2.74,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = true,
    },
    [9] = {
        name = "Elite Preset 9",
        tier = 10,
        color = Color3.fromRGB(156, 33, 62),
        color2 = Color3.fromRGB(70, 216, 116),
        accent = Color3.fromRGB(242, 158, 212),
        rings = 6,
        beams = 8,
        spikes = 4,
        particles = 40,
        size = 2.02,
        spin = 103,
        glow = 1.52,
        trans = 0.46,
        pulse = 1.72,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [10] = {
        name = "Elite Preset 10",
        tier = 2,
        color = Color3.fromRGB(44, 184, 90),
        color2 = Color3.fromRGB(72, 128, 216),
        accent = Color3.fromRGB(145, 103, 189),
        rings = 2,
        beams = 9,
        spikes = 3,
        particles = 5,
        size = 3.64,
        spin = 199,
        glow = 2.1,
        trans = 0.58,
        pulse = 1.14,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [11] = {
        name = "Elite Preset 11",
        tier = 8,
        color = Color3.fromRGB(179, 97, 130),
        color2 = Color3.fromRGB(239, 113, 87),
        accent = Color3.fromRGB(41, 83, 39),
        rings = 6,
        beams = 8,
        spikes = 11,
        particles = 39,
        size = 1.8,
        spin = 36,
        glow = 1.82,
        trans = 0.26,
        pulse = 2.43,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [12] = {
        name = "Elite Preset 12",
        tier = 4,
        color = Color3.fromRGB(140, 239, 73),
        color2 = Color3.fromRGB(96, 190, 163),
        accent = Color3.fromRGB(238, 158, 63),
        rings = 1,
        beams = 1,
        spikes = 16,
        particles = 18,
        size = 2.26,
        spin = 200,
        glow = 0.71,
        trans = 0.37,
        pulse = 2.17,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [13] = {
        name = "Elite Preset 13",
        tier = 1,
        color = Color3.fromRGB(245, 174, 208),
        color2 = Color3.fromRGB(149, 105, 145),
        accent = Color3.fromRGB(127, 48, 215),
        rings = 4,
        beams = 7,
        spikes = 2,
        particles = 16,
        size = 3.76,
        spin = 130,
        glow = 2.23,
        trans = 0.43,
        pulse = 1.48,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [14] = {
        name = "Elite Preset 14",
        tier = 8,
        color = Color3.fromRGB(142, 110, 243),
        color2 = Color3.fromRGB(95, 79, 30),
        accent = Color3.fromRGB(252, 166, 209),
        rings = 8,
        beams = 10,
        spikes = 11,
        particles = 5,
        size = 2.53,
        spin = 335,
        glow = 0.5,
        trans = 0.68,
        pulse = 0.55,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [15] = {
        name = "Elite Preset 15",
        tier = 6,
        color = Color3.fromRGB(152, 60, 186),
        color2 = Color3.fromRGB(173, 157, 42),
        accent = Color3.fromRGB(184, 91, 118),
        rings = 1,
        beams = 10,
        spikes = 13,
        particles = 29,
        size = 3.47,
        spin = 160,
        glow = 0.83,
        trans = 0.36,
        pulse = 1.68,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [16] = {
        name = "Elite Preset 16",
        tier = 9,
        color = Color3.fromRGB(105, 185, 94),
        color2 = Color3.fromRGB(226, 140, 42),
        accent = Color3.fromRGB(253, 248, 123),
        rings = 5,
        beams = 4,
        spikes = 8,
        particles = 41,
        size = 2.79,
        spin = 155,
        glow = 0.81,
        trans = 0.39,
        pulse = 2.1,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [17] = {
        name = "Elite Preset 17",
        tier = 5,
        color = Color3.fromRGB(53, 101, 203),
        color2 = Color3.fromRGB(130, 182, 182),
        accent = Color3.fromRGB(203, 173, 65),
        rings = 2,
        beams = 4,
        spikes = 10,
        particles = 55,
        size = 1.54,
        spin = 229,
        glow = 2.63,
        trans = 0.69,
        pulse = 2.89,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [18] = {
        name = "Elite Preset 18",
        tier = 10,
        color = Color3.fromRGB(155, 171, 96),
        color2 = Color3.fromRGB(99, 106, 31),
        accent = Color3.fromRGB(243, 252, 30),
        rings = 8,
        beams = 6,
        spikes = 4,
        particles = 27,
        size = 2.07,
        spin = 182,
        glow = 0.45,
        trans = 0.05,
        pulse = 0.58,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [19] = {
        name = "Elite Preset 19",
        tier = 7,
        color = Color3.fromRGB(232, 226, 52),
        color2 = Color3.fromRGB(174, 236, 133),
        accent = Color3.fromRGB(203, 101, 34),
        rings = 5,
        beams = 8,
        spikes = 2,
        particles = 37,
        size = 2.6,
        spin = 243,
        glow = 1.03,
        trans = 0.55,
        pulse = 2.31,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [20] = {
        name = "Elite Preset 20",
        tier = 7,
        color = Color3.fromRGB(40, 118, 111),
        color2 = Color3.fromRGB(48, 169, 88),
        accent = Color3.fromRGB(35, 204, 109),
        rings = 8,
        beams = 10,
        spikes = 14,
        particles = 20,
        size = 3.32,
        spin = 56,
        glow = 0.95,
        trans = 0.76,
        pulse = 2.85,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [21] = {
        name = "Elite Preset 21",
        tier = 5,
        color = Color3.fromRGB(74, 202, 226),
        color2 = Color3.fromRGB(116, 78, 182),
        accent = Color3.fromRGB(121, 252, 241),
        rings = 8,
        beams = 10,
        spikes = 14,
        particles = 10,
        size = 1.54,
        spin = 30,
        glow = 2.19,
        trans = 0.69,
        pulse = 1.15,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [22] = {
        name = "Elite Preset 22",
        tier = 5,
        color = Color3.fromRGB(212, 75, 50),
        color2 = Color3.fromRGB(44, 214, 154),
        accent = Color3.fromRGB(117, 255, 69),
        rings = 5,
        beams = 8,
        spikes = 4,
        particles = 18,
        size = 2.41,
        spin = 268,
        glow = 2.84,
        trans = 0.37,
        pulse = 1.3,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [23] = {
        name = "Elite Preset 23",
        tier = 1,
        color = Color3.fromRGB(80, 83, 212),
        color2 = Color3.fromRGB(231, 157, 251),
        accent = Color3.fromRGB(54, 225, 116),
        rings = 1,
        beams = 6,
        spikes = 10,
        particles = 36,
        size = 2.42,
        spin = 205,
        glow = 1.65,
        trans = 0.64,
        pulse = 1.2,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [24] = {
        name = "Elite Preset 24",
        tier = 4,
        color = Color3.fromRGB(112, 223, 201),
        color2 = Color3.fromRGB(116, 230, 228),
        accent = Color3.fromRGB(178, 101, 236),
        rings = 8,
        beams = 10,
        spikes = 10,
        particles = 58,
        size = 2.01,
        spin = 197,
        glow = 0.65,
        trans = 0.22,
        pulse = 0.61,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [25] = {
        name = "Elite Preset 25",
        tier = 2,
        color = Color3.fromRGB(131, 194, 146),
        color2 = Color3.fromRGB(215, 80, 95),
        accent = Color3.fromRGB(233, 76, 96),
        rings = 2,
        beams = 9,
        spikes = 8,
        particles = 16,
        size = 3.55,
        spin = 182,
        glow = 1.52,
        trans = 0.33,
        pulse = 1.2,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [26] = {
        name = "Elite Preset 26",
        tier = 9,
        color = Color3.fromRGB(111, 186, 101),
        color2 = Color3.fromRGB(90, 166, 123),
        accent = Color3.fromRGB(201, 47, 72),
        rings = 2,
        beams = 4,
        spikes = 3,
        particles = 13,
        size = 3.8,
        spin = 324,
        glow = 2.77,
        trans = 0.54,
        pulse = 0.94,
        flutter = false,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [27] = {
        name = "Elite Preset 27",
        tier = 5,
        color = Color3.fromRGB(45, 128, 107),
        color2 = Color3.fromRGB(128, 165, 207),
        accent = Color3.fromRGB(204, 92, 145),
        rings = 6,
        beams = 7,
        spikes = 14,
        particles = 54,
        size = 0.51,
        spin = 51,
        glow = 2.27,
        trans = 0.62,
        pulse = 1.93,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [28] = {
        name = "Elite Preset 28",
        tier = 5,
        color = Color3.fromRGB(148, 143, 54),
        color2 = Color3.fromRGB(84, 136, 62),
        accent = Color3.fromRGB(54, 233, 150),
        rings = 1,
        beams = 6,
        spikes = 3,
        particles = 9,
        size = 2.71,
        spin = 72,
        glow = 2.46,
        trans = 0.27,
        pulse = 1.03,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [29] = {
        name = "Elite Preset 29",
        tier = 2,
        color = Color3.fromRGB(55, 54, 216),
        color2 = Color3.fromRGB(171, 79, 41),
        accent = Color3.fromRGB(145, 90, 93),
        rings = 1,
        beams = 6,
        spikes = 9,
        particles = 51,
        size = 2.29,
        spin = 270,
        glow = 2.51,
        trans = 0.43,
        pulse = 2.21,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [30] = {
        name = "Elite Preset 30",
        tier = 5,
        color = Color3.fromRGB(127, 249, 110),
        color2 = Color3.fromRGB(171, 228, 208),
        accent = Color3.fromRGB(160, 218, 79),
        rings = 7,
        beams = 8,
        spikes = 16,
        particles = 17,
        size = 2.64,
        spin = 278,
        glow = 2.24,
        trans = 0.26,
        pulse = 2.34,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [31] = {
        name = "Elite Preset 31",
        tier = 4,
        color = Color3.fromRGB(71, 131, 107),
        color2 = Color3.fromRGB(111, 215, 130),
        accent = Color3.fromRGB(113, 40, 33),
        rings = 1,
        beams = 1,
        spikes = 14,
        particles = 26,
        size = 2.18,
        spin = 129,
        glow = 1.93,
        trans = 0.08,
        pulse = 0.78,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [32] = {
        name = "Elite Preset 32",
        tier = 7,
        color = Color3.fromRGB(214, 196, 220),
        color2 = Color3.fromRGB(229, 159, 93),
        accent = Color3.fromRGB(216, 114, 246),
        rings = 5,
        beams = 10,
        spikes = 7,
        particles = 20,
        size = 3.92,
        spin = 67,
        glow = 2.05,
        trans = 0.51,
        pulse = 1.66,
        flutter = false,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [33] = {
        name = "Elite Preset 33",
        tier = 5,
        color = Color3.fromRGB(124, 244, 201),
        color2 = Color3.fromRGB(39, 163, 225),
        accent = Color3.fromRGB(33, 61, 195),
        rings = 2,
        beams = 6,
        spikes = 14,
        particles = 15,
        size = 1.36,
        spin = 207,
        glow = 0.65,
        trans = 0.25,
        pulse = 2.06,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = true,
    },
    [34] = {
        name = "Elite Preset 34",
        tier = 3,
        color = Color3.fromRGB(166, 64, 175),
        color2 = Color3.fromRGB(116, 42, 213),
        accent = Color3.fromRGB(139, 246, 70),
        rings = 4,
        beams = 2,
        spikes = 7,
        particles = 44,
        size = 2.26,
        spin = 158,
        glow = 2.76,
        trans = 0.1,
        pulse = 2.71,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [35] = {
        name = "Elite Preset 35",
        tier = 9,
        color = Color3.fromRGB(59, 152, 85),
        color2 = Color3.fromRGB(245, 76, 82),
        accent = Color3.fromRGB(102, 59, 76),
        rings = 7,
        beams = 9,
        spikes = 2,
        particles = 52,
        size = 3.43,
        spin = 244,
        glow = 1.58,
        trans = 0.34,
        pulse = 1.19,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [36] = {
        name = "Elite Preset 36",
        tier = 1,
        color = Color3.fromRGB(65, 119, 166),
        color2 = Color3.fromRGB(218, 113, 212),
        accent = Color3.fromRGB(80, 198, 130),
        rings = 1,
        beams = 4,
        spikes = 12,
        particles = 58,
        size = 2.71,
        spin = 110,
        glow = 2.23,
        trans = 0.76,
        pulse = 1.54,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [37] = {
        name = "Elite Preset 37",
        tier = 8,
        color = Color3.fromRGB(30, 224, 115),
        color2 = Color3.fromRGB(204, 89, 76),
        accent = Color3.fromRGB(138, 235, 33),
        rings = 7,
        beams = 3,
        spikes = 6,
        particles = 58,
        size = 2.64,
        spin = 164,
        glow = 1.84,
        trans = 0.51,
        pulse = 0.94,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [38] = {
        name = "Elite Preset 38",
        tier = 8,
        color = Color3.fromRGB(255, 41, 253),
        color2 = Color3.fromRGB(230, 34, 115),
        accent = Color3.fromRGB(148, 201, 154),
        rings = 6,
        beams = 3,
        spikes = 7,
        particles = 9,
        size = 2.03,
        spin = 54,
        glow = 2.65,
        trans = 0.23,
        pulse = 1.87,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [39] = {
        name = "Elite Preset 39",
        tier = 9,
        color = Color3.fromRGB(37, 251, 115),
        color2 = Color3.fromRGB(218, 125, 103),
        accent = Color3.fromRGB(78, 247, 182),
        rings = 8,
        beams = 5,
        spikes = 7,
        particles = 10,
        size = 1.75,
        spin = 171,
        glow = 1.97,
        trans = 0.37,
        pulse = 2.82,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [40] = {
        name = "Elite Preset 40",
        tier = 1,
        color = Color3.fromRGB(232, 238, 168),
        color2 = Color3.fromRGB(210, 53, 228),
        accent = Color3.fromRGB(194, 48, 238),
        rings = 4,
        beams = 4,
        spikes = 12,
        particles = 44,
        size = 0.98,
        spin = 91,
        glow = 1.53,
        trans = 0.46,
        pulse = 1.38,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = true,
    },
    [41] = {
        name = "Elite Preset 41",
        tier = 4,
        color = Color3.fromRGB(97, 58, 246),
        color2 = Color3.fromRGB(227, 105, 253),
        accent = Color3.fromRGB(68, 111, 246),
        rings = 8,
        beams = 2,
        spikes = 5,
        particles = 35,
        size = 3.59,
        spin = 66,
        glow = 0.72,
        trans = 0.35,
        pulse = 2.31,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [42] = {
        name = "Elite Preset 42",
        tier = 10,
        color = Color3.fromRGB(130, 127, 160),
        color2 = Color3.fromRGB(159, 189, 147),
        accent = Color3.fromRGB(102, 144, 170),
        rings = 3,
        beams = 3,
        spikes = 15,
        particles = 21,
        size = 0.52,
        spin = 15,
        glow = 1.59,
        trans = 0.74,
        pulse = 2.77,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [43] = {
        name = "Elite Preset 43",
        tier = 1,
        color = Color3.fromRGB(35, 191, 78),
        color2 = Color3.fromRGB(179, 121, 136),
        accent = Color3.fromRGB(133, 222, 181),
        rings = 8,
        beams = 3,
        spikes = 13,
        particles = 35,
        size = 2.8,
        spin = 215,
        glow = 1.13,
        trans = 0.48,
        pulse = 2.17,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [44] = {
        name = "Elite Preset 44",
        tier = 1,
        color = Color3.fromRGB(42, 104, 168),
        color2 = Color3.fromRGB(118, 252, 208),
        accent = Color3.fromRGB(189, 191, 100),
        rings = 3,
        beams = 2,
        spikes = 4,
        particles = 32,
        size = 0.91,
        spin = 204,
        glow = 2.37,
        trans = 0.38,
        pulse = 0.87,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [45] = {
        name = "Elite Preset 45",
        tier = 8,
        color = Color3.fromRGB(126, 100, 248),
        color2 = Color3.fromRGB(189, 237, 58),
        accent = Color3.fromRGB(45, 184, 110),
        rings = 2,
        beams = 10,
        spikes = 6,
        particles = 52,
        size = 3.87,
        spin = 177,
        glow = 1.42,
        trans = 0.28,
        pulse = 1.28,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [46] = {
        name = "Elite Preset 46",
        tier = 1,
        color = Color3.fromRGB(176, 65, 237),
        color2 = Color3.fromRGB(221, 197, 110),
        accent = Color3.fromRGB(236, 133, 185),
        rings = 5,
        beams = 5,
        spikes = 11,
        particles = 22,
        size = 2.08,
        spin = 1,
        glow = 1.37,
        trans = 0.69,
        pulse = 0.69,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [47] = {
        name = "Elite Preset 47",
        tier = 1,
        color = Color3.fromRGB(79, 252, 186),
        color2 = Color3.fromRGB(249, 184, 242),
        accent = Color3.fromRGB(235, 206, 231),
        rings = 1,
        beams = 4,
        spikes = 8,
        particles = 32,
        size = 3.86,
        spin = 140,
        glow = 1.93,
        trans = 0.46,
        pulse = 2.48,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [48] = {
        name = "Elite Preset 48",
        tier = 6,
        color = Color3.fromRGB(254, 47, 101),
        color2 = Color3.fromRGB(142, 95, 216),
        accent = Color3.fromRGB(204, 107, 199),
        rings = 5,
        beams = 10,
        spikes = 5,
        particles = 50,
        size = 1.07,
        spin = 28,
        glow = 0.65,
        trans = 0.1,
        pulse = 0.92,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [49] = {
        name = "Elite Preset 49",
        tier = 3,
        color = Color3.fromRGB(145, 180, 124),
        color2 = Color3.fromRGB(101, 104, 158),
        accent = Color3.fromRGB(88, 238, 139),
        rings = 1,
        beams = 5,
        spikes = 3,
        particles = 44,
        size = 2.85,
        spin = 301,
        glow = 2.63,
        trans = 0.28,
        pulse = 0.88,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [50] = {
        name = "Elite Preset 50",
        tier = 3,
        color = Color3.fromRGB(120, 218, 46),
        color2 = Color3.fromRGB(182, 135, 167),
        accent = Color3.fromRGB(123, 68, 62),
        rings = 2,
        beams = 6,
        spikes = 1,
        particles = 16,
        size = 2.21,
        spin = 174,
        glow = 1.54,
        trans = 0.14,
        pulse = 0.77,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [51] = {
        name = "Elite Preset 51",
        tier = 10,
        color = Color3.fromRGB(88, 69, 153),
        color2 = Color3.fromRGB(139, 43, 87),
        accent = Color3.fromRGB(34, 235, 204),
        rings = 6,
        beams = 10,
        spikes = 5,
        particles = 43,
        size = 1.23,
        spin = 123,
        glow = 1.15,
        trans = 0.27,
        pulse = 2.48,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [52] = {
        name = "Elite Preset 52",
        tier = 1,
        color = Color3.fromRGB(129, 62, 237),
        color2 = Color3.fromRGB(79, 174, 233),
        accent = Color3.fromRGB(236, 169, 45),
        rings = 8,
        beams = 4,
        spikes = 12,
        particles = 40,
        size = 1.04,
        spin = 83,
        glow = 0.35,
        trans = 0.74,
        pulse = 1.07,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [53] = {
        name = "Elite Preset 53",
        tier = 8,
        color = Color3.fromRGB(236, 215, 149),
        color2 = Color3.fromRGB(156, 35, 200),
        accent = Color3.fromRGB(83, 59, 223),
        rings = 8,
        beams = 7,
        spikes = 16,
        particles = 53,
        size = 1.64,
        spin = 278,
        glow = 0.51,
        trans = 0.22,
        pulse = 1.44,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [54] = {
        name = "Elite Preset 54",
        tier = 2,
        color = Color3.fromRGB(36, 183, 152),
        color2 = Color3.fromRGB(146, 235, 153),
        accent = Color3.fromRGB(126, 158, 209),
        rings = 5,
        beams = 5,
        spikes = 10,
        particles = 5,
        size = 3.77,
        spin = 203,
        glow = 1.64,
        trans = 0.2,
        pulse = 2.13,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = false,
    },
    [55] = {
        name = "Elite Preset 55",
        tier = 2,
        color = Color3.fromRGB(42, 176, 134),
        color2 = Color3.fromRGB(68, 178, 155),
        accent = Color3.fromRGB(75, 100, 84),
        rings = 7,
        beams = 3,
        spikes = 5,
        particles = 25,
        size = 3.13,
        spin = 116,
        glow = 2.67,
        trans = 0.49,
        pulse = 1.57,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [56] = {
        name = "Elite Preset 56",
        tier = 8,
        color = Color3.fromRGB(107, 123, 118),
        color2 = Color3.fromRGB(85, 40, 200),
        accent = Color3.fromRGB(118, 215, 109),
        rings = 1,
        beams = 10,
        spikes = 12,
        particles = 32,
        size = 2.22,
        spin = 78,
        glow = 2.48,
        trans = 0.14,
        pulse = 1.32,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [57] = {
        name = "Elite Preset 57",
        tier = 9,
        color = Color3.fromRGB(94, 124, 183),
        color2 = Color3.fromRGB(217, 229, 61),
        accent = Color3.fromRGB(224, 57, 174),
        rings = 4,
        beams = 10,
        spikes = 6,
        particles = 27,
        size = 2.87,
        spin = 90,
        glow = 2.42,
        trans = 0.5,
        pulse = 2.41,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [58] = {
        name = "Elite Preset 58",
        tier = 5,
        color = Color3.fromRGB(224, 95, 210),
        color2 = Color3.fromRGB(171, 116, 117),
        accent = Color3.fromRGB(200, 60, 80),
        rings = 5,
        beams = 2,
        spikes = 2,
        particles = 34,
        size = 0.51,
        spin = 142,
        glow = 0.31,
        trans = 0.53,
        pulse = 0.63,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [59] = {
        name = "Elite Preset 59",
        tier = 10,
        color = Color3.fromRGB(94, 50, 181),
        color2 = Color3.fromRGB(106, 38, 127),
        accent = Color3.fromRGB(103, 98, 190),
        rings = 3,
        beams = 3,
        spikes = 1,
        particles = 11,
        size = 1.16,
        spin = 328,
        glow = 1.23,
        trans = 0.09,
        pulse = 1.25,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [60] = {
        name = "Elite Preset 60",
        tier = 2,
        color = Color3.fromRGB(85, 33, 180),
        color2 = Color3.fromRGB(142, 86, 73),
        accent = Color3.fromRGB(243, 48, 85),
        rings = 3,
        beams = 4,
        spikes = 11,
        particles = 57,
        size = 3.63,
        spin = 316,
        glow = 2.4,
        trans = 0.06,
        pulse = 1.7,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = true,
    },
    [61] = {
        name = "Elite Preset 61",
        tier = 5,
        color = Color3.fromRGB(106, 71, 234),
        color2 = Color3.fromRGB(184, 133, 63),
        accent = Color3.fromRGB(52, 254, 108),
        rings = 6,
        beams = 10,
        spikes = 7,
        particles = 53,
        size = 1.18,
        spin = 116,
        glow = 2.82,
        trans = 0.62,
        pulse = 1.92,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [62] = {
        name = "Elite Preset 62",
        tier = 1,
        color = Color3.fromRGB(163, 89, 90),
        color2 = Color3.fromRGB(197, 188, 47),
        accent = Color3.fromRGB(77, 46, 71),
        rings = 5,
        beams = 8,
        spikes = 13,
        particles = 37,
        size = 3.78,
        spin = 269,
        glow = 1.25,
        trans = 0.51,
        pulse = 1.28,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = false,
    },
    [63] = {
        name = "Elite Preset 63",
        tier = 10,
        color = Color3.fromRGB(79, 68, 203),
        color2 = Color3.fromRGB(50, 104, 116),
        accent = Color3.fromRGB(241, 59, 169),
        rings = 5,
        beams = 2,
        spikes = 15,
        particles = 7,
        size = 2.35,
        spin = 158,
        glow = 1.59,
        trans = 0.65,
        pulse = 2.82,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [64] = {
        name = "Elite Preset 64",
        tier = 4,
        color = Color3.fromRGB(202, 241, 145),
        color2 = Color3.fromRGB(177, 190, 185),
        accent = Color3.fromRGB(68, 128, 80),
        rings = 3,
        beams = 4,
        spikes = 7,
        particles = 23,
        size = 2.38,
        spin = 123,
        glow = 0.37,
        trans = 0.36,
        pulse = 1.46,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [65] = {
        name = "Elite Preset 65",
        tier = 5,
        color = Color3.fromRGB(248, 222, 115),
        color2 = Color3.fromRGB(123, 33, 252),
        accent = Color3.fromRGB(175, 133, 229),
        rings = 4,
        beams = 5,
        spikes = 11,
        particles = 35,
        size = 3.24,
        spin = 291,
        glow = 1.63,
        trans = 0.08,
        pulse = 1.57,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [66] = {
        name = "Elite Preset 66",
        tier = 7,
        color = Color3.fromRGB(220, 153, 89),
        color2 = Color3.fromRGB(40, 244, 78),
        accent = Color3.fromRGB(132, 45, 129),
        rings = 8,
        beams = 10,
        spikes = 13,
        particles = 19,
        size = 3.01,
        spin = 341,
        glow = 2.42,
        trans = 0.14,
        pulse = 2.96,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [67] = {
        name = "Elite Preset 67",
        tier = 8,
        color = Color3.fromRGB(154, 75, 215),
        color2 = Color3.fromRGB(60, 144, 84),
        accent = Color3.fromRGB(105, 153, 245),
        rings = 1,
        beams = 6,
        spikes = 15,
        particles = 33,
        size = 3.35,
        spin = 20,
        glow = 1.66,
        trans = 0.14,
        pulse = 1.06,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [68] = {
        name = "Elite Preset 68",
        tier = 6,
        color = Color3.fromRGB(104, 75, 69),
        color2 = Color3.fromRGB(50, 129, 242),
        accent = Color3.fromRGB(199, 161, 34),
        rings = 7,
        beams = 1,
        spikes = 6,
        particles = 34,
        size = 1.34,
        spin = 151,
        glow = 1.78,
        trans = 0.17,
        pulse = 1.89,
        flutter = true,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [69] = {
        name = "Elite Preset 69",
        tier = 8,
        color = Color3.fromRGB(87, 51, 147),
        color2 = Color3.fromRGB(36, 213, 177),
        accent = Color3.fromRGB(159, 120, 141),
        rings = 3,
        beams = 7,
        spikes = 3,
        particles = 29,
        size = 3.0,
        spin = 110,
        glow = 1.35,
        trans = 0.41,
        pulse = 2.53,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = true,
    },
    [70] = {
        name = "Elite Preset 70",
        tier = 8,
        color = Color3.fromRGB(160, 233, 243),
        color2 = Color3.fromRGB(102, 250, 95),
        accent = Color3.fromRGB(138, 175, 150),
        rings = 1,
        beams = 10,
        spikes = 15,
        particles = 48,
        size = 0.94,
        spin = 228,
        glow = 2.21,
        trans = 0.62,
        pulse = 1.16,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [71] = {
        name = "Elite Preset 71",
        tier = 1,
        color = Color3.fromRGB(188, 161, 218),
        color2 = Color3.fromRGB(222, 222, 184),
        accent = Color3.fromRGB(242, 115, 195),
        rings = 4,
        beams = 8,
        spikes = 13,
        particles = 6,
        size = 3.11,
        spin = 185,
        glow = 2.67,
        trans = 0.69,
        pulse = 2.76,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [72] = {
        name = "Elite Preset 72",
        tier = 7,
        color = Color3.fromRGB(126, 130, 83),
        color2 = Color3.fromRGB(158, 72, 182),
        accent = Color3.fromRGB(60, 37, 221),
        rings = 2,
        beams = 3,
        spikes = 5,
        particles = 52,
        size = 0.82,
        spin = 106,
        glow = 1.66,
        trans = 0.58,
        pulse = 2.65,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [73] = {
        name = "Elite Preset 73",
        tier = 6,
        color = Color3.fromRGB(136, 100, 253),
        color2 = Color3.fromRGB(240, 38, 149),
        accent = Color3.fromRGB(120, 204, 221),
        rings = 8,
        beams = 2,
        spikes = 9,
        particles = 17,
        size = 2.95,
        spin = 27,
        glow = 1.96,
        trans = 0.52,
        pulse = 2.69,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [74] = {
        name = "Elite Preset 74",
        tier = 2,
        color = Color3.fromRGB(100, 32, 89),
        color2 = Color3.fromRGB(89, 158, 214),
        accent = Color3.fromRGB(189, 207, 140),
        rings = 5,
        beams = 3,
        spikes = 7,
        particles = 27,
        size = 2.69,
        spin = 160,
        glow = 2.5,
        trans = 0.17,
        pulse = 2.9,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [75] = {
        name = "Elite Preset 75",
        tier = 8,
        color = Color3.fromRGB(156, 131, 152),
        color2 = Color3.fromRGB(162, 144, 32),
        accent = Color3.fromRGB(80, 86, 104),
        rings = 7,
        beams = 2,
        spikes = 8,
        particles = 13,
        size = 1.11,
        spin = 233,
        glow = 2.48,
        trans = 0.44,
        pulse = 0.56,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [76] = {
        name = "Elite Preset 76",
        tier = 2,
        color = Color3.fromRGB(200, 137, 36),
        color2 = Color3.fromRGB(158, 159, 234),
        accent = Color3.fromRGB(154, 104, 188),
        rings = 8,
        beams = 10,
        spikes = 14,
        particles = 14,
        size = 0.92,
        spin = 287,
        glow = 2.21,
        trans = 0.34,
        pulse = 1.29,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [77] = {
        name = "Elite Preset 77",
        tier = 1,
        color = Color3.fromRGB(224, 56, 223),
        color2 = Color3.fromRGB(103, 85, 176),
        accent = Color3.fromRGB(120, 141, 225),
        rings = 7,
        beams = 1,
        spikes = 6,
        particles = 16,
        size = 2.64,
        spin = 223,
        glow = 2.11,
        trans = 0.19,
        pulse = 2.02,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [78] = {
        name = "Elite Preset 78",
        tier = 1,
        color = Color3.fromRGB(34, 45, 80),
        color2 = Color3.fromRGB(181, 126, 241),
        accent = Color3.fromRGB(203, 152, 152),
        rings = 6,
        beams = 4,
        spikes = 7,
        particles = 33,
        size = 0.97,
        spin = 287,
        glow = 1.39,
        trans = 0.73,
        pulse = 2.85,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [79] = {
        name = "Elite Preset 79",
        tier = 2,
        color = Color3.fromRGB(80, 143, 206),
        color2 = Color3.fromRGB(32, 184, 115),
        accent = Color3.fromRGB(127, 225, 175),
        rings = 7,
        beams = 2,
        spikes = 8,
        particles = 30,
        size = 2.52,
        spin = 29,
        glow = 1.04,
        trans = 0.57,
        pulse = 1.37,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [80] = {
        name = "Elite Preset 80",
        tier = 1,
        color = Color3.fromRGB(241, 234, 53),
        color2 = Color3.fromRGB(127, 105, 109),
        accent = Color3.fromRGB(185, 137, 162),
        rings = 8,
        beams = 8,
        spikes = 13,
        particles = 5,
        size = 0.57,
        spin = 359,
        glow = 2.37,
        trans = 0.5,
        pulse = 2.11,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [81] = {
        name = "Elite Preset 81",
        tier = 6,
        color = Color3.fromRGB(55, 196, 173),
        color2 = Color3.fromRGB(247, 88, 107),
        accent = Color3.fromRGB(37, 159, 236),
        rings = 8,
        beams = 5,
        spikes = 5,
        particles = 45,
        size = 1.75,
        spin = 14,
        glow = 2.14,
        trans = 0.76,
        pulse = 2.06,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [82] = {
        name = "Elite Preset 82",
        tier = 7,
        color = Color3.fromRGB(129, 37, 106),
        color2 = Color3.fromRGB(86, 235, 85),
        accent = Color3.fromRGB(88, 193, 97),
        rings = 5,
        beams = 7,
        spikes = 11,
        particles = 30,
        size = 0.63,
        spin = 229,
        glow = 0.34,
        trans = 0.15,
        pulse = 2.03,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [83] = {
        name = "Elite Preset 83",
        tier = 7,
        color = Color3.fromRGB(232, 191, 194),
        color2 = Color3.fromRGB(190, 203, 219),
        accent = Color3.fromRGB(92, 198, 175),
        rings = 5,
        beams = 6,
        spikes = 1,
        particles = 15,
        size = 1.43,
        spin = 106,
        glow = 2.17,
        trans = 0.1,
        pulse = 1.28,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [84] = {
        name = "Elite Preset 84",
        tier = 2,
        color = Color3.fromRGB(220, 117, 175),
        color2 = Color3.fromRGB(59, 67, 46),
        accent = Color3.fromRGB(201, 207, 106),
        rings = 8,
        beams = 3,
        spikes = 9,
        particles = 25,
        size = 1.16,
        spin = 64,
        glow = 0.54,
        trans = 0.76,
        pulse = 2.99,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [85] = {
        name = "Elite Preset 85",
        tier = 10,
        color = Color3.fromRGB(61, 96, 91),
        color2 = Color3.fromRGB(210, 142, 146),
        accent = Color3.fromRGB(214, 249, 69),
        rings = 1,
        beams = 5,
        spikes = 13,
        particles = 7,
        size = 3.03,
        spin = 121,
        glow = 0.78,
        trans = 0.12,
        pulse = 2.26,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [86] = {
        name = "Elite Preset 86",
        tier = 10,
        color = Color3.fromRGB(87, 178, 107),
        color2 = Color3.fromRGB(115, 250, 100),
        accent = Color3.fromRGB(70, 248, 231),
        rings = 7,
        beams = 7,
        spikes = 5,
        particles = 59,
        size = 0.63,
        spin = 268,
        glow = 1.31,
        trans = 0.25,
        pulse = 1.22,
        flutter = true,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [87] = {
        name = "Elite Preset 87",
        tier = 5,
        color = Color3.fromRGB(130, 140, 188),
        color2 = Color3.fromRGB(114, 231, 172),
        accent = Color3.fromRGB(50, 248, 230),
        rings = 4,
        beams = 7,
        spikes = 7,
        particles = 10,
        size = 3.83,
        spin = 313,
        glow = 0.37,
        trans = 0.65,
        pulse = 2.09,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [88] = {
        name = "Elite Preset 88",
        tier = 8,
        color = Color3.fromRGB(179, 171, 128),
        color2 = Color3.fromRGB(30, 153, 47),
        accent = Color3.fromRGB(226, 159, 163),
        rings = 1,
        beams = 4,
        spikes = 16,
        particles = 25,
        size = 0.99,
        spin = 192,
        glow = 2.62,
        trans = 0.44,
        pulse = 1.81,
        flutter = false,
        trail = true,
        aura = false,
        wings = false,
        halo = false,
    },
    [89] = {
        name = "Elite Preset 89",
        tier = 8,
        color = Color3.fromRGB(204, 53, 135),
        color2 = Color3.fromRGB(142, 248, 215),
        accent = Color3.fromRGB(224, 147, 126),
        rings = 2,
        beams = 9,
        spikes = 12,
        particles = 34,
        size = 3.44,
        spin = 225,
        glow = 2.17,
        trans = 0.35,
        pulse = 0.91,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [90] = {
        name = "Elite Preset 90",
        tier = 8,
        color = Color3.fromRGB(147, 238, 165),
        color2 = Color3.fromRGB(154, 46, 198),
        accent = Color3.fromRGB(248, 95, 190),
        rings = 3,
        beams = 2,
        spikes = 10,
        particles = 5,
        size = 1.96,
        spin = 62,
        glow = 1.59,
        trans = 0.13,
        pulse = 1.19,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [91] = {
        name = "Elite Preset 91",
        tier = 8,
        color = Color3.fromRGB(74, 135, 198),
        color2 = Color3.fromRGB(140, 213, 89),
        accent = Color3.fromRGB(116, 238, 136),
        rings = 2,
        beams = 1,
        spikes = 13,
        particles = 12,
        size = 0.87,
        spin = 328,
        glow = 1.26,
        trans = 0.27,
        pulse = 1.14,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [92] = {
        name = "Elite Preset 92",
        tier = 7,
        color = Color3.fromRGB(142, 227, 97),
        color2 = Color3.fromRGB(143, 68, 139),
        accent = Color3.fromRGB(248, 219, 118),
        rings = 8,
        beams = 8,
        spikes = 5,
        particles = 58,
        size = 2.14,
        spin = 109,
        glow = 2.05,
        trans = 0.67,
        pulse = 2.39,
        flutter = false,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [93] = {
        name = "Elite Preset 93",
        tier = 8,
        color = Color3.fromRGB(163, 242, 243),
        color2 = Color3.fromRGB(35, 101, 185),
        accent = Color3.fromRGB(189, 159, 228),
        rings = 5,
        beams = 2,
        spikes = 6,
        particles = 35,
        size = 0.53,
        spin = 106,
        glow = 2.78,
        trans = 0.64,
        pulse = 0.52,
        flutter = false,
        trail = true,
        aura = false,
        wings = false,
        halo = false,
    },
    [94] = {
        name = "Elite Preset 94",
        tier = 2,
        color = Color3.fromRGB(82, 195, 189),
        color2 = Color3.fromRGB(39, 201, 146),
        accent = Color3.fromRGB(77, 144, 144),
        rings = 2,
        beams = 3,
        spikes = 5,
        particles = 20,
        size = 2.15,
        spin = 237,
        glow = 1.72,
        trans = 0.68,
        pulse = 1.57,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [95] = {
        name = "Elite Preset 95",
        tier = 6,
        color = Color3.fromRGB(185, 162, 94),
        color2 = Color3.fromRGB(222, 57, 91),
        accent = Color3.fromRGB(39, 111, 205),
        rings = 4,
        beams = 8,
        spikes = 13,
        particles = 36,
        size = 1.32,
        spin = 147,
        glow = 2.38,
        trans = 0.19,
        pulse = 1.3,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [96] = {
        name = "Elite Preset 96",
        tier = 4,
        color = Color3.fromRGB(208, 106, 123),
        color2 = Color3.fromRGB(172, 231, 78),
        accent = Color3.fromRGB(219, 219, 187),
        rings = 3,
        beams = 5,
        spikes = 3,
        particles = 16,
        size = 1.2,
        spin = 125,
        glow = 0.89,
        trans = 0.66,
        pulse = 2.55,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [97] = {
        name = "Elite Preset 97",
        tier = 1,
        color = Color3.fromRGB(42, 209, 181),
        color2 = Color3.fromRGB(227, 192, 164),
        accent = Color3.fromRGB(246, 119, 179),
        rings = 6,
        beams = 10,
        spikes = 3,
        particles = 56,
        size = 0.64,
        spin = 58,
        glow = 2.18,
        trans = 0.66,
        pulse = 0.99,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [98] = {
        name = "Elite Preset 98",
        tier = 1,
        color = Color3.fromRGB(104, 30, 116),
        color2 = Color3.fromRGB(119, 129, 108),
        accent = Color3.fromRGB(179, 198, 68),
        rings = 3,
        beams = 3,
        spikes = 11,
        particles = 21,
        size = 2.44,
        spin = 68,
        glow = 2.1,
        trans = 0.43,
        pulse = 2.69,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [99] = {
        name = "Elite Preset 99",
        tier = 7,
        color = Color3.fromRGB(121, 83, 83),
        color2 = Color3.fromRGB(134, 205, 138),
        accent = Color3.fromRGB(44, 211, 72),
        rings = 6,
        beams = 9,
        spikes = 7,
        particles = 52,
        size = 3.95,
        spin = 300,
        glow = 2.9,
        trans = 0.48,
        pulse = 1.74,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = true,
    },
    [100] = {
        name = "Elite Preset 100",
        tier = 3,
        color = Color3.fromRGB(103, 99, 179),
        color2 = Color3.fromRGB(147, 63, 245),
        accent = Color3.fromRGB(181, 233, 232),
        rings = 5,
        beams = 3,
        spikes = 14,
        particles = 48,
        size = 0.78,
        spin = 292,
        glow = 1.52,
        trans = 0.44,
        pulse = 2.73,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [101] = {
        name = "Elite Preset 101",
        tier = 6,
        color = Color3.fromRGB(140, 252, 190),
        color2 = Color3.fromRGB(52, 84, 251),
        accent = Color3.fromRGB(58, 128, 195),
        rings = 5,
        beams = 5,
        spikes = 12,
        particles = 57,
        size = 2.51,
        spin = 251,
        glow = 1.42,
        trans = 0.21,
        pulse = 2.28,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = false,
    },
    [102] = {
        name = "Elite Preset 102",
        tier = 7,
        color = Color3.fromRGB(88, 212, 243),
        color2 = Color3.fromRGB(52, 78, 90),
        accent = Color3.fromRGB(45, 136, 250),
        rings = 1,
        beams = 3,
        spikes = 7,
        particles = 20,
        size = 2.49,
        spin = 297,
        glow = 1.85,
        trans = 0.39,
        pulse = 0.95,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [103] = {
        name = "Elite Preset 103",
        tier = 2,
        color = Color3.fromRGB(78, 212, 45),
        color2 = Color3.fromRGB(237, 92, 103),
        accent = Color3.fromRGB(218, 48, 131),
        rings = 1,
        beams = 7,
        spikes = 2,
        particles = 5,
        size = 1.62,
        spin = 250,
        glow = 0.3,
        trans = 0.33,
        pulse = 2.69,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [104] = {
        name = "Elite Preset 104",
        tier = 3,
        color = Color3.fromRGB(110, 141, 116),
        color2 = Color3.fromRGB(202, 63, 195),
        accent = Color3.fromRGB(199, 190, 150),
        rings = 2,
        beams = 7,
        spikes = 6,
        particles = 57,
        size = 2.87,
        spin = 118,
        glow = 2.11,
        trans = 0.1,
        pulse = 0.96,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = true,
    },
    [105] = {
        name = "Elite Preset 105",
        tier = 5,
        color = Color3.fromRGB(162, 229, 118),
        color2 = Color3.fromRGB(215, 113, 133),
        accent = Color3.fromRGB(57, 229, 169),
        rings = 7,
        beams = 10,
        spikes = 10,
        particles = 28,
        size = 0.72,
        spin = 310,
        glow = 2.85,
        trans = 0.61,
        pulse = 1.68,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [106] = {
        name = "Elite Preset 106",
        tier = 7,
        color = Color3.fromRGB(145, 251, 177),
        color2 = Color3.fromRGB(54, 95, 115),
        accent = Color3.fromRGB(209, 60, 43),
        rings = 2,
        beams = 6,
        spikes = 4,
        particles = 53,
        size = 2.53,
        spin = 171,
        glow = 0.82,
        trans = 0.32,
        pulse = 0.58,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [107] = {
        name = "Elite Preset 107",
        tier = 5,
        color = Color3.fromRGB(34, 235, 126),
        color2 = Color3.fromRGB(128, 58, 242),
        accent = Color3.fromRGB(186, 247, 186),
        rings = 2,
        beams = 1,
        spikes = 1,
        particles = 44,
        size = 3.63,
        spin = 248,
        glow = 1.81,
        trans = 0.29,
        pulse = 0.65,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [108] = {
        name = "Elite Preset 108",
        tier = 8,
        color = Color3.fromRGB(228, 65, 231),
        color2 = Color3.fromRGB(65, 213, 165),
        accent = Color3.fromRGB(39, 34, 214),
        rings = 2,
        beams = 9,
        spikes = 13,
        particles = 29,
        size = 1.03,
        spin = 159,
        glow = 2.71,
        trans = 0.19,
        pulse = 2.22,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [109] = {
        name = "Elite Preset 109",
        tier = 6,
        color = Color3.fromRGB(33, 219, 55),
        color2 = Color3.fromRGB(165, 55, 127),
        accent = Color3.fromRGB(149, 117, 48),
        rings = 3,
        beams = 8,
        spikes = 6,
        particles = 25,
        size = 2.14,
        spin = 196,
        glow = 2.84,
        trans = 0.42,
        pulse = 0.98,
        flutter = true,
        trail = false,
        aura = false,
        wings = false,
        halo = false,
    },
    [110] = {
        name = "Elite Preset 110",
        tier = 6,
        color = Color3.fromRGB(228, 197, 121),
        color2 = Color3.fromRGB(236, 61, 93),
        accent = Color3.fromRGB(186, 240, 170),
        rings = 3,
        beams = 3,
        spikes = 8,
        particles = 20,
        size = 3.03,
        spin = 115,
        glow = 1.31,
        trans = 0.13,
        pulse = 0.79,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = true,
    },
    [111] = {
        name = "Elite Preset 111",
        tier = 3,
        color = Color3.fromRGB(100, 193, 32),
        color2 = Color3.fromRGB(106, 221, 210),
        accent = Color3.fromRGB(37, 203, 241),
        rings = 1,
        beams = 9,
        spikes = 11,
        particles = 40,
        size = 1.88,
        spin = 162,
        glow = 1.57,
        trans = 0.78,
        pulse = 0.94,
        flutter = false,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [112] = {
        name = "Elite Preset 112",
        tier = 7,
        color = Color3.fromRGB(63, 86, 159),
        color2 = Color3.fromRGB(138, 162, 59),
        accent = Color3.fromRGB(225, 85, 250),
        rings = 2,
        beams = 2,
        spikes = 8,
        particles = 49,
        size = 3.5,
        spin = 173,
        glow = 0.95,
        trans = 0.71,
        pulse = 1.65,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [113] = {
        name = "Elite Preset 113",
        tier = 9,
        color = Color3.fromRGB(161, 97, 93),
        color2 = Color3.fromRGB(119, 183, 185),
        accent = Color3.fromRGB(158, 222, 62),
        rings = 1,
        beams = 1,
        spikes = 11,
        particles = 35,
        size = 2.68,
        spin = 63,
        glow = 1.65,
        trans = 0.25,
        pulse = 2.77,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [114] = {
        name = "Elite Preset 114",
        tier = 4,
        color = Color3.fromRGB(93, 139, 85),
        color2 = Color3.fromRGB(224, 176, 103),
        accent = Color3.fromRGB(215, 138, 152),
        rings = 7,
        beams = 6,
        spikes = 7,
        particles = 12,
        size = 2.25,
        spin = 32,
        glow = 1.96,
        trans = 0.36,
        pulse = 1.36,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [115] = {
        name = "Elite Preset 115",
        tier = 3,
        color = Color3.fromRGB(194, 115, 151),
        color2 = Color3.fromRGB(111, 59, 166),
        accent = Color3.fromRGB(117, 128, 169),
        rings = 4,
        beams = 4,
        spikes = 8,
        particles = 23,
        size = 1.38,
        spin = 235,
        glow = 1.44,
        trans = 0.36,
        pulse = 1.32,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = true,
    },
    [116] = {
        name = "Elite Preset 116",
        tier = 7,
        color = Color3.fromRGB(208, 134, 178),
        color2 = Color3.fromRGB(96, 83, 111),
        accent = Color3.fromRGB(79, 48, 38),
        rings = 1,
        beams = 6,
        spikes = 7,
        particles = 37,
        size = 3.75,
        spin = 82,
        glow = 0.46,
        trans = 0.59,
        pulse = 1.01,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = true,
    },
    [117] = {
        name = "Elite Preset 117",
        tier = 4,
        color = Color3.fromRGB(114, 71, 99),
        color2 = Color3.fromRGB(98, 82, 187),
        accent = Color3.fromRGB(79, 194, 217),
        rings = 4,
        beams = 8,
        spikes = 8,
        particles = 47,
        size = 3.8,
        spin = 295,
        glow = 1.96,
        trans = 0.51,
        pulse = 2.43,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [118] = {
        name = "Elite Preset 118",
        tier = 9,
        color = Color3.fromRGB(37, 98, 59),
        color2 = Color3.fromRGB(231, 43, 136),
        accent = Color3.fromRGB(130, 216, 197),
        rings = 6,
        beams = 9,
        spikes = 13,
        particles = 23,
        size = 0.75,
        spin = 181,
        glow = 2.78,
        trans = 0.09,
        pulse = 2.3,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [119] = {
        name = "Elite Preset 119",
        tier = 1,
        color = Color3.fromRGB(114, 180, 51),
        color2 = Color3.fromRGB(171, 68, 83),
        accent = Color3.fromRGB(151, 95, 93),
        rings = 4,
        beams = 5,
        spikes = 2,
        particles = 11,
        size = 2.18,
        spin = 194,
        glow = 2.33,
        trans = 0.73,
        pulse = 1.92,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [120] = {
        name = "Elite Preset 120",
        tier = 5,
        color = Color3.fromRGB(104, 34, 85),
        color2 = Color3.fromRGB(220, 141, 81),
        accent = Color3.fromRGB(170, 162, 131),
        rings = 2,
        beams = 6,
        spikes = 1,
        particles = 42,
        size = 0.87,
        spin = 316,
        glow = 2.07,
        trans = 0.05,
        pulse = 1.39,
        flutter = false,
        trail = false,
        aura = false,
        wings = true,
        halo = false,
    },
    [121] = {
        name = "Elite Preset 121",
        tier = 9,
        color = Color3.fromRGB(236, 124, 156),
        color2 = Color3.fromRGB(152, 87, 195),
        accent = Color3.fromRGB(187, 81, 33),
        rings = 7,
        beams = 5,
        spikes = 15,
        particles = 12,
        size = 3.43,
        spin = 154,
        glow = 2.76,
        trans = 0.35,
        pulse = 0.64,
        flutter = false,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [122] = {
        name = "Elite Preset 122",
        tier = 5,
        color = Color3.fromRGB(114, 134, 174),
        color2 = Color3.fromRGB(248, 39, 132),
        accent = Color3.fromRGB(54, 170, 160),
        rings = 4,
        beams = 4,
        spikes = 5,
        particles = 20,
        size = 3.01,
        spin = 59,
        glow = 2.82,
        trans = 0.42,
        pulse = 0.95,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = true,
    },
    [123] = {
        name = "Elite Preset 123",
        tier = 4,
        color = Color3.fromRGB(96, 150, 207),
        color2 = Color3.fromRGB(211, 132, 115),
        accent = Color3.fromRGB(98, 186, 221),
        rings = 1,
        beams = 5,
        spikes = 4,
        particles = 55,
        size = 1.96,
        spin = 311,
        glow = 1.73,
        trans = 0.78,
        pulse = 1.23,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [124] = {
        name = "Elite Preset 124",
        tier = 3,
        color = Color3.fromRGB(76, 162, 169),
        color2 = Color3.fromRGB(65, 131, 206),
        accent = Color3.fromRGB(123, 103, 229),
        rings = 8,
        beams = 2,
        spikes = 14,
        particles = 28,
        size = 0.65,
        spin = 91,
        glow = 0.64,
        trans = 0.54,
        pulse = 0.65,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [125] = {
        name = "Elite Preset 125",
        tier = 10,
        color = Color3.fromRGB(220, 73, 33),
        color2 = Color3.fromRGB(199, 140, 93),
        accent = Color3.fromRGB(242, 195, 186),
        rings = 7,
        beams = 3,
        spikes = 12,
        particles = 27,
        size = 2.96,
        spin = 151,
        glow = 2.64,
        trans = 0.56,
        pulse = 1.55,
        flutter = false,
        trail = false,
        aura = true,
        wings = true,
        halo = true,
    },
    [126] = {
        name = "Elite Preset 126",
        tier = 3,
        color = Color3.fromRGB(128, 176, 192),
        color2 = Color3.fromRGB(226, 250, 61),
        accent = Color3.fromRGB(67, 89, 131),
        rings = 8,
        beams = 2,
        spikes = 6,
        particles = 10,
        size = 3.3,
        spin = 102,
        glow = 0.46,
        trans = 0.48,
        pulse = 2.63,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [127] = {
        name = "Elite Preset 127",
        tier = 4,
        color = Color3.fromRGB(186, 159, 191),
        color2 = Color3.fromRGB(122, 126, 84),
        accent = Color3.fromRGB(187, 244, 252),
        rings = 1,
        beams = 8,
        spikes = 11,
        particles = 53,
        size = 0.76,
        spin = 330,
        glow = 1.73,
        trans = 0.31,
        pulse = 2.9,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [128] = {
        name = "Elite Preset 128",
        tier = 9,
        color = Color3.fromRGB(88, 50, 206),
        color2 = Color3.fromRGB(194, 37, 168),
        accent = Color3.fromRGB(186, 128, 35),
        rings = 2,
        beams = 1,
        spikes = 15,
        particles = 59,
        size = 1.34,
        spin = 111,
        glow = 1.96,
        trans = 0.32,
        pulse = 2.52,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [129] = {
        name = "Elite Preset 129",
        tier = 10,
        color = Color3.fromRGB(237, 232, 76),
        color2 = Color3.fromRGB(75, 110, 161),
        accent = Color3.fromRGB(43, 234, 160),
        rings = 5,
        beams = 7,
        spikes = 3,
        particles = 44,
        size = 3.07,
        spin = 24,
        glow = 2.43,
        trans = 0.14,
        pulse = 2.01,
        flutter = true,
        trail = false,
        aura = false,
        wings = false,
        halo = true,
    },
    [130] = {
        name = "Elite Preset 130",
        tier = 3,
        color = Color3.fromRGB(157, 102, 145),
        color2 = Color3.fromRGB(188, 190, 236),
        accent = Color3.fromRGB(197, 112, 173),
        rings = 2,
        beams = 4,
        spikes = 11,
        particles = 27,
        size = 1.82,
        spin = 155,
        glow = 1.64,
        trans = 0.47,
        pulse = 1.49,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = true,
    },
    [131] = {
        name = "Elite Preset 131",
        tier = 2,
        color = Color3.fromRGB(185, 165, 224),
        color2 = Color3.fromRGB(105, 157, 55),
        accent = Color3.fromRGB(138, 166, 241),
        rings = 2,
        beams = 2,
        spikes = 12,
        particles = 26,
        size = 2.52,
        spin = 119,
        glow = 2.57,
        trans = 0.08,
        pulse = 0.84,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [132] = {
        name = "Elite Preset 132",
        tier = 9,
        color = Color3.fromRGB(45, 160, 102),
        color2 = Color3.fromRGB(174, 162, 79),
        accent = Color3.fromRGB(230, 124, 244),
        rings = 8,
        beams = 9,
        spikes = 9,
        particles = 46,
        size = 3.6,
        spin = 246,
        glow = 1.5,
        trans = 0.48,
        pulse = 0.51,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = true,
    },
    [133] = {
        name = "Elite Preset 133",
        tier = 8,
        color = Color3.fromRGB(158, 59, 194),
        color2 = Color3.fromRGB(64, 223, 249),
        accent = Color3.fromRGB(168, 146, 205),
        rings = 8,
        beams = 4,
        spikes = 9,
        particles = 20,
        size = 2.1,
        spin = 8,
        glow = 2.15,
        trans = 0.25,
        pulse = 2.76,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [134] = {
        name = "Elite Preset 134",
        tier = 1,
        color = Color3.fromRGB(235, 154, 252),
        color2 = Color3.fromRGB(137, 67, 175),
        accent = Color3.fromRGB(68, 209, 32),
        rings = 7,
        beams = 9,
        spikes = 14,
        particles = 13,
        size = 2.54,
        spin = 158,
        glow = 2.62,
        trans = 0.54,
        pulse = 2.74,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [135] = {
        name = "Elite Preset 135",
        tier = 8,
        color = Color3.fromRGB(221, 134, 98),
        color2 = Color3.fromRGB(156, 115, 244),
        accent = Color3.fromRGB(44, 147, 201),
        rings = 1,
        beams = 10,
        spikes = 3,
        particles = 57,
        size = 4.0,
        spin = 254,
        glow = 1.12,
        trans = 0.08,
        pulse = 2.64,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = true,
    },
    [136] = {
        name = "Elite Preset 136",
        tier = 8,
        color = Color3.fromRGB(253, 129, 96),
        color2 = Color3.fromRGB(246, 98, 69),
        accent = Color3.fromRGB(241, 251, 200),
        rings = 1,
        beams = 1,
        spikes = 3,
        particles = 47,
        size = 0.62,
        spin = 160,
        glow = 2.69,
        trans = 0.26,
        pulse = 2.84,
        flutter = false,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [137] = {
        name = "Elite Preset 137",
        tier = 1,
        color = Color3.fromRGB(152, 44, 130),
        color2 = Color3.fromRGB(139, 104, 89),
        accent = Color3.fromRGB(149, 115, 242),
        rings = 6,
        beams = 10,
        spikes = 1,
        particles = 52,
        size = 1.83,
        spin = 87,
        glow = 1.04,
        trans = 0.6,
        pulse = 2.27,
        flutter = true,
        trail = true,
        aura = false,
        wings = true,
        halo = true,
    },
    [138] = {
        name = "Elite Preset 138",
        tier = 8,
        color = Color3.fromRGB(114, 74, 130),
        color2 = Color3.fromRGB(193, 48, 244),
        accent = Color3.fromRGB(32, 84, 116),
        rings = 3,
        beams = 2,
        spikes = 15,
        particles = 11,
        size = 3.12,
        spin = 321,
        glow = 0.48,
        trans = 0.22,
        pulse = 0.91,
        flutter = false,
        trail = false,
        aura = true,
        wings = false,
        halo = false,
    },
    [139] = {
        name = "Elite Preset 139",
        tier = 1,
        color = Color3.fromRGB(240, 209, 155),
        color2 = Color3.fromRGB(109, 204, 200),
        accent = Color3.fromRGB(152, 214, 83),
        rings = 6,
        beams = 10,
        spikes = 7,
        particles = 10,
        size = 0.75,
        spin = 325,
        glow = 0.86,
        trans = 0.75,
        pulse = 1.02,
        flutter = false,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [140] = {
        name = "Elite Preset 140",
        tier = 2,
        color = Color3.fromRGB(137, 91, 108),
        color2 = Color3.fromRGB(178, 86, 206),
        accent = Color3.fromRGB(136, 145, 58),
        rings = 6,
        beams = 8,
        spikes = 2,
        particles = 31,
        size = 0.55,
        spin = 316,
        glow = 1.13,
        trans = 0.41,
        pulse = 2.89,
        flutter = true,
        trail = true,
        aura = true,
        wings = false,
        halo = false,
    },
    [141] = {
        name = "Elite Preset 141",
        tier = 2,
        color = Color3.fromRGB(131, 179, 170),
        color2 = Color3.fromRGB(47, 203, 36),
        accent = Color3.fromRGB(179, 105, 196),
        rings = 8,
        beams = 5,
        spikes = 15,
        particles = 57,
        size = 2.99,
        spin = 354,
        glow = 2.21,
        trans = 0.3,
        pulse = 2.16,
        flutter = true,
        trail = true,
        aura = true,
        wings = true,
        halo = false,
    },
    [142] = {
        name = "Elite Preset 142",
        tier = 3,
        color = Color3.fromRGB(88, 44, 247),
        color2 = Color3.fromRGB(207, 187, 120),
        accent = Color3.fromRGB(133, 205, 192),
        rings = 2,
        beams = 4,
        spikes = 15,
        particles = 26,
        size = 0.97,
        spin = 71,
        glow = 0.88,
        trans = 0.71,
        pulse = 1.73,
        flutter = true,
        trail = false,
        aura = true,
        wings = false,
        halo = true,
    },
    [143] = {
        name = "Elite Preset 143",
        tier = 5,
        color = Color3.fromRGB(253, 219, 86),
        color2 = Color3.fromRGB(215, 184, 198),
        accent = Color3.fromRGB(149, 100, 249),
        rings = 4,
        beams = 3,
        spikes = 14,
        particles = 35,
        size = 1.65,
        spin = 78,
        glow = 0.64,
        trans = 0.78,
        pulse = 1.59,
        flutter = false,
        trail = true,
        aura = false,
        wings = true,
        halo = false,
    },
    [144] = {
        name = "Elite Preset 144",
        tier = 6,
        color = Color3.fromRGB(71, 240, 85),
        color2 = Color3.fromRGB(45, 144, 99),
        accent = Color3.fromRGB(135, 169, 47),
        rings = 3,
        beams = 3,
        spikes = 9,
        particles = 45,
        size = 1.12,
        spin = 233,
        glow = 0.69,
        trans = 0.68,
        pulse = 1.78,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [145] = {
        name = "Elite Preset 145",
        tier = 9,
        color = Color3.fromRGB(199, 67, 78),
        color2 = Color3.fromRGB(128, 50, 42),
        accent = Color3.fromRGB(230, 242, 76),
        rings = 4,
        beams = 9,
        spikes = 6,
        particles = 27,
        size = 3.9,
        spin = 254,
        glow = 2.39,
        trans = 0.59,
        pulse = 2.6,
        flutter = true,
        trail = false,
        aura = false,
        wings = true,
        halo = true,
    },
    [146] = {
        name = "Elite Preset 146",
        tier = 2,
        color = Color3.fromRGB(128, 101, 112),
        color2 = Color3.fromRGB(218, 209, 235),
        accent = Color3.fromRGB(187, 108, 201),
        rings = 2,
        beams = 6,
        spikes = 12,
        particles = 35,
        size = 1.45,
        spin = 234,
        glow = 1.9,
        trans = 0.27,
        pulse = 0.83,
        flutter = false,
        trail = false,
        aura = false,
        wings = false,
        halo = true,
    },
    [147] = {
        name = "Elite Preset 147",
        tier = 5,
        color = Color3.fromRGB(136, 120, 171),
        color2 = Color3.fromRGB(116, 132, 253),
        accent = Color3.fromRGB(124, 53, 171),
        rings = 3,
        beams = 9,
        spikes = 4,
        particles = 29,
        size = 2.11,
        spin = 88,
        glow = 2.38,
        trans = 0.18,
        pulse = 2.25,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [148] = {
        name = "Elite Preset 148",
        tier = 3,
        color = Color3.fromRGB(238, 233, 177),
        color2 = Color3.fromRGB(254, 155, 241),
        accent = Color3.fromRGB(99, 185, 174),
        rings = 6,
        beams = 5,
        spikes = 16,
        particles = 51,
        size = 0.99,
        spin = 66,
        glow = 0.91,
        trans = 0.11,
        pulse = 2.02,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
    [149] = {
        name = "Elite Preset 149",
        tier = 1,
        color = Color3.fromRGB(102, 49, 161),
        color2 = Color3.fromRGB(140, 127, 194),
        accent = Color3.fromRGB(197, 67, 205),
        rings = 2,
        beams = 7,
        spikes = 4,
        particles = 26,
        size = 1.88,
        spin = 58,
        glow = 0.89,
        trans = 0.39,
        pulse = 2.12,
        flutter = true,
        trail = true,
        aura = false,
        wings = false,
        halo = true,
    },
    [150] = {
        name = "Elite Preset 150",
        tier = 7,
        color = Color3.fromRGB(165, 209, 185),
        color2 = Color3.fromRGB(186, 100, 123),
        accent = Color3.fromRGB(212, 110, 89),
        rings = 1,
        beams = 1,
        spikes = 7,
        particles = 54,
        size = 1.93,
        spin = 156,
        glow = 0.8,
        trans = 0.1,
        pulse = 0.59,
        flutter = true,
        trail = false,
        aura = true,
        wings = true,
        halo = false,
    },
}

local eliteModel=nil
local function clearElite()
    if eliteModel then pcall(function() eliteModel:Destroy() end) end
    eliteModel=nil
end
local function buildElite()
    clearElite()
    if not Config.elitePreset.enabled then return end
    local d=COSMETIC_PRESETS_V2[Config.elitePreset.selected or 1]
    if not d then return end
    local char=LocalPlayer.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local m=new("Model",{Name="ElitePreset"},fxFolder)
    eliteModel=m
    local col=d.color
    local s=d.size*(Config.elitePreset.size or 1)
    local core=fxPart(m,Vector3.new(0.8,0.8,0.8)*s,CFrame.new(0,0,0),col,d.trans,Enum.Material.Neon,Enum.PartType.Ball)
    for i=1,d.rings do
        local r=(1+i*0.5)*s
        fxPart(m,Vector3.new(0.08,r*2,r*2)*s,CFrame.new(0,0,0)*CFrame.Angles(0,i*0.7,math.rad(90)),col,d.trans+0.1,Enum.Material.Neon,Enum.PartType.Cylinder)
    end
    for i=1,d.beams do
        local a=(i-1)*math.pi*2/math.max(d.beams,1)
        local dir=Vector3.new(math.cos(a),0.2,math.sin(a))
        local len=(1.5+(i%3)*0.5)*s
        fxPart(m,Vector3.new(0.1,0.1,len)*s,CFrame.lookAt(dir*len*0.5,dir*len*0.5+dir),d.color2,d.trans+0.1,Enum.Material.Neon,Enum.PartType.Block)
    end
    for i=1,d.spikes do
        local a=(i-1)*math.pi*2/math.max(d.spikes,1)
        local dir=Vector3.new(math.cos(a),(i%2==0) and 0.4 or -0.3,math.sin(a)).Unit
        local len=(0.8+(i%4)*0.2)*s
        fxPart(m,Vector3.new(0.1,0.1,len)*s,CFrame.lookAt(dir*len*0.5,dir*len*0.5+dir),d.accent,d.trans+0.15,Enum.Material.Neon,Enum.PartType.Block)
    end
    new("ParticleEmitter",{Name="EliteParticles",Texture="rbxasset://textures/particles/sparkles_main.dds",Color=ColorSequence.new(col,d.color2),Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2*s),NumberSequenceKeypoint.new(1,0)}),Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.2),NumberSequenceKeypoint.new(1,1)}),Lifetime=NumberRange.new(0.8,1.6),Speed=NumberRange.new(1,4),SpreadAngle=Vector2.new(180,180),Rate=d.particles,LightEmission=1},core)
    new("PointLight",{Brightness=d.glow*2,Range=18*s,Color=col},core)
end
local function updateElite(dt)
    if not Config.elitePreset.enabled then clearElite(); return end
    if not eliteModel then buildElite() end
    if not eliteModel then return end
    local char=LocalPlayer.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local d=COSMETIC_PRESETS_V2[Config.elitePreset.selected or 1]
    if not d then return end
    local t=tick()
    eliteModel:PivotTo(root.CFrame*CFrame.Angles(0,t*math.rad(Config.elitePreset.spin or 60),0))
    local pulse=1+math.sin(t*d.pulse)*0.06
    eliteModel:ScaleTo(pulse)
end
local elitePage=pages.cosmetic
section(elitePage,"elite presets (150)")
toggleRow(elitePage,"Elite preset",Config.elitePreset.enabled,function(v) Config.elitePreset.enabled=v; if v then buildElite() else clearElite() end end)
cycleRow(elitePage,"Elite", (function() local t={} for _,d in ipairs(COSMETIC_PRESETS_V2) do t[#t+1]=d.name end return t end)(), Config.elitePreset.selected, function(i) Config.elitePreset.selected=i; buildElite() end)
sliderRow(elitePage,"Elite size",0.4,3,Config.elitePreset.size,"x",function(v) Config.elitePreset.size=v end)
sliderRow(elitePage,"Elite spin",0,360,Config.elitePreset.spin," deg/s",function(v) Config.elitePreset.spin=v end)
local _origUpdateExpansion15=updateExpansion
updateExpansion=function(dt)
    if _origUpdateExpansion15 then pcall(_origUpdateExpansion15,dt) end
    updateElite(dt)
end
    print("Expansion 15 loaded: 150 elite presets")
end
end

function initExpansion16()
--// ============================================================
--// EXPANSION 16: GIANT AURA RNG + SATURN ORB + WEATHER SHADER + MINECRAFT FOG V2
--// Inspired by attached videos and Aura RNG community visuals
--// ============================================================

Config.giantAura = Config.giantAura or {
    enabled = false, selected = 1, size = 1, spin = 45,
    rainbow = false, color = Color3.fromRGB(190, 90, 255),
    rings = true, halos = true, groundRunes = true, beams = true,
    spikes = true, particles = true, glow = true, pulse = true,
    haloHeight = 3.2, groundRadius = 5, opacity = 0.35,
}
Config.saturnOrb = Config.saturnOrb or {
    enabled = false, color = Color3.fromRGB(120, 200, 255),
    color2 = Color3.fromRGB(255, 255, 255), size = 1,
    spin = 60, tilt = 24, particles = true, glow = true,
}
Config.weatherShader = Config.weatherShader or {
    enabled = false, wetGloss = 0.7, reflectColor = Color3.fromRGB(150, 180, 255),
    puddleRate = 20, snowAccum = 0.5, sparkle = true,
}
Config.mcFogV2 = Config.mcFogV2 or {
    enabled = false, color = Color3.fromRGB(130, 150, 190),
    density = 0.5, start = 10, height = 8, haze = 0.6,
    animate = true, flowSpeed = 1, layers = 3,
}

local PREMIUM_AURAS = {
    [1] = {
        name = "Celestial",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 215, 100),
        color2 = Color3.fromRGB(255, 120, 200),
        accent = Color3.fromRGB(255, 255, 180),
        rings = 4, beams = 8, spikes = 12,
        particles = 60, size = 0.94, glow = 2.4,
        spin = 22, pulse = 1.48,
        halos = 4, groundRunes = 1,
    },
    [2] = {
        name = "Equinox",
        rarity = "Mythic",
        color = Color3.fromRGB(120, 255, 180),
        color2 = Color3.fromRGB(255, 100, 200),
        accent = Color3.fromRGB(200, 255, 220),
        rings = 5, beams = 10, spikes = 16,
        particles = 70, size = 0.98, glow = 2.6,
        spin = 129, pulse = 2.34,
        halos = 5, groundRunes = 2,
    },
    [3] = {
        name = "Solstice",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 140, 60),
        color2 = Color3.fromRGB(255, 240, 120),
        accent = Color3.fromRGB(255, 200, 80),
        rings = 4, beams = 8, spikes = 12,
        particles = 55, size = 1.0, glow = 2.5,
        spin = 112, pulse = 2.03,
        halos = 3, groundRunes = 1,
    },
    [4] = {
        name = "Aurora",
        rarity = "Epic",
        color = Color3.fromRGB(80, 255, 200),
        color2 = Color3.fromRGB(160, 100, 255),
        accent = Color3.fromRGB(200, 255, 240),
        rings = 3, beams = 6, spikes = 10,
        particles = 45, size = 0.92, glow = 2.2,
        spin = 100, pulse = 0.84,
        halos = 5, groundRunes = 1,
    },
    [5] = {
        name = "Galaxy",
        rarity = "Legendary",
        color = Color3.fromRGB(100, 80, 220),
        color2 = Color3.fromRGB(220, 100, 255),
        accent = Color3.fromRGB(180, 180, 255),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 2.8,
        spin = 26, pulse = 1.18,
        halos = 2, groundRunes = 3,
    },
    [6] = {
        name = "Nebula",
        rarity = "Mythic",
        color = Color3.fromRGB(180, 60, 220),
        color2 = Color3.fromRGB(255, 120, 180),
        accent = Color3.fromRGB(220, 160, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 1.0, glow = 2.6,
        spin = 74, pulse = 1.78,
        halos = 2, groundRunes = 1,
    },
    [7] = {
        name = "Starlight",
        rarity = "Rare",
        color = Color3.fromRGB(200, 220, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(180, 200, 255),
        rings = 3, beams = 5, spikes = 8,
        particles = 35, size = 0.85, glow = 2.0,
        spin = 97, pulse = 1.5,
        halos = 3, groundRunes = 2,
    },
    [8] = {
        name = "Cosmic",
        rarity = "Celestial",
        color = Color3.fromRGB(90, 120, 255),
        color2 = Color3.fromRGB(200, 80, 255),
        accent = Color3.fromRGB(140, 180, 255),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.1, glow = 3.0,
        spin = 110, pulse = 1.43,
        halos = 2, groundRunes = 3,
    },
    [9] = {
        name = "Eternal",
        rarity = "Divine",
        color = Color3.fromRGB(255, 230, 150),
        color2 = Color3.fromRGB(255, 180, 80),
        accent = Color3.fromRGB(255, 255, 200),
        rings = 8, beams = 16, spikes = 24,
        particles = 100, size = 1.15, glow = 3.2,
        spin = 75, pulse = 2.15,
        halos = 2, groundRunes = 2,
    },
    [10] = {
        name = "Infinity",
        rarity = "Mythic",
        color = Color3.fromRGB(120, 255, 255),
        color2 = Color3.fromRGB(255, 120, 255),
        accent = Color3.fromRGB(200, 255, 255),
        rings = 6, beams = 12, spikes = 18,
        particles = 85, size = 1.08, glow = 2.9,
        spin = 103, pulse = 1.68,
        halos = 2, groundRunes = 3,
    },
    [11] = {
        name = "Void",
        rarity = "Legendary",
        color = Color3.fromRGB(30, 20, 60),
        color2 = Color3.fromRGB(120, 60, 200),
        accent = Color3.fromRGB(80, 40, 140),
        rings = 5, beams = 10, spikes = 14,
        particles = 60, size = 1.0, glow = 2.7,
        spin = 47, pulse = 2.06,
        halos = 2, groundRunes = 3,
    },
    [12] = {
        name = "Supernova",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 200, 100),
        color2 = Color3.fromRGB(255, 80, 120),
        accent = Color3.fromRGB(255, 240, 180),
        rings = 7, beams = 14, spikes = 22,
        particles = 95, size = 1.12, glow = 3.1,
        spin = 64, pulse = 1.56,
        halos = 5, groundRunes = 1,
    },
    [13] = {
        name = "Blackhole",
        rarity = "Divine",
        color = Color3.fromRGB(20, 10, 40),
        color2 = Color3.fromRGB(180, 80, 255),
        accent = Color3.fromRGB(100, 50, 160),
        rings = 8, beams = 16, spikes = 24,
        particles = 110, size = 1.2, glow = 3.4,
        spin = 96, pulse = 1.76,
        halos = 2, groundRunes = 3,
    },
    [14] = {
        name = "Solar",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 160, 40),
        color2 = Color3.fromRGB(255, 80, 20),
        accent = Color3.fromRGB(255, 220, 100),
        rings = 5, beams = 10, spikes = 14,
        particles = 60, size = 1.0, glow = 2.5,
        spin = 123, pulse = 1.05,
        halos = 5, groundRunes = 2,
    },
    [15] = {
        name = "Lunar",
        rarity = "Epic",
        color = Color3.fromRGB(180, 200, 255),
        color2 = Color3.fromRGB(220, 240, 255),
        accent = Color3.fromRGB(200, 220, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.95, glow = 2.3,
        spin = 92, pulse = 1.85,
        halos = 2, groundRunes = 3,
    },
    [16] = {
        name = "Eclipse",
        rarity = "Mythic",
        color = Color3.fromRGB(60, 30, 100),
        color2 = Color3.fromRGB(255, 120, 60),
        accent = Color3.fromRGB(140, 80, 180),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 2.9,
        spin = 70, pulse = 1.97,
        halos = 4, groundRunes = 2,
    },
    [17] = {
        name = "AuroraBorealis",
        rarity = "Epic",
        color = Color3.fromRGB(60, 255, 180),
        color2 = Color3.fromRGB(120, 180, 255),
        accent = Color3.fromRGB(180, 255, 220),
        rings = 4, beams = 8, spikes = 14,
        particles = 55, size = 0.98, glow = 2.4,
        spin = 113, pulse = 0.82,
        halos = 2, groundRunes = 2,
    },
    [18] = {
        name = "Rainbow",
        rarity = "Rare",
        color = Color3.fromRGB(255, 80, 80),
        color2 = Color3.fromRGB(80, 255, 80),
        accent = Color3.fromRGB(80, 80, 255),
        rings = 3, beams = 6, spikes = 10,
        particles = 45, size = 0.9, glow = 2.2,
        spin = 112, pulse = 1.33,
        halos = 3, groundRunes = 1,
    },
    [19] = {
        name = "Phantom",
        rarity = "Legendary",
        color = Color3.fromRGB(200, 200, 220),
        color2 = Color3.fromRGB(100, 100, 140),
        accent = Color3.fromRGB(160, 160, 200),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 1.0, glow = 2.6,
        spin = 22, pulse = 1.69,
        halos = 4, groundRunes = 2,
    },
    [20] = {
        name = "Chroma",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 100, 200),
        color2 = Color3.fromRGB(100, 200, 255),
        accent = Color3.fromRGB(255, 200, 100),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.1, glow = 3.0,
        spin = 43, pulse = 1.48,
        halos = 5, groundRunes = 1,
    },
    [21] = {
        name = "Matrix",
        rarity = "Epic",
        color = Color3.fromRGB(60, 255, 100),
        color2 = Color3.fromRGB(20, 180, 60),
        accent = Color3.fromRGB(120, 255, 150),
        rings = 4, beams = 8, spikes = 12,
        particles = 55, size = 0.95, glow = 2.4,
        spin = 45, pulse = 1.28,
        halos = 2, groundRunes = 2,
    },
    [22] = {
        name = "Glitch",
        rarity = "Rare",
        color = Color3.fromRGB(255, 60, 180),
        color2 = Color3.fromRGB(60, 255, 200),
        accent = Color3.fromRGB(200, 80, 255),
        rings = 3, beams = 6, spikes = 10,
        particles = 45, size = 0.9, glow = 2.2,
        spin = 127, pulse = 2.2,
        halos = 4, groundRunes = 1,
    },
    [23] = {
        name = "Dream",
        rarity = "Epic",
        color = Color3.fromRGB(200, 160, 255),
        color2 = Color3.fromRGB(255, 200, 240),
        accent = Color3.fromRGB(220, 180, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.95, glow = 2.3,
        spin = 103, pulse = 0.81,
        halos = 3, groundRunes = 2,
    },
    [24] = {
        name = "Reality",
        rarity = "Divine",
        color = Color3.fromRGB(255, 255, 255),
        color2 = Color3.fromRGB(200, 200, 255),
        accent = Color3.fromRGB(255, 240, 240),
        rings = 8, beams = 16, spikes = 24,
        particles = 105, size = 1.15, glow = 3.3,
        spin = 100, pulse = 1.16,
        halos = 3, groundRunes = 3,
    },
    [25] = {
        name = "Time",
        rarity = "Celestial",
        color = Color3.fromRGB(120, 180, 255),
        color2 = Color3.fromRGB(200, 120, 255),
        accent = Color3.fromRGB(160, 200, 255),
        rings = 6, beams = 12, spikes = 18,
        particles = 85, size = 1.08, glow = 2.9,
        spin = 24, pulse = 1.91,
        halos = 4, groundRunes = 3,
    },
    [26] = {
        name = "Space",
        rarity = "Mythic",
        color = Color3.fromRGB(40, 60, 140),
        color2 = Color3.fromRGB(120, 80, 220),
        accent = Color3.fromRGB(80, 100, 180),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 2.8,
        spin = 123, pulse = 1.72,
        halos = 4, groundRunes = 1,
    },
    [27] = {
        name = "Chaos",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 60, 60),
        color2 = Color3.fromRGB(255, 180, 40),
        accent = Color3.fromRGB(255, 100, 80),
        rings = 5, beams = 10, spikes = 16,
        particles = 70, size = 1.0, glow = 2.7,
        spin = 57, pulse = 0.84,
        halos = 5, groundRunes = 3,
    },
    [28] = {
        name = "Order",
        rarity = "Celestial",
        color = Color3.fromRGB(200, 220, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(220, 240, 255),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.1, glow = 3.0,
        spin = 71, pulse = 2.33,
        halos = 4, groundRunes = 1,
    },
    [29] = {
        name = "Divine",
        rarity = "Divine",
        color = Color3.fromRGB(255, 240, 180),
        color2 = Color3.fromRGB(255, 220, 100),
        accent = Color3.fromRGB(255, 255, 220),
        rings = 9, beams = 18, spikes = 26,
        particles = 115, size = 1.2, glow = 3.5,
        spin = 44, pulse = 1.85,
        halos = 5, groundRunes = 2,
    },
    [30] = {
        name = "Olympian",
        rarity = "Divine",
        color = Color3.fromRGB(220, 200, 255),
        color2 = Color3.fromRGB(180, 160, 255),
        accent = Color3.fromRGB(240, 230, 255),
        rings = 8, beams = 16, spikes = 24,
        particles = 105, size = 1.15, glow = 3.3,
        spin = 107, pulse = 2.14,
        halos = 3, groundRunes = 2,
    },
    [31] = {
        name = "Titan",
        rarity = "Legendary",
        color = Color3.fromRGB(160, 120, 80),
        color2 = Color3.fromRGB(220, 180, 120),
        accent = Color3.fromRGB(190, 150, 100),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 1.0, glow = 2.6,
        spin = 107, pulse = 2.0,
        halos = 3, groundRunes = 2,
    },
    [32] = {
        name = "Starfall",
        rarity = "Epic",
        color = Color3.fromRGB(180, 200, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(200, 220, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 55, size = 0.95, glow = 2.4,
        spin = 81, pulse = 1.42,
        halos = 3, groundRunes = 3,
    },
    [33] = {
        name = "Meteor",
        rarity = "Rare",
        color = Color3.fromRGB(255, 140, 60),
        color2 = Color3.fromRGB(255, 80, 40),
        accent = Color3.fromRGB(255, 180, 100),
        rings = 3, beams = 6, spikes = 10,
        particles = 40, size = 0.9, glow = 2.2,
        spin = 110, pulse = 0.88,
        halos = 4, groundRunes = 3,
    },
    [34] = {
        name = "Comet",
        rarity = "Epic",
        color = Color3.fromRGB(120, 200, 255),
        color2 = Color3.fromRGB(200, 240, 255),
        accent = Color3.fromRGB(160, 220, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.95, glow = 2.3,
        spin = 69, pulse = 2.28,
        halos = 5, groundRunes = 3,
    },
    [35] = {
        name = "Phoenix",
        rarity = "Mythic",
        color = Color3.fromRGB(255, 100, 40),
        color2 = Color3.fromRGB(255, 220, 60),
        accent = Color3.fromRGB(255, 140, 60),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 2.9,
        spin = 121, pulse = 1.74,
        halos = 4, groundRunes = 2,
    },
    [36] = {
        name = "Dragon",
        rarity = "Celestial",
        color = Color3.fromRGB(120, 40, 180),
        color2 = Color3.fromRGB(255, 80, 60),
        accent = Color3.fromRGB(180, 60, 200),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.1, glow = 3.1,
        spin = 92, pulse = 1.29,
        halos = 4, groundRunes = 3,
    },
}

--// ---------- GIANT AURA ----------
local giantAuraModel = nil
local giantAuraParts = {}
local giantAuraEmitters = {}

local function clearGiantAura()
    if giantAuraModel then pcall(function() giantAuraModel:Destroy() end) end
    giantAuraModel = nil
    giantAuraParts = {}
    giantAuraEmitters = {}
end

local function giantColor()
    if Config.giantAura.rainbow then
        return Color3.fromHSV((tick() * 0.18) % 1, 0.75, 1)
    end
    return Config.giantAura.color
end

local function giantCylinder(model, radius, thickness, y, rotY, rotX, zRot, col, trans)
    local p = fxPart(model,
        Vector3.new(thickness, radius * 2, radius * 2),
        CFrame.new(0, y, 0) * CFrame.Angles(rotX or 0, rotY or 0, math.rad(90) + (zRot or 0)),
        col, trans, Enum.Material.Neon, Enum.PartType.Cylinder)
    giantAuraParts[#giantAuraParts + 1] = p
    return p
end

local function buildGiantAura()
    clearGiantAura()
    if not Config.giantAura.enabled then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local def = PREMIUM_AURAS[Config.giantAura.selected or 1] or PREMIUM_AURAS[1]
    if not def then return end
    local model = new("Model", { Name = "GiantAuraRNG" }, fxFolder)
    giantAuraModel = model
    local scale = (def.size or 1) * (Config.giantAura.size or 1)
    local col = giantColor()
    local col2 = def.color2
    local accent = def.accent
    local opacity = Config.giantAura.opacity or 0.35

    -- core glow ball
    local core = fxPart(model, Vector3.new(1.1, 1.1, 1.1) * scale,
        CFrame.new(0, 0, 0), col, 0.06, Enum.Material.Neon, Enum.PartType.Ball)
    giantAuraParts[#giantAuraParts + 1] = core
    fxPart(model, Vector3.new(0.6, 0.6, 0.6) * scale,
        CFrame.new(0, 0, 0), Color3.new(1, 1, 1), 0, Enum.Material.Neon, Enum.PartType.Ball)

    -- multiple horizontal rotating rings (video style)
    if Config.giantAura.rings then
        for i = 1, (def.rings or 4) do
            local r = (2 + i * 0.9) * scale
            local y = (i - 2) * 0.7 * scale
            giantCylinder(model, r, 0.08 * scale, y, i * 0.8, 0, 0,
                (i % 2 == 0) and col or col2, opacity + i * 0.04)
            -- secondary tilted ring for depth
            giantCylinder(model, r * 0.85, 0.05 * scale, y, i * 0.5, math.rad(18 + i * 4), 0,
                accent, opacity + 0.2)
        end
    end

    -- halo disk above head (umbrella-like glow from video)
    if Config.giantAura.halos then
        for i = 1, (def.halos or 3) do
            local r = (2.5 + i * 0.8) * scale
            local y = (Config.giantAura.haloHeight or 3.2) * scale + i * 0.3
            giantCylinder(model, r, 0.06 * scale, y, i * 1.1, 0, 0, col2, opacity + 0.15)
            giantCylinder(model, r * 0.7, 0.04 * scale, y + 0.2, -i * 0.9, math.rad(12), 0, accent, opacity + 0.25)
        end
        -- halo dome (sphere flattened)
        local dome = fxPart(model, Vector3.new(3.2, 0.35, 3.2) * scale,
            CFrame.new(0, (Config.giantAura.haloHeight or 3.2) * scale, 0),
            col, 0.55, Enum.Material.Neon, Enum.PartType.Ball)
        giantAuraParts[#giantAuraParts + 1] = dome
    end

    -- ground runes (energy circles on floor from video)
    if Config.giantAura.groundRunes then
        for i = 1, (def.groundRunes or 2) do
            local r = (Config.giantAura.groundRadius or 5) * scale + i * 1.2
            giantCylinder(model, r, 0.06 * scale, -2.85, i * 0.7, 0, 0, col2, opacity + 0.2)
            -- rune spikes around circle
            for j = 1, 8 do
                local a = (j - 1) * math.pi / 4 + i * 0.3
                local dir = Vector3.new(math.cos(a), 0, math.sin(a))
                local len = 0.6 * scale
                local p = fxPart(model, Vector3.new(0.08, 0.08, len) * scale,
                    CFrame.lookAt(dir * r, dir * r + dir), accent, opacity + 0.1,
                    Enum.Material.Neon, Enum.PartType.Block)
                giantAuraParts[#giantAuraParts + 1] = p
            end
        end
    end

    -- energy beams radiating outward
    if Config.giantAura.beams then
        for i = 1, (def.beams or 8) do
            local a = (i - 1) * math.pi * 2 / math.max(def.beams, 1)
            local dir = Vector3.new(math.cos(a), 0.25, math.sin(a))
            local len = (2.8 + (i % 3) * 0.6) * scale
            local mid = dir * (len * 0.5)
            local p = fxPart(model, Vector3.new(0.1, 0.1, len) * scale,
                CFrame.lookAt(mid, mid + dir), col2, opacity, Enum.Material.Neon, Enum.PartType.Block)
            giantAuraParts[#giantAuraParts + 1] = p
            local tip = fxPart(model, Vector3.new(0.24, 0.24, 0.24) * scale,
                CFrame.new(dir * len), accent, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
            giantAuraParts[#giantAuraParts + 1] = tip
        end
    end

    -- spikes
    if Config.giantAura.spikes then
        for i = 1, (def.spikes or 12) do
            local a = (i - 1) * math.pi * 2 / math.max(def.spikes, 1)
            local up = (i % 2 == 0) and 0.55 or -0.4
            local dir = Vector3.new(math.cos(a), up, math.sin(a)).Unit
            local len = (1.4 + (i % 4) * 0.3) * scale
            local mid = dir * (len * 0.5)
            local p = fxPart(model, Vector3.new(0.12, 0.12, len) * scale,
                CFrame.lookAt(mid, mid + dir), (i % 3 == 0) and accent or col2, opacity + 0.1,
                Enum.Material.Neon, Enum.PartType.Block)
            giantAuraParts[#giantAuraParts + 1] = p
        end
    end

    -- floating particles
    if Config.giantAura.particles then
        local em = new("ParticleEmitter", {
            Name = "GiantAuraParticles",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col2),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.3 * scale),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(1.2, 2.6),
            Speed = NumberRange.new(1, 5),
            SpreadAngle = Vector2.new(180, 180),
            Acceleration = Vector3.new(0, 1.2, 0),
            Rate = def.particles or 60,
            LightEmission = 1,
            RotSpeed = NumberRange.new(-90, 90),
        }, core)
        giantAuraEmitters[#giantAuraEmitters + 1] = em
    end

    if Config.giantAura.glow then
        new("PointLight", { Brightness = (def.glow or 1) * 3, Range = 25 * scale, Color = col }, core)
        new("Highlight", { FillColor = col, OutlineColor = col2, FillTransparency = 0.6, OutlineTransparency = 0.3 }, model)
    end
end

local function updateGiantAura(dt)
    if not Config.giantAura.enabled then
        clearGiantAura()
        return
    end
    if not giantAuraModel then buildGiantAura() end
    if not giantAuraModel then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local t = tick()
    local col = giantColor()
    local def = PREMIUM_AURAS[Config.giantAura.selected or 1] or PREMIUM_AURAS[1]
    local scale = def and ((def.size or 1) * (Config.giantAura.size or 1)) or 1
    local spin = math.rad(Config.giantAura.spin or 45) * dt
    local pulse = Config.giantAura.pulse and (1 + math.sin(t * (def and def.pulse or 1.5) * 2) * 0.06) or 1
    giantAuraModel:PivotTo(root.CFrame * CFrame.Angles(0, t * spin, 0) * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0))
    for _, p in ipairs(giantAuraParts) do
        if p and p.Parent then
            if Config.giantAura.rainbow then p.Color = col end
            local s = p.Size
            if Config.giantAura.pulse and p.Name ~= "GiantCore" then
                p.Size = Vector3.new(s.X * pulse, s.Y * pulse, s.Z * pulse)
            end
        end
    end
    for _, em in ipairs(giantAuraEmitters) do
        if em and em.Parent then em.Color = ColorSequence.new(col, def and def.color2 or col) end
    end
end

--// ---------- SATURN ORB V2 (like video 1) ----------
local saturnOrbModel = nil
local saturnParts = {}

local function clearSaturnOrb()
    if saturnOrbModel then pcall(function() saturnOrbModel:Destroy() end) end
    saturnOrbModel = nil
    saturnParts = {}
end

local function buildSaturnOrb()
    clearSaturnOrb()
    if not Config.saturnOrb.enabled then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local model = new("Model", { Name = "SaturnOrbV2" }, fxFolder)
    saturnOrbModel = model
    local col = Config.saturnOrb.color
    local col2 = Config.saturnOrb.color2
    local s = Config.saturnOrb.size or 1
    local tilt = math.rad(Config.saturnOrb.tilt or 24)

    -- bright core
    local core = fxPart(model, Vector3.new(1.2, 1.2, 1.2) * s, CFrame.new(0, 0, 0),
        col, 0.02, Enum.Material.Neon, Enum.PartType.Ball)
    saturnParts[#saturnParts + 1] = core
    local inner = fxPart(model, Vector3.new(0.7, 0.7, 0.7) * s, CFrame.new(0, 0, 0),
        Color3.new(1, 1, 1), 0, Enum.Material.Neon, Enum.PartType.Ball)
    saturnParts[#saturnParts + 1] = inner

    -- tilted Saturn rings (multiple layered discs)
    for i = 1, 5 do
        local r = (2.2 + i * 0.55) * s
        local ring = fxPart(model, Vector3.new(0.05, r * 2, r * 2) * s,
            CFrame.new(0, 0, 0) * CFrame.Angles(tilt, i * 0.6, math.rad(90)),
            (i % 2 == 0) and col2 or col, 0.2 + i * 0.08, Enum.Material.Neon, Enum.PartType.Cylinder)
        saturnParts[#saturnParts + 1] = ring
    end

    -- orbiting sparks around ring
    for i = 1, 8 do
        local a = (i - 1) * math.pi / 4
        local dir = Vector3.new(math.cos(a), 0.2, math.sin(a))
        local len = 3.2 * s
        local p = fxPart(model, Vector3.new(0.12, 0.12, 0.12) * s,
            CFrame.new(dir * len), col2, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
        saturnParts[#saturnParts + 1] = p
    end

    if Config.saturnOrb.particles then
        new("ParticleEmitter", {
            Name = "SaturnSparks",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col2),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25 * s), NumberSequenceKeypoint.new(1, 0) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) }),
            Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(1, 4),
            SpreadAngle = Vector2.new(180, 180), Rate = 30, LightEmission = 1,
        }, core)
    end
    if Config.saturnOrb.glow then
        new("PointLight", { Brightness = 3, Range = 20 * s, Color = col }, core)
        new("Highlight", { FillColor = col, OutlineColor = col2, FillTransparency = 0.5, OutlineTransparency = 0.2 }, model)
    end
end

local function updateSaturnOrb(dt)
    if not Config.saturnOrb.enabled then clearSaturnOrb(); return end
    if not saturnOrbModel then buildSaturnOrb() end
    if not saturnOrbModel then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local t = tick()
    -- position above head like video
    saturnOrbModel:PivotTo(root.CFrame * CFrame.new(0, 4.5 * (Config.saturnOrb.size or 1), 0)
        * CFrame.Angles(0, t * math.rad(Config.saturnOrb.spin or 60), 0))
end

--// ---------- WEATHER SHADER V2 (rain wet-gloss + snow accumulation) ----------
local weatherShaderFolder = nil
local puddleParts = {}

local function clearWeatherShader()
    if weatherShaderFolder then pcall(function() weatherShaderFolder:Destroy() end) end
    weatherShaderFolder = nil
    puddleParts = {}
end

local function buildWeatherShader()
    clearWeatherShader()
    if not Config.weatherShader.enabled then return end
    weatherShaderFolder = new("Folder", { Name = "BenchWeatherShader" }, fxFolder)
    local folder = weatherShaderFolder
    local gloss = math.clamp(Config.weatherShader.wetGloss or 0.7, 0, 1)
    -- reflective puddles scattered around camera
    for i = 1, 12 do
        local a = (i - 1) * math.pi / 6
        local r = 8 + (i % 4) * 4
        local p = new("Part", {
            Name = "WetPuddle" .. i,
            Size = Vector3.new(3 + (i % 3), 0.02, 3 + (i % 2)),
            CFrame = CFrame.new(math.cos(a) * r, 0.02, math.sin(a) * r),
            Transparency = 0.9 - gloss * 0.55,
            Anchored = true, CanCollide = false, CastShadow = false,
            Material = Enum.Material.Glass,
            Color = Config.weatherShader.reflectColor or Color3.fromRGB(150, 180, 255),
        }, folder)
        puddleParts[#puddleParts + 1] = p
        if Config.weatherShader.sparkle then
            new("ParticleEmitter", {
                Name = "PuddleSparkle",
                Texture = "rbxasset://textures/particles/sparkles_main.dds",
                Color = ColorSequence.new(Color3.new(1, 1, 1), Config.weatherShader.reflectColor),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0) }),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
                Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(0.2, 1),
                SpreadAngle = Vector2.new(180, 180), Rate = Config.weatherShader.puddleRate or 20,
                LightEmission = 1,
            }, p)
        end
    end
    -- snow accumulation layer (white translucent ground patches)
    if Config.weather.snowAccum then
        for i = 1, 8 do
            local a = (i - 1) * math.pi / 4
            local r = 6 + i * 2
            local p = new("Part", {
                Name = "SnowPatch" .. i,
                Size = Vector3.new(4, 0.03, 4),
                CFrame = CFrame.new(math.cos(a) * r, 0.03, math.sin(a) * r),
                Transparency = 1 - math.clamp(Config.weatherShader.snowAccum or 0.5, 0, 1) * 0.7,
                Anchored = true, CanCollide = false, CastShadow = false,
                Material = Enum.Material.Snow, Color = Color3.new(1, 1, 1),
            }, folder)
            puddleParts[#puddleParts + 1] = p
        end
    end
end

local function updateWeatherShader(dt)
    if not Config.weatherShader.enabled then clearWeatherShader(); return end
    if not weatherShaderFolder then buildWeatherShader() end
    if not weatherShaderFolder then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.CFrame.Position
    for _, p in ipairs(puddleParts) do
        if p and p.Parent then
            local ox = tonumber(p:GetAttribute("ox")) or 0
            local oz = tonumber(p:GetAttribute("oz")) or 0
            p.CFrame = CFrame.new(pos.X + ox, 0.02, pos.Z + oz)
        end
    end
end

--// ---------- MINECRAFT FOG V2 (animated layered volumetric-style) ----------
local mcFogFolder = nil
local mcFogParts = {}

local function clearMcFogV2()
    if mcFogFolder then pcall(function() mcFogFolder:Destroy() end) end
    mcFogFolder = nil
    mcFogParts = {}
end

local function buildMcFogV2()
    clearMcFogV2()
    if not Config.mcFogV2.enabled then return end
    mcFogFolder = new("Folder", { Name = "BenchMcFogV2" }, fxFolder)
    local folder = mcFogFolder
    local col = Config.mcFogV2.color
    local layers = math.clamp(Config.mcFogV2.layers or 3, 1, 6)
    for i = 1, layers do
        local part = new("Part", {
            Name = "McFogLayer" .. i,
            Size = Vector3.new(160, 0.5, 160),
            Transparency = 1,
            Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            CastShadow = false,
        }, folder)
        local em = new("ParticleEmitter", {
            Name = "McFogVolume" .. i,
            Texture = "rbxasset://textures/particles/smoke_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1, 1, 1), 0.35)),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 8 + i * 2),
                NumberSequenceKeypoint.new(0.5, 12 + i * 3),
                NumberSequenceKeypoint.new(1, 16 + i * 4),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.92),
                NumberSequenceKeypoint.new(0.5, 0.82),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(6, 12), Speed = NumberRange.new(0.3, 1.5),
            SpreadAngle = Vector2.new(180, 180),
            Acceleration = Vector3.new(0.2, 0.1, 0.2),
            Rate = 40 * math.clamp(Config.mcFogV2.density or 0.5, 0, 1),
            LightEmission = 0.2, LightInfluence = 0.8,
            RotSpeed = NumberRange.new(-10, 10),
            EmissionDirection = Enum.NormalId.Top,
        }, part)
        part:SetAttribute("layer", i)
        mcFogParts[#mcFogParts + 1] = part
    end
    -- apply lighting fog too
    pcall(function()
        Lighting.FogColor = col
        Lighting.FogStart = Config.mcFogV2.start or 10
        Lighting.FogEnd = 200
    end)
end

local function updateMcFogV2(dt)
    if not Config.mcFogV2.enabled then clearMcFogV2(); return end
    if not mcFogParts or #mcFogParts == 0 then buildMcFogV2() end
    if not mcFogFolder then return end
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local base = (root and root.Position) or (cam and cam.CFrame.Position) or Vector3.new(0, 0, 0)
    local t = tick()
    local speed = Config.mcFogV2.flowSpeed or 1
    for _, part in ipairs(mcFogParts) do
        if part and part.Parent then
            local layer = tonumber(part:GetAttribute("layer")) or 1
            local y = base.Y - 2 + (Config.mcFogV2.height or 8) * (layer / math.max(#mcFogParts, 1))
            local driftX = Config.mcFogV2.animate and math.sin(t * 0.2 * speed + layer) * 3 or 0
            local driftZ = Config.mcFogV2.animate and math.cos(t * 0.15 * speed + layer) * 3 or 0
            part.CFrame = CFrame.new(base.X + driftX, y, base.Z + driftZ)
            local em = part:FindFirstChildOfClass("ParticleEmitter")
            if em then
                em.Color = ColorSequence.new(Config.mcFogV2.color,
                    Config.mcFogV2.color:Lerp(Color3.new(1, 1, 1), 0.35))
                em.Rate = 40 * math.clamp(Config.mcFogV2.density or 0.5, 0, 1)
            end
        end
    end
end

--// ---------- UI ----------
local megaPage = pages.aura or pages.cosmetic
section(megaPage, "GIANT AURA RNG (video style)")
local auraNames16 = {}
for _, d in ipairs(PREMIUM_AURAS) do auraNames16[#auraNames16 + 1] = d.name .. " [" .. d.rarity .. "]" end
cycleRow(megaPage, "Premium aura", auraNames16, Config.giantAura.selected, function(i)
    Config.giantAura.selected = i
    clearGiantAura()
end)
toggleRow(megaPage, "Giant aura enable", Config.giantAura.enabled, function(v)
    Config.giantAura.enabled = v
    if v then buildGiantAura() else clearGiantAura() end
end)
colorPicker(megaPage, "Aura color", Config.giantAura, "color", function() clearGiantAura() end)
toggleRow(megaPage, "Rainbow", Config.giantAura.rainbow, function(v) Config.giantAura.rainbow = v end)
sliderRow(megaPage, "Aura size", 0.5, 3, Config.giantAura.size, "x", function(v) Config.giantAura.size = v end)
sliderRow(megaPage, "Spin", 0, 360, Config.giantAura.spin, " deg/s", function(v) Config.giantAura.spin = v end)
sliderRow(megaPage, "Halo height", 1, 8, Config.giantAura.haloHeight, " stud", function(v) Config.giantAura.haloHeight = v end)
sliderRow(megaPage, "Ground radius", 2, 12, Config.giantAura.groundRadius, " stud", function(v) Config.giantAura.groundRadius = v end)
sliderRow(megaPage, "Opacity", 0.05, 0.9, Config.giantAura.opacity, "", function(v) Config.giantAura.opacity = v; clearGiantAura() end)
toggleRow(megaPage, "Rings", Config.giantAura.rings, function(v) Config.giantAura.rings = v; clearGiantAura() end)
toggleRow(megaPage, "Halos", Config.giantAura.halos, function(v) Config.giantAura.halos = v; clearGiantAura() end)
toggleRow(megaPage, "Ground runes", Config.giantAura.groundRunes, function(v) Config.giantAura.groundRunes = v; clearGiantAura() end)
toggleRow(megaPage, "Beams", Config.giantAura.beams, function(v) Config.giantAura.beams = v; clearGiantAura() end)
toggleRow(megaPage, "Spikes", Config.giantAura.spikes, function(v) Config.giantAura.spikes = v; clearGiantAura() end)
toggleRow(megaPage, "Particles", Config.giantAura.particles, function(v) Config.giantAura.particles = v; clearGiantAura() end)
toggleRow(megaPage, "Glow", Config.giantAura.glow, function(v) Config.giantAura.glow = v; clearGiantAura() end)
toggleRow(megaPage, "Pulse", Config.giantAura.pulse, function(v) Config.giantAura.pulse = v end)
note(megaPage, "36 premium aura RNG: Celestial, Equinox, Solstice, Galaxy, Nebula, Void, Supernova, Blackhole, Eternal...", 34)

section(megaPage, "SATURN ORB V2 (video style)")
toggleRow(megaPage, "Saturn orb", Config.saturnOrb.enabled, function(v)
    Config.saturnOrb.enabled = v
    if v then buildSaturnOrb() else clearSaturnOrb() end
end)
colorPicker(megaPage, "Orb color", Config.saturnOrb, "color", function() clearSaturnOrb() end)
colorPicker(megaPage, "Orb color 2", Config.saturnOrb, "color2", function() clearSaturnOrb() end)
sliderRow(megaPage, "Orb size", 0.4, 3, Config.saturnOrb.size, "x", function(v) Config.saturnOrb.size = v; clearSaturnOrb() end)
sliderRow(megaPage, "Orb spin", 0, 360, Config.saturnOrb.spin, " deg/s", function(v) Config.saturnOrb.spin = v end)
sliderRow(megaPage, "Ring tilt", -80, 80, Config.saturnOrb.tilt, " deg", function(v) Config.saturnOrb.tilt = v; clearSaturnOrb() end)
toggleRow(megaPage, "Orb particles", Config.saturnOrb.particles, function(v) Config.saturnOrb.particles = v; clearSaturnOrb() end)
toggleRow(megaPage, "Orb glow", Config.saturnOrb.glow, function(v) Config.saturnOrb.glow = v; clearSaturnOrb() end)

local renderMega = pages.render or pages.gui
section(renderMega, "WEATHER SHADER V2 (wet gloss)")
toggleRow(renderMega, "Weather shader", Config.weatherShader.enabled, function(v)
    Config.weatherShader.enabled = v
    if v then buildWeatherShader() else clearWeatherShader() end
end)
sliderRow(renderMega, "Wet gloss", 0, 1, Config.weatherShader.wetGloss, "", function(v)
    Config.weatherShader.wetGloss = v; clearWeatherShader()
end)
colorPicker(renderMega, "Reflect color", Config.weatherShader, "reflectColor", function() clearWeatherShader() end)
sliderRow(renderMega, "Puddle rate", 0, 60, Config.weatherShader.puddleRate, "", function(v)
    Config.weatherShader.puddleRate = v; clearWeatherShader()
end)
toggleRow(renderMega, "Snow accumulation", Config.weatherShader.snowAccum, function(v)
    Config.weatherShader.snowAccum = v; clearWeatherShader()
end)
toggleRow(renderMega, "Puddle sparkle", Config.weatherShader.sparkle, function(v)
    Config.weatherShader.sparkle = v; clearWeatherShader()
end)

section(renderMega, "MINECRAFT FOG V2 (animated)")
toggleRow(renderMega, "MC fog V2", Config.mcFogV2.enabled, function(v)
    Config.mcFogV2.enabled = v
    if v then buildMcFogV2() else clearMcFogV2() end
end)
colorPicker(renderMega, "Fog V2 color", Config.mcFogV2, "color", function() clearMcFogV2() end)
sliderRow(renderMega, "Fog V2 density", 0, 1, Config.mcFogV2.density, "", function(v) Config.mcFogV2.density = v end)
sliderRow(renderMega, "Fog V2 start", 0, 100, Config.mcFogV2.start, " stud", function(v) Config.mcFogV2.start = v end)
sliderRow(renderMega, "Fog V2 height", 1, 30, Config.mcFogV2.height, " stud", function(v) Config.mcFogV2.height = v end)
sliderRow(renderMega, "Fog V2 haze", 0, 1, Config.mcFogV2.haze, "", function(v) Config.mcFogV2.haze = v end)
sliderRow(renderMega, "Fog layers", 1, 6, Config.mcFogV2.layers, "", function(v) Config.mcFogV2.layers = v; clearMcFogV2() end)
toggleRow(renderMega, "Fog animate", Config.mcFogV2.animate, function(v) Config.mcFogV2.animate = v end)
sliderRow(renderMega, "Flow speed", 0.1, 3, Config.mcFogV2.flowSpeed, "x", function(v) Config.mcFogV2.flowSpeed = v end)

local _origUpdateExpansion16 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion16 then pcall(_origUpdateExpansion16, dt) end
    updateGiantAura(dt)
    updateSaturnOrb(dt)
    updateWeatherShader(dt)
    updateMcFogV2(dt)
end

    print("Expansion 16 loaded: 36 premium auras, Saturn orb, weather shader, MC fog V2")
end

--// ============================================================
--// EXPANSION 17: GIANT AURA RNG V2 + SATURN ORB V3 + WEATHER SHADER V3 + MC FOG V3
--// ============================================================

function initExpansion17()
local PREMIUM_AURAS_V2 = {
    [1] = {
        name = "Celestial",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 215, 100),
        color2 = Color3.fromRGB(255, 120, 200),
        accent = Color3.fromRGB(255, 255, 180),
        rings = 5, beams = 10, spikes = 16,
        particles = 80, size = 1.0, glow = 2.8,
        spin = 25, pulse = 1.65,
        halos = 5, groundRunes = 2,
    },
    [2] = {
        name = "Equinox",
        rarity = "Mythic",
        color = Color3.fromRGB(120, 255, 180),
        color2 = Color3.fromRGB(255, 100, 200),
        accent = Color3.fromRGB(200, 255, 220),
        rings = 6, beams = 12, spikes = 20,
        particles = 90, size = 1.05, glow = 3.0,
        spin = 31, pulse = 1.59,
        halos = 4, groundRunes = 2,
    },
    [3] = {
        name = "Solstice",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 140, 60),
        color2 = Color3.fromRGB(255, 240, 120),
        accent = Color3.fromRGB(255, 200, 80),
        rings = 5, beams = 10, spikes = 16,
        particles = 75, size = 1.0, glow = 2.8,
        spin = 26, pulse = 0.96,
        halos = 4, groundRunes = 2,
    },
    [4] = {
        name = "Aurora",
        rarity = "Epic",
        color = Color3.fromRGB(80, 255, 200),
        color2 = Color3.fromRGB(160, 100, 255),
        accent = Color3.fromRGB(200, 255, 240),
        rings = 4, beams = 8, spikes = 12,
        particles = 60, size = 0.95, glow = 2.4,
        spin = 81, pulse = 1.56,
        halos = 3, groundRunes = 4,
    },
    [5] = {
        name = "Galaxy",
        rarity = "Legendary",
        color = Color3.fromRGB(100, 80, 220),
        color2 = Color3.fromRGB(220, 100, 255),
        accent = Color3.fromRGB(180, 180, 255),
        rings = 7, beams = 14, spikes = 24,
        particles = 100, size = 1.1, glow = 3.2,
        spin = 128, pulse = 2.03,
        halos = 3, groundRunes = 2,
    },
    [6] = {
        name = "Nebula",
        rarity = "Mythic",
        color = Color3.fromRGB(180, 60, 220),
        color2 = Color3.fromRGB(255, 120, 180),
        accent = Color3.fromRGB(220, 160, 255),
        rings = 6, beams = 12, spikes = 18,
        particles = 85, size = 1.05, glow = 3.0,
        spin = 132, pulse = 0.81,
        halos = 6, groundRunes = 4,
    },
    [7] = {
        name = "Starlight",
        rarity = "Rare",
        color = Color3.fromRGB(200, 220, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(180, 200, 255),
        rings = 4, beams = 6, spikes = 10,
        particles = 50, size = 0.9, glow = 2.2,
        spin = 120, pulse = 0.91,
        halos = 6, groundRunes = 4,
    },
    [8] = {
        name = "Cosmic",
        rarity = "Celestial",
        color = Color3.fromRGB(90, 120, 255),
        color2 = Color3.fromRGB(200, 80, 255),
        accent = Color3.fromRGB(140, 180, 255),
        rings = 8, beams = 16, spikes = 28,
        particles = 110, size = 1.15, glow = 3.4,
        spin = 20, pulse = 2.68,
        halos = 5, groundRunes = 4,
    },
    [9] = {
        name = "Eternal",
        rarity = "Divine",
        color = Color3.fromRGB(255, 230, 150),
        color2 = Color3.fromRGB(255, 180, 80),
        accent = Color3.fromRGB(255, 255, 200),
        rings = 9, beams = 18, spikes = 32,
        particles = 120, size = 1.2, glow = 3.6,
        spin = 24, pulse = 2.0,
        halos = 3, groundRunes = 4,
    },
    [10] = {
        name = "Infinity",
        rarity = "Mythic",
        color = Color3.fromRGB(120, 255, 255),
        color2 = Color3.fromRGB(255, 120, 255),
        accent = Color3.fromRGB(200, 255, 255),
        rings = 7, beams = 14, spikes = 22,
        particles = 95, size = 1.1, glow = 3.2,
        spin = 108, pulse = 1.75,
        halos = 6, groundRunes = 2,
    },
    [11] = {
        name = "Void",
        rarity = "Legendary",
        color = Color3.fromRGB(30, 20, 60),
        color2 = Color3.fromRGB(120, 60, 200),
        accent = Color3.fromRGB(80, 40, 140),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 3.0,
        spin = 29, pulse = 2.78,
        halos = 3, groundRunes = 4,
    },
    [12] = {
        name = "Supernova",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 200, 100),
        color2 = Color3.fromRGB(255, 80, 120),
        accent = Color3.fromRGB(255, 240, 180),
        rings = 8, beams = 16, spikes = 26,
        particles = 105, size = 1.12, glow = 3.4,
        spin = 60, pulse = 2.31,
        halos = 5, groundRunes = 4,
    },
    [13] = {
        name = "Blackhole",
        rarity = "Divine",
        color = Color3.fromRGB(20, 10, 40),
        color2 = Color3.fromRGB(180, 80, 255),
        accent = Color3.fromRGB(100, 50, 160),
        rings = 9, beams = 18, spikes = 32,
        particles = 125, size = 1.25, glow = 3.8,
        spin = 43, pulse = 2.27,
        halos = 5, groundRunes = 3,
    },
    [14] = {
        name = "Solar",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 160, 40),
        color2 = Color3.fromRGB(255, 80, 20),
        accent = Color3.fromRGB(255, 220, 100),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 3.0,
        spin = 90, pulse = 2.26,
        halos = 3, groundRunes = 3,
    },
    [15] = {
        name = "Lunar",
        rarity = "Epic",
        color = Color3.fromRGB(180, 200, 255),
        color2 = Color3.fromRGB(220, 240, 255),
        accent = Color3.fromRGB(200, 220, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 1.0, glow = 2.6,
        spin = 104, pulse = 1.98,
        halos = 4, groundRunes = 2,
    },
    [16] = {
        name = "Eclipse",
        rarity = "Mythic",
        color = Color3.fromRGB(60, 30, 100),
        color2 = Color3.fromRGB(255, 120, 60),
        accent = Color3.fromRGB(140, 80, 180),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.08, glow = 3.1,
        spin = 135, pulse = 2.64,
        halos = 5, groundRunes = 3,
    },
    [17] = {
        name = "AuroraBorealis",
        rarity = "Epic",
        color = Color3.fromRGB(60, 255, 180),
        color2 = Color3.fromRGB(120, 180, 255),
        accent = Color3.fromRGB(180, 255, 220),
        rings = 5, beams = 10, spikes = 16,
        particles = 70, size = 1.0, glow = 2.7,
        spin = 66, pulse = 1.65,
        halos = 6, groundRunes = 2,
    },
    [18] = {
        name = "Rainbow",
        rarity = "Rare",
        color = Color3.fromRGB(255, 80, 80),
        color2 = Color3.fromRGB(80, 255, 80),
        accent = Color3.fromRGB(80, 80, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 55, size = 0.92, glow = 2.4,
        spin = 70, pulse = 1.41,
        halos = 3, groundRunes = 3,
    },
    [19] = {
        name = "Phantom",
        rarity = "Legendary",
        color = Color3.fromRGB(200, 200, 220),
        color2 = Color3.fromRGB(100, 100, 140),
        accent = Color3.fromRGB(160, 160, 200),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.02, glow = 2.9,
        spin = 84, pulse = 1.22,
        halos = 3, groundRunes = 2,
    },
    [20] = {
        name = "Chroma",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 100, 200),
        color2 = Color3.fromRGB(100, 200, 255),
        accent = Color3.fromRGB(255, 200, 100),
        rings = 8, beams = 16, spikes = 24,
        particles = 100, size = 1.12, glow = 3.3,
        spin = 110, pulse = 2.76,
        halos = 4, groundRunes = 4,
    },
    [21] = {
        name = "Matrix",
        rarity = "Epic",
        color = Color3.fromRGB(60, 255, 100),
        color2 = Color3.fromRGB(20, 180, 60),
        accent = Color3.fromRGB(120, 255, 150),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 1.0, glow = 2.7,
        spin = 81, pulse = 1.81,
        halos = 6, groundRunes = 3,
    },
    [22] = {
        name = "Glitch",
        rarity = "Rare",
        color = Color3.fromRGB(255, 60, 180),
        color2 = Color3.fromRGB(60, 255, 200),
        accent = Color3.fromRGB(200, 80, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 55, size = 0.92, glow = 2.4,
        spin = 104, pulse = 1.17,
        halos = 3, groundRunes = 3,
    },
    [23] = {
        name = "Dream",
        rarity = "Epic",
        color = Color3.fromRGB(200, 160, 255),
        color2 = Color3.fromRGB(255, 200, 240),
        accent = Color3.fromRGB(220, 180, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 60, size = 0.98, glow = 2.5,
        spin = 144, pulse = 1.84,
        halos = 5, groundRunes = 2,
    },
    [24] = {
        name = "Reality",
        rarity = "Divine",
        color = Color3.fromRGB(255, 255, 255),
        color2 = Color3.fromRGB(200, 200, 255),
        accent = Color3.fromRGB(255, 240, 240),
        rings = 9, beams = 18, spikes = 32,
        particles = 115, size = 1.2, glow = 3.5,
        spin = 68, pulse = 2.11,
        halos = 6, groundRunes = 3,
    },
    [25] = {
        name = "Time",
        rarity = "Celestial",
        color = Color3.fromRGB(120, 180, 255),
        color2 = Color3.fromRGB(200, 120, 255),
        accent = Color3.fromRGB(160, 200, 255),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.1, glow = 3.1,
        spin = 64, pulse = 1.06,
        halos = 6, groundRunes = 2,
    },
    [26] = {
        name = "Space",
        rarity = "Mythic",
        color = Color3.fromRGB(40, 60, 140),
        color2 = Color3.fromRGB(120, 80, 220),
        accent = Color3.fromRGB(80, 100, 180),
        rings = 7, beams = 14, spikes = 20,
        particles = 85, size = 1.08, glow = 3.0,
        spin = 129, pulse = 1.76,
        halos = 3, groundRunes = 2,
    },
    [27] = {
        name = "Chaos",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 60, 60),
        color2 = Color3.fromRGB(255, 180, 40),
        accent = Color3.fromRGB(255, 100, 80),
        rings = 6, beams = 12, spikes = 20,
        particles = 85, size = 1.05, glow = 3.0,
        spin = 33, pulse = 2.18,
        halos = 5, groundRunes = 4,
    },
    [28] = {
        name = "Order",
        rarity = "Celestial",
        color = Color3.fromRGB(200, 220, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(220, 240, 255),
        rings = 8, beams = 16, spikes = 24,
        particles = 95, size = 1.12, glow = 3.2,
        spin = 119, pulse = 2.65,
        halos = 6, groundRunes = 4,
    },
    [29] = {
        name = "Divine",
        rarity = "Divine",
        color = Color3.fromRGB(255, 240, 180),
        color2 = Color3.fromRGB(255, 220, 100),
        accent = Color3.fromRGB(255, 255, 220),
        rings = 10, beams = 20, spikes = 34,
        particles = 130, size = 1.3, glow = 3.8,
        spin = 107, pulse = 1.31,
        halos = 5, groundRunes = 4,
    },
    [30] = {
        name = "Olympian",
        rarity = "Divine",
        color = Color3.fromRGB(220, 200, 255),
        color2 = Color3.fromRGB(180, 160, 255),
        accent = Color3.fromRGB(240, 230, 255),
        rings = 9, beams = 18, spikes = 28,
        particles = 110, size = 1.18, glow = 3.5,
        spin = 98, pulse = 2.54,
        halos = 5, groundRunes = 3,
    },
    [31] = {
        name = "Titan",
        rarity = "Legendary",
        color = Color3.fromRGB(160, 120, 80),
        color2 = Color3.fromRGB(220, 180, 120),
        accent = Color3.fromRGB(190, 150, 100),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.02, glow = 2.8,
        spin = 97, pulse = 2.02,
        halos = 6, groundRunes = 4,
    },
    [32] = {
        name = "Starfall",
        rarity = "Epic",
        color = Color3.fromRGB(180, 200, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(200, 220, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 0.98, glow = 2.5,
        spin = 55, pulse = 0.86,
        halos = 4, groundRunes = 2,
    },
    [33] = {
        name = "Meteor",
        rarity = "Rare",
        color = Color3.fromRGB(255, 140, 60),
        color2 = Color3.fromRGB(255, 80, 40),
        accent = Color3.fromRGB(255, 180, 100),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.92, glow = 2.3,
        spin = 136, pulse = 1.48,
        halos = 4, groundRunes = 3,
    },
    [34] = {
        name = "Comet",
        rarity = "Epic",
        color = Color3.fromRGB(120, 200, 255),
        color2 = Color3.fromRGB(200, 240, 255),
        accent = Color3.fromRGB(160, 220, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 60, size = 0.98, glow = 2.5,
        spin = 87, pulse = 1.67,
        halos = 5, groundRunes = 3,
    },
    [35] = {
        name = "Phoenix",
        rarity = "Mythic",
        color = Color3.fromRGB(255, 100, 40),
        color2 = Color3.fromRGB(255, 220, 60),
        accent = Color3.fromRGB(255, 140, 60),
        rings = 7, beams = 14, spikes = 20,
        particles = 85, size = 1.08, glow = 3.1,
        spin = 128, pulse = 1.62,
        halos = 6, groundRunes = 2,
    },
    [36] = {
        name = "Dragon",
        rarity = "Celestial",
        color = Color3.fromRGB(120, 40, 180),
        color2 = Color3.fromRGB(255, 80, 60),
        accent = Color3.fromRGB(180, 60, 200),
        rings = 8, beams = 16, spikes = 24,
        particles = 95, size = 1.12, glow = 3.3,
        spin = 21, pulse = 2.63,
        halos = 4, groundRunes = 2,
    },
    [37] = {
        name = "NeonPulse",
        rarity = "Epic",
        color = Color3.fromRGB(0, 255, 255),
        color2 = Color3.fromRGB(255, 0, 255),
        accent = Color3.fromRGB(255, 255, 0),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.0, glow = 2.9,
        spin = 92, pulse = 0.81,
        halos = 4, groundRunes = 4,
    },
    [38] = {
        name = "FrostBite",
        rarity = "Rare",
        color = Color3.fromRGB(200, 240, 255),
        color2 = Color3.fromRGB(100, 200, 255),
        accent = Color3.fromRGB(150, 220, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.95, glow = 2.3,
        spin = 20, pulse = 1.77,
        halos = 6, groundRunes = 4,
    },
    [39] = {
        name = "Inferno",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 80, 0),
        color2 = Color3.fromRGB(255, 200, 0),
        accent = Color3.fromRGB(255, 100, 40),
        rings = 7, beams = 14, spikes = 20,
        particles = 85, size = 1.08, glow = 3.1,
        spin = 55, pulse = 1.69,
        halos = 3, groundRunes = 3,
    },
    [40] = {
        name = "Shadow",
        rarity = "Mythic",
        color = Color3.fromRGB(40, 40, 60),
        color2 = Color3.fromRGB(120, 80, 255),
        accent = Color3.fromRGB(60, 40, 120),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.05, glow = 3.0,
        spin = 29, pulse = 1.52,
        halos = 4, groundRunes = 2,
    },
    [41] = {
        name = "Prism",
        rarity = "Rare",
        color = Color3.fromRGB(255, 0, 0),
        color2 = Color3.fromRGB(0, 255, 0),
        accent = Color3.fromRGB(0, 0, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.95, glow = 2.4,
        spin = 84, pulse = 2.61,
        halos = 4, groundRunes = 4,
    },
}

--// ============================================================
--// EXPANSION 17: GIANT AURA RNG V2 + SATURN ORB V3 + WEATHER SHADER V3 + MC FOG V3
--// Video-accurate visuals: concentric rings, umbrella halo, ground runes, tilted orb, wet-gloss rain
--// ============================================================

Config.giantAuraV2 = Config.giantAuraV2 or {
    enabled = true, selected = 1, size = 1, spin = 45,
    rainbow = false, color = Color3.fromRGB(190, 90, 255),
    rings = true, halos = true, groundRunes = true, beams = true,
    spikes = true, particles = true, glow = true, pulse = true,
    haloHeight = 3.4, groundRadius = 6, opacity = 0.3,
    ringCount = 6, haloCount = 4, beamCount = 16,
}
Config.saturnOrbV3 = Config.saturnOrbV3 or {
    enabled = true, color = Color3.fromRGB(120, 200, 255),
    color2 = Color3.fromRGB(255, 255, 255), size = 1,
    spin = 70, tilt = 28, particles = true, glow = true,
    ringLayers = 8, coreBrightness = 6,
}
Config.weatherShaderV3 = Config.weatherShaderV3 or {
    enabled = true, wetGloss = 0.8, reflectColor = Color3.fromRGB(150, 180, 255),
    puddleRate = 30, snowAccum = 0.6, sparkle = true,
    puddleCount = 20, reflectIntensity = 1.2,
}
Config.mcFogV3 = Config.mcFogV3 or {
    enabled = true, color = Color3.fromRGB(130, 150, 190),
    density = 0.55, start = 8, height = 10, haze = 0.7,
    animate = true, flowSpeed = 1.2, layers = 4,
}

local PREMIUM_AURAS_V2 = {
    [1] = {
        name = "Celestial",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 215, 100),
        color2 = Color3.fromRGB(255, 120, 200),
        accent = Color3.fromRGB(255, 255, 180),
        rings = 5, beams = 10, spikes = 16,
        particles = 80, size = 1.0, glow = 2.8,
        spin = 25, pulse = 1.65,
        halos = 5, groundRunes = 2,
    },
    [2] = {
        name = "Equinox",
        rarity = "Mythic",
        color = Color3.fromRGB(120, 255, 180),
        color2 = Color3.fromRGB(255, 100, 200),
        accent = Color3.fromRGB(200, 255, 220),
        rings = 6, beams = 12, spikes = 20,
        particles = 90, size = 1.05, glow = 3.0,
        spin = 31, pulse = 1.59,
        halos = 4, groundRunes = 2,
    },
    [3] = {
        name = "Solstice",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 140, 60),
        color2 = Color3.fromRGB(255, 240, 120),
        accent = Color3.fromRGB(255, 200, 80),
        rings = 5, beams = 10, spikes = 16,
        particles = 75, size = 1.0, glow = 2.8,
        spin = 26, pulse = 0.96,
        halos = 4, groundRunes = 2,
    },
    [4] = {
        name = "Aurora",
        rarity = "Epic",
        color = Color3.fromRGB(80, 255, 200),
        color2 = Color3.fromRGB(160, 100, 255),
        accent = Color3.fromRGB(200, 255, 240),
        rings = 4, beams = 8, spikes = 12,
        particles = 60, size = 0.95, glow = 2.4,
        spin = 81, pulse = 1.56,
        halos = 3, groundRunes = 4,
    },
    [5] = {
        name = "Galaxy",
        rarity = "Legendary",
        color = Color3.fromRGB(100, 80, 220),
        color2 = Color3.fromRGB(220, 100, 255),
        accent = Color3.fromRGB(180, 180, 255),
        rings = 7, beams = 14, spikes = 24,
        particles = 100, size = 1.1, glow = 3.2,
        spin = 128, pulse = 2.03,
        halos = 3, groundRunes = 2,
    },
    [6] = {
        name = "Nebula",
        rarity = "Mythic",
        color = Color3.fromRGB(180, 60, 220),
        color2 = Color3.fromRGB(255, 120, 180),
        accent = Color3.fromRGB(220, 160, 255),
        rings = 6, beams = 12, spikes = 18,
        particles = 85, size = 1.05, glow = 3.0,
        spin = 132, pulse = 0.81,
        halos = 6, groundRunes = 4,
    },
    [7] = {
        name = "Starlight",
        rarity = "Rare",
        color = Color3.fromRGB(200, 220, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(180, 200, 255),
        rings = 4, beams = 6, spikes = 10,
        particles = 50, size = 0.9, glow = 2.2,
        spin = 120, pulse = 0.91,
        halos = 6, groundRunes = 4,
    },
    [8] = {
        name = "Cosmic",
        rarity = "Celestial",
        color = Color3.fromRGB(90, 120, 255),
        color2 = Color3.fromRGB(200, 80, 255),
        accent = Color3.fromRGB(140, 180, 255),
        rings = 8, beams = 16, spikes = 28,
        particles = 110, size = 1.15, glow = 3.4,
        spin = 20, pulse = 2.68,
        halos = 5, groundRunes = 4,
    },
    [9] = {
        name = "Eternal",
        rarity = "Divine",
        color = Color3.fromRGB(255, 230, 150),
        color2 = Color3.fromRGB(255, 180, 80),
        accent = Color3.fromRGB(255, 255, 200),
        rings = 9, beams = 18, spikes = 32,
        particles = 120, size = 1.2, glow = 3.6,
        spin = 24, pulse = 2.0,
        halos = 3, groundRunes = 4,
    },
    [10] = {
        name = "Infinity",
        rarity = "Mythic",
        color = Color3.fromRGB(120, 255, 255),
        color2 = Color3.fromRGB(255, 120, 255),
        accent = Color3.fromRGB(200, 255, 255),
        rings = 7, beams = 14, spikes = 22,
        particles = 95, size = 1.1, glow = 3.2,
        spin = 108, pulse = 1.75,
        halos = 6, groundRunes = 2,
    },
    [11] = {
        name = "Void",
        rarity = "Legendary",
        color = Color3.fromRGB(30, 20, 60),
        color2 = Color3.fromRGB(120, 60, 200),
        accent = Color3.fromRGB(80, 40, 140),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 3.0,
        spin = 29, pulse = 2.78,
        halos = 3, groundRunes = 4,
    },
    [12] = {
        name = "Supernova",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 200, 100),
        color2 = Color3.fromRGB(255, 80, 120),
        accent = Color3.fromRGB(255, 240, 180),
        rings = 8, beams = 16, spikes = 26,
        particles = 105, size = 1.12, glow = 3.4,
        spin = 60, pulse = 2.31,
        halos = 5, groundRunes = 4,
    },
    [13] = {
        name = "Blackhole",
        rarity = "Divine",
        color = Color3.fromRGB(20, 10, 40),
        color2 = Color3.fromRGB(180, 80, 255),
        accent = Color3.fromRGB(100, 50, 160),
        rings = 9, beams = 18, spikes = 32,
        particles = 125, size = 1.25, glow = 3.8,
        spin = 43, pulse = 2.27,
        halos = 5, groundRunes = 3,
    },
    [14] = {
        name = "Solar",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 160, 40),
        color2 = Color3.fromRGB(255, 80, 20),
        accent = Color3.fromRGB(255, 220, 100),
        rings = 6, beams = 12, spikes = 18,
        particles = 80, size = 1.05, glow = 3.0,
        spin = 90, pulse = 2.26,
        halos = 3, groundRunes = 3,
    },
    [15] = {
        name = "Lunar",
        rarity = "Epic",
        color = Color3.fromRGB(180, 200, 255),
        color2 = Color3.fromRGB(220, 240, 255),
        accent = Color3.fromRGB(200, 220, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 1.0, glow = 2.6,
        spin = 104, pulse = 1.98,
        halos = 4, groundRunes = 2,
    },
    [16] = {
        name = "Eclipse",
        rarity = "Mythic",
        color = Color3.fromRGB(60, 30, 100),
        color2 = Color3.fromRGB(255, 120, 60),
        accent = Color3.fromRGB(140, 80, 180),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.08, glow = 3.1,
        spin = 135, pulse = 2.64,
        halos = 5, groundRunes = 3,
    },
    [17] = {
        name = "AuroraBorealis",
        rarity = "Epic",
        color = Color3.fromRGB(60, 255, 180),
        color2 = Color3.fromRGB(120, 180, 255),
        accent = Color3.fromRGB(180, 255, 220),
        rings = 5, beams = 10, spikes = 16,
        particles = 70, size = 1.0, glow = 2.7,
        spin = 66, pulse = 1.65,
        halos = 6, groundRunes = 2,
    },
    [18] = {
        name = "Rainbow",
        rarity = "Rare",
        color = Color3.fromRGB(255, 80, 80),
        color2 = Color3.fromRGB(80, 255, 80),
        accent = Color3.fromRGB(80, 80, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 55, size = 0.92, glow = 2.4,
        spin = 70, pulse = 1.41,
        halos = 3, groundRunes = 3,
    },
    [19] = {
        name = "Phantom",
        rarity = "Legendary",
        color = Color3.fromRGB(200, 200, 220),
        color2 = Color3.fromRGB(100, 100, 140),
        accent = Color3.fromRGB(160, 160, 200),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.02, glow = 2.9,
        spin = 84, pulse = 1.22,
        halos = 3, groundRunes = 2,
    },
    [20] = {
        name = "Chroma",
        rarity = "Celestial",
        color = Color3.fromRGB(255, 100, 200),
        color2 = Color3.fromRGB(100, 200, 255),
        accent = Color3.fromRGB(255, 200, 100),
        rings = 8, beams = 16, spikes = 24,
        particles = 100, size = 1.12, glow = 3.3,
        spin = 110, pulse = 2.76,
        halos = 4, groundRunes = 4,
    },
    [21] = {
        name = "Matrix",
        rarity = "Epic",
        color = Color3.fromRGB(60, 255, 100),
        color2 = Color3.fromRGB(20, 180, 60),
        accent = Color3.fromRGB(120, 255, 150),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 1.0, glow = 2.7,
        spin = 81, pulse = 1.81,
        halos = 6, groundRunes = 3,
    },
    [22] = {
        name = "Glitch",
        rarity = "Rare",
        color = Color3.fromRGB(255, 60, 180),
        color2 = Color3.fromRGB(60, 255, 200),
        accent = Color3.fromRGB(200, 80, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 55, size = 0.92, glow = 2.4,
        spin = 104, pulse = 1.17,
        halos = 3, groundRunes = 3,
    },
    [23] = {
        name = "Dream",
        rarity = "Epic",
        color = Color3.fromRGB(200, 160, 255),
        color2 = Color3.fromRGB(255, 200, 240),
        accent = Color3.fromRGB(220, 180, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 60, size = 0.98, glow = 2.5,
        spin = 144, pulse = 1.84,
        halos = 5, groundRunes = 2,
    },
    [24] = {
        name = "Reality",
        rarity = "Divine",
        color = Color3.fromRGB(255, 255, 255),
        color2 = Color3.fromRGB(200, 200, 255),
        accent = Color3.fromRGB(255, 240, 240),
        rings = 9, beams = 18, spikes = 32,
        particles = 115, size = 1.2, glow = 3.5,
        spin = 68, pulse = 2.11,
        halos = 6, groundRunes = 3,
    },
    [25] = {
        name = "Time",
        rarity = "Celestial",
        color = Color3.fromRGB(120, 180, 255),
        color2 = Color3.fromRGB(200, 120, 255),
        accent = Color3.fromRGB(160, 200, 255),
        rings = 7, beams = 14, spikes = 20,
        particles = 90, size = 1.1, glow = 3.1,
        spin = 64, pulse = 1.06,
        halos = 6, groundRunes = 2,
    },
    [26] = {
        name = "Space",
        rarity = "Mythic",
        color = Color3.fromRGB(40, 60, 140),
        color2 = Color3.fromRGB(120, 80, 220),
        accent = Color3.fromRGB(80, 100, 180),
        rings = 7, beams = 14, spikes = 20,
        particles = 85, size = 1.08, glow = 3.0,
        spin = 129, pulse = 1.76,
        halos = 3, groundRunes = 2,
    },
    [27] = {
        name = "Chaos",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 60, 60),
        color2 = Color3.fromRGB(255, 180, 40),
        accent = Color3.fromRGB(255, 100, 80),
        rings = 6, beams = 12, spikes = 20,
        particles = 85, size = 1.05, glow = 3.0,
        spin = 33, pulse = 2.18,
        halos = 5, groundRunes = 4,
    },
    [28] = {
        name = "Order",
        rarity = "Celestial",
        color = Color3.fromRGB(200, 220, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(220, 240, 255),
        rings = 8, beams = 16, spikes = 24,
        particles = 95, size = 1.12, glow = 3.2,
        spin = 119, pulse = 2.65,
        halos = 6, groundRunes = 4,
    },
    [29] = {
        name = "Divine",
        rarity = "Divine",
        color = Color3.fromRGB(255, 240, 180),
        color2 = Color3.fromRGB(255, 220, 100),
        accent = Color3.fromRGB(255, 255, 220),
        rings = 10, beams = 20, spikes = 34,
        particles = 130, size = 1.3, glow = 3.8,
        spin = 107, pulse = 1.31,
        halos = 5, groundRunes = 4,
    },
    [30] = {
        name = "Olympian",
        rarity = "Divine",
        color = Color3.fromRGB(220, 200, 255),
        color2 = Color3.fromRGB(180, 160, 255),
        accent = Color3.fromRGB(240, 230, 255),
        rings = 9, beams = 18, spikes = 28,
        particles = 110, size = 1.18, glow = 3.5,
        spin = 98, pulse = 2.54,
        halos = 5, groundRunes = 3,
    },
    [31] = {
        name = "Titan",
        rarity = "Legendary",
        color = Color3.fromRGB(160, 120, 80),
        color2 = Color3.fromRGB(220, 180, 120),
        accent = Color3.fromRGB(190, 150, 100),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.02, glow = 2.8,
        spin = 97, pulse = 2.02,
        halos = 6, groundRunes = 4,
    },
    [32] = {
        name = "Starfall",
        rarity = "Epic",
        color = Color3.fromRGB(180, 200, 255),
        color2 = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(200, 220, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 65, size = 0.98, glow = 2.5,
        spin = 55, pulse = 0.86,
        halos = 4, groundRunes = 2,
    },
    [33] = {
        name = "Meteor",
        rarity = "Rare",
        color = Color3.fromRGB(255, 140, 60),
        color2 = Color3.fromRGB(255, 80, 40),
        accent = Color3.fromRGB(255, 180, 100),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.92, glow = 2.3,
        spin = 136, pulse = 1.48,
        halos = 4, groundRunes = 3,
    },
    [34] = {
        name = "Comet",
        rarity = "Epic",
        color = Color3.fromRGB(120, 200, 255),
        color2 = Color3.fromRGB(200, 240, 255),
        accent = Color3.fromRGB(160, 220, 255),
        rings = 5, beams = 10, spikes = 14,
        particles = 60, size = 0.98, glow = 2.5,
        spin = 87, pulse = 1.67,
        halos = 5, groundRunes = 3,
    },
    [35] = {
        name = "Phoenix",
        rarity = "Mythic",
        color = Color3.fromRGB(255, 100, 40),
        color2 = Color3.fromRGB(255, 220, 60),
        accent = Color3.fromRGB(255, 140, 60),
        rings = 7, beams = 14, spikes = 20,
        particles = 85, size = 1.08, glow = 3.1,
        spin = 128, pulse = 1.62,
        halos = 6, groundRunes = 2,
    },
    [36] = {
        name = "Dragon",
        rarity = "Celestial",
        color = Color3.fromRGB(120, 40, 180),
        color2 = Color3.fromRGB(255, 80, 60),
        accent = Color3.fromRGB(180, 60, 200),
        rings = 8, beams = 16, spikes = 24,
        particles = 95, size = 1.12, glow = 3.3,
        spin = 21, pulse = 2.63,
        halos = 4, groundRunes = 2,
    },
    [37] = {
        name = "NeonPulse",
        rarity = "Epic",
        color = Color3.fromRGB(0, 255, 255),
        color2 = Color3.fromRGB(255, 0, 255),
        accent = Color3.fromRGB(255, 255, 0),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.0, glow = 2.9,
        spin = 92, pulse = 0.81,
        halos = 4, groundRunes = 4,
    },
    [38] = {
        name = "FrostBite",
        rarity = "Rare",
        color = Color3.fromRGB(200, 240, 255),
        color2 = Color3.fromRGB(100, 200, 255),
        accent = Color3.fromRGB(150, 220, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.95, glow = 2.3,
        spin = 20, pulse = 1.77,
        halos = 6, groundRunes = 4,
    },
    [39] = {
        name = "Inferno",
        rarity = "Legendary",
        color = Color3.fromRGB(255, 80, 0),
        color2 = Color3.fromRGB(255, 200, 0),
        accent = Color3.fromRGB(255, 100, 40),
        rings = 7, beams = 14, spikes = 20,
        particles = 85, size = 1.08, glow = 3.1,
        spin = 55, pulse = 1.69,
        halos = 3, groundRunes = 3,
    },
    [40] = {
        name = "Shadow",
        rarity = "Mythic",
        color = Color3.fromRGB(40, 40, 60),
        color2 = Color3.fromRGB(120, 80, 255),
        accent = Color3.fromRGB(60, 40, 120),
        rings = 6, beams = 12, spikes = 18,
        particles = 75, size = 1.05, glow = 3.0,
        spin = 29, pulse = 1.52,
        halos = 4, groundRunes = 2,
    },
    [41] = {
        name = "Prism",
        rarity = "Rare",
        color = Color3.fromRGB(255, 0, 0),
        color2 = Color3.fromRGB(0, 255, 0),
        accent = Color3.fromRGB(0, 0, 255),
        rings = 4, beams = 8, spikes = 12,
        particles = 50, size = 0.95, glow = 2.4,
        spin = 84, pulse = 2.61,
        halos = 4, groundRunes = 4,
    },
}

--// ---------- GIANT AURA V2 (video style: concentric rings + umbrella halo + ground runes) ----------
local giantAuraV2Model = nil
local giantAuraV2Parts = {}
local giantAuraV2Emitters = {}

local function clearGiantAuraV2()
    if giantAuraV2Model then pcall(function() giantAuraV2Model:Destroy() end) end
    giantAuraV2Model = nil
    giantAuraV2Parts = {}
    giantAuraV2Emitters = {}
end

local function giantAuraV2Color()
    if Config.giantAuraV2.rainbow then
        return Color3.fromHSV((tick() * 0.16) % 1, 0.78, 1)
    end
    return Config.giantAuraV2.color
end

local function giantAuraV2Cylinder(model, radius, thickness, y, rotY, rotX, zRot, col, trans)
    local p = fxPart(model,
        Vector3.new(thickness, radius * 2, radius * 2),
        CFrame.new(0, y, 0) * CFrame.Angles(rotX or 0, rotY or 0, math.rad(90) + (zRot or 0)),
        col, trans, Enum.Material.Neon, Enum.PartType.Cylinder)
    giantAuraV2Parts[#giantAuraV2Parts + 1] = p
    return p
end

local function buildGiantAuraV2()
    clearGiantAuraV2()
    if not Config.giantAuraV2.enabled then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local def = PREMIUM_AURAS_V2[Config.giantAuraV2.selected or 1] or PREMIUM_AURAS_V2[1]
    if not def then return end
    local model = new("Model", { Name = "GiantAuraRNGV2" }, fxFolder)
    giantAuraV2Model = model
    local scale = (def.size or 1) * (Config.giantAuraV2.size or 1)
    local col = giantAuraV2Color()
    local col2 = def.color2
    local accent = def.accent
    local opacity = Config.giantAuraV2.opacity or 0.3

    -- core glow ball
    local core = fxPart(model, Vector3.new(1.2, 1.2, 1.2) * scale,
        CFrame.new(0, 0, 0), col, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
    giantAuraV2Parts[#giantAuraV2Parts + 1] = core
    fxPart(model, Vector3.new(0.7, 0.7, 0.7) * scale,
        CFrame.new(0, 0, 0), Color3.new(1, 1, 1), 0, Enum.Material.Neon, Enum.PartType.Ball)

    -- concentric rotating rings (video style)
    if Config.giantAuraV2.rings then
        local ringCount = Config.giantAuraV2.ringCount or 6
        for i = 1, ringCount do
            local r = (2.5 + i * 1.1) * scale
            local y = (i - ringCount/2) * 0.55 * scale
            local trans = opacity + i * 0.035
            local ringCol = (i % 2 == 0) and col or col2
            giantAuraV2Cylinder(model, r, 0.07 * scale, y, i * 1.0, 0, 0, ringCol, trans)
            -- secondary tilted ring for depth
            giantAuraV2Cylinder(model, r * 0.88, 0.045 * scale, y + 0.15 * scale, -i * 0.75, math.rad(20 + i * 5), 0, accent, trans + 0.12)
        end
    end

    -- umbrella halo disk above head (video style)
    if Config.giantAuraV2.halos then
        local haloCount = Config.giantAuraV2.haloCount or 4
        for i = 1, haloCount do
            local r = (3 + i * 1.0) * scale
            local y = (Config.giantAuraV2.haloHeight or 3.4) * scale + i * 0.25 * scale
            giantAuraV2Cylinder(model, r, 0.055 * scale, y, i * 1.25, 0, 0, col2, opacity + 0.1)
            giantAuraV2Cylinder(model, r * 0.72, 0.035 * scale, y + 0.2 * scale, -i * 1.1, math.rad(14 + i * 3), 0, accent, opacity + 0.22)
        end
        -- halo dome
        local dome = fxPart(model, Vector3.new(3.6, 0.4, 3.6) * scale,
            CFrame.new(0, (Config.giantAuraV2.haloHeight or 3.4) * scale, 0),
            col, 0.5, Enum.Material.Neon, Enum.PartType.Ball)
        giantAuraV2Parts[#giantAuraV2Parts + 1] = dome
    end

    -- ground runes (energy circles on floor)
    if Config.giantAuraV2.groundRunes then
        local runeCount = 2
        for i = 1, runeCount do
            local r = (Config.giantAuraV2.groundRadius or 6) * scale + i * 1.4
            giantAuraV2Cylinder(model, r, 0.055 * scale, -2.9, i * 0.9, 0, 0, col2, opacity + 0.18)
            -- rune spikes around circle
            for j = 1, 10 do
                local a = (j - 1) * math.pi / 5 + i * 0.4
                local dir = Vector3.new(math.cos(a), 0, math.sin(a))
                local len = 0.7 * scale
                local p = fxPart(model, Vector3.new(0.07, 0.07, len) * scale,
                    CFrame.lookAt(dir * r, dir * r + dir), accent, opacity + 0.08,
                    Enum.Material.Neon, Enum.PartType.Block)
                giantAuraV2Parts[#giantAuraV2Parts + 1] = p
            end
        end
    end

    -- energy beams radiating outward
    if Config.giantAuraV2.beams then
        local beamCount = Config.giantAuraV2.beamCount or 16
        for i = 1, beamCount do
            local a = (i - 1) * math.pi * 2 / beamCount
            local dir = Vector3.new(math.cos(a), 0.28, math.sin(a))
            local len = (3.2 + (i % 4) * 0.7) * scale
            local mid = dir * (len * 0.5)
            local p = fxPart(model, Vector3.new(0.09, 0.09, len) * scale,
                CFrame.lookAt(mid, mid + dir), col2, opacity, Enum.Material.Neon, Enum.PartType.Block)
            giantAuraV2Parts[#giantAuraV2Parts + 1] = p
            local tip = fxPart(model, Vector3.new(0.22, 0.22, 0.22) * scale,
                CFrame.new(dir * len), accent, 0.04, Enum.Material.Neon, Enum.PartType.Ball)
            giantAuraV2Parts[#giantAuraV2Parts + 1] = tip
        end
    end

    -- spikes
    if Config.giantAuraV2.spikes then
        for i = 1, (def.spikes or 18) do
            local a = (i - 1) * math.pi * 2 / math.max(def.spikes or 18, 1)
            local up = (i % 2 == 0) and 0.6 or -0.45
            local dir = Vector3.new(math.cos(a), up, math.sin(a)).Unit
            local len = (1.6 + (i % 5) * 0.35) * scale
            local mid = dir * (len * 0.5)
            local p = fxPart(model, Vector3.new(0.11, 0.11, len) * scale,
                CFrame.lookAt(mid, mid + dir), (i % 3 == 0) and accent or col2, opacity + 0.08,
                Enum.Material.Neon, Enum.PartType.Block)
            giantAuraV2Parts[#giantAuraV2Parts + 1] = p
        end
    end

    -- floating particles
    if Config.giantAuraV2.particles then
        local em = new("ParticleEmitter", {
            Name = "GiantAuraV2Particles",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col2),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.35 * scale),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.12),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(1.4, 2.8),
            Speed = NumberRange.new(1, 6),
            SpreadAngle = Vector2.new(180, 180),
            Acceleration = Vector3.new(0, 1.4, 0),
            Rate = def.particles or 80,
            LightEmission = 1,
            RotSpeed = NumberRange.new(-100, 100),
        }, core)
        giantAuraV2Emitters[#giantAuraV2Emitters + 1] = em
    end

    if Config.giantAuraV2.glow then
        new("PointLight", { Brightness = (def.glow or 1) * 3.5, Range = 30 * scale, Color = col }, core)
        new("Highlight", { FillColor = col, OutlineColor = col2, FillTransparency = 0.55, OutlineTransparency = 0.25 }, model)
    end
end

local function updateGiantAuraV2(dt)
    if not Config.giantAuraV2.enabled then
        clearGiantAuraV2()
        return
    end
    if not giantAuraV2Model then buildGiantAuraV2() end
    if not giantAuraV2Model then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local t = tick()
    local col = giantAuraV2Color()
    local def = PREMIUM_AURAS_V2[Config.giantAuraV2.selected or 1] or PREMIUM_AURAS_V2[1]
    local scale = def and ((def.size or 1) * (Config.giantAuraV2.size or 1)) or 1
    local spin = math.rad(Config.giantAuraV2.spin or 45) * dt
    local pulse = Config.giantAuraV2.pulse and (1 + math.sin(t * (def and def.pulse or 1.6) * 2) * 0.05) or 1
    giantAuraV2Model:PivotTo(root.CFrame * CFrame.Angles(0, t * spin, 0))
    for _, p in ipairs(giantAuraV2Parts) do
        if p and p.Parent then
            if Config.giantAuraV2.rainbow then p.Color = col end
            local s = p.Size
            if Config.giantAuraV2.pulse then
                p.Size = Vector3.new(s.X * pulse, s.Y * pulse, s.Z * pulse)
            end
        end
    end
    for _, em in ipairs(giantAuraV2Emitters) do
        if em and em.Parent then em.Color = ColorSequence.new(col, def and def.color2 or col) end
    end
end

--// ---------- SATURN ORB V3 (video style: tilted multi-layer orb) ----------
local saturnOrbV3Model = nil
local saturnV3Parts = {}

local function clearSaturnOrbV3()
    if saturnOrbV3Model then pcall(function() saturnOrbV3Model:Destroy() end) end
    saturnOrbV3Model = nil
    saturnV3Parts = {}
end

local function buildSaturnOrbV3()
    clearSaturnOrbV3()
    if not Config.saturnOrbV3.enabled then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local model = new("Model", { Name = "SaturnOrbV3" }, fxFolder)
    saturnOrbV3Model = model
    local col = Config.saturnOrbV3.color
    local col2 = Config.saturnOrbV3.color2
    local s = Config.saturnOrbV3.size or 1
    local tilt = math.rad(Config.saturnOrbV3.tilt or 28)

    -- bright core
    local core = fxPart(model, Vector3.new(1.4, 1.4, 1.4) * s, CFrame.new(0, 0, 0),
        col, 0.01, Enum.Material.Neon, Enum.PartType.Ball)
    saturnV3Parts[#saturnV3Parts + 1] = core
    local inner = fxPart(model, Vector3.new(0.9, 0.9, 0.9) * s, CFrame.new(0, 0, 0),
        Color3.new(1, 1, 1), 0, Enum.Material.Neon, Enum.PartType.Ball)
    saturnV3Parts[#saturnV3Parts + 1] = inner

    -- tilted Saturn rings (multiple layered discs)
    local ringLayers = Config.saturnOrbV3.ringLayers or 8
    for i = 1, ringLayers do
        local r = (2.4 + i * 0.62) * s
        local trans = 0.15 + i * 0.075
        local ring = fxPart(model, Vector3.new(0.045, r * 2, r * 2) * s,
            CFrame.new(0, 0, 0) * CFrame.Angles(tilt, i * 0.72, math.rad(90)),
            (i % 3 == 0) and col2 or col, trans, Enum.Material.Neon, Enum.PartType.Cylinder)
        saturnV3Parts[#saturnV3Parts + 1] = ring
    end

    -- orbiting sparks
    for i = 1, 12 do
        local a = (i - 1) * math.pi / 6
        local dir = Vector3.new(math.cos(a), 0.22, math.sin(a))
        local len = 3.6 * s
        local p = fxPart(model, Vector3.new(0.11, 0.11, 0.11) * s,
            CFrame.new(dir * len), col2, 0.04, Enum.Material.Neon, Enum.PartType.Ball)
        saturnV3Parts[#saturnV3Parts + 1] = p
    end

    if Config.saturnOrbV3.particles then
        new("ParticleEmitter", {
            Name = "SaturnV3Sparks",
            Texture = "rbxasset://textures/particles/sparkles_main.dds",
            Color = ColorSequence.new(col, col2),
            Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3 * s), NumberSequenceKeypoint.new(1, 0) }),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 1) }),
            Lifetime = NumberRange.new(1, 1.8), Speed = NumberRange.new(1, 5),
            SpreadAngle = Vector2.new(180, 180), Rate = 40, LightEmission = 1,
        }, core)
    end
    if Config.saturnOrbV3.glow then
        new("PointLight", { Brightness = Config.saturnOrbV3.coreBrightness or 6, Range = 24 * s, Color = col }, core)
        new("Highlight", { FillColor = col, OutlineColor = col2, FillTransparency = 0.45, OutlineTransparency = 0.15 }, model)
    end
end

local function updateSaturnOrbV3(dt)
    if not Config.saturnOrbV3.enabled then clearSaturnOrbV3(); return end
    if not saturnOrbV3Model then buildSaturnOrbV3() end
    if not saturnOrbV3Model then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local t = tick()
    saturnOrbV3Model:PivotTo(root.CFrame * CFrame.new(0, 4.8 * (Config.saturnOrbV3.size or 1), 0)
        * CFrame.Angles(0, t * math.rad(Config.saturnOrbV3.spin or 70), 0))
end

--// ---------- WEATHER SHADER V3 (wet gloss rain + snow accumulation) ----------
local weatherShaderV3Folder = nil
local puddleV3Parts = {}

local function clearWeatherShaderV3()
    if weatherShaderV3Folder then pcall(function() weatherShaderV3Folder:Destroy() end) end
    weatherShaderV3Folder = nil
    puddleV3Parts = {}
end

local function buildWeatherShaderV3()
    clearWeatherShaderV3()
    if not Config.weatherShaderV3.enabled then return end
    weatherShaderV3Folder = new("Folder", { Name = "BenchWeatherShaderV3" }, fxFolder)
    local folder = weatherShaderV3Folder
    local gloss = math.clamp(Config.weatherShaderV3.wetGloss or 0.8, 0, 1)
    local count = Config.weatherShaderV3.puddleCount or 20
    -- reflective puddles scattered around camera
    for i = 1, count do
        local a = (i - 1) * math.pi * 2 / count
        local r = 10 + (i % 5) * 5
        local p = new("Part", {
            Name = "WetPuddleV3" .. i,
            Size = Vector3.new(4 + (i % 4), 0.015, 4 + (i % 3)),
            CFrame = CFrame.new(math.cos(a) * r, 0.015, math.sin(a) * r),
            Transparency = 0.92 - gloss * 0.62,
            Anchored = true, CanCollide = false, CastShadow = false,
            Material = Enum.Material.Glass,
            Color = Config.weatherShaderV3.reflectColor or Color3.fromRGB(150, 180, 255),
        }, folder)
        puddleV3Parts[#puddleV3Parts + 1] = p
        if Config.weatherShaderV3.sparkle then
            new("ParticleEmitter", {
                Name = "PuddleSparkleV3",
                Texture = "rbxasset://textures/particles/sparkles_main.dds",
                Color = ColorSequence.new(Color3.new(1, 1, 1), Config.weatherShaderV3.reflectColor),
                Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0) }),
                Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) }),
                Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(0.3, 1.2),
                SpreadAngle = Vector2.new(180, 180), Rate = Config.weatherShaderV3.puddleRate or 30,
                LightEmission = 1,
            }, p)
        end
    end
    -- snow accumulation layer
    if Config.weatherShaderV3.snowAccum then
        for i = 1, 12 do
            local a = (i - 1) * math.pi / 6
            local r = 7 + i * 2.5
            local p = new("Part", {
                Name = "SnowPatchV3" .. i,
                Size = Vector3.new(5, 0.025, 5),
                CFrame = CFrame.new(math.cos(a) * r, 0.025, math.sin(a) * r),
                Transparency = 1 - math.clamp(Config.weatherShaderV3.snowAccum or 0.6, 0, 1) * 0.75,
                Anchored = true, CanCollide = false, CastShadow = false,
                Material = Enum.Material.Snow, Color = Color3.new(1, 1, 1),
            }, folder)
            puddleV3Parts[#puddleV3Parts + 1] = p
        end
    end
end

local function updateWeatherShaderV3(dt)
    if not Config.weatherShaderV3.enabled then clearWeatherShaderV3(); return end
    if not weatherShaderV3Folder then buildWeatherShaderV3() end
    if not weatherShaderV3Folder then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local pos = cam.CFrame.Position
    for i, p in ipairs(puddleV3Parts) do
        if p and p.Parent then
            local offset = (i % 4) * 4
            local oz = math.floor(i / 4) * 4
            p.CFrame = CFrame.new(pos.X + math.cos(tick() + i) * 0.5, 0.015, pos.Z + offset + oz)
        end
    end
end

--// ---------- MINECRAFT FOG V3 (animated layered volumetric-style fog) ----------
local mcFogV3Folder = nil
local mcFogV3Parts = {}

local function clearMcFogV3()
    if mcFogV3Folder then pcall(function() mcFogV3Folder:Destroy() end) end
    mcFogV3Folder = nil
    mcFogV3Parts = {}
end

local function buildMcFogV3()
    clearMcFogV3()
    if not Config.mcFogV3.enabled then return end
    mcFogV3Folder = new("Folder", { Name = "BenchMcFogV3" }, fxFolder)
    local folder = mcFogV3Folder
    local col = Config.mcFogV3.color
    local layers = math.clamp(Config.mcFogV3.layers or 4, 1, 8)
    for i = 1, layers do
        local part = new("Part", {
            Name = "McFogV3Layer" .. i,
            Size = Vector3.new(180, 0.6, 180),
            Transparency = 1,
            Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            CastShadow = false,
        }, folder)
        local em = new("ParticleEmitter", {
            Name = "McFogV3Volume" .. i,
            Texture = "rbxasset://textures/particles/smoke_main.dds",
            Color = ColorSequence.new(col, col:Lerp(Color3.new(1, 1, 1), 0.4)),
            Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 10 + i * 2.5),
                NumberSequenceKeypoint.new(0.5, 14 + i * 3.5),
                NumberSequenceKeypoint.new(1, 18 + i * 4.5),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.94),
                NumberSequenceKeypoint.new(0.5, 0.84),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Lifetime = NumberRange.new(7, 14), Speed = NumberRange.new(0.4, 1.8),
            SpreadAngle = Vector2.new(180, 180),
            Acceleration = Vector3.new(0.3, 0.15, 0.3),
            Rate = 50 * math.clamp(Config.mcFogV3.density or 0.55, 0, 1),
            LightEmission = 0.25, LightInfluence = 0.85,
            RotSpeed = NumberRange.new(-12, 12),
            EmissionDirection = Enum.NormalId.Top,
        }, part)
        part:SetAttribute("layer", i)
        mcFogV3Parts[#mcFogV3Parts + 1] = part
    end
    pcall(function()
        Lighting.FogColor = col
        Lighting.FogStart = Config.mcFogV3.start or 8
        Lighting.FogEnd = 180
    end)
end

local function updateMcFogV3(dt)
    if not Config.mcFogV3.enabled then clearMcFogV3(); return end
    if not mcFogV3Parts or #mcFogV3Parts == 0 then buildMcFogV3() end
    if not mcFogV3Folder then return end
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local base = (root and root.Position) or (cam and cam.CFrame.Position) or Vector3.new(0, 0, 0)
    local t = tick()
    local speed = Config.mcFogV3.flowSpeed or 1.2
    for _, part in ipairs(mcFogV3Parts) do
        if part and part.Parent then
            local layer = tonumber(part:GetAttribute("layer")) or 1
            local y = base.Y - 1.5 + (Config.mcFogV3.height or 10) * (layer / math.max(#mcFogV3Parts, 1))
            local driftX = Config.mcFogV3.animate and math.sin(t * 0.18 * speed + layer) * 4 or 0
            local driftZ = Config.mcFogV3.animate and math.cos(t * 0.14 * speed + layer) * 4 or 0
            part.CFrame = CFrame.new(base.X + driftX, y, base.Z + driftZ)
            local em = part:FindFirstChildOfClass("ParticleEmitter")
            if em then
                em.Color = ColorSequence.new(Config.mcFogV3.color,
                    Config.mcFogV3.color:Lerp(Color3.new(1, 1, 1), 0.4))
                em.Rate = 50 * math.clamp(Config.mcFogV3.density or 0.55, 0, 1)
            end
        end
    end
end

--// ---------- UI ----------
local megaPageV2 = pages.aura or pages.cosmetic
section(megaPageV2, "GIANT AURA RNG V2 (video style)")
local auraNames17 = {}
for _, d in ipairs(PREMIUM_AURAS_V2) do auraNames17[#auraNames17 + 1] = d.name .. " [" .. d.rarity .. "]" end
cycleRow(megaPageV2, "Premium aura V2", auraNames17, Config.giantAuraV2.selected, function(i)
    Config.giantAuraV2.selected = i
    clearGiantAuraV2()
end)
toggleRow(megaPageV2, "Giant aura V2 enable", Config.giantAuraV2.enabled, function(v)
    Config.giantAuraV2.enabled = v
    if v then buildGiantAuraV2() else clearGiantAuraV2() end
end)
colorPicker(megaPageV2, "Aura V2 color", Config.giantAuraV2, "color", function() clearGiantAuraV2() end)
toggleRow(megaPageV2, "Rainbow", Config.giantAuraV2.rainbow, function(v) Config.giantAuraV2.rainbow = v end)
sliderRow(megaPageV2, "Aura V2 size", 0.5, 4, Config.giantAuraV2.size, "x", function(v) Config.giantAuraV2.size = v end)
sliderRow(megaPageV2, "Spin", 0, 360, Config.giantAuraV2.spin, " deg/s", function(v) Config.giantAuraV2.spin = v end)
sliderRow(megaPageV2, "Halo height", 1, 10, Config.giantAuraV2.haloHeight, " stud", function(v) Config.giantAuraV2.haloHeight = v end)
sliderRow(megaPageV2, "Ground radius", 2, 16, Config.giantAuraV2.groundRadius, " stud", function(v) Config.giantAuraV2.groundRadius = v end)
sliderRow(megaPageV2, "Opacity", 0.05, 0.95, Config.giantAuraV2.opacity, "", function(v) Config.giantAuraV2.opacity = v; clearGiantAuraV2() end)
sliderRow(megaPageV2, "Ring count", 2, 10, Config.giantAuraV2.ringCount, "", function(v) Config.giantAuraV2.ringCount = v; clearGiantAuraV2() end)
sliderRow(megaPageV2, "Halo count", 2, 8, Config.giantAuraV2.haloCount, "", function(v) Config.giantAuraV2.haloCount = v; clearGiantAuraV2() end)
sliderRow(megaPageV2, "Beam count", 8, 32, Config.giantAuraV2.beamCount, "", function(v) Config.giantAuraV2.beamCount = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Rings", Config.giantAuraV2.rings, function(v) Config.giantAuraV2.rings = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Halos", Config.giantAuraV2.halos, function(v) Config.giantAuraV2.halos = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Ground runes", Config.giantAuraV2.groundRunes, function(v) Config.giantAuraV2.groundRunes = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Beams", Config.giantAuraV2.beams, function(v) Config.giantAuraV2.beams = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Spikes", Config.giantAuraV2.spikes, function(v) Config.giantAuraV2.spikes = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Particles", Config.giantAuraV2.particles, function(v) Config.giantAuraV2.particles = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Glow", Config.giantAuraV2.glow, function(v) Config.giantAuraV2.glow = v; clearGiantAuraV2() end)
toggleRow(megaPageV2, "Pulse", Config.giantAuraV2.pulse, function(v) Config.giantAuraV2.pulse = v end)
note(megaPageV2, "50 premium aura RNG: Celestial, Equinox, Solstice, Galaxy, Nebula, Void, Supernova, Blackhole, Eternal, Divine, Olympian...", 34)

section(megaPageV2, "SATURN ORB V3 (video style)")
toggleRow(megaPageV2, "Saturn orb V3", Config.saturnOrbV3.enabled, function(v)
    Config.saturnOrbV3.enabled = v
    if v then buildSaturnOrbV3() else clearSaturnOrbV3() end
end)
colorPicker(megaPageV2, "Orb V3 color", Config.saturnOrbV3, "color", function() clearSaturnOrbV3() end)
colorPicker(megaPageV2, "Orb V3 color 2", Config.saturnOrbV3, "color2", function() clearSaturnOrbV3() end)
sliderRow(megaPageV2, "Orb V3 size", 0.5, 4, Config.saturnOrbV3.size, "x", function(v) Config.saturnOrbV3.size = v; clearSaturnOrbV3() end)
sliderRow(megaPageV2, "Orb V3 spin", 0, 360, Config.saturnOrbV3.spin, " deg/s", function(v) Config.saturnOrbV3.spin = v end)
sliderRow(megaPageV2, "Ring tilt", -90, 90, Config.saturnOrbV3.tilt, " deg", function(v) Config.saturnOrbV3.tilt = v; clearSaturnOrbV3() end)
sliderRow(megaPageV2, "Ring layers", 2, 12, Config.saturnOrbV3.ringLayers, "", function(v) Config.saturnOrbV3.ringLayers = v; clearSaturnOrbV3() end)
sliderRow(megaPageV2, "Core brightness", 1, 12, Config.saturnOrbV3.coreBrightness, "", function(v) Config.saturnOrbV3.coreBrightness = v; clearSaturnOrbV3() end)
toggleRow(megaPageV2, "Orb V3 particles", Config.saturnOrbV3.particles, function(v) Config.saturnOrbV3.particles = v; clearSaturnOrbV3() end)
toggleRow(megaPageV2, "Orb V3 glow", Config.saturnOrbV3.glow, function(v) Config.saturnOrbV3.glow = v; clearSaturnOrbV3() end)

local renderMegaV2 = pages.render or pages.gui
section(renderMegaV2, "WEATHER SHADER V3 (wet gloss rain)")
toggleRow(renderMegaV2, "Weather shader V3", Config.weatherShaderV3.enabled, function(v)
    Config.weatherShaderV3.enabled = v
    if v then buildWeatherShaderV3() else clearWeatherShaderV3() end
end)
sliderRow(renderMegaV2, "Wet gloss V3", 0, 1, Config.weatherShaderV3.wetGloss, "", function(v)
    Config.weatherShaderV3.wetGloss = v; clearWeatherShaderV3()
end)
colorPicker(renderMegaV2, "Reflect color V3", Config.weatherShaderV3, "reflectColor", function() clearWeatherShaderV3() end)
sliderRow(renderMegaV2, "Puddle count", 5, 40, Config.weatherShaderV3.puddleCount, "", function(v)
    Config.weatherShaderV3.puddleCount = v; clearWeatherShaderV3()
end)
sliderRow(renderMegaV2, "Puddle rate", 0, 80, Config.weatherShaderV3.puddleRate, "", function(v)
    Config.weatherShaderV3.puddleRate = v; clearWeatherShaderV3()
end)
toggleRow(renderMegaV2, "Snow accumulation V3", Config.weatherShaderV3.snowAccum, function(v)
    Config.weatherShaderV3.snowAccum = v; clearWeatherShaderV3()
end)
toggleRow(renderMegaV2, "Puddle sparkle V3", Config.weatherShaderV3.sparkle, function(v)
    Config.weatherShaderV3.sparkle = v; clearWeatherShaderV3()
end)

section(renderMegaV2, "MINECRAFT FOG V3 (animated)")
toggleRow(renderMegaV2, "MC fog V3", Config.mcFogV3.enabled, function(v)
    Config.mcFogV3.enabled = v
    if v then buildMcFogV3() else clearMcFogV3() end
end)
colorPicker(renderMegaV2, "Fog V3 color", Config.mcFogV3, "color", function() clearMcFogV3() end)
sliderRow(renderMegaV2, "Fog V3 density", 0, 1, Config.mcFogV3.density, "", function(v) Config.mcFogV3.density = v end)
sliderRow(renderMegaV2, "Fog V3 start", 0, 100, Config.mcFogV3.start, " stud", function(v) Config.mcFogV3.start = v end)
sliderRow(renderMegaV2, "Fog V3 height", 2, 40, Config.mcFogV3.height, " stud", function(v) Config.mcFogV3.height = v end)
sliderRow(renderMegaV2, "Fog V3 haze", 0, 1, Config.mcFogV3.haze, "", function(v) Config.mcFogV3.haze = v end)
sliderRow(renderMegaV2, "Fog V3 layers", 1, 8, Config.mcFogV3.layers, "", function(v) Config.mcFogV3.layers = v; clearMcFogV3() end)
toggleRow(renderMegaV2, "Fog V3 animate", Config.mcFogV3.animate, function(v) Config.mcFogV3.animate = v end)
sliderRow(renderMegaV2, "Flow speed", 0.2, 4, Config.mcFogV3.flowSpeed, "x", function(v) Config.mcFogV3.flowSpeed = v end)

local _origUpdateExpansion17 = updateExpansion
updateExpansion = function(dt)
    if _origUpdateExpansion17 then pcall(_origUpdateExpansion17, dt) end
    updateGiantAuraV2(dt)
    updateSaturnOrbV3(dt)
    updateWeatherShaderV3(dt)
    updateMcFogV3(dt)
end
    print("Expansion 17 loaded: 50 premium auras V2, Saturn orb V3, weather shader V3, MC fog V3")
end

initCosmeticsAndMusic()



