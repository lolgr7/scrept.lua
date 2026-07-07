-- خدمات اللعبة
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

-- ==============================================
-- 🔒 نظام القائمة السوداء / المسموح بهم فقط
-- ==============================================
local AllowedUsers = {
    -- ضع هنا أسماء اللاعبين المسموح لهم باستخدام السكربت
    [""] = true,       -- اسمك هنا
    ["PlayerName2"] = true, -- أضف أي أسماء أخرى تريدها
    ["AdminUser"] = true
}

-- التحقق من صلاحية المستخدم فور تشغيل السكربت
local LocalPlayer = Players.LocalPlayer
if not AllowedUsers[LocalPlayer.Name] then
    -- إظهار رسالة رفض ثم إيقاف السكربت تماماً
    local DeniedGui = Instance.new("ScreenGui")
    DeniedGui.Name = "AccessDenied"
    DeniedGui.Parent = game.CoreGui
    DeniedGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    local Frame = Instance.new("Frame")
    Frame.Parent = DeniedGui
    Frame.BackgroundColor3 = Color3.fromRGB(20, 5, 5)
    Frame.BorderColor3 = Color3.fromRGB(180, 30, 30)
    Frame.Position = UDim2.new(0.5, -180, 0.5, -60)
    Frame.Size = UDim2.new(0, 360, 0, 120)
    
    local Text = Instance.new("TextLabel")
    Text.Parent = Frame
    Text.BackgroundTransparency = 1
    Text.Size = UDim2.new(1, 0, 1, 0)
    Text.Font = Enum.Font.GothamBold
    Text.Text = "❌ الوصول مرفوض\nأنت غير مسموح لك باستخدام هذا السكربت"
    Text.TextColor3 = Color3.fromRGB(255, 80, 80)
    Text.TextSize = 16
    Text.TextWrapped = true
    
    task.wait(3.5)
    DeniedGui:Destroy()
    error("تم رفض الوصول: المستخدم غير مسموح به") -- إيقاف السكربت نهائياً
end

-- المتغيرات الأساسية بعد التحقق
local player = LocalPlayer
local playerName = player.Name
local container = Workspace:WaitForChild(playerName, 15)

-- باقي الإعدادات والمتغيرات كما هي سابقاً
local SkyPresets = {
    Orange = {
        SkyboxBk = "rbxassetid://75806894209584",
        SkyboxDn = "rbxassetid://88955070832523",
        SkyboxFt = "rbxassetid://137588397191887",
        SkyboxLf = "rbxassetid://124955584991258",
        SkyboxRt = "rbxassetid://140343245463200",
        SkyboxUp = "rbxassetid://134383800716949"
    },
    Aurora = {
        SkyboxBk = "rbxassetid://128600713462148",
        SkyboxDn = "rbxassetid://129205524771926",
        SkyboxFt = "rbxassetid://91295549823939",
        SkyboxLf = "rbxassetid://78049621027692",
        SkyboxRt = "rbxassetid://97339481871314",
        SkyboxUp = "rbxassetid://85412515491070"
    },
    ["Purple Thing"] = {
        SkyboxBk = "rbxassetid://16553658937",
        SkyboxDn = "rbxassetid://16553660713",
        SkyboxFt = "rbxassetid://16553662144",
        SkyboxLf = "rbxassetid://16553664042",
        SkyboxRt = "rbxassetid://16553665766",
        SkyboxUp = "rbxassetid://16553667750"
    },
    ["Universe Thing"] = {
        SkyboxBk = "rbxassetid://159454299",
        SkyboxDn = "rbxassetid://159454296",
        SkyboxFt = "rbxassetid://159454293",
        SkyboxLf = "rbxassetid://159454286",
        SkyboxRt = "rbxassetid://159454300",
        SkyboxUp = "rbxassetid://159454288"
    },
    ["Moonlight"] = {
        SkyboxBk = "rbxassetid://116261899350523",
        SkyboxDn = "rbxassetid://92257816837512",
        SkyboxFt = "rbxassetid://108326981730305",
        SkyboxLf = "rbxassetid://131834280163741",
        SkyboxRt = "rbxassetid://99525277797873",
        SkyboxUp = "rbxassetid://125425274451894"
    }
}

