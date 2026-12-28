-- WeaponSwap: keeps one dagger and one sword per character and puts either in the
-- main hand (slot 16) on demand. /ws opens a window where the items are dragged in.
-- What Forever allows (tested in game 2026-11-15):
--   * C_Item.EquipItemByName works from a key press (macro or click) and is blocked
--     when an addon calls it from an event.
--   * Picking the item up from the bags and dropping it on the slot works from an
--     event out of combat, and is blocked in combat.
--   * In combat, C_Item.EquipItemByName from addon code is blocked even from a key
--     press (the /ws slash command is addon code). Only Blizzard's secure macro
--     commands can swap in combat.
--   * In combat, "/use <bag> <slot>" on a one-hander puts it in the OFF hand (debug
--     log 2026-11-15: the sword swapped with the off-hand copy, main hand kept the
--     dagger, and each swap started the global cooldown, so Sinister Strike failed).
-- So the macros use "/equipslot 16 <bag> <slot>": the weapon not in the main hand always sits
-- in the same bag slot (equipping swaps it with the one coming out), and a bag slot
-- names one exact copy, which matters with two swords of the same item id. The addon
-- rewrites the macros with that slot out of combat. The automatic swaps run only out
-- of combat: dagger on entering stealth, sword when combat ends or after a stealth opener,
-- and whichever the options want after login, a loading screen or a resurrection.
-- "After a stealth opener" still works: the game reports the opener's cast a moment
-- before it flags you in combat, so the sword does come back (written in the CurseForge
-- FAQ, docs/curseforge.md, 2026-11-15). Any later swap in that fight needs a macro.
-- With the dagger in the off hand and no weapon in the bags there is no bag slot, and
-- [equipped:Daggers] is true in either hand, so the macros use "/equipslot 16 <name>":
-- equipping the off-hand weapon in the main hand swaps the two hands. Not yet confirmed
-- in game (1.3.1, 2026-11-20): that it swaps in combat, and that pressing it with the
-- weapon already in the main hand neither errors nor starts the global cooldown.

local MAIN_HAND = 16
local ROLES = { "dagger", "sword" }
local EMPTY_ICON = "Interface\\PaperDoll\\UI-PaperDoll-Slot-MainHand"

local GetItemInfo = GetItemInfo or C_Item.GetItemInfo
local GetItemInfoInstant = GetItemInfoInstant or C_Item.GetItemInfoInstant
local GetItemIcon = GetItemIcon or C_Item.GetItemIconByID

-- Text the player reads: the English string is the key. Locales/<locale>.lua fills ns.L on
-- a client in its language, and whatever it lacks stays English. Macro names, the /ws
-- arguments and macro conditionals are not text: the game and the macros read them as written.
local _, ns = ...
local L = setmetatable(ns and ns.L or {}, { __index = function(_, key) return key end })
local ROLE_NAMES = { dagger = L["dagger"], sword = L["sword"] }

-- Debug log: /ws debug toggles it. Lines go only to WeaponSwapDB.log (cleared at each
-- login or /reload), which
-- the game writes to WTF\...\SavedVariables\WeaponSwap.lua on /reload or logout.
local LOG_MAX = 2000
local function log(fmt, ...)
  if not (WeaponSwapDB and WeaponSwapDB.debug) then return end
  local mh = GetInventoryItemLink("player", 16)
  local line = format("%s %.2f [%s%s%s mh=%s] " .. fmt, date("%H:%M:%S"), GetTime(),
    InCombatLockdown() and "combat" or "nocombat", IsStealthed() and " stealth" or "",
    CursorHasItem() and " CURSOR" or "", mh and mh:match("%[(.-)%]") or "none", ...)
  WeaponSwapDB.log = WeaponSwapDB.log or {}
  tinsert(WeaponSwapDB.log, line)
  while #WeaponSwapDB.log > LOG_MAX do tremove(WeaponSwapDB.log, 1) end
end

-- Picks the item up from the bags and drops it on the slot.
local function cursorEquip(id, slot)
  local Container = C_Container or _G
  for bag = 0, NUM_BAG_SLOTS or 4 do
    for i = 1, Container.GetContainerNumSlots(bag) do
      if Container.GetContainerItemID(bag, i) == id then
        log("cursorEquip %s from bag %d slot %d", tostring(id), bag, i)
        ClearCursor()
        Container.PickupContainerItem(bag, i)
        PickupInventoryItem(slot)
        return true
      end
    end
  end
  -- Dagger in the off hand: dropping it on the main hand swaps the two hands.
  if slot == 16 and GetInventoryItemID("player", 17) == id then
    log("cursorEquip %s from the off hand", tostring(id))
    ClearCursor()
    PickupInventoryItem(17)
    PickupInventoryItem(16)
    return true
  end
end

-- Out of combat, take the item from the bags: with two copies of the same sword
-- (same item id), equipping by id may grab the one already in the off hand.
-- In combat the bag route is blocked, so fall back to equipping by id.
-- Forever has no global EquipItemByName.
local function equipItem(id, slot)
  if not InCombatLockdown() and cursorEquip(id, slot) then return true end
  local equipByName = EquipItemByName or (C_Item and C_Item.EquipItemByName)
  if equipByName then
    equipByName(id, slot)
    return true
  end
  return cursorEquip(id, slot)
end

