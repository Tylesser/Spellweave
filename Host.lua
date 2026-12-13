local addonName, ns = ...
local L = ns.L

-- Tylesser - Spellweave (2026-12-13): what the shared files Styles.lua, FX.lua and CastBars.lua (the same as
-- Codex's Modules/Bars) need from their host. Settings in SpellweaveDB.settings. Starts at PLAYER_LOGIN, unless
-- Codex runs its own Cast bars module (the player forced it on there): then Codex does the job.

local T = ns.T
local CB = {}
ns.castbars = CB

ns.TITLE = "Tylesser - Spellweave"
ns.PREFIX = T.Prefix("Spellweave")
CB.MEDIA = "Interface\\AddOns\\Spellweave\\Media\\"

local function DB()
  if type(SpellweaveDB) ~= "table" then
    SpellweaveDB = {}
  end
  return SpellweaveDB
end

function CB.HostDB(defaults)
  local db = DB()
  db.settings = type(db.settings) == "table" and db.settings or {}
  for key, value in pairs(defaults) do
    if db.settings[key] == nil then
      db.settings[key] = value
    end
  end
  return db.settings
end

-- The "theme" look's colour: the shared Tylesser theme's gold (it follows the Theme button).
function CB.Accent()
  return T.GOLD[1], T.GOLD[2], T.GOLD[3]
end

function CB.Font(fontString, size)
  if not fontString:SetFont("Fonts\\ARIALN.TTF", size, "OUTLINE") then
    fontString:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, "OUTLINE")
  end
end

function CB.Changed()
  if ns.RefreshOptions then
    ns.RefreshOptions()
  end
end

-- With Codex loaded, Codex's own unit frames (target, focus, party) ask for the enemy marks through
-- TylesserCodex.CastEnemy; Codex sets it only while its own module runs, so here it is lent to Codex.
function CB.OnEnabled()
  local codex = _G.TylesserCodex
  if type(codex) == "table" and codex.CastEnemy == nil then
    codex.CastEnemy = CB.CastEnemy
  end
end

function CB.Say(text)
  print(ns.PREFIX .. text)
end

-- Codex's own Cast bars module, when the player forced it on, does the job: two copies would draw over one bar.
function CB.CodexRuns()
  local codex = _G.TylesserCodex
  if type(codex) ~= "table" or type(codex.CastBarsModuleOn) ~= "function" then
    return false
  end
  local ok, on = pcall(codex.CastBarsModuleOn)
  return ok and on == true
end

function CB.StatusText()
  if CB.CodexRuns() then
    return L["Codex's Cast bars module does this job now; Spellweave waits."]
  end
  if not CB.running then
    return L["Starting..."]
  end
  return L["Your cast bar takes the look of what you cast."]
end

-- The gallery's window (Gallery.lua): a Tylesser panel with a title band and a close button, Escape, Alt-scaling
-- (sizes in SpellweaveDB.panelScale) and gamepad.
CB.GALLERY_NAME = "SpellweaveGallery"

function CB.NewWindow(name, title)
  local frame = CreateFrame("Frame", name, UIParent)
  frame:SetFrameStrata("DIALOG")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetPoint("CENTER")
  frame:SetSize(400, 300)
  T.Stone(frame)
  T.TitleBar(frame, title)
  local close = T.CloseButton(frame)
  close:SetPoint("TOPRIGHT", -9, -9)
  close:SetScript("OnClick", function()
    frame:Hide()
  end)
  table.insert(UISpecialFrames, name)
  frame.contentTop = 46
  local db = DB()
  db.panelScale = type(db.panelScale) == "table" and db.panelScale or {}
  T.Scalable(frame, "gallery", db.panelScale)
  return frame
end

function CB.Text(parent, size, kind)
  local text = parent:CreateFontString(nil, "OVERLAY")
  if kind == "accent" then
    T.Font(text, size, T.GOLD)
  else
    CB.Font(text, size)
    local color = kind == "bright" and { 1, 1, 1 } or T.MUTED
    text:SetTextColor(color[1], color[2], color[3])
  end
  text:SetJustifyH("LEFT")
  return text
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function()
  if not CB.CodexRuns() then
    CB.Enable()
  end
end)