local SkyEnabled = true
local ShadowsDisabled = false
local ShadowConnection = nil
local ActiveSniperMode = nil
local WeaponConnection = nil
local DiscordLink = "https://discord.gg/2STNU8PZH"

local DefaultWeaponSettings = {
    ["Sniper"] = { AimDelay = 0.25, Recoil = 2, Instability = 1.5, Scope = true },
    ["G36"] = { AimDelay = 0.15 },
    ["GR7"] = { AimDelay = 0.2, Recoil = 2.5, Instability = 1.8, Scope = true }
}

local SniperModes = {
    OG = {
        ["Sniper"] = { AimDelay = 0, Recoil = 0.5, Instability = 1, Scope = false },
        ["G36"] = { AimDelay = 0 },
        ["GR7"] = { AimDelay = 0, Recoil = 1.2, Instability = 2.1, Scope = true }
    },
    Speed = {
        ["Sniper"] = { AimDelay = 0.1, Recoil = 4.5, Instability = 2.7, Scope = true },
        ["G36"] = { AimDelay = 0.1 },
        ["GR7"] = { AimDelay = 0.35, Recoil = 5.2, Instability = 2.1, Scope = true }
    }
}

-- دالة تطبيق السماء المخصصة
local function applyCustomSky(presetName)
    if not SkyEnabled then return end
    
    for _, child in pairs(Lighting:GetChildren()) do
        if child:IsA("Sky") or child:IsA("Atmosphere") then
            child:Destroy()
        end
    end

    local settings = SkyPresets[presetName]
    local NewSky = Instance.new("Sky")
    NewSky.Name = "CustomSky_"..presetName
    NewSky.SkyboxBk = settings.SkyboxBk
    NewSky.SkyboxDn = settings.SkyboxDn
    NewSky.SkyboxFt = settings.SkyboxFt
    NewSky.SkyboxLf = settings.SkyboxLf
    NewSky.SkyboxRt = settings.SkyboxRt
    NewSky.SkyboxUp = settings.SkyboxUp
    NewSky.Parent = Lighting

    local Atmosphere = Instance.new("Atmosphere")
    Atmosphere.Density = 0.05
    Atmosphere.Offset = 0
    Atmosphere.Parent = Lighting
end

local function resetDefaultSky()
    for _, child in pairs(Lighting:GetChildren()) do
        if child:IsA("Sky") or child:IsA("Atmosphere") then
            child:Destroy()
        end
    end
    Lighting.Brightness = 2
    Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
end

local function applyWeaponSettings(settings)
    if not container then return end
    
    for _, inst in pairs(container:GetChildren()) do
        if inst:IsA("BasePart") or inst:IsA("Model") then
            local weaponSettings = settings[inst.Name]
            if weaponSettings then
                for k, v in pairs(weaponSettings) do
                    inst:SetAttribute(k, v)
                end
            end
        end
    end

    if WeaponConnection then WeaponConnection:Disconnect() end
    WeaponConnection = container.ChildAdded:Connect(function(inst)
        task.wait()
        if inst:IsA("BasePart") or inst:IsA("Model") then
            local weaponSettings = settings[inst.Name]
            if weaponSettings then
                for k, v in pairs(weaponSettings) do
                    inst:SetAttribute(k, v)
                end
            end
        end
    end)
end

local function updateSniperButtons()
    if ActiveSniperMode == "OG" then
        OGSniperButton.BackgroundColor3 = Color3.fromRGB(30, 150, 60)
        OGSniperButton.Text = "✅ OG Sniper (مفعل)"
        SniperSpeedBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 200)
        SniperSpeedBtn.Text = "⚡ Sniper Speed"
    elseif ActiveSniperMode == "Speed" then
        SniperSpeedBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 60)
        SniperSpeedBtn.Text = "✅ Sniper Speed (مفعل)"
        OGSniperButton.BackgroundColor3 = Color3.fromRGB(50, 180, 120)
        OGSniperButton.Text = "🎯 OG Sniper"
    else
        OGSniperButton.BackgroundColor3 = Color3.fromRGB(50, 180, 120)
        OGSniperButton.Text = "🎯 OG Sniper"
        SniperSpeedBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 200)
        SniperSpeedBtn.Text = "⚡ Sniper Speed"
    end
end

