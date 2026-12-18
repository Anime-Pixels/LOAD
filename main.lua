--========================================================
-- ANIME PIXEL LEGENDS - LOADING SCREEN V5.2
-- SOLID BLACK BACKGROUND | NO OUTSIDE PARTICLES
-- 2D PIXEL ART STYLE (PURPLE PANEL + GOLD FRAME)
-- REALISTIC LOAD TO 95% + SLOW CRAWL TO 100%
-- + FLOATING SWORD, WAVE TITLE, BOUNCING SQUARES
-- VOLT EXECUTOR | CLIENT-SIDE VISUAL ONLY
--========================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("PixelLoadingUI")
if Old then Old:Destroy() end

--========================================================
-- CONFIGURATION
--========================================================

local TITLE_TEXT = "ANIME PIXEL LEGENDS"
local SUBTITLE_TEXT = "Loading your script progress"
local DONE_TEXT = "Progress loaded!"

-- Hanggang saan ang "normal" na loading
local STOP_AT = 95
-- Gaano katagal (seconds) bago umabot ng 95%
local LOAD_DURATION = 12
-- Gaano katagal mula 95% hanggang 100% (600 = 10 minutes)
local FINAL_DURATION = 600
-- 2 = smooth na pabagal, 3 = sobrang bagal sa dulo
local SLOWDOWN_POWER = 2

-- true = may manipis na pixel progress bar sa baba ng panel
-- false = eksaktong kamukha ng image (walang bar)
local SHOW_PROGRESS = false

local PANEL_W, PANEL_H = 560, 320

--========================================================
-- COLORS
--========================================================

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local C = {
    BG         = rgb(0, 0, 0),
    GOLD       = rgb(255, 212, 72),
    GOLD_LIGHT = rgb(255, 240, 150),
    GOLD_DARK  = rgb(222, 132, 32),
    INSET      = rgb(30, 24, 62),
    PANEL      = rgb(46, 38, 98),
    PANEL_HI   = rgb(64, 55, 130),
    PANEL_LO   = rgb(38, 31, 82),
    TEXT       = rgb(208, 200, 238),
    TEXT_SHADE = rgb(24, 18, 48),
    OUTLINE    = rgb(18, 12, 30),
    YELLOW     = rgb(255, 206, 46),
    PINK       = rgb(255, 112, 182),
    CYAN       = rgb(122, 222, 255),
    WHITE      = rgb(255, 255, 255),
    SHINE      = rgb(255, 250, 210),
}

-- Kulay ng bawat letra sa pixel art
local PIXEL_COLORS = {
    G = C.GOLD,
    Y = C.GOLD_LIGHT,
    D = rgb(145, 100, 15),
    W = rgb(238, 240, 250),
    S = rgb(178, 186, 205),
    s = rgb(110, 115, 130),
    K = rgb(130, 76, 38),
    O = C.OUTLINE,
    P = rgb(255, 130, 180),
    p = rgb(255, 195, 220),
    R = rgb(235, 50, 70),
    B = rgb(60, 140, 255),
    b = rgb(150, 205, 255),
    M = rgb(155, 70, 230),
    m = rgb(205, 150, 255),
}

--========================================================
-- HELPERS
--========================================================

local function Box(Parent, Color, Pos, Size, Z)
    local F = Instance.new("Frame")
    F.BackgroundColor3 = Color
    F.BorderSizePixel = 0
    F.Position = Pos
    F.Size = Size
    F.ZIndex = Z or 1
    F.Parent = Parent
    return F
end

local function BuildSprite(Parent, Grid, PixelSize, Z)
    local Pixels = {}
    local Rows, Cols = #Grid, #Grid[1]

    for r = 1, Rows do
        for c = 1, Cols do
            local Char = string.sub(Grid[r], c, c)
            local Color = PIXEL_COLORS[Char]
            if Color then
                local Px = Box(
                    Parent, Color,
                    UDim2.fromOffset((c - 1) * PixelSize, (r - 1) * PixelSize),
                    UDim2.fromOffset(PixelSize, PixelSize),
                    Z
                )
                table.insert(Pixels, {Frame = Px, Char = Char, R = r, C = c, Base = Color})
            end
        end
    end

    return Vector2.new(Cols * PixelSize, Rows * PixelSize), Pixels
