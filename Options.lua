local addonName, ns = ...
local L = ns.L

-- Tylesser - Spellweave: the options page (Tylesser's settings window), the addon compartment entry and /spellweave.
-- The same choices as Codex's Cast bars section (Codex/Modules/Bars/CastPage.lua), with a sample bar that casts
-- again and again in the chosen look.

local T = ns.T
local CB = ns.castbars

local WIDTH = 560
local panel, view

local MODES = {
  { key = "simple", name = L["Match the spell"] },
  { key = "ornate", name = L["Match the spell, ornate"] },
  { key = "real", name = L["Match the spell, realistic"] },
  { key = "plain", name = L["The game's own bar"] },
}

local CHECKS = {
  { key = "particles", name = L["Moving edge and particles"] },
  { key = "frame", name = L["Frame and end caps (ornate looks)"] },
  { key = "ticks", name = L["Tick marks on channels"] },
  { key = "latency", name = L["Latency zone at the end"] },
  { key = "pushback", name = L["Mark the time lost to pushback"] },
  { key = "shake", name = L["Shake when interrupted"] },
  { key = "flash", name = L["Flash when a cast finishes"] },
  { key = "queue", name = L["Count crafts in a queue"] },
  { key = "enemyGlow", name = L["Enemy casts: glow while you can interrupt"] },
  { key = "enemyStripes", name = L["Enemy casts: stripes when you can't"] },
}

local GROUPS = { school = L["Spell schools"], activity = L["What you are doing"], ornate = L["Ornate"], real = L["Realistic"] }

local function Label(parent, text, small)
  local label = parent:CreateFontString(nil, "OVERLAY", small and "GameFontHighlightSmall" or "GameFontNormal")
  label:SetText(text or "")
  label:SetJustifyH("LEFT")
  return label
end

local function ModeName(mode)
  for _, item in ipairs(MODES) do
    if item.key == mode then
      return item.name
    end
  end
  local style = CB.STYLES[mode]
  return style and L["Always: %s"]:format(style.name) or MODES[1].name
end

-- A menu of choices under a button (the game's own menus); without the menu API, the next choice.
local function OpenChoice(button, choices, current, pick)
  if MenuUtil and MenuUtil.CreateContextMenu then
    MenuUtil.CreateContextMenu(button, function(_, root)
      for _, choice in ipairs(choices) do
        if choice.title then
          root:CreateTitle(choice.title)
        else
          root:CreateRadio(choice.text, function()
            return choice.key == current
          end, function()
            pick(choice.key)
          end)
        end
      end
    end)
    return
  end
  local list, at = {}, 0
  for _, choice in ipairs(choices) do
    if not choice.title then
      list[#list + 1] = choice.key
      if choice.key == current then
        at = #list
      end
    end
  end
  pick(list[at % #list + 1])
end

local function Set(key, value)
  CB.Set(key, value) -- (restyles a cast in progress, then refreshes this page through CB.Changed)
end

-- The sample: the chosen look, or under "match the spell" the sample picker's kind of cast.
local SAMPLE_TIME = 2.6
local function SampleKey()
  local mode = CB.DB().mode
  if CB.STYLES[mode] then
    return mode
  end
  local sample = view.sample or "fire"
  if mode == "ornate" then
    return CB.ORNATE_OF[sample] or sample
  end
  if mode == "real" then
    local ornate = CB.ORNATE_OF[sample]
    return (ornate and CB.REAL_OF[ornate]) or CB.REAL_OF[sample] or ornate or sample
  end
  if mode == "plain" then
    return nil
  end
  return sample
end

local function SampleCast()
  local key = SampleKey()
  local style = key and CB.STYLES[key]
  view.channel = key == "fishing" or key == "firstaid" or key == "tide"
  view.text:SetText(style and style.name or L["The game's own bar"])
  CB.Reset(view.fx)
  CB.SetLook(view.fx, key, { particles = CB.Opt("particles"), frame = CB.Opt("frame") })
  if key and view.channel and CB.Opt("ticks") then
    CB.SetTicks(view.fx, 5)
  elseif key and CB.Opt("latency") then
    CB.SetLatency(view.fx, 0.08)
  end
  view.start = GetTime()
end

local function SampleUpdate()
  if not view.start then
    return
  end
  local t = (GetTime() - view.start) / SAMPLE_TIME
  if t >= 1.25 then
    SampleCast()
    return
  end
  view.bar:SetValue(view.channel and 1 - math.min(1, t) or math.min(1, t))
  if t >= 1 and not view.flashed then
    view.flashed = true
    if CB.Opt("flash") then
      CB.Flash(view.fx)
    end
  elseif t < 1 then
    view.flashed = false
  end
end

local function Refresh()
  if not view then
    return
  end
  view.status:SetText(CB.StatusText())
  local db = CB.DB()
  view.mode:SetText(ModeName(db.mode))
  local matching = db.mode == "simple" or db.mode == "ornate" or db.mode == "real"
  view.sampleButton:SetText(CB.STYLES[view.sample or "fire"].name)
  view.sampleButton:SetEnabled(matching)
  for _, check in ipairs(view.checks) do
    check:SetChecked(db[check.key] and true or false)
  end
  SampleCast()
end
ns.RefreshOptions = Refresh

local function Build()
  view = { checks = {} }
  local content = CreateFrame("Frame", nil, panel)
  content:SetPoint("TOPLEFT", panel, "TOPLEFT", 24, T.OPTIONS_TOP)
  content:SetSize(WIDTH, 520)
  view.status = Label(content, "", true)
  view.status:SetTextColor(T.MUTED[1], T.MUTED[2], T.MUTED[3])
  view.status:SetPoint("TOPLEFT", 0, 0)
  view.status:SetWidth(WIDTH)
  local about = Label(content, L["Your cast bar takes the look of what you cast: fire, frost, shadow and the other schools, or what you are doing (your hearthstone, a mount, fishing, crafting, gathering, opening a lock, a bandage). The ornate looks add a frame, end caps and particles. Spells are known by their ID, in every language."]
    .. " " .. L["The realistic looks add simulated fire, smoke, ice, lightning and water, and a frame of their own."], true)
  about:SetPoint("TOPLEFT", view.status, "BOTTOMLEFT", 0, -10)
  about:SetWidth(WIDTH)
  about:SetWordWrap(true)

  local lookLabel = Label(content, L["Look"])
  lookLabel:SetPoint("TOPLEFT", about, "BOTTOMLEFT", 0, -18)
  view.mode = T.Button(content, 260, 24, "")
  view.mode:SetPoint("LEFT", lookLabel, "LEFT", 90, 0)
  view.mode:SetScript("OnClick", function(self)
    local choices = {}
    for _, item in ipairs(MODES) do
      choices[#choices + 1] = { key = item.key, text = item.name }
    end
    local group
    for _, key in ipairs(CB.ORDER) do
      local style = CB.STYLES[key]
      if style.group ~= group then
        group = style.group
        choices[#choices + 1] = { title = GROUPS[group] }
      end
      choices[#choices + 1] = { key = key, text = L["Always: %s"]:format(style.name) }
    end
    OpenChoice(self, choices, CB.DB().mode, function(key)
      Set("mode", key)
    end)
  end)
  local sampleLabel = Label(content, L["Sample"])
  sampleLabel:SetPoint("TOPLEFT", lookLabel, "BOTTOMLEFT", 0, -20)
  view.sampleButton = T.Button(content, 260, 24, "")
  view.sampleButton:SetPoint("LEFT", sampleLabel, "LEFT", 90, 0)
  view.sampleButton:SetScript("OnClick", function(self)
    local choices = {}
    for _, key in ipairs(CB.ORDER) do
      if CB.STYLES[key].group ~= "ornate" and CB.STYLES[key].group ~= "real" then
        choices[#choices + 1] = { key = key, text = CB.STYLES[key].name }
      end
    end
    OpenChoice(self, choices, view.sample or "fire", function(key)
      view.sample = key
      Refresh()
    end)
  end)

  -- the sample bar
  local holder = CreateFrame("Frame", nil, content)
  holder:SetPoint("TOPLEFT", sampleLabel, "BOTTOMLEFT", 26, -26)
  holder:SetSize(320, 20)
  local bar = CreateFrame("StatusBar", nil, holder)
  bar:SetAllPoints(holder)
  bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  bar:SetMinMaxValues(0, 1)
  bar:SetValue(0)
  view.bar = bar
  view.text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  view.text:SetPoint("LEFT", bar, "LEFT", 6, 0)
  view.fx = CB.NewFX(bar, { preview = true })
  CB.LiftText(view.fx, { view.text })
  holder:SetScript("OnUpdate", SampleUpdate)
  local gallery = T.Button(content, 170, 24, L["Show all looks"])
  gallery:SetPoint("LEFT", holder, "RIGHT", 24, 0)
  gallery:SetScript("OnClick", function()
    CB.Gallery()
  end)
  gallery:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(L["A window with every look casting side by side."], 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  gallery:SetScript("OnLeave", GameTooltip_Hide)
  local note = Label(content, L["The bar keeps its place and size: move it in Edit Mode (Cast Bar). Casts no list knows take your theme's colour."], true)
  note:SetTextColor(T.MUTED[1], T.MUTED[2], T.MUTED[3])
  note:SetPoint("TOPLEFT", sampleLabel, "BOTTOMLEFT", 0, -62)
  note:SetWidth(WIDTH)
  note:SetWordWrap(true)

  -- the effects, two columns
  local anchor = note
  for index, spec in ipairs(CHECKS) do
    local check = T.Check(content, spec.name)
    check.key = spec.key
    local column = (index - 1) % 2
    local row = math.floor((index - 1) / 2)
    check:SetPoint("TOPLEFT", note, "BOTTOMLEFT", column * (WIDTH / 2), -16 - row * 28)
    check:SetScript("OnClick", function(self)
      Set(spec.key, self:GetChecked() and true or false)
    end)
    view.checks[#view.checks + 1] = check
    anchor = check
  end
  Refresh()
end

local function CreateOptions()
  panel = CreateFrame("Frame")
  T.OptionsPage(panel, "Spellweave",
    L["Your cast bar in the look of what you cast, with ticks, latency, pushback and enemy interrupt marks."])
  panel:SetScript("OnShow", function()
    if not view then
      Build()
    end
    Refresh()
  end)
  ns.optionsCategory = ns.T.RegisterOptions(panel, ns.TITLE)
  ns.panel = panel
end

function ns.OpenOptions()
  ns.T.OpenOptions(ns.optionsCategory)
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function()
  CreateOptions()
  T.AddCompartment({ text = ns.TITLE, onClick = ns.OpenOptions,
    tooltip = { L["Click: the options and a sample bar."] } })
end)

SLASH_TYLESSERSPELLWEAVE1 = "/spellweave"
SLASH_TYLESSERSPELLWEAVE2 = "/sweave"
SlashCmdList.TYLESSERSPELLWEAVE = function(msg)
  local command = strtrim(msg or ""):lower()
  if command == "" or command == "options" then
    ns.OpenOptions()
  elseif command == "looks" or command == "gallery" then
    CB.Gallery()
  elseif command == "feedback" then
    T.ShowFeedback()
  elseif command == "status" then
    CB.Say(CB.StatusText())
  else
    CB.Say(L["/spellweave opens the options. /spellweave looks, status, feedback."])
  end
end