local function showNotification(text)
    NotificationText.Text = text
    NotificationFrame.Visible = true
    NotificationFrame.BackgroundTransparency = 1
    TweenService:Create(NotificationFrame, TweenInfo.new(0.3), {BackgroundTransparency = 0.1}):Play()
    task.wait(2.5)
    TweenService:Create(NotificationFrame, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    task.wait(0.3)
    NotificationFrame.Visible = false
end

-- ==============================
-- واجهة القائمة
-- ==============================
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Sidebar = Instance.new("Frame")
local ContentArea = Instance.new("Frame")
local MenuTitle = Instance.new("TextLabel")

local EnvButton = Instance.new("TextButton")
local CombatButton = Instance.new("TextButton")
local DiscordButton = Instance.new("TextButton")

local EnvPage = Instance.new("Frame")
local SkyToggleLabel = Instance.new("TextLabel")
local SkyTrueBtn = Instance.new("TextButton")
local SkyFalseBtn = Instance.new("TextButton")
local OrangeSkyBtn = Instance.new("TextButton")
local GreenSkyBtn = Instance.new("TextButton")
local PurpleSkyBtn = Instance.new("TextButton")
local UniverseSkyBtn = Instance.new("TextButton")
local MoonlightSkyBtn = Instance.new("TextButton")
local HideShadowsBtn = Instance.new("TextButton")

local CombatPage = Instance.new("Frame")
local OGSniperButton = Instance.new("TextButton")
local SniperSpeedBtn = Instance.new("TextButton")
local ResetWeaponsBtn = Instance.new("TextButton")

local DiscordPage = Instance.new("Frame")
local DiscordTitle = Instance.new("TextLabel")
local DiscordLinkDisplay = Instance.new("TextLabel")

local HideButton = Instance.new("TextButton")
local ExitButton = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")

local NotificationFrame = Instance.new("Frame")
local NotificationText = Instance.new("TextLabel")

ScreenGui.Name = "ByGR7Menu"
ScreenGui.Parent = game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 18, 30)
MainFrame.BorderColor3 = Color3.fromRGB(40, 70, 120)
MainFrame.Position = UDim2.new(0.02, 0, 0.02, 0)
MainFrame.Size = UDim2.new(0, 450, 0, 620)
MainFrame.Active = true
MainFrame.Draggable = true

Sidebar.Name = "Sidebar"
Sidebar.Parent = MainFrame
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 28, 48)
Sidebar.Size = UDim2.new(0, 130, 1, 0)

MenuTitle.Name = "MenuTitle"
MenuTitle.Parent = Sidebar
MenuTitle.BackgroundTransparency = 1
MenuTitle.Position = UDim2.new(0, 10, 0, 15)
MenuTitle.Size = UDim2.new(1, -20, 0, 30)
MenuTitle.Font = Enum.Font.GothamBold
MenuTitle.Text = "📋 By GR7"
MenuTitle.TextColor3 = Color3.fromRGB(200, 220, 255)
MenuTitle.TextSize = 15

EnvButton.Name = "EnvButton"
EnvButton.Parent = Sidebar
EnvButton.BackgroundColor3 = Color3.fromRGB(30, 50, 90)
EnvButton.Position = UDim2.new(0, 10, 0, 55)
EnvButton.Size = UDim2.new(1, -20, 0, 35)
EnvButton.Font = Enum.Font.GothamSemibold
EnvButton.Text = "🌍 Environment"
EnvButton.TextColor3 = Color3.fromRGB(180, 210, 255)
EnvButton.TextSize = 13

CombatButton.Name = "CombatButton"
CombatButton.Parent = Sidebar
CombatButton.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
CombatButton.Position = UDim2.new(0, 10, 0, 95)
CombatButton.Size = UDim2.new(1, -20, 0, 35)
CombatButton.Font = Enum.Font.GothamSemibold
CombatButton.Text = "⚔️ Combat"
CombatButton.TextColor3 = Color3.fromRGB(150, 170, 200)
CombatButton.TextSize = 13

DiscordButton.Name = "DiscordButton"
DiscordButton.Parent = Sidebar
DiscordButton.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
DiscordButton.Position = UDim2.new(0, 10, 0, 135)
DiscordButton.Size = UDim2.new(1, -20, 0, 35)
DiscordButton.Font = Enum.Font.GothamSemibold
DiscordButton.Text = "💬 Discord"
DiscordButton.TextColor3 = Color3.fromRGB(150, 170, 200)
DiscordButton.TextSize = 13

