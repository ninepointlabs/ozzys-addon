-- DoT tracker (feature "dots"): your DoTs on your current target.
--
-- A small plain frame (not secure). It runs a 0.25 s ticker only while the
-- feature is on and you have a living enemy target; otherwise the ticker is
-- cancelled and the frame hidden. Text comes from Modules/Dots.lua, which
-- says "hidden" when Forever hides the target's auras.
local _, ns = ...
local UI = ns.UI

local DF = {}
ns.DotFrame = DF
DF.MAX = 6
local f, ticker

local function cfg() return ns.db.char.dots end

local function build()
    if f then return f end
    f = CreateFrame("Frame", "OzzysDotFrame", UIParent, "BackdropTemplate")
    f:SetSize(200, 30)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    UI.Backdrop(f, { 0.05, 0.05, 0.07, 0.75 }, UI.C.border)
    f:SetScript("OnDragStart", function(self) if not cfg().locked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, rel, x, y = self:GetPoint()
        cfg().point = { point, rel, x, y }
    end)
    f.title = UI.Text(f, 10, UI.C.dim)
    f.title:SetPoint("TOPLEFT", 8, -5)
    f.title:SetText("YOUR DOTS ON TARGET")
    f.lines = {}
    for i = 1, DF.MAX do
        local icon = f:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetPoint("TOPLEFT", 8, -18 - (i - 1) * 17)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local text = UI.Text(f, 11)
        text:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        text:SetWidth(170)
        text:SetWordWrap(false)
        f.lines[i] = { icon = icon, text = text }
    end
    DF.Place()
    f:Hide()
    return f
end

function DF.Place()
    if not f then return end
    f:ClearAllPoints()
    local p = cfg().point
    if p then f:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4]) else f:SetPoint("CENTER", UIParent, "CENTER", 220, -60) end
end

local COLORS = { on = UI.C.good, off = UI.C.warn, hidden = UI.C.dim }

local function draw()
    if not f then return end
    local rows = ns.Dots.Rows()
    local n = math.min(#rows, DF.MAX)
    for i = 1, DF.MAX do
        local line, r = f.lines[i], rows[i]
        if r and i <= n then
            line.icon:SetTexture(r.icon)
            line.icon:Show()
            line.text:SetTextColor(unpack(COLORS[r.state]))
            line.text:SetText(ns.Dots.RowText(r))
            line.text:Show()
        else
            line.icon:Hide()
            line.text:Hide()
        end
    end
    f:SetHeight(22 + n * 17)
end
DF.Draw = draw

local function stopTicker()
    if ticker then ticker:Cancel() ticker = nil end
end

function DF.Refresh()
    if not ns.db then return end
    if not ns.Features.On("dots") or not ns.isWarlock or not ns.Dots.Active() then
        stopTicker()
        if f then f:Hide() end
        return
    end
    build()
    draw()
    f:Show()
    if not ticker then ticker = C_Timer.NewTicker(0.25, function() pcall(draw) end) end
end

function DF.Ticking() return ticker ~= nil end
function DF.IsShown() return f and f:IsShown() or false end