-- Event-driven swap: only out of combat, and never while you hold something.
local function autoEquip(role)
  local id = WeaponSwapDB[role]
  if not id or InCombatLockdown() or CursorHasItem() then
    log("autoEquip %s skipped", role)
    return
  end
  if GetInventoryItemID("player", MAIN_HAND) ~= id then
    log("autoEquip %s", role)
    cursorEquip(id, MAIN_HAND)
  end
end

local function say(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99WeaponSwap|r " .. msg)
end

local function itemName(id)
  return id and (GetItemInfo(id) or format(L["item %d"], id)) or L["not set"]
end

local function equip(role)
  local id = WeaponSwapDB[role]
  if not id then
    say(format(L["%s not set. Type /ws and drag it into the window."], ROLE_NAMES[role]))
    return
  end
  if GetInventoryItemID("player", MAIN_HAND) ~= id then
    if not equipItem(id, MAIN_HAND) then
      say(format(L["%s is not in your bags."], itemName(id)))
    end
  end
end

local function spellName(id)
  if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
  if GetSpellInfo then return (GetSpellInfo(id)) end
  local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
  return info and info.name
end

-- Macros -----------------------------------------------------------------------

-- {swap} equips the weapon in the given role. {spellID} is the localized spell name
-- without a rank suffix.
-- alts: the body, fallback and /startattack used while option alt.key is ticked (the first
-- ticked one wins; the window unticks the others).
local MACROS = {
  -- A failed "/cast Ambush" out of stealth stops the macro on Forever (Rafael, 2026-11-18:
  -- "must be in stealth", no Backstab), so the stealth check is a conditional, not a fallthrough.
  -- Its /startattack is [nostealth]: in stealth an auto attack swing would break it before Ambush.
  -- Its Pick Pocket (asked by a CurseForge user, 2026-12-21) is [stealth] for the same reason: a
  -- failed one could stop the macro before Backstab. Not confirmed in game: whether one that fails
  -- in stealth (a beast, a target already robbed) stops Ambush, here and in WS Ambush / WS Garrote.
  { name = "WS Backstab", body = "#showtooltip\n{swap}\n/cast [stealth] {8676}; {53}", fallback = "dagger", startAttack = "[nostealth]", pickPocket = "[stealth,nocombat]", shortTooltip = "{53}" },
  { name = "WS Ambush", body = "#showtooltip {8676}\n{swap}\n/cast {8676}", fallback = "dagger", pickPocket = true },
  -- Garrote needs no dagger (kb spell 703: stealthed and behind, damage from Attack Power), so
  -- it goes first and the sword comes back on the same press, like WS Sinister (Rafael, 2026-11-29).
  { name = "WS Garrote", body = "#showtooltip {703}\n/cast {703}\n{swap}", fallback = "sword", pickPocket = true },
  { name = "WS Sword", body = "{swap}", fallback = "sword", iconFrom = "sword" },
  -- riposte: "/cast Riposte" goes before the named strike (asked by a CurseForge user,
  -- 2026-11-24; Hemorrhage too, Rafael, 2026-11-28). Not confirmed in game: if a failed /cast
  -- stops the macro here too, Riposte not lit up would stop the strike and the swap on that press.
  { name = "WS Sinister", body = "#showtooltip {1752}\n/cast {1752}\n{swap}", fallback = "sword", startAttack = true, riposte = true },
  -- hemoDagger: Hemorrhage deals 145% weapon damage with a dagger instead of 100% (Wowhead
  -- tooltip), so the dagger goes in first and stays, like WS Backstab.
  { name = "WS Hemorrhage", body = "#showtooltip {16511}\n/cast {16511}\n{swap}", fallback = "sword", startAttack = true, riposte = true,
    alts = { { key = "hemoDagger", fallback = "dagger", startAttack = true, riposte = true,
      body = "#showtooltip {16511}\n{swap}\n/cast {16511}" } } },
  { name = "WS Slice", body = "#showtooltip {5171}\n/cast {5171}\n{swap}", fallback = "sword" },
  -- Asked by a CurseForge user (2026-12-20).
  { name = "WS Eviscerate", body = "#showtooltip {2098}\n/cast {2098}\n{swap}", fallback = "sword" },
  -- Out of stealth: Ghostly Strike lets the next Ambush skip Stealth (7 s). Macro conditionals
  -- cannot see the buff, so a cast sequence does it: Ghostly Strike, then Ambush, back to
  -- Ghostly Strike after 7 s without a press. Ghostly Strike comes before the swap, like
  -- WS Sinister, so it and the swap share a press. In stealth it is a plain Ambush, so its
  -- /startattack is [nostealth], as in WS Backstab.
  -- ghostlyAlone: solo the target faces you, and Ambush needs you behind it even with the
  -- Ghostly Strike buff, so it is Ghostly Strike alone and the sword back, like WS Sinister.
  -- ghostlyGarrote: the buff opens Garrote too, and with Dirty Deeds Garrote needs no position,
  -- so solo the sequence is Ghostly Strike, then Garrote (Rafael, 2026-12-06: Ambush opener,
  -- Ghostly Strike, Garrote). No swap: it hits with the weapon in hand, dagger or sword.
  { name = "WS Ghostly", body = "#showtooltip\n/cast [stealth] {8676}\n/castsequence [nostealth] reset=7 {14278}, {8676}\n{swap}", fallback = "dagger", startAttack = "[nostealth]",
    alts = {
      { key = "ghostlyAlone", fallback = "sword", startAttack = true,
        body = "#showtooltip {14278}\n/cast {14278}\n{swap}" },
      { key = "ghostlyGarrote", startAttack = true,
        body = "#showtooltip\n/castsequence reset=7 {14278}, {703}" },
    } },
}

-- Ghostly Strike opening Ambush out of stealth is a Forever rule. Forever's interface is
-- 1.60.x (16001); Classic Era is 1.15.x, TBC 2.x, Mists 5.x. On those WS Ghostly and its
-- option are left out.
local INTERFACE = select(4, GetBuildInfo())
local FOREVER = INTERFACE >= 16000 and INTERFACE < 20000
if not FOREVER then
  for i = #MACROS, 1, -1 do
    if MACROS[i].name == "WS Ghostly" then tremove(MACROS, i) end
  end
end

local function macroIcon(m)
  local id = m.iconFrom and WeaponSwapDB[m.iconFrom]
  return id and GetItemIcon(id) or "INV_MISC_QUESTIONMARK"
end

local function findInBags(id)
  if not id then return end
  local Container = C_Container or _G
  for bag = 0, NUM_BAG_SLOTS or 4 do
    for i = 1, Container.GetContainerNumSlots(bag) do
      if Container.GetContainerItemID(bag, i) == id then return bag .. " " .. i end
    end
  end
end

-- The bag slot holding the dagger (sword mode) or the spare sword (dagger mode).
local function swapSlot()
  return findInBags(WeaponSwapDB.dagger) or findInBags(WeaponSwapDB.sword)
end

-- Dagger and sword both equipped, one per hand, neither in the bags: the names the
-- macros equip by. Nil while an item name has not loaded yet.
local function handNames()
  local d, s = WeaponSwapDB.dagger, WeaponSwapDB.sword
  if not d or not s or findInBags(d) or findInBags(s) then return end
  local mh, oh = GetInventoryItemID("player", 16), GetInventoryItemID("player", 17)
  if not ((mh == d and oh == s) or (mh == s and oh == d)) then return end
  -- GetItemInfo(id) drops a random suffix: the macros said "Raider Shortsword" for a "Raider
  -- Shortsword of Stamina" (CurseForge comment, 2026-12-28), so the name comes from the worn item's
  -- link. Not confirmed in game: that /equipslot fails without the suffix, or works with it.
  local function wornName(id)
    local link = GetInventoryItemLink("player", mh == id and 16 or 17)
    local name = link and link:match("%[(.-)%]")
    if name and name ~= "" then return name end
    GetItemInfo(id) -- not loaded yet: asks the server, and GET_ITEM_INFO_RECEIVED follows
  end
  local dagger, sword = wornName(d), wornName(s)
  if dagger and sword then return { dagger = dagger, sword = sword } end
end

local MAX_MACRO_BYTES = 255
local WEAPON_CLASS, DAGGER_SUBCLASS = 2, 15
local GetItemSubClassInfo = (C_Item and C_Item.GetItemSubClassInfo) or GetItemSubClassInfo

-- The text [equipped:...] compares is the item's subtype, in the client's language. The subclass
-- API is the fallback while no dagger is saved; on enUS it returns the same "Daggers" (kb probe,
-- 2026-12-20), so 1.9.1, which stopped asking it first, changed nothing there.
local function itemSubtype(id)
  local subType = id and GetItemInfoInstant and select(3, GetItemInfoInstant(id))
  if subType and subType ~= "" then return subType end
end

local function daggerSubtype()
  return itemSubtype(WeaponSwapDB.dagger)
    or (GetItemSubClassInfo and GetItemSubClassInfo(WEAPON_CLASS, DAGGER_SUBCLASS))
end

-- The condition under which a macro swaps to put `role` in the main hand from the bag slot.
-- [equipped:...] looks at both hands, so it has to name a type the off hand does not hold.
-- With another dagger in the off hand [equipped:Daggers] is always true: WS Sinister swapped
-- dagger and sword on every press and WS Backstab never drew the dagger (probably the two
-- CurseForge comments of 2026-12-19/20; the setup is replayed in tests/test_macros.py). Then
-- the macros test the other weapon's type instead: the one in the main hand while the dagger
-- waits in the bags, else the saved sword.
local function swapCondition(role)
  local dagger = daggerSubtype()
  if not dagger or dagger == "" then return end
  if itemSubtype(GetInventoryItemID("player", 17)) == dagger then
    local other = findInBags(WeaponSwapDB.dagger) and itemSubtype(GetInventoryItemID("player", MAIN_HAND))
    if not other or other == dagger then other = itemSubtype(WeaponSwapDB.sword) end
    if other and other ~= dagger then
      return (role == "dagger" and "equipped:" or "noequipped:") .. other
    end
  end
  return (role == "dagger" and "noequipped:" or "equipped:") .. dagger
end

-- Pick Pocket before Ambush, on one press: it has no global cooldown, and the debug log
-- (2026-11-16) shows "/cast Pick Pocket" + "/cast Sap" landing both on the same press.
-- Ambush still needs you behind the target, Pick Pocket does not. [nocombat] skips it
-- after Vanish, where it fails.
local function macroBody(m, slot, names)
  for _, alt in ipairs(m.alts or {}) do
    if WeaponSwapDB[alt.key] then m = alt break end
  end
  local body, startAttack = m.body, m.startAttack
  local pickLine -- the Pick Pocket line of a macro that also works without it
  if m.pickPocket and WeaponSwapDB.pickPocket then
    local cond = m.pickPocket == true and "[nocombat]" or m.pickPocket
    -- A bare #showtooltip shows the first /cast, which would now be Pick Pocket: name the strike.
    body = body:gsub("^#showtooltip(\n.-\n/cast )([^\n]+)", "#showtooltip %2%1%2")
    body = body:gsub("\n/cast ", "\n/cast " .. cond .. " {921}\n/cast ", 1)
    if m.shortTooltip then pickLine = "\n/cast " .. cond .. " {921}" end
  end
  if m.riposte and WeaponSwapDB.riposte then
    body = body:gsub("\n/cast ", "\n/cast {14251}\n/cast ", 1)
  end
  -- Before the /cast: a failed /cast stops the macro, and auto attack should start anyway.
  if startAttack and WeaponSwapDB.startAttack then
    local cond = startAttack == true and "" or " " .. startAttack
    body = body:gsub("\n/cast", "\n/startattack" .. cond .. "\n/cast", 1) -- /cast or /castsequence
  end
  local swap, byName
  local name = names and names[m.fallback]
  if not m.fallback then
    -- A body with no swap: only its spell names are filled in below.
  elseif slot then
    local condition = swapCondition(m.fallback)
    if not condition then return nil, L["dagger subclass name unavailable"] end
    swap = format("/equipslot [%s] %d %s", condition, MAIN_HAND, slot)
  elseif name then
    -- One weapon per hand: the dagger condition would match either hand.
    swap, byName = format("/equipslot %d %s", MAIN_HAND, name), true
  else
    -- No weapon in the bags: /ws works out of combat only.
    swap = "/ws " .. m.fallback
  end
  -- The bodies to try, best first, when the names are too long: the strike's icon in stealth and
  -- out of it, one fixed icon, the icon of the first /cast (Pick Pocket's in stealth), and last no
  -- Pick Pocket at all, which costs less than losing the swap in combat to /ws.
  local variants = { body }
  if pickLine then
    local bare = body:gsub("^#showtooltip[^\n]*", "#showtooltip")
    local first, last = bare:find(pickLine, 1, true)
    variants[2] = "#showtooltip " .. m.shortTooltip .. bare:sub(#"#showtooltip" + 1)
    variants[3] = bare
    variants[4] = bare:sub(1, first - 1) .. bare:sub(last + 1)
  end
  local function fill(template, swapLine)
    local missing
    local text = template:gsub("{(%w+)}", function(token)
      if token == "swap" then return swapLine end
      local localized = spellName(tonumber(token))
      if not localized or localized == "" then missing = token end
      return localized
    end)
    if missing then return nil, format(L["spell name unavailable for %s"], missing) end
    return text
  end
  -- The first variant within the limit, else the last one. Lua string lengths count bytes: never
  -- let the game truncate an equip or cast line.
  local function fit(swapLine)
    local text, reason
    for i, template in ipairs(variants) do
      text, reason = fill(template, swapLine)
      if not text then return nil, reason end
      if #text <= MAX_MACRO_BYTES then
        return text, i == 4 and format(L["left Pick Pocket out to fit in %d bytes"], MAX_MACRO_BYTES) or nil
      end
    end
    return text
  end
  local text, reason = fit(swap)
  if not text then return nil, reason end
  if #text > MAX_MACRO_BYTES and byName then
    -- A long item name (two bytes a letter in Cyrillic): swap through /ws, out of combat only.
    -- Leaving the old macro would keep a bag slot that may hold another weapon by now.
    reason = format(L["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"], name, #text, MAX_MACRO_BYTES)
    text = fit("/ws " .. m.fallback)
  end
  if #text > MAX_MACRO_BYTES then
    return nil, format(L["macro uses %d bytes (limit %d)"], #text, MAX_MACRO_BYTES)
  end
  return text, reason
end

-- reason with a body: the macro was written, in a reduced form.
local macroWarnings = {}
local function reportMacroError(name, body, reason, explicit)
  if reason and (explicit or macroWarnings[name] ~= reason) then
    say(format(body and "%s: %s." or L["could not write %s: %s."], name, reason))
  end
  macroWarnings[name] = reason
end

-- Rewrites existing macros whose generated contents changed. Out of combat only.
local function updateMacros()
  if not WeaponSwapDB or InCombatLockdown() then return end
  local slot, names = swapSlot(), handNames()
  for _, m in ipairs(MACROS) do
    local index = GetMacroIndexByName(m.name)
    if index > 0 then
      local body, reason = macroBody(m, slot, names)
      reportMacroError(m.name, body, reason)
      if body and select(3, GetMacroInfo(index)) ~= body then
        EditMacro(index, m.name, macroIcon(m), body)
      end
    end
  end
end

-- Creates the macros as character macros, or rewrites them if they already exist.
local function createMacros()
  if InCombatLockdown() then
    say(L["cannot create macros in combat."])
    return
  end
  local slot, names = swapSlot(), handNames()
  local allReady = true
  for _, m in ipairs(MACROS) do
    local index = GetMacroIndexByName(m.name)
    local body, reason = macroBody(m, slot, names)
    reportMacroError(m.name, body, reason, true)
    if not body then
      allReady = false
    elseif index > 0 then
      EditMacro(index, m.name, macroIcon(m), body)
    elseif not CreateMacro(m.name, macroIcon(m), body, true) then
      allReady = false
      say(format(L["could not create %s: character macro slots are full."], m.name))
    end
  end
  for _, m in ipairs(MACROS) do
    if m.button then m.button:GetScript("OnShow")(m.button) end
  end
  if names then
    say(L["dagger and sword both equipped: the macros swap your hands."])
  elseif not slot then
    say(L["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."])
  end
  if allReady then say(L["macros ready. Drag them from the window to your action bar."]) end
end

-- Window -----------------------------------------------------------------------

local window, slots, checks

-- now(): the weapon the option wants in the current state, applied when it is ticked
-- and by settle().
local function daggerIfStealthed() return IsStealthed() and "dagger" or nil end
local function swordIfNotStealthed() return not IsStealthed() and "sword" or nil end
local adoptSword -- defined below setRole
-- Options added after 1.3.1 are off until ticked, so an update keeps the old behaviour.
local OPTIONS = {
  { key = "stealthDagger", label = L["Dagger when entering stealth"], now = daggerIfStealthed },
  { key = "swordLeaveStealth", label = L["Sword when leaving stealth"], now = swordIfNotStealthed },
  { key = "swordAfterCombat", label = L["Sword when combat ends"], now = swordIfNotStealthed },
  { key = "swordAfterOpener", label = L["Sword after the opener"] },
  { key = "pickPocket", label = L["Pick Pocket before Ambush and Garrote"], macros = true },
  { key = "startAttack", label = L["/startattack in the strike macros"], macros = true },
  { key = "ghostlyAlone", label = L["WS Ghostly: Ghostly Strike alone, no dagger"], macros = true, excludes = "ghostlyGarrote" },
  { key = "ghostlyGarrote", label = L["WS Ghostly: Ghostly Strike, then Garrote"], macros = true, excludes = "ghostlyAlone" },
  { key = "riposte", label = L["WS Sinister, WS Hemorrhage: Riposte first"], macros = true },
  { key = "hemoDagger", label = L["WS Hemorrhage: dagger in first"], macros = true },
  { key = "adoptSword", label = L["A sword you equip by hand becomes the sword"], onTick = function() adoptSword() end },
  { key = "debug", label = L["Debug log (/reload saves it)"], clearLog = true },
}
if not FOREVER then
  for i = #OPTIONS, 1, -1 do
    local key = OPTIONS[i].key
    if key == "ghostlyAlone" or key == "ghostlyGarrote" then tremove(OPTIONS, i) end
  end
end

-- Puts in the weapon the ticked options want right now: after login, /reload, a
-- loading screen or a resurrection.
local function settle()
  if UnitIsDeadOrGhost("player") then return end
  for _, opt in ipairs(OPTIONS) do
    local role = opt.now and WeaponSwapDB[opt.key] and opt.now()
    if role then
      autoEquip(role)
      return
    end
  end
end

-- Stealth openers. Cheap Shot and Garrote do not need the dagger (Wowhead tooltips,
-- 2026-11-16), but stealth put it in, so the sword comes back after them too.
-- List the Forever spell IDs in rank order, including the Backstab book at level 60.
local AMBUSH = { 8676, 8724, 8725, 11267, 11268, 11269 }
local BACKSTAB = { 53, 2589, 2590, 2591, 8721, 11279, 11280, 11281, 25300 }
local CHEAP_SHOT = { 1833 }
local GARROTE = { 703, 8631, 8632, 8633, 11289, 11290 }
local OPENER_RANKS = { AMBUSH, BACKSTAB, CHEAP_SHOT, GARROTE }
local SWAP_BACK_AFTER = {}
for _, ranks in ipairs(OPENER_RANKS) do
  for _, id in ipairs(ranks) do SWAP_BACK_AFTER[id] = true end
end

local function isOpener(spellID)
  if issecretvalue and issecretvalue(spellID) then return false end
  if SWAP_BACK_AFTER[spellID] then return true end
  if spellID then
    -- An id outside the lists is matched by name: other clients have more ranks, and Forever's
    -- DB2 has a second id for each rank (Ambush 462718-462723, kb spell Ambush, 2026-12-19);
    -- which of the two a cast reports is not confirmed in game.
    local name = spellName(spellID)
    if name then
      for _, ranks in ipairs(OPENER_RANKS) do
        if name == spellName(ranks[1]) then return true end
      end
    end
  end
end

local function refresh()
  if not window then return end
  for role, button in pairs(slots) do
    local id = WeaponSwapDB[role]
    button.icon:SetTexture(id and GetItemIcon(id) or EMPTY_ICON)
    button.name:SetText(id and itemName(id) or "|cff808080" .. L["drag here"] .. "|r")
  end
  for key, check in pairs(checks) do
    check:SetChecked(WeaponSwapDB[key])
  end
end

local function setRole(role, id)
  WeaponSwapDB[role] = id
  if id then say(ROLE_NAMES[role] .. " = " .. itemName(id)) end
  refresh()
  updateMacros()
end

-- A one-hand weapon other than a dagger put in the main hand, not by WeaponSwap (its
-- swaps only put the saved weapons there), becomes the sword. 2 = weapon, 15 = dagger.
local ONE_HAND = { INVTYPE_WEAPON = true, INVTYPE_WEAPONMAINHAND = true }
function adoptSword()
  local id = GetInventoryItemID("player", MAIN_HAND)
  if not WeaponSwapDB.adoptSword or not id or id == WeaponSwapDB.dagger or id == WeaponSwapDB.sword then return end
  local _, _, _, equipLoc, _, classID, subclassID = GetItemInfoInstant(id)
  if classID == WEAPON_CLASS and subclassID ~= DAGGER_SUBCLASS and ONE_HAND[equipLoc] then
    log("adoptSword %s", tostring(id))
    setRole("sword", id)
  end
end

local function dropOnSlot(button)
  local kind, id = GetCursorInfo()
  if kind == "item" then
    setRole(button.role, id)
    ClearCursor()
    return true
  end
end

local function buildWindow()
  window = CreateFrame("Frame", "WeaponSwapFrame", UIParent, "BasicFrameTemplateWithInset")
  window:SetSize(420, 460) -- room for the row of nine macro icons and twelve options
  window:SetPoint("CENTER")
  window:Hide() -- frames start shown; /ws toggles it right after building
  window:SetMovable(true)
  window:EnableMouse(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  window:SetScript("OnShow", refresh)
  tinsert(UISpecialFrames, "WeaponSwapFrame") -- Esc closes it

  local title = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  title:SetPoint("TOP", 0, -5)
  title:SetText("WeaponSwap")

  slots = {}
  for i, role in ipairs(ROLES) do
    local b = CreateFrame("Button", nil, window)
    b.role = role
    b:SetSize(36, 36)
    b:SetPoint("TOPLEFT", 16, -34 - (i - 1) * 44)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    local label = window:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("TOPLEFT", b, "TOPRIGHT", 8, -2)
    label:SetText(role == "dagger" and L["Dagger (Backstab / Ambush)"] or L["Sword"])
    b.name = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.name:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -4)

    b:SetScript("OnReceiveDrag", dropOnSlot)
    b:SetScript("OnClick", function(self, mouse)
      if mouse == "RightButton" then
        setRole(self.role, nil)
      elseif not dropOnSlot(self) then
        equip(self.role)
      end
    end)
    b:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      local id = WeaponSwapDB[self.role]
      if id then GameTooltip:SetItemByID(id) else GameTooltip:SetText(self.role == "dagger" and L["Drag a dagger here"] or L["Drag a sword here"]) end
      GameTooltip:AddLine(L["Left-click: equip  ·  Right-click: clear"], 0.6, 0.6, 0.6)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    slots[role] = b
  end

  local create = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
  create:SetSize(116, 22)
  create:SetPoint("TOPLEFT", 16, -130)
  create:SetText(L["Create / update"])
  create:SetScript("OnClick", createMacros)

  -- One icon per macro: drag it to the action bar.
  for i, m in ipairs(MACROS) do
    local b = CreateFrame("Button", nil, window)
    b:SetSize(26, 26)
    b:SetPoint("LEFT", create, "RIGHT", 6 + (i - 1) * 30, 0)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnShow", function(self)
      local _, texture = GetMacroInfo(m.name)
      self.icon:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")
    end)
    b:SetScript("OnDragStart", function()
      if GetMacroIndexByName(m.name) > 0 then PickupMacro(m.name) else say(L["click Create / update first."]) end
    end)
    b:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(m.name)
      GameTooltip:AddLine(L["Drag to your action bar"], 0.6, 0.6, 0.6)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    m.button = b
  end

  checks = {}
  for i, opt in ipairs(OPTIONS) do
    local c = CreateFrame("CheckButton", nil, window, "UICheckButtonTemplate")
    c:SetSize(24, 24)
    c:SetPoint("TOPLEFT", 12, -158 - (i - 1) * 24)
    c:SetScript("OnClick", function(self)
      WeaponSwapDB[opt.key] = self:GetChecked() and true or nil
      if opt.excludes and WeaponSwapDB[opt.key] then
        WeaponSwapDB[opt.excludes] = nil
        refresh()
      end
      if opt.clearLog and WeaponSwapDB[opt.key] then WeaponSwapDB.log = {} end
      if opt.macros then updateMacros() end
      if opt.onTick and WeaponSwapDB[opt.key] then opt.onTick() end
      local role = opt.now and WeaponSwapDB[opt.key] and opt.now()
      if role then autoEquip(role) end
    end)
    local label = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", c, "RIGHT", 2, 0)
    label:SetText(opt.label)
    checks[opt.key] = c
  end
end

-- Energy glow ------------------------------------------------------------------
-- With the sword in, the game greys out WS Backstab and WS Ambush (no dagger), even
-- though the macro swaps first. Forever gives addons the player's energy as a secret
-- value: addon code cannot compare it, but a StatusBar can display it. So each such
-- button gets a highlight drawn as a status bar running from cost - 1 to cost: the
-- game fills it (the button lights up) once energy reaches the opener's cost.
-- Blizzard's action bars only.

local OPENERS = { ["WS Backstab"] = BACKSTAB, ["WS Ambush"] = AMBUSH }
local IsSpellKnown = (C_SpellBook and C_SpellBook.IsSpellKnown) or IsSpellKnown
local ENERGY = Enum and Enum.PowerType and Enum.PowerType.Energy or 3
local BAR_PREFIXES = { "ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
  "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button" }
local glows = {} -- button -> status bar
local lit = {} -- the bars shown now, the only ones an energy tick has to feed
local glowBroken -- set when the game refuses, so it fails once instead of every tick

local function energyCost(ranks)
  local GetCost = (C_Spell and C_Spell.GetSpellPowerCost) or GetSpellPowerCost
  if not GetCost then return end
  -- The newest listed rank that is known; with none known (an id the lists lack), the
  -- localized name, which the game resolves to the rank learned, as 1.8.0 did in English.
  local spell = spellName(ranks[1])
  for i = #ranks, 1, -1 do
    if IsSpellKnown and IsSpellKnown(ranks[i]) then
      spell = ranks[i]
      break
    end
  end
  for _, c in ipairs(spell and GetCost(spell) or {}) do
    if c.type == ENERGY then return c.cost end
  end
end

local function createGlows()
  for _, prefix in ipairs(BAR_PREFIXES) do
    for i = 1, 12 do
      local button = _G[prefix .. i]
      if button and button.icon and not glows[button] then
        local bar = CreateFrame("StatusBar", nil, button)
        bar:SetAllPoints(button.icon)
        bar:SetFrameLevel(button:GetFrameLevel() + 2)
        bar:SetStatusBarTexture("Interface\\Buttons\\ButtonHilight-Square")
        bar:GetStatusBarTexture():SetBlendMode("ADD")
        bar:Hide()
        glows[button] = bar
      end
    end
  end
end

-- Shows the glow on WS Backstab / WS Ambush while the sword is in.
local function updateGlow(button, bar)
  local action = button.action
  local ranks = action and GetActionInfo(action) == "macro" and OPENERS[GetActionText(action) or ""]
  local cost = ranks and energyCost(ranks)
  if not cost or not WeaponSwapDB or GetInventoryItemID("player", MAIN_HAND) == WeaponSwapDB.dagger
      or (ranks == AMBUSH and not IsStealthed()) then
    bar:Hide()
    lit[bar] = nil
    return
  end
  bar:SetMinMaxValues(cost - 1, cost)
  bar:SetValue(UnitPower("player", ENERGY))
  bar:Show()
  lit[bar] = true
end

local function updateAllGlows()
  for button, bar in pairs(glows) do updateGlow(button, bar) end
end

local function updateEnergy()
  for bar in pairs(lit) do bar:SetValue(UnitPower("player", ENERGY)) end
end

local function updateGlows(update)
  if glowBroken then return end
  local ok, err = pcall(update)
  if not ok then
    glowBroken = true
    for _, b in pairs(glows) do b:Hide() end
    log("energy glow disabled: %s", tostring(err))
  end
end

local glowEvents = CreateFrame("Frame")
glowEvents:RegisterEvent("PLAYER_LOGIN")
glowEvents:RegisterEvent("SPELLS_CHANGED")
glowEvents:RegisterUnitEvent("UNIT_POWER_FREQUENT", "player")
glowEvents:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
glowEvents:RegisterEvent("UPDATE_STEALTH")
glowEvents:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
glowEvents:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
glowEvents:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
glowEvents:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_LOGIN" then
    if select(2, UnitClass("player")) ~= "ROGUE" then
      self:UnregisterAllEvents()
      return
    end
    createGlows()
  end
  updateGlows(event == "UNIT_POWER_FREQUENT" and updateEnergy or updateAllGlows)
end)

-- Slash command ----------------------------------------------------------------

SLASH_WEAPONSWAP1 = "/ws"
SLASH_WEAPONSWAP2 = "/WS"
SLASH_WEAPONSWAP3 = "/Ws"
SLASH_WEAPONSWAP4 = "/wS"
SlashCmdList.WEAPONSWAP = function(input)
  local cmd = input:match("^%s*(%S*)"):lower()
  if cmd == "dagger" or cmd == "sword" then
    equip(cmd)
  elseif cmd == "debug" then
    WeaponSwapDB.debug = not WeaponSwapDB.debug or nil
    if WeaponSwapDB.debug then WeaponSwapDB.log = {} end
    say(WeaponSwapDB.debug and L["debug ON (log cleared; /reload saves it to disk)"] or L["debug OFF"])
    refresh()
  elseif cmd == "help" then
    say(L["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"])
  else
    if not window then buildWindow() end
    window:SetShown(not window:IsShown())
  end
end

-- Events -----------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("GET_ITEM_INFO_RECEIVED") -- names load lazily from the server
events:RegisterEvent("UPDATE_STEALTH")
events:RegisterEvent("PLAYER_REGEN_ENABLED") -- combat ended
events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
events:RegisterEvent("SPELLS_CHANGED")
events:RegisterEvent("BAG_UPDATE_DELAYED") -- bag slots moved: rewrite the macros
events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED") -- a weapon moved to or from the off hand
events:RegisterEvent("PLAYER_ENTERING_WORLD") -- login, /reload, loading screens
events:RegisterEvent("PLAYER_ALIVE") -- resurrected without releasing
events:RegisterEvent("PLAYER_UNGHOST") -- back from ghost
events:SetScript("OnEvent", function(_, event, arg1, _, spellID)
  if event == "ADDON_LOADED" then
    if arg1 == "WeaponSwap" then
      WeaponSwapDB = WeaponSwapDB or {}
      WeaponSwapDB.auto = nil -- removed option
      WeaponSwapDB.openerOnly = nil -- removed before any release (2026-11-22)
      -- Each session starts a fresh log: the file on disk keeps the previous session
      -- until the next /reload or logout writes this one.
      WeaponSwapDB.log = {}
    end
  elseif event == "UPDATE_STEALTH" then
    if IsStealthed() then
      if WeaponSwapDB.stealthDagger then autoEquip("dagger") end
    elseif WeaponSwapDB.swordLeaveStealth then
      autoEquip("sword") -- skips in combat
    end
  elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
    -- The opener's cast arrives before combat is flagged, so this swap goes through (see the
    -- top of the file). autoEquip skips in combat otherwise; swordAfterCombat covers that.
    if WeaponSwapDB.swordAfterOpener and isOpener(spellID) then
      autoEquip("sword")
    end
  elseif event == "BAG_UPDATE_DELAYED" or event == "PLAYER_EQUIPMENT_CHANGED" or event == "SPELLS_CHANGED" then
    if event == "PLAYER_EQUIPMENT_CHANGED" and arg1 == MAIN_HAND then adoptSword() end
    updateMacros()
  elseif event == "GET_ITEM_INFO_RECEIVED" then
    -- The hand-swap macros need the item names.
    if arg1 == WeaponSwapDB.dagger or arg1 == WeaponSwapDB.sword then updateMacros() end
    if window and window:IsShown() then refresh() end
  elseif event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
    settle()
    if event == "PLAYER_ENTERING_WORLD" then updateMacros() end
  elseif event == "PLAYER_REGEN_ENABLED" then
    updateMacros()
    if WeaponSwapDB.stealthDagger and IsStealthed() then
      autoEquip("dagger")
    elseif WeaponSwapDB.swordAfterCombat then
      autoEquip("sword")
    end
  elseif window and window:IsShown() then
    refresh()
  end
end)

-- Debug events: only logged while /ws debug is on.
local debug = CreateFrame("Frame")
debug:RegisterEvent("PLAYER_REGEN_DISABLED")
debug:RegisterEvent("PLAYER_REGEN_ENABLED")
debug:RegisterEvent("UPDATE_STEALTH")
debug:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
debug:RegisterEvent("UI_ERROR_MESSAGE")
debug:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
debug:RegisterUnitEvent("UNIT_SPELLCAST_FAILED", "player")
debug:SetScript("OnEvent", function(_, event, a, b, c)
  if not (WeaponSwapDB and WeaponSwapDB.debug) then return end
  if event == "PLAYER_EQUIPMENT_CHANGED" then
    if a == 16 or a == 17 then log("%s slot %d", event, a) end
  elseif event == "UI_ERROR_MESSAGE" then
    log("%s %s", event, tostring(b))
  elseif event == "ITEM_LOCK_CHANGED" then
    log("%s bag %s slot %s", event, tostring(a), tostring(b))
  elseif event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_SPELLCAST_FAILED" then
    if issecretvalue and issecretvalue(c) then
      log("%s <secret>", event)
    else
      log("%s %s %s", event, tostring(c), tostring(c and spellName(c))) -- the id tells the ranks apart
    end
  else
    log("%s", event)
  end
end)

-- Opener log: always on, kept across sessions, the last lines only. It records what one press
-- in stealth did (button, casts, failed casts, red errors, the target's creature type), which is
-- the evidence for claims about the opener macros. `kb ws-log` prints it. No names are written.
local OPENERS_MAX = 200
local OPENER_TAIL = 1.5 -- seconds after stealth drops: the opener's own events may come late
local wasStealthed, stealthEnd

local function plain(value)
  if issecretvalue and issecretvalue(value) then return "<secret>" end
  return tostring(value)
end

local function logOpener(what)
  if not WeaponSwapDB then return end
  if not (IsStealthed() or wasStealthed or (stealthEnd and GetTime() - stealthEnd <= OPENER_TAIL)) then return end
  local lines = WeaponSwapDB.openers or {}
  WeaponSwapDB.openers = lines
  tinsert(lines, format("%s %.2f [%s%s%s target=%s] %s", date("%Y-%m-%d %H:%M:%S"), GetTime(),
    InCombatLockdown() and "combat" or "nocombat", IsStealthed() and " stealth" or "",
    GetInventoryItemID("player", MAIN_HAND) == WeaponSwapDB.dagger and " dagger" or "",
    plain(UnitCreatureType("target")), what))
  while #lines > OPENERS_MAX do tremove(lines, 1) end
end

local openerEvents = CreateFrame("Frame")
openerEvents:RegisterEvent("UPDATE_STEALTH")
openerEvents:RegisterEvent("UI_ERROR_MESSAGE")
openerEvents:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
openerEvents:RegisterUnitEvent("UNIT_SPELLCAST_FAILED", "player")
openerEvents:SetScript("OnEvent", function(_, event, _, message, spellID)
  if event == "UPDATE_STEALTH" then
    if IsStealthed() then
      wasStealthed = true
    elseif wasStealthed then
      wasStealthed, stealthEnd = nil, GetTime()
      logOpener("stealth ended")
    end
  elseif event == "UI_ERROR_MESSAGE" then
    logOpener("error: " .. plain(message))
  else
    local id = plain(spellID)
    local name = id ~= "<secret>" and spellID and spellName(spellID)
    logOpener((event == "UNIT_SPELLCAST_FAILED" and "failed " or "cast ") .. id .. (name and " " .. plain(name) or ""))
  end
end)

-- The hook runs after the button's macro, so a press can be listed after its own casts. Not
-- confirmed in game: that Forever's action buttons call UseAction.
if UseAction then
  hooksecurefunc("UseAction", function(slot)
    if GetActionInfo(slot) == "macro" then logOpener("press " .. plain(GetActionText(slot))) end
  end)
end

-- What the macros call (hooks run after the call and do not taint it).
if C_Container and C_Container.UseContainerItem then
  hooksecurefunc(C_Container, "UseContainerItem", function(bag, slot)
    local link = C_Container.GetContainerItemLink(bag, slot)
    log("UseContainerItem %s %s %s", tostring(bag), tostring(slot), link and link:match("%[(.-)%]") or "empty")
  end)
end
if C_Item and C_Item.EquipItemByName then
  hooksecurefunc(C_Item, "EquipItemByName", function(item, slot)
    log("EquipItemByName %s %s", tostring(item), tostring(slot))
  end)
end