end

-- Maliit na pixel "twinkle" (plus shape) na lumalaki tapos nawawala
local function Sparkle(Parent, X, Y, Color, PxSize, Z)
    local s = PxSize or 3
    local Holder = Instance.new("Frame")
    Holder.AnchorPoint = Vector2.new(0.5, 0.5)
    Holder.Position = UDim2.fromOffset(X, Y)
    Holder.Size = UDim2.fromOffset(s, s)
    Holder.BackgroundTransparency = 1
    Holder.ZIndex = Z or 8
    Holder.Parent = Parent

    local Offsets = {{0, 0}, {-s, 0}, {s, 0}, {0, -s}, {0, s}, {-2 * s, 0}, {2 * s, 0}, {0, -2 * s}, {0, 2 * s}}
    for i, o in ipairs(Offsets) do
        local P = Box(Holder, i == 1 and C.WHITE or Color, UDim2.fromOffset(o[1], o[2]), UDim2.fromOffset(s, s), Z or 8)
        if i > 5 then P.BackgroundTransparency = 0.4 end
    end

    local Scale = Instance.new("UIScale")
    Scale.Scale = 0
    Scale.Parent = Holder

    TweenService:Create(Scale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1.2}):Play()
    task.delay(0.2, function()
        local T = TweenService:Create(Scale, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0})
        T:Play()
        T.Completed:Connect(function() Holder:Destroy() end)
    end)
end

--========================================================
-- GUI SETUP
--========================================================

local Screen = Instance.new("ScreenGui")
Screen.Name = "PixelLoadingUI"
Screen.IgnoreGuiInset = true
Screen.ResetOnSpawn = false
Screen.DisplayOrder = 999999
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.Parent = PlayerGui

local Background = Box(Screen, C.BG, UDim2.new(), UDim2.fromScale(1, 1), 1)

--========================================================
-- CLEAN BLACK BACKGROUND (NO OUTSIDE PARTICLES)
--========================================================

--========================================================
-- PANEL HOLDER (AUTO-FIT SA SCREEN + ENTRANCE SCALE)
--========================================================

local Holder = Instance.new("Frame")
Holder.Name = "PanelHolder"
Holder.AnchorPoint = Vector2.new(0.5, 0.5)
Holder.Position = UDim2.fromScale(0.5, 0.5)
Holder.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
Holder.BackgroundTransparency = 1
Holder.ZIndex = 10
Holder.Parent = Background

local FitScale = Instance.new("UIScale")
FitScale.Parent = Holder

local function UpdateFit()
    local Cam = workspace.CurrentCamera
    if not Cam then return end
    local Vp = Cam.ViewportSize
    FitScale.Scale = math.clamp(
        math.min((Vp.X - 40) / PANEL_W, (Vp.Y - 120) / PANEL_H),
        0.45, 1.25
    )
end
UpdateFit()

local FitConn
if workspace.CurrentCamera then
    FitConn = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateFit)
end

local Wrapper = Instance.new("Frame")
Wrapper.Size = UDim2.fromScale(1, 1)
Wrapper.BackgroundTransparency = 1
Wrapper.ZIndex = 10
Wrapper.Parent = Holder

local EnterScale = Instance.new("UIScale")
EnterScale.Scale = 0.6
EnterScale.Parent = Wrapper

-- Drop shadow ng panel
local PanelShadow = Box(Wrapper, rgb(0, 0, 0), UDim2.fromOffset(8, 8), UDim2.fromScale(1, 1), 1)
PanelShadow.BackgroundTransparency = 1

-- CanvasGroup para sabay-sabay mag-fade lahat ng laman
local Panel = Instance.new("CanvasGroup")
Panel.Name = "MainPanel"
Panel.Size = UDim2.fromScale(1, 1)
Panel.BackgroundColor3 = C.GOLD
Panel.BorderSizePixel = 0
Panel.GroupTransparency = 1
Panel.ZIndex = 2
Panel.Parent = Wrapper

