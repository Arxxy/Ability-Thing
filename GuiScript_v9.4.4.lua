-- ============================================
--  GuiScript_v9.4.4.lua  (LocalScript)  - MODIFIED
--  v9.4.4 — Removed persistent transparent overlay (fixed) — Internet tab kept
--  Place inside: StarterPlayerScripts or StarterGui
-- ============================================

local VERSION = "v9.4.4"

-- ============================================
--  WHAT'S NEW
-- ============================================
local WHATS_NEW = {
    ["v9.2.0"] = { count = 4, changes = {
        "Full visual rework — charcoal + violet/teal frosted theme",
        "Teal + violet accent palette — modern neon look",
        "Subtle pulse glow on accents",
        "Cleaner header and button glow",
    }},
    ["v9.4.4"] = { count = 2, changes = {
        "Fixed float icon toggle & added robust open/close functions",
        "Per-version settings filename and white icons",
    }},
}

-- ============================================
--  PALETTE — charcoal + violet/teal + soft white
-- ============================================
local C = {
    BG       = Color3.fromRGB(10, 12, 18),    -- deep charcoal
    SURFACE  = Color3.fromRGB(20, 24, 30),   -- muted panel
    SURFACE2 = Color3.fromRGB(28, 32, 40),   -- raised surface
    BORDER   = Color3.fromRGB(70, 50, 110),  -- violet border
    ACCENT   = Color3.fromRGB(76, 217, 196), -- teal
    ACCENT2  = Color3.fromRGB(170, 80, 230), -- violet
    ACCENT3  = Color3.fromRGB(240, 245, 255), -- soft white
    GREEN    = Color3.fromRGB(80, 210, 140),
    RED      = Color3.fromRGB(220, 60, 80),
    ORANGE   = Color3.fromRGB(255, 160, 40),
    TEXT     = Color3.fromRGB(230, 235, 245),
    TEXT_DIM = Color3.fromRGB(120, 135, 155),
    WHITE    = Color3.fromRGB(255, 255, 255),
    SHADOW   = Color3.fromRGB(0, 0, 0),
}

local FONT_COLOR = C.WHITE -- brighter font color for readability

-- ============================================
--  Services
-- ============================================
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local HttpService      = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================
--  UTILS: Gradients, z-index enforcement
-- ============================================
local function applyGradient(obj, topColor, bottomColor)
    local g = Instance.new("UIGradient", obj)
    g.Color    = ColorSequence.new(topColor, bottomColor)
    g.Rotation = 90
    return g
end

local function forceHighZIndex(root, z)
    z = z or 99999
    pcall(function()
        if root:IsA("GuiBase2d") then root.ZIndex = z end
    end)
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("GuiBase2d") then
            pcall(function() d.ZIndex = z end)
        end
    end
end

-- ============================================
--  PULSE EFFECT (debounced per-control)
-- ============================================
local _lastPulse = {}
local PULSE_MIN_INTERVAL = 0.28

local function pulseEffect(parent, color)
    if not parent or not parent:IsA("GuiObject") then return end
    local now = tick()
    if _lastPulse[parent] and now - _lastPulse[parent] < PULSE_MIN_INTERVAL then return end
    _lastPulse[parent] = now
    
    local p = Instance.new("Frame")
    p.Name = "PulseEffect"
    p.Size = UDim2.new(0.92, 0, 0.92, 0)
    p.Position = UDim2.new(0.04, 0, 0.04, 0)
    p.BackgroundColor3 = color or parent.BackgroundColor3 or C.ACCENT
    p.BackgroundTransparency = 0.65
    p.BorderSizePixel = 0
    p.ZIndex = (parent.ZIndex or 2) + 2
    Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)
    p.Parent = parent

    local tween = TweenService:Create(p, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(1.3, 0, 1.3, 0),
        Position = UDim2.new(-0.15*0.5, 0, -0.15*0.5, 0),
        BackgroundTransparency = 1,
    })
    tween:Play()
    tween.Completed:Connect(function() p:Destroy() end)
end

-- additional content truncated for brevity