ContentArea.Name = "ContentArea"
ContentArea.Parent = MainFrame
ContentArea.BackgroundTransparency = 1
ContentArea.Position = UDim2.new(0, 140, 0, 10)
ContentArea.Size = UDim2.new(1, -150, 1, -20)

-- صفحة البيئة
EnvPage.Name = "EnvPage"
EnvPage.Parent = ContentArea
EnvPage.BackgroundTransparency = 1
EnvPage.Size = UDim2.new(1, 0, 1, 0)

local EnvTitle = Instance.new("TextLabel")
EnvTitle.Parent = EnvPage
EnvTitle.BackgroundTransparency = 1
EnvTitle.Position = UDim2.new(0, 5, 0, 5)
EnvTitle.Size = UDim2.new(1, -10, 0, 25)
EnvTitle.Font = Enum.Font.GothamBold
EnvTitle.Text = "🌍 Environment"
EnvTitle.TextColor3 = Color3.fromRGB(200, 220, 255)
EnvTitle.TextSize = 16

SkyToggleLabel.Parent = EnvPage
SkyToggleLabel.BackgroundTransparency = 1
SkyToggleLabel.Position = UDim2.new(0, 5, 0, 40)
SkyToggleLabel.Size = UDim2.new(1, -10, 0, 20)
SkyToggleLabel.Font = Enum.Font.GothamSemibold
SkyToggleLabel.Text = "🔘 تفعيل السماء المخصصة:"
SkyToggleLabel.TextColor3 = Color3.fromRGB(170, 180, 210)
SkyToggleLabel.TextSize = 13

SkyTrueBtn.Parent = EnvPage
SkyTrueBtn.BackgroundColor3 = Color3.fromRGB(30, 90, 50)
SkyTrueBtn.Position = UDim2.new(0, 5, 0, 65)
SkyTrueBtn.Size = UDim2.new(0, 100, 0, 30)
SkyTrueBtn.Font = Enum.Font.GothamBold
SkyTrueBtn.Text = "✅ نعم"
SkyTrueBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
SkyTrueBtn.TextSize = 13

SkyFalseBtn.Parent = EnvPage
SkyFalseBtn.BackgroundColor3 = Color3.fromRGB(90, 30, 30)
SkyFalseBtn.Position = UDim2.new(0, 115, 0, 65)
SkyFalseBtn.Size = UDim2.new(0, 100, 0, 30)
SkyFalseBtn.Font = Enum.Font.GothamBold
SkyFalseBtn.Text = "❌ لا"
SkyFalseBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
SkyFalseBtn.TextSize = 13

OrangeSkyBtn.Parent = EnvPage
OrangeSkyBtn.BackgroundColor3 = Color3.fromRGB(120, 70, 30)
OrangeSkyBtn.Position = UDim2.new(0, 5, 0, 105)
OrangeSkyBtn.Size = UDim2.new(1, -10, 0, 35)
OrangeSkyBtn.Font = Enum.Font.GothamSemibold
OrangeSkyBtn.Text = "🧡 سماء برتقالية"
OrangeSkyBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
OrangeSkyBtn.TextSize = 14

GreenSkyBtn.Parent = EnvPage
GreenSkyBtn.BackgroundColor3 = Color3.fromRGB(30, 80, 70)
GreenSkyBtn.Position = UDim2.new(0, 5, 0, 145)
GreenSkyBtn.Size = UDim2.new(1, -10, 0, 35)
GreenSkyBtn.Font = Enum.Font.GothamSemibold
GreenSkyBtn.Text = "💚 سماء Aurora"
GreenSkyBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
GreenSkyBtn.TextSize = 14

PurpleSkyBtn.Parent = EnvPage
PurpleSkyBtn.BackgroundColor3 = Color3.fromRGB(70, 40, 100)
PurpleSkyBtn.Position = UDim2.new(0, 5, 0, 185)
PurpleSkyBtn.Size = UDim2.new(1, -10, 0, 35)
PurpleSkyBtn.Font = Enum.Font.GothamSemibold
PurpleSkyBtn.Text = "💜 Purple Thing"
PurpleSkyBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
PurpleSkyBtn.TextSize = 14