--========================================================
-- PIXEL BORDER (GOLD FRAME + PURPLE INSIDE)
--========================================================

-- Gold frame: liwanag sa taas, orange sa kanan at baba
Box(Panel, C.GOLD_LIGHT, UDim2.new(), UDim2.new(1, -6, 0, 3), 1)
Box(Panel, C.GOLD_DARK, UDim2.new(1, -6, 0, 0), UDim2.new(0, 6, 1, 0), 1)
Box(Panel, C.GOLD_DARK, UDim2.new(0, 0, 1, -6), UDim2.new(1, 0, 0, 6), 1)

-- Madilim na inset line
Box(Panel, C.INSET, UDim2.fromOffset(9, 9), UDim2.new(1, -18, 1, -18), 2)

-- Purple na loob
Box(Panel, C.PANEL, UDim2.fromOffset(13, 13), UDim2.new(1, -26, 1, -26), 3)

-- Highlight sa taas/kaliwa, shade sa baba
Box(Panel, C.PANEL_HI, UDim2.fromOffset(13, 13), UDim2.new(1, -26, 0, 4), 4)
Box(Panel, C.PANEL_HI, UDim2.fromOffset(13, 13), UDim2.new(0, 4, 1, -26), 4)
Box(Panel, C.PANEL_LO, UDim2.new(0, 13, 1, -17), UDim2.new(1, -26, 0, 4), 4)

--========================================================
-- CORNER GOLD DOTS
--========================================================

local CornerDots = {}
local DOT = 7
local DotPositions = {
    {22, 22},
    {PANEL_W - 22 - DOT, 22},
    {PANEL_W - 22 - DOT, PANEL_H - 22 - DOT},
    {22, PANEL_H - 22 - DOT},
}

for _, P in ipairs(DotPositions) do
    Box(Panel, C.OUTLINE, UDim2.fromOffset(P[1] + 2, P[2] + 2), UDim2.fromOffset(DOT, DOT), 5)
    local Dot = Box(Panel, C.GOLD, UDim2.fromOffset(P[1], P[2]), UDim2.fromOffset(DOT, DOT), 6)
    table.insert(CornerDots, Dot)
end

--========================================================
-- FLOATING PIXEL SWORD
--========================================================

local SWORD_Y = 72
local SWORD_PX = 5

local SWORD_GRID = {
    "...........OOO",
    "..........OWWO",
    ".........OWWSO",
    "........OWWSO.",
    ".......OWWSO..",
    "......OWWSO...",
    ".....OWWSO....",
    ".OO.OWWSO.....",
    ".OGOWWSO......",
    "..OGOSO.......",
    "..OKGO........",
    ".OKOOGO.......",
    "OYOO..OO......",
    "OOO...........",
}

-- Glow diamonds sa likod ng espada
local function MakeGlow(Size, Transparency)
    local G = Instance.new("Frame")
    G.AnchorPoint = Vector2.new(0.5, 0.5)
    G.Position = UDim2.new(0.5, 0, 0, SWORD_Y)
    G.Size = UDim2.fromOffset(Size, Size)
    G.Rotation = 45
    G.BackgroundColor3 = C.GOLD_LIGHT
    G.BackgroundTransparency = Transparency
    G.BorderSizePixel = 0
    G.ZIndex = 5
    G.Parent = Panel
    local S = Instance.new("UIScale")
    S.Parent = G
    return G, S
end

local GlowA, GlowAScale = MakeGlow(70, 0.92)
local GlowB, GlowBScale = MakeGlow(46, 0.86)

-- Anino sa ilalim ng espada
local SwordShadow = Instance.new("Frame")
SwordShadow.AnchorPoint = Vector2.new(0.5, 0.5)
SwordShadow.Position = UDim2.new(0.5, 0, 0, SWORD_Y + 46)
SwordShadow.Size = UDim2.fromOffset(46, 6)
SwordShadow.BackgroundColor3 = rgb(0, 0, 0)
SwordShadow.BackgroundTransparency = 1
SwordShadow.BorderSizePixel = 0
SwordShadow.ZIndex = 5
SwordShadow.Parent = Panel
local ShadowCorner = Instance.new("UICorner")
ShadowCorner.CornerRadius = UDim.new(1, 0)
ShadowCorner.Parent = SwordShadow

