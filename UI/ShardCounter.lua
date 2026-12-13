-- Soul Shard counter (feature "shards", option "counter"): a small movable
-- frame with the shard icon and your count. Plain frame (not secure): it only
-- shows text. Click opens the shard guide; drag to move unless locked.
local _, ns = ...
local UI = ns.UI

local SC = {}
ns.ShardCounter = SC
local f

local function cfg() return ns.db.char.shards end

local function build()
    if f then return f end
    f = CreateFrame("Button", "OzzysShardCounter", UIParent, "BackdropTemplate")
    f:SetSize(92, 30)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    UI.Backdrop(f, { 0.05, 0.05, 0.07, 0.82 }, UI.C.border)
    f:SetScript("OnDragStart", function(self) if not cfg().locked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, rel, x, y = self:GetPoint()
        cfg().point = { point, rel, x, y }
    end)
    f:SetScript("OnClick", function() UI.Open(ns.Features.On("guides") and "learn" or "home", "Shards and stones") end)
    f:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Soul Shards")
        local st = self.state
        if st then
            GameTooltip:AddLine(ns.Shards.Summary(st), 1, 1, 1, true)
            GameTooltip:AddLine(("Low at %d · you want at most %d"):format(cfg().low, cfg().cap), 0.8, 0.8, 0.8, true)
        end
        GameTooltip:AddLine("Click: open · Drag: move", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(20, 20)
    f.icon:SetPoint("LEFT", 6, 0)
    f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    f.icon:SetTexture(ns.Shards.ICON)
    f.text = UI.Text(f, 14)
    f.text:SetPoint("LEFT", f.icon, "RIGHT", 6, 0)
    f.text:SetWordWrap(false)
    SC.Place()
    return f
end

function SC.Place()
    if not f then return end
    f:ClearAllPoints()
    local p = cfg().point
    if p then f:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4]) else f:SetPoint("BOTTOM", UIParent, "BOTTOM", -150, 232) end
end

-- What the counter shows (tests read it): text, colour key, visible.
function SC.View(st)
    st = st or ns.Shards.State()
    local show = ns.Features.On("shards") and cfg().counter and ns.isWarlock or false
    local kind = (st.count == 0 and st.inUse and "bad") or ((st.low or not st.roomForShard) and "warn") or (st.over and "info") or "text"
    local text = tostring(st.count)
    if cfg().cap then text = text .. " / " .. cfg().cap end
    return text, kind, show, st
end

local COLORS = { bad = UI.C.bad, warn = UI.C.warn, info = UI.C.info, text = UI.C.text }

function SC.Refresh()
    if not ns.db then return end
    if not ns.Features.On("shards") or not cfg().counter then
        if f then f:Hide() end
        return
    end
    local text, kind, show, st = SC.View()
    if not show then if f then f:Hide() end return end
    build()
    f.state = st
    f.text:SetText(text)
    f.text:SetTextColor(unpack(COLORS[kind]))
    f:SetWidth(40 + f.text:GetStringWidth())
    f:Show()
end

function SC.IsShown() return f and f:IsShown() or false end