UniverseSkyBtn.Parent = EnvPage
UniverseSkyBtn.BackgroundColor3 = Color3.fromRGB(30, 60, 110)
UniverseSkyBtn.Position = UDim2.new(0, 5, 0, 225)
UniverseSkyBtn.Size = UDim2.new(1, -10, 0, 35)
UniverseSkyBtn.Font = Enum.Font.GothamSemibold
UniverseSkyBtn.Text = "🌌 Universe Thing"
UniverseSkyBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
UniverseSkyBtn.TextSize = 14

MoonlightSkyBtn.Parent = EnvPage
MoonlightSkyBtn.BackgroundColor3 = Color3.fromRGB(40, 50, 90)
MoonlightSkyBtn.Position = UDim2.new(0, 5, 0, 265)
MoonlightSkyBtn.Size = UDim2.new(1, -10, 0, 35)
MoonlightSkyBtn.Font = Enum.Font.GothamSemibold
MoonlightSkyBtn.Text = "🌙 Moonlight"
MoonlightSkyBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
MoonlightSkyBtn.TextSize = 14

HideShadowsBtn.Parent = EnvPage
HideShadowsBtn.BackgroundColor3 = Color3.fromRGB(35, 70, 120)
HideShadowsBtn.Position = UDim2.new(0, 5, 0, 305)
HideShadowsBtn.Size = UDim2.new(1, -10, 0, 35)
HideShadowsBtn.Font = Enum.Font.GothamSemibold
HideShadowsBtn.Text = "🌑 إخفاء الظلال والعشب"
HideShadowsBtn.TextColor3 = Color3.fromRGB(220, 240, 255)
HideShadowsBtn.TextSize = 14

-- صفحة القتال
CombatPage.Name = "CombatPage"
CombatPage.Parent = ContentArea
CombatPage.BackgroundTransparency = 1
CombatPage.Visible = false
CombatPage.Size = UDim2.new(1, 0, 1, 0)

local CombatTitle = Instance.new("TextLabel")
CombatTitle.Parent = CombatPage
CombatTitle.BackgroundTransparency = 1
CombatTitle.Position = UDim2.new(0, 5, 0, 5)
CombatTitle.Size = UDim2.new(1, -10, 0, 25)
CombatTitle.Font = Enum.Font.GothamBold
CombatTitle.Text = "⚔️ Combat"
CombatTitle.TextColor3 = Color3.fromRGB(200, 220, 255)
CombatTitle.TextSize = 16

OGSniperButton.Parent = CombatPage
OGSniperButton.BackgroundColor3 = Color3.fromRGB(50, 180, 120)
OGSniperButton.Position = UDim2.new(0, 5, 0, 40)
OGSniperButton.Size = UDim2.new(1, -10, 0, 35)
OGSniperButton.Font = Enum.Font.GothamSemibold
OGSniperButton.Text = "🎯 OG Sniper"
OGSniperButton.TextColor3 = Color3.fromRGB(255, 255, 255)
OGSniperButton.TextSize = 14

SniperSpeedBtn.Parent = CombatPage
SniperSpeedBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 200)
SniperSpeedBtn.Position = UDim2.new(0, 5, 0, 85)
SniperSpeedBtn.Size = UDim2.new(1, -10, 0, 35)
SniperSpeedBtn.Font = Enum.Font.GothamSemibold
SniperSpeedBtn.Text = "⚡ Sniper Speed"
SniperSpeedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SniperSpeedBtn.TextSize = 14

ResetWeaponsBtn.Parent = CombatPage
ResetWeaponsBtn.BackgroundColor3 = Color3.fromRGB(180, 140, 40)
ResetWeaponsBtn.Position = UDim2.new(0, 5, 0, 130)
ResetWeaponsBtn.Size = UDim2.new(1, -10, 0, 35)
ResetWeaponsBtn.Font = Enum.Font.GothamSemibold
ResetWeaponsBtn.Text = "🔄 إعادة إعدادات الأسلحة الافتراضية"
ResetWeaponsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ResetWeaponsBtn.TextSize = 14

-- صفحة الديسكورد
DiscordPage.Name = "DiscordPage"
DiscordPage.Parent = ContentArea
DiscordPage.BackgroundTransparency = 1
DiscordPage.Visible = false
DiscordPage.Size = UDim2.new(1, 0, 1, 0)