local SwordHolder = Instance.new("Frame")
SwordHolder.Name = "Sword"
SwordHolder.AnchorPoint = Vector2.new(0.5, 0.5)
SwordHolder.Position = UDim2.new(0.5, 0, 0, SWORD_Y - 80)
SwordHolder.BackgroundTransparency = 1
SwordHolder.ZIndex = 7
SwordHolder.Parent = Panel

local SwordSize, SwordPixels = BuildSprite(SwordHolder, SWORD_GRID, SWORD_PX, 7)
SwordHolder.Size = UDim2.fromOffset(SwordSize.X, SwordSize.Y)

--========================================================
-- WAVY TITLE (BAWAT LETRA GUMAGALAW)
--========================================================

local TITLE_Y = 150
local TITLE_SIZE = 34
local TITLE_FONT = Enum.Font.Arcade
local LETTER_GAP = 2

local TitleRow = Instance.new("Frame")
TitleRow.AnchorPoint = Vector2.new(0.5, 0.5)
TitleRow.Position = UDim2.new(0.5, 0, 0, TITLE_Y)
TitleRow.BackgroundTransparency = 1
TitleRow.ZIndex = 7
TitleRow.Parent = Panel

local TitleScale = Instance.new("UIScale")
TitleScale.Parent = TitleRow

local Letters = {}
local CursorX = 0

for i = 1, #TITLE_TEXT do
    local Ch = string.sub(TITLE_TEXT, i, i)
    local W = TextService:GetTextSize(Ch, TITLE_SIZE, TITLE_FONT, Vector2.new(500, 500)).X
    if Ch == " " then W = math.max(W, TITLE_SIZE * 0.45) end

    local Slot = Instance.new("Frame")
    Slot.Position = UDim2.fromOffset(CursorX, 0)
    Slot.Size = UDim2.fromOffset(W, TITLE_SIZE + 8)
    Slot.BackgroundTransparency = 1
    Slot.ZIndex = 7
    Slot.Parent = TitleRow

    local Mover = Instance.new("Frame")
    Mover.Size = UDim2.fromScale(1, 1)
    Mover.BackgroundTransparency = 1
    Mover.ZIndex = 7
    Mover.Parent = Slot

    local Shadow = Instance.new("TextLabel")
    Shadow.Position = UDim2.fromOffset(3, 3)
    Shadow.Size = UDim2.fromScale(1, 1)
    Shadow.BackgroundTransparency = 1
    Shadow.Text = Ch
    Shadow.Font = TITLE_FONT
    Shadow.TextSize = TITLE_SIZE
    Shadow.TextColor3 = rgb(110, 50, 18)
    Shadow.TextTransparency = 1
    Shadow.ZIndex = 7
    Shadow.Parent = Mover

    local Main = Instance.new("TextLabel")
    Main.Size = UDim2.fromScale(1, 1)
    Main.BackgroundTransparency = 1
    Main.Text = Ch
    Main.Font = TITLE_FONT
    Main.TextSize = TITLE_SIZE
    Main.TextColor3 = C.WHITE
    Main.TextStrokeColor3 = rgb(60, 28, 10)
    Main.TextStrokeTransparency = 1
    Main.TextTransparency = 1
    Main.ZIndex = 8
    Main.Parent = Mover

    local Grad = Instance.new("UIGradient")
    Grad.Rotation = 90
    Grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, rgb(255, 240, 120)),
        ColorSequenceKeypoint.new(0.55, rgb(255, 206, 60)),
        ColorSequenceKeypoint.new(1, rgb(240, 150, 35)),
    })
    Grad.Parent = Main

    table.insert(Letters, {
        Mover = Mover, Main = Main, Shadow = Shadow,
        CenterX = CursorX + W / 2, Index = i, IsSpace = Ch == " ",
    })

    CursorX += W + LETTER_GAP