DiscordTitle.Parent = DiscordPage
DiscordTitle.BackgroundTransparency = 1
DiscordTitle.Position = UDim2.new(0, 5, 0, 5)
DiscordTitle.Size = UDim2.new(1, -10, 0, 35)
DiscordTitle.Font = Enum.Font.GothamBold
DiscordTitle.Text = "💬 رابط السيرفر تم نسخه تلقائياً!"
DiscordTitle.TextColor3 = Color3.fromRGB(200, 220, 255)
DiscordTitle.TextSize = 16

DiscordLinkDisplay.Parent = DiscordPage
DiscordLinkDisplay.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
DiscordLinkDisplay.BorderColor3 = Color3.fromRGB(50, 80, 130)
DiscordLinkDisplay.Position = UDim2.new(0, 5, 0, 55)
DiscordLinkDisplay.Size = UDim2.new(1, -10, 0, 45)
DiscordLinkDisplay.Font = Enum.Font.Gotham
DiscordLinkDisplay.Text = DiscordLink
DiscordLinkDisplay.TextColor3 = Color3.fromRGB(180, 210, 255)
DiscordLinkDisplay.TextSize = 13
DiscordLinkDisplay.TextWrapped = true

-- أزرار التحكم السفلي
HideButton.Parent = MainFrame
HideButton.BackgroundColor3 = Color3.fromRGB(80, 60, 30)
HideButton.Position = UDim2.new(0, 10, 1, -70)
HideButton.Size = UDim2.new(0, 110, 0, 25)
HideButton.Font = Enum.Font.GothamSemibold
HideButton.Text = "🙈 إخفاء"
HideButton.TextColor3 = Color3.fromRGB(255, 255, 255)
HideButton.TextSize = 12

ExitButton.Parent = MainFrame
ExitButton.BackgroundColor3 = Color3.fromRGB(90, 30, 30)
ExitButton.Position = UDim2.new(0, 10, 1, -40)
ExitButton.Size = UDim2.new(0, 110, 0, 25)
ExitButton.Font = Enum.Font.GothamSemibold
ExitButton.Text = "❌ خروج"
ExitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ExitButton.TextSize = 12

StatusLabel.Parent = MainFrame
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0, 145, 1, -30)
StatusLabel.Size = UDim2.new(1, -155, 0, 20)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Text = "✅ جاهز للعمل"
StatusLabel.TextColor3 = Color3.fromRGB(150, 170, 200)
StatusLabel.TextSize = 11

NotificationFrame.Parent = ScreenGui
NotificationFrame.BackgroundColor3 = Color3.fromRGB(15, 25, 45)
NotificationFrame.BorderColor3 = Color3.fromRGB(50, 80, 130)
NotificationFrame.Position = UDim2.new(0.5, -160, 0.5, -30)
NotificationFrame.Size = UDim2.new(0, 320, 0, 60)
NotificationFrame.Visible = false
NotificationFrame.BackgroundTransparency = 0.1
NotificationFrame.BorderSizePixel = 2

NotificationText.Parent = NotificationFrame
NotificationText.BackgroundTransparency = 1
NotificationText.Size = UDim2.new(1, 0, 1, 0)
NotificationText.Font = Enum.Font.GothamBold
NotificationText.TextColor3 = Color3.fromRGB(220, 240, 255)
NotificationText.TextSize = 15
NotificationText.TextWrapped = true

-- ==============================
-- تبديل الصفحات
-- ==============================
local function switchPage(pageName)
    EnvPage.Visible = false
    CombatPage.Visible = false
    DiscordPage.Visible = false

    EnvButton.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
    EnvButton.TextColor3 = Color3.fromRGB(150, 170, 200)
    CombatButton.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
    CombatButton.TextColor3 = Color3.fromRGB(150, 170, 200)
    DiscordButton.BackgroundColor3 = Color3.fromRGB(20, 35, 60)
    DiscordButton.TextColor3 = Color3.fromRGB(150, 170, 200)

    if pageName == "Environment" then
        EnvPage.Visible = true
        EnvButton.BackgroundColor3 = Color3.fromRGB(30, 50, 90)
        EnvButton.TextColor3 = Color3.fromRGB(180, 210, 255)
    elseif pageName == "Combat" then
        CombatPage.Visible = true
        CombatButton.BackgroundColor3 = Color3.fromRGB(30, 50, 90)
        CombatButton.TextColor3 = Color3.fromRGB(180, 210, 255)
    elseif pageName == "Discord" then
        DiscordPage.Visible = true
        DiscordButton.BackgroundColor3 = Color3.fromRGB(30, 50, 90)
        DiscordButton.TextColor3 = Color3.fromRGB(180, 210, 255)
        setclipboard(DiscordLink)
        showNotification("✅ تم نسخ رابط الديسكورد تلقائياً!")
    end