end

local TitleWidth = CursorX - LETTER_GAP
TitleRow.Size = UDim2.fromOffset(TitleWidth, TITLE_SIZE + 8)
TitleScale.Scale = math.min(1, (PANEL_W - 80) / TitleWidth)

--========================================================
-- SUBTITLE "Loading your progress..."
--========================================================

local SUB_Y = 224

local function MakeSub(Offset, Color, Z)
    local L = Instance.new("TextLabel")
    L.AnchorPoint = Vector2.new(0.5, 0.5)
    L.Position = UDim2.new(0.5, Offset, 0, SUB_Y + Offset)
    L.Size = UDim2.fromOffset(PANEL_W - 60, 26)
    L.BackgroundTransparency = 1
    L.RichText = true
    L.Font = Enum.Font.Arcade
    L.TextSize = 19
    L.TextColor3 = Color
    L.Text = SUBTITLE_TEXT
    L.ZIndex = Z
    L.Parent = Panel
    return L
end

local SubShadow = MakeSub(2, C.TEXT_SHADE, 6)
local Subtitle = MakeSub(0, C.TEXT, 7)

local function SetSubtitle(Text)
    SubShadow.Text = Text
    Subtitle.Text = Text
end

--========================================================
-- LOADING PERCENT (GITNA, SA ILALIM NG TITLE)
--========================================================

local PCT_Y = 191

local PctHolder = Instance.new("Frame")
PctHolder.AnchorPoint = Vector2.new(0.5, 0.5)
PctHolder.Position = UDim2.new(0.5, 0, 0, PCT_Y)
PctHolder.Size = UDim2.fromOffset(160, 30)
PctHolder.BackgroundTransparency = 1
PctHolder.ZIndex = 7
PctHolder.Parent = Panel

local PctScale = Instance.new("UIScale")
PctScale.Parent = PctHolder

local function MakePct(Offset, Color, Z)
    local L = Instance.new("TextLabel")
    L.Position = UDim2.fromOffset(Offset, Offset)
    L.Size = UDim2.fromScale(1, 1)
    L.BackgroundTransparency = 1
    L.Font = Enum.Font.Arcade
    L.TextSize = 26
    L.TextColor3 = Color
    L.Text = "0%"
    L.ZIndex = Z
    L.Parent = PctHolder
    return L
end

local PctShadow = MakePct(3, rgb(110, 50, 18), 7)
local PctLabel = MakePct(0, C.WHITE, 8)
PctLabel.TextStrokeColor3 = rgb(60, 28, 10)
PctLabel.TextStrokeTransparency = 0.4

local PctGrad = Instance.new("UIGradient")
PctGrad.Rotation = 90
PctGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, rgb(255, 240, 120)),
    ColorSequenceKeypoint.new(0.55, rgb(255, 206, 60)),
    ColorSequenceKeypoint.new(1, rgb(240, 150, 35)),
})
PctGrad.Parent = PctLabel

local LastWhole = -1

local function SetPercent(Value, WithDecimal)
    local Text
    if WithDecimal then
        Text = string.format("%.1f%%", math.floor(Value * 10) / 10)
    else
        Text = math.floor(Value) .. "%"
    end
    PctLabel.Text = Text
    PctShadow.Text = Text

    -- Maliit na "pop" tuwing nadadagdagan ng buong numero
    local Whole = math.floor(Value)
    if Whole ~= LastWhole then
        LastWhole = Whole
        PctScale.Scale = 1.18
        TweenService:Create(PctScale,
            TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    end
end

--========================================================
-- BOUNCING SQUARES (YELLOW, PINK, CYAN)
--========================================================

local SQ = 30
local SQUARE_BASE_Y = PANEL_H - 28

local SquareRow = Instance.new("Frame")
SquareRow.AnchorPoint = Vector2.new(0.5, 1)
SquareRow.Position = UDim2.new(0.5, 0, 0, SQUARE_BASE_Y)
SquareRow.Size = UDim2.fromOffset(160, 70)
SquareRow.BackgroundTransparency = 1
SquareRow.ZIndex = 7
SquareRow.Parent = Panel

local Squares = {}
local SQUARE_COLORS = {C.YELLOW, C.PINK, C.CYAN}

for i, Color in ipairs(SQUARE_COLORS) do
    local XOff = (i - 2) * 46

    local Shade = Instance.new("Frame")
    Shade.AnchorPoint = Vector2.new(0.5, 0.5)
    Shade.Position = UDim2.new(0.5, XOff, 1, -3)
    Shade.Size = UDim2.fromOffset(28, 5)
    Shade.BackgroundColor3 = rgb(0, 0, 0)
    Shade.BackgroundTransparency = 0.6
    Shade.BorderSizePixel = 0
    Shade.ZIndex = 7
    Shade.Parent = SquareRow
    local SC = Instance.new("UICorner")
    SC.CornerRadius = UDim.new(1, 0)
    SC.Parent = Shade

    local Sq = Instance.new("Frame")
    Sq.AnchorPoint = Vector2.new(0.5, 0.5)
    Sq.Size = UDim2.fromOffset(SQ, SQ)
    Sq.BackgroundColor3 = Color
    Sq.BorderSizePixel = 0
    Sq.ZIndex = 8
    Sq.Parent = SquareRow

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = C.OUTLINE
    Stroke.Thickness = 3
    Stroke.LineJoinMode = Enum.LineJoinMode.Miter
    Stroke.Parent = Sq

    -- Pixel highlight sa loob
    local Hi = Box(Sq, C.WHITE, UDim2.fromOffset(4, 4), UDim2.fromOffset(7, 4), 9)
    Hi.BackgroundTransparency = 0.45
    local Hi2 = Box(Sq, C.WHITE, UDim2.fromOffset(4, 8), UDim2.fromOffset(4, 4), 9)
    Hi2.BackgroundTransparency = 0.45

    table.insert(Squares, {Frame = Sq, Shade = Shade, XOff = XOff})
end

--========================================================
-- OPTIONAL PROGRESS BAR
--========================================================

local BarFill
if SHOW_PROGRESS then
    local BarBack = Box(Panel, C.INSET, UDim2.new(0, 40, 1, -26), UDim2.new(1, -80, 0, 6), 6)
    BarFill = Box(BarBack, C.GOLD, UDim2.new(), UDim2.fromScale(0, 1), 7)
end

local function SetProgress(Value, WithDecimal)
    SetPercent(Value, WithDecimal)
    if BarFill then
        BarFill.Size = UDim2.fromScale(math.floor(Value / 100 * 40) / 40, 1)
    end
end

--========================================================
-- MAIN ANIMATION LOOP (2D)
--========================================================

local StartClock = os.clock()
local ExitStart = nil
local Done = false

local JumpHeight = 18
local JumpPeriod = 1.1

local NextSwordSparkle = 1.0
local NextTitleSparkle = 1.6
local NextShine = 1.4
local ShineStart = nil

local RenderConn = RunService.Heartbeat:Connect(function()
    local Now = os.clock()
    local t = Now - StartClock
    local Fade = ExitStart and math.clamp((Now - ExitStart) / 0.45, 0, 1) or 0

    -- Solid black background; no particles outside the panel
    Background.BackgroundColor3 = C.BG
    Background.BackgroundTransparency = Fade
    PanelShadow.BackgroundTransparency = math.max(0.45 + 0.55 * (1 - math.min(t / 0.35, 1)), 0.45 + 0.55 * Fade)

    -- Corner dots: kislap paikot
    for i, Dot in ipairs(CornerDots) do
        local Pulse = math.max(0, math.sin(t * 3 - (i - 1) * 1.57))
        Dot.BackgroundColor3 = C.GOLD:Lerp(C.WHITE, Pulse * 0.75)
    end

    -- Sword: bagsak na may bounce, tapos lutang
    local DropA = math.clamp((t - 0.15) / 0.75, 0, 1)
    local Drop = (1 - TweenService:GetValue(DropA, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)) * -90
    local Bob = math.floor(math.sin(t * 2.2) * 5 + 0.5) * DropA
    local SwordY = SWORD_Y + Bob + Drop

    SwordHolder.Position = UDim2.new(0.5, 0, 0, SwordY)
    SwordHolder.Rotation = math.sin(t * 1.4) * 6 * DropA

    GlowA.Rotation = 45 + t * 25
    GlowB.Rotation = 45 - t * 40
    GlowAScale.Scale = (1 + math.sin(t * 3) * 0.1) * DropA
    GlowBScale.Scale = (1 + math.sin(t * 3 + 1.5) * 0.12) * DropA

    SwordShadow.Size = UDim2.fromOffset(46 - Bob * 2, 6)
    SwordShadow.BackgroundTransparency = math.clamp(0.62 + Bob * 0.025 + (1 - DropA) * 0.4, 0, 1)

    -- Shine na dumadaan sa blade
    if t >= NextShine then
        ShineStart = t
        NextShine = t + 2.4
    end
    local ShinePos = ShineStart and (-6 + (t - ShineStart) / 0.45 * 20) or nil
    if ShineStart and t - ShineStart > 0.5 then ShineStart = nil end

    for _, Px in ipairs(SwordPixels) do
        if Px.Char == "W" or Px.Char == "S" then
            local On = ShinePos and math.abs((Px.C - Px.R) - ShinePos) <= 1.2
            Px.Frame.BackgroundColor3 = On and C.SHINE or Px.Base
        end
    end

    -- Sparkle sa blade
    if t >= NextSwordSparkle and DropA >= 1 then
        NextSwordSparkle = t + math.random(5, 12) / 10
        local K = math.random()
        Sparkle(Panel,
            PANEL_W / 2 + 22 - K * 30 + math.random(-8, 8),
            SwordY - 27 + K * 30 + math.random(-8, 8),
            C.GOLD_LIGHT, 2, 9)
    end

    -- Title: isa-isang lilitaw, tapos alon
    local RevealStart = 0.35
    for _, L in ipairs(Letters) do
        local A = math.clamp((t - RevealStart - L.Index * 0.045) / 0.25, 0, 1)
        local Wave = math.floor(math.sin(t * 3.2 - L.Index * 0.42) * 3 + 0.5)
        local Pop = (1 - TweenService:GetValue(A, Enum.EasingStyle.Back, Enum.EasingDirection.Out)) * -22

        L.Mover.Position = UDim2.fromOffset(0, Wave * A + Pop)
        L.Main.TextTransparency = 1 - A
        L.Main.TextStrokeTransparency = 1 - A * 0.6
        L.Shadow.TextTransparency = 1 - A
    end

    if t >= NextTitleSparkle and t > 1.5 then
        NextTitleSparkle = t + math.random(8, 18) / 10
        local L
        repeat L = Letters[math.random(1, #Letters)] until not L.IsSpace
        local S = TitleScale.Scale
        Sparkle(Panel,
            PANEL_W / 2 + (L.CenterX - TitleWidth / 2) * S + math.random(-6, 6),
            TITLE_Y - 14 * S + math.random(-4, 4),
            C.WHITE, 2, 9)
    end

    -- Subtitle dots (hindi gumagalaw yung text dahil invisible yung kulang na dots)
    if not Done then
        local N = math.floor(t * 3) % 4
        local Hidden = 3 - N
        local Text = SUBTITLE_TEXT .. string.rep(".", N)
        if Hidden > 0 then
            Text ..= '<font transparency="1">' .. string.rep(".", Hidden) .. "</font>"
        end
        SetSubtitle(Text)
    end

    -- Bouncing squares: talon, ikot, squash pag-landing
    for i, S in ipairs(Squares) do
        local Local = t - (i - 1) * 0.16
        local P = (Local % JumpPeriod) / JumpPeriod
        local Jumps = math.floor(Local / JumpPeriod)

        local H, SX, SY, Rot = 0, 1, 1, 0
        if P < 0.5 then
            local A = P / 0.5
            H = math.sin(A * math.pi) * JumpHeight
            Rot = A * 90
            local St = math.abs(math.cos(A * math.pi))
            SX = 1 - 0.08 * St
            SY = 1 + 0.12 * St
        elseif P < 0.64 then
            local A = (P - 0.5) / 0.14
            local Sq = math.sin(A * math.pi)
            SX = 1 + 0.28 * Sq
            SY = 1 - 0.25 * Sq
        end

        H = math.floor(H + 0.5)
        local W = math.floor(SQ * SX + 0.5)
        local Ht = math.floor(SQ * SY + 0.5)

        S.Frame.Size = UDim2.fromOffset(W, Ht)
        S.Frame.Position = UDim2.new(0.5, S.XOff, 1, -8 - Ht / 2 - H)
        S.Frame.Rotation = Jumps * 90 + Rot

        local HN = H / math.max(JumpHeight, 1)
        S.Shade.Size = UDim2.fromOffset(28 * (1 - HN * 0.45), 5)
        S.Shade.BackgroundTransparency = 0.55 + HN * 0.3
    end
end)

--========================================================
-- ENTRANCE ANIMATION
--========================================================

TweenService:Create(EnterScale,
    TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
TweenService:Create(Panel,
    TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {GroupTransparency = 0}):Play()

--========================================================
-- PHASE 1 + 2: REALISTIC LOADING 0% -> 95%
--========================================================

local Percentage = 0
SetProgress(0)
task.wait(0.6)

local AvgStepTime = 0.09
local Steps = LOAD_DURATION / AvgStepTime
local AvgIncrement = STOP_AT / Steps

while Percentage < STOP_AT do
    local Increment = AvgIncrement * (math.random(30, 180) / 100)
    if math.random() < 0.06 then Increment *= 3 end

    Percentage = math.min(Percentage + Increment, STOP_AT)
    SetProgress(Percentage)

    local Delay = math.random(4, 14) / 100
    if math.random() < 0.05 then Delay = math.random(40, 120) / 100 end
    task.wait(Delay)
end

Percentage = STOP_AT
SetProgress(Percentage)
task.wait(1.5)

--========================================================
-- PHASE 3: 95% -> 100% PABAGAL NG PABAGAL
--========================================================

local FinalStart = os.clock()
local Remaining = 100 - STOP_AT

while true do
    local Progress = math.min((os.clock() - FinalStart) / FINAL_DURATION, 1)
    local Eased = 1 - (1 - Progress) ^ SLOWDOWN_POWER
    Percentage = STOP_AT + Eased * Remaining
    SetProgress(Percentage, true)

    if Progress >= 1 then break end
    task.wait(0.1)
end

SetProgress(100)

--========================================================
-- COMPLETED: CELEBRATE
--========================================================

Done = true
SetSubtitle(DONE_TEXT)

-- 100% na malaking pop
PctLabel.Text = "100%"
PctShadow.Text = "100%"
PctScale.Scale = 1.45
TweenService:Create(PctScale,
    TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1.1}):Play()
Subtitle.TextColor3 = C.GOLD_LIGHT

JumpHeight = 32
JumpPeriod = 0.8

for i = 1, 10 do
    local Angle = (i / 10) * math.pi * 2
    Sparkle(Panel,
        PANEL_W / 2 + math.cos(Angle) * 55,
        SWORD_Y + math.sin(Angle) * 40,
        i % 2 == 0 and C.GOLD_LIGHT or C.CYAN, 3, 9)
end

task.wait(1.4)

--========================================================
-- EXIT ANIMATION
--========================================================

ExitStart = os.clock()

local Fade = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

TweenService:Create(EnterScale, Fade, {Scale = 0.85}):Play()
TweenService:Create(Panel, Fade, {GroupTransparency = 1}):Play()

task.wait(0.5)

RenderConn:Disconnect()
if FitConn then FitConn:Disconnect() end
Screen:Destroy()

--========================================================
-- END ANIME PIXEL LEGENDS LOADING V5.1 - NO FALLING ITEMS
--========================================================