end

-- ==============================
-- وظائف الأزرار
-- ==============================
EnvButton.MouseButton1Click:Connect(function() switchPage("Environment") end)
CombatButton.MouseButton1Click:Connect(function() switchPage("Combat") end)
DiscordButton.MouseButton1Click:Connect(function() switchPage("Discord") end)

SkyTrueBtn.MouseButton1Click:Connect(function()
    SkyEnabled = true
    SkyTrueBtn.BackgroundColor3 = Color3.fromRGB(30, 90, 50)
    SkyFalseBtn.BackgroundColor3 = Color3.fromRGB(90, 30, 30)
    showNotification("✅ تم تفعيل السماء المخصصة")
    StatusLabel.Text = "✅ سماء مخصصة مفعلة"
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

SkyFalseBtn.MouseButton1Click:Connect(function()
    SkyEnabled = false
    SkyFalseBtn.BackgroundColor3 = Color3.fromRGB(70, 20, 20)
    SkyTrueBtn.BackgroundColor3 = Color3.fromRGB(30, 90, 50)
    resetDefaultSky()
    showNotification("❌ تم إيقاف السماء المخصصة | عودة للسماء العادية")
    StatusLabel.Text = "✅ سماء عادية"
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

OrangeSkyBtn.MouseButton1Click:Connect(function()
    if SkyEnabled then
        applyCustomSky("Orange")
        showNotification("🧡 تم التبديل لسماء برتقالية")
        StatusLabel.Text = "✅ سماء برتقالية"
    else
        showNotification("⚠️ قم بتفعيل السماء المخصصة أولاً!")
    end
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

GreenSkyBtn.MouseButton1Click:Connect(function()
    if SkyEnabled then
        applyCustomSky("Aurora")
        showNotification("💚 تم التبديل لسماء Aurora")
        StatusLabel.Text = "✅ سماء Aurora"
    else
        showNotification("⚠️ قم بتفعيل السماء المخصصة أولاً!")
    end
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

PurpleSkyBtn.MouseButton1Click:Connect(function()
    if SkyEnabled then
        applyCustomSky("Purple Thing")
        showNotification("💜 تم التبديل لسماء Purple Thing")
        StatusLabel.Text = "✅ سماء Purple Thing"
    else
        showNotification("⚠️ قم بتفعيل السماء المخصصة أولاً!")
    end
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

UniverseSkyBtn.MouseButton1Click:Connect(function()
    if SkyEnabled then
        applyCustomSky("Universe Thing")
        showNotification("🌌 تم التبديل لسماء Universe Thing")
        StatusLabel.Text = "✅ سماء Universe Thing"
    else
        showNotification("⚠️ قم بتفعيل السماء المخصصة أولاً!")
    end
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

MoonlightSkyBtn.MouseButton1Click:Connect(function()
    if SkyEnabled then
        applyCustomSky("Moonlight")
        showNotification("🌙 تم التبديل لسماء Moonlight")
        StatusLabel.Text = "✅ سماء Moonlight"
    else
        showNotification("⚠️ قم بتفعيل السماء المخصصة أولاً!")
    end
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

HideShadowsBtn.MouseButton1Click:Connect(function()
    local Terrain = Workspace:FindFirstChildOfClass("Terrain")
    if not ShadowsDisabled then
        ShadowsDisabled = true
        HideShadowsBtn.BackgroundColor3 = Color3.fromRGB(60, 100, 180)
        HideShadowsBtn.Text = "☀️ إظهار الظلال والعشب"
        
        Lighting.GlobalShadows = false
        Lighting.ShadowSoftness = 0
        ShadowConnection = RunService.RenderStepped:Connect(function()
            Lighting.Brightness = 6
            Lighting.OutdoorAmbient = Color3.fromRGB(50, 50, 50)
            Lighting.GlobalShadows = false
            if Terrain and Terrain.Decoration == true then
                Terrain.Decoration = false
            end
        end)
        
        showNotification("🌑 تم إيقاف الظلال والعشب (زيادة الأداء)")
        StatusLabel.Text = "✅ الظلال معطلة"
    else
        ShadowsDisabled = false
        HideShadowsBtn.BackgroundColor3 = Color3.fromRGB(80, 120, 200)
        HideShadowsBtn.Text = "🌑 إخفاء الظلال والعشب"
        
        if ShadowConnection then ShadowConnection:Disconnect() end
        Lighting.GlobalShadows = true
        Lighting.ShadowSoftness = 0.2
        Lighting.Brightness = 2
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        if Terrain then Terrain.Decoration = true end
        
        showNotification("☀️ تم إعادة الظلال والعشب")
        StatusLabel.Text = "✅ الظلال مفعلة"
    end
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

OGSniperButton.MouseButton1Click:Connect(function()
    if ActiveSniperMode == "OG" then
        ActiveSniperMode = nil
        if WeaponConnection then WeaponConnection:Disconnect() end
        applyWeaponSettings(DefaultWeaponSettings)
        showNotification("❌ تم إيقاف OG Sniper")
        StatusLabel.Text = "✅ وضع القنص معطل"
    else
        ActiveSniperMode = "OG"
        applyWeaponSettings(SniperModes.OG)
        showNotification("✅ تم تفعيل OG Sniper")
        StatusLabel.Text = "✅ OG Sniper مفعلة"
    end
    updateSniperButtons()
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

SniperSpeedBtn.MouseButton1Click:Connect(function()
    if ActiveSniperMode == "Speed" then
        ActiveSniperMode = nil
        if WeaponConnection then WeaponConnection:Disconnect() end
        applyWeaponSettings(DefaultWeaponSettings)
        showNotification("❌ تم إيقاف Sniper Speed")
        StatusLabel.Text = "✅ وضع القنص معطل"
    else
        ActiveSniperMode = "Speed"
        applyWeaponSettings(SniperModes.Speed)
        showNotification("✅ تم تفعيل Sniper Speed")
        StatusLabel.Text = "✅ Sniper Speed مفعلة"
    end
    updateSniperButtons()
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

ResetWeaponsBtn.MouseButton1Click:Connect(function()
    ActiveSniperMode = nil
    if WeaponConnection then WeaponConnection:Disconnect() end
    applyWeaponSettings(DefaultWeaponSettings)
    updateSniperButtons()
    showNotification("🔄 تم إعادة إعدادات الأسلحة الافتراضية")
    StatusLabel.Text = "✅ إعدادات الأسلحة افتراضية"
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

-- زر الإخفاء
HideButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    showNotification("ℹ️ تم إخفاء القائمة | اضغط K للإظهار")
    StatusLabel.Text = "✅ القائمة مخفية"
    task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
end)

-- زر الخروج
ExitButton.MouseButton1Click:Connect(function()
    showNotification("❌ يتم إغلاق القائمة...")
    task.wait(0.8)
    if ShadowConnection then ShadowConnection:Disconnect() end
    if WeaponConnection then WeaponConnection:Disconnect() end
    ScreenGui:Destroy()
end)

-- مفتاح الإظهار/الإخفاء K
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.K then
        MainFrame.Visible = not MainFrame.Visible
        if MainFrame.Visible then
            showNotification("✅ تم إظهار القائمة (مفتاح K)")
            StatusLabel.Text = "✅ القائمة ظاهرة"
        else
            showNotification("ℹ️ تم إخفاء القائمة (مفتاح K)")
            StatusLabel.Text = "✅ القائمة مخفية"
        end
        task.wait(2) StatusLabel.Text = "✅ جاهز للعمل"
    end
end)

print("📋 تم تحميل القائمة بنجاح ✅")
print("🔹 مفتاح الإظهار/الإخفاء: K")
print("🔹 نظام القائمة السوداء مفعول ✅")
print("🔹 فقط المستخدمين المسموح لهم يمكنهم تشغيل السكربت")