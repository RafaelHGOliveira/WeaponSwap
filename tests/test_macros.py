# /// script
# requires-python = ">=3.10"
# dependencies = ["lupa"]
# ///
"""Loads WeaponSwap.lua against a stubbed WoW API and checks the macro bodies and the
out-of-combat swaps for each weapon setup. Run: uv run tests/test_macros.py [-v]

It checks what the addon writes, not what the game does with it: client behaviour
(does /equipslot swap hands in combat?) still needs a test in game.
"""
import pathlib
import re
import sys

ADDON = pathlib.Path(__file__).resolve().parent.parent / "WeaponSwap.lua"
VERBOSE = "-v" in sys.argv
sys.stdout.reconfigure(encoding="utf-8")  # -v prints localized bodies; a Windows console is cp1252

try:
    from lupa import lua51 as L
except ImportError:
    import lupa as L

DAGGER, SWORD = 100, 200
SPELL_NAMES = {
    53: "Backstab", 703: "Garrote", 921: "Pick Pocket", 1752: "Sinister Strike",
    5171: "Slice and Dice", 8676: "Ambush", 14251: "Riposte",
    14278: "Ghostly Strike", 16511: "Hemorrhage", 2098: "Eviscerate",
}
STUBS = r"""
format, tinsert, tremove, strmatch = string.format, table.insert, table.remove, string.match
date = os.date
function GetTime() return state.now or 0 end
function UnitCreatureType() return state.creature end
function UseAction() end
function GetBuildInfo() return "1.60.1", "71139", "", INTERFACE or 16001 end
NUM_BAG_SLOTS = 4
state = { bags = {}, inv = {}, combat = false, stealth = false, macros = {}, picked = {}, names = {}, instant = {} }
function InCombatLockdown() return state.combat end
function IsStealthed() return state.stealth end
function CursorHasItem() return false end
function ClearCursor() end
-- The link names the copy worn, random suffix included; GetItemInfo(id) only knows the base item.
function GetInventoryItemLink(_, slot)
  local id = state.inv[slot]
  if not id then return end
  local name = state.names[id] and state.names[id] .. (state.suffix and state.suffix[id] or "") or ""
  return "|cnIQ2:|Hitem:" .. id .. "::::::::17:1490|h[" .. name .. "]|h|r"
end
function GetInventoryItemID(_, slot) return state.inv[slot] end
function PickupInventoryItem(slot) tinsert(state.picked, "inv " .. slot) end
function UnitIsDeadOrGhost() return false end
function UnitClass() return "Rogue", state.class or "ROGUE" end
function GetCursorInfo() end
C_Container = {
  GetContainerNumSlots = function(bag) return 16 end,
  GetContainerItemID = function(bag, i) return state.bags[bag .. " " .. i] end,
  PickupContainerItem = function(bag, i) tinsert(state.picked, "bag " .. bag .. " " .. i) end,
  GetContainerItemLink = function() end,
  UseContainerItem = function() end,
}
C_Item = {
  GetItemInfo = function(id) return state.names[id] end,
  GetItemSubClassInfo = function(classID, subclassID)
    assert(classID == 2 and subclassID == 15)
    return daggerType
  end,
  GetItemIconByID = function(id) return "icon" .. id end,
  EquipItemByName = function() end,
  GetItemInfoInstant = function(id)
    local t = state.instant[id]
    if t then return id, nil, t[3], t[1], nil, 2, t[2] end
    if id == 100 and itemSubtype then return id, "Weapon", itemSubtype, "INVTYPE_WEAPON", nil, 2, 15 end
  end,
}
C_Spell = { GetSpellName = function(id) return spellNames[id] end }
C_SpellBook = { IsSpellKnown = function(id) return state.known and state.known[id] end }
-- itemSubtype: the dagger's subtype, the text [equipped:...] compares in game (1.8.0's "Daggers"
-- matched on enUS). daggerType: what the subclass API returns. In game it is "Daggers" too (enUS,
-- kb probe 2026-12-20); the singular DisplayName here shows the macros do not depend on it.
itemSubtype = "Daggers"
daggerType = "Dagger"
function GetMacroIndexByName(name) return state.create and 0 or 1 end
function GetMacroInfo(i) return nil, nil, nil end
edited = {}
function EditMacro(i, name, icon, body) edited[name] = body end
function CreateMacro(name, icon, body, perCharacter)
  assert(perCharacter)
  edited[name] = body
  return 1
end
hooks = {}
function hooksecurefunc(owner, name, fn)
  if fn then hooks[name] = fn else hooks[owner] = name end
end
SlashCmdList = {}
UISpecialFrames = {}
chat = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) tinsert(chat, m) end }
handlers = {}
local function stubFrame()
  local f, scripts = {}, {}
  setmetatable(f, { __index = function(t, k)
    if k == "SetScript" then
      return function(self, what, fn)
        scripts[what] = fn
        if what == "OnEvent" then tinsert(handlers, fn) end
        if what == "OnClick" and self.text == (createLabel or "Create / update") then createMacrosClick = fn end
      end
    elseif k == "GetScript" then
      return function(_, what) return scripts[what] end
    elseif k == "SetText" then
      return function(self, value) self.text = value end
    end
    return function() return stubFrame() end
  end })
  return f
end
function CreateFrame() return stubFrame() end
"""

lua = L.LuaRuntime(unpack_returned_tuples=True)
lua.execute(STUBS)
lua.globals().spellNames = lua.table_from(SPELL_NAMES)
lua.execute(ADDON.read_text(encoding="utf-8"))
g = lua.globals()
on_event = g.handlers[2]  # 1 = energy glow, 2 = main events, 3 = debug
on_event(None, "ADDON_LOADED", "WeaponSwap")
g.WeaponSwapDB.dagger, g.WeaponSwapDB.sword = DAGGER, SWORD


CONDITION = re.compile(r"\[(?:no)?equipped:([^\]]+)\]")


def check_conditions(bodies, subtype, where=""):
    """In game [equipped:X] is true only when X is the weapon's subtype: any other text makes
    [noequipped:X] always true, and the dagger macros swap on every press (1.9.0)."""
    for name, body in bodies.items():
        for text in CONDITION.findall(body):
            assert text == subtype, f"{where}{name}: [equipped:{text}] never matches a dagger ({subtype!r})\n{body}"


def run(title, bags, inv, names=True, opts=(), subtype=None):
    st = g.state
    st.bags = lua.table_from(bags)
    st.inv = lua.table_from(inv)
    st.names = lua.table_from({DAGGER: "Edward's Knife", SWORD: "Vileblood Scimitar of the 100% Monkey"} if names else {})
    for k in ("pickPocket", "startAttack", "ghostlyAlone", "ghostlyGarrote", "riposte", "hemoDagger"):
        g.WeaponSwapDB[k] = True if k in opts else None
    g.edited = lua.table()
    on_event(None, "BAG_UPDATE_DELAYED")
    if VERBOSE:
        print("=" * 8, title)
    for name in sorted(g.edited):
        body = g.edited[name]
        if VERBOSE:
            print(f"-- {name} ({len(body.encode('utf-8'))} bytes)")
            print(body)
        assert len(body.encode("utf-8")) <= 255, name
        assert "%s" not in body and "{" not in body, name
    bodies = {n: g.edited[n] for n in g.edited}
    if g.itemSubtype:
        check_conditions(bodies, subtype or g.itemSubtype, f"{title}: ")
    return bodies


bag_sword = run("bag mode: sword MH, dagger in bag 0 7", {"0 7": DAGGER}, {16: SWORD, 17: SWORD})
assert all("16 0 7" in b for b in bag_sword.values())
assert "[noequipped:Daggers] 16 0 7" in bag_sword["WS Ambush"]
assert bag_sword["WS Garrote"] == "#showtooltip Garrote\n/cast Garrote\n/equipslot [equipped:Daggers] 16 0 7"

two = run("bag mode: dagger MH, sword OH, spare sword in bag 1 3", {"1 3": SWORD}, {16: DAGGER, 17: SWORD})
assert all("16 1 3" in b for b in two.values())

hand = run("hand mode: sword MH, dagger OH", {}, {16: SWORD, 17: DAGGER}, opts=("pickPocket", "startAttack"))
assert hand["WS Ambush"] == "#showtooltip Ambush\n/equipslot 16 Edward's Knife\n/cast [nocombat] Pick Pocket\n/cast Ambush"
assert hand["WS Sword"] == "/equipslot 16 Vileblood Scimitar of the 100% Monkey"
assert hand["WS Garrote"] == "#showtooltip Garrote\n/cast [nocombat] Pick Pocket\n/cast Garrote\n/equipslot 16 Vileblood Scimitar of the 100% Monkey"
assert hand["WS Sinister"].endswith("/equipslot 16 Vileblood Scimitar of the 100% Monkey")
assert "/startattack\n/cast Sinister Strike" in hand["WS Sinister"]
# Pick Pocket only in stealth, and the icon stays the strike's.
assert hand["WS Backstab"] == ("#showtooltip [stealth] Ambush; Backstab\n/equipslot 16 Edward's Knife\n/startattack [nostealth]\n"
                               "/cast [stealth,nocombat] Pick Pocket\n/cast [stealth] Ambush; Backstab")
assert hand["WS Ghostly"].startswith("#showtooltip\n/startattack [nostealth]\n/cast [stealth] Ambush\n/castsequence")
assert "/startattack" not in hand["WS Slice"]
assert "/startattack" not in bag_sword["WS Backstab"]
assert not any("equipped:Daggers" in b for b in hand.values())

hand2 = run("hand mode after a swap: dagger MH, sword OH (same bodies)", {}, {16: DAGGER, 17: SWORD}, opts=("pickPocket", "startAttack"))
assert hand2 == hand

# Random suffixes ("Raider Shortsword of Stamina", CurseForge comment, 2026-12-28): the whole name,
# whichever hand each weapon is in.
g.state.suffix = lua.table_from({DAGGER: " of Agility", SWORD: " of Stamina"})
for inv in ({16: SWORD, 17: DAGGER}, {16: DAGGER, 17: SWORD}):
    suffixed = run(f"hand mode, random suffixes, {inv}", {}, inv)
    assert suffixed["WS Sword"] == "/equipslot 16 Vileblood Scimitar of the 100% Monkey of Stamina"
    assert "\n/equipslot 16 Edward's Knife of Agility\n" in suffixed["WS Ambush"]
g.state.suffix = None

noname = run("hand mode, names not loaded: /ws fallback", {}, {16: SWORD, 17: DAGGER}, names=False)
assert "/ws dagger" in noname["WS Ambush"] and "/ws sword" in noname["WS Sword"]
g.state.names = lua.table_from({DAGGER: "Edward's Knife", SWORD: "Vileblood Scimitar of the 100% Monkey"})
g.edited = lua.table()
on_event(None, "GET_ITEM_INFO_RECEIVED", 999)
assert len(list(g.edited)) == 0, "unrelated item must not rewrite"
on_event(None, "GET_ITEM_INFO_RECEIVED", DAGGER)
assert g.edited["WS Ambush"].startswith("#showtooltip Ambush\n/equipslot 16 Edward's Knife")


# What the main hand holds after each of four presses in one fight (the addon rewrites nothing in
# combat). [equipped:X] is true when either hand holds a weapon of subtype X, as in the game.
DAGGER2, SWORD2, MACE = 101, 201, 210
SUBTYPES = {DAGGER: "Daggers", DAGGER2: "Daggers", SWORD: "One-Handed Swords", SWORD2: "One-Handed Swords",
            MACE: "One-Handed Maces"}
SWAP = re.compile(r"/equipslot \[(no)?equipped:([^\]]+)\] 16 (\d+ \d+)")


def presses(macro, bags, inv, subtype):
    g.state.instant = lua.table_from({i: lua.table_from(["INVTYPE_WEAPON", 15 if s == "Daggers" else 7, s])
                                      for i, s in SUBTYPES.items()})
    body = run(f"{macro} presses, {bags}, {inv}", bags, inv, subtype=subtype)[macro]
    g.state.instant = lua.table()
    bags, inv, seen = dict(bags), dict(inv), []
    no, kind, slot = SWAP.search(body).groups()
    for _ in range(4):
        if (kind in {SUBTYPES[i] for i in inv.values()}) != bool(no):
            bags[slot], inv[16] = inv[16], bags[slot]
        seen.append(inv[16])
    return seen


for bags, inv, other, subtype in (
    ({"0 7": DAGGER}, {16: SWORD, 17: SWORD2}, SWORD, "Daggers"),
    ({"0 7": SWORD}, {16: DAGGER, 17: SWORD2}, SWORD, "Daggers"),
    # A second dagger in the off hand: up to 1.9.1 WS Sinister swapped on every press here.
    ({"0 7": DAGGER}, {16: SWORD, 17: DAGGER2}, SWORD, "One-Handed Swords"),
    ({"0 7": SWORD}, {16: DAGGER, 17: DAGGER2}, SWORD, "One-Handed Swords"),
    ({"0 7": DAGGER}, {16: SWORD, 17: DAGGER}, SWORD, "One-Handed Swords"),  # two copies of one dagger
    ({"0 7": DAGGER}, {16: MACE, 17: DAGGER2}, MACE, "One-Handed Maces"),  # not the saved sword
):
    assert presses("WS Backstab", bags, inv, subtype) == [DAGGER] * 4, (bags, inv)
    for macro in ("WS Sinister", "WS Eviscerate", "WS Sword"):
        assert presses(macro, bags, inv, subtype) == [other] * 4, (macro, bags, inv)
assert bag_sword["WS Eviscerate"] == "#showtooltip Eviscerate\n/cast Eviscerate\n/equipslot [equipped:Daggers] 16 0 7"

none = run("nothing in bags, dagger not equipped: /ws fallback", {}, {16: SWORD})
assert "/ws dagger" in none["WS Ambush"]

# Defaults are the 1.3.1 bodies: the new options are off until ticked.
assert bag_sword["WS Backstab"] == "#showtooltip\n/equipslot [noequipped:Daggers] 16 0 7\n/cast [stealth] Ambush; Backstab"
assert bag_sword["WS Ghostly"] == "#showtooltip\n/cast [stealth] Ambush\n/castsequence [nostealth] reset=7 Ghostly Strike, Ambush\n/equipslot [noequipped:Daggers] 16 0 7"
hand_plain = "#showtooltip\n/equipslot 16 Edward's Knife\n/startattack [nostealth]\n/cast [stealth] Ambush; Backstab"
assert none["WS Backstab"] == "#showtooltip\n/ws dagger\n/cast [stealth] Ambush; Backstab"

# pickPocket changes the three opener macros and no other.
pp = run("pickPocket, bag mode", {"0 7": DAGGER}, {16: SWORD, 17: SWORD}, opts=("pickPocket",))
assert pp["WS Backstab"] == ("#showtooltip [stealth] Ambush; Backstab\n/equipslot [noequipped:Daggers] 16 0 7\n"
                             "/cast [stealth,nocombat] Pick Pocket\n/cast [stealth] Ambush; Backstab")
assert {n for n in pp if pp[n] != bag_sword[n]} == {"WS Backstab", "WS Ambush", "WS Garrote"}

# ghostlyAlone: the 1553d96 body, Ghostly Strike alone and the sword back.
gh = run("ghostlyAlone, bag mode", {"0 7": DAGGER}, {16: SWORD, 17: SWORD}, opts=("ghostlyAlone", "startAttack"))
assert gh["WS Ghostly"] == "#showtooltip Ghostly Strike\n/startattack\n/cast Ghostly Strike\n/equipslot [equipped:Daggers] 16 0 7"
ghh = run("ghostlyAlone, hand mode", {}, {16: SWORD, 17: DAGGER}, opts=("ghostlyAlone", "startAttack"))
assert ghh["WS Ghostly"] == "#showtooltip Ghostly Strike\n/startattack\n/cast Ghostly Strike\n/equipslot 16 Vileblood Scimitar of the 100% Monkey"
assert ghh["WS Backstab"] == hand_plain,"ghostlyAlone leaves WS Backstab alone"

# ghostlyGarrote: Ghostly Strike then Garrote, no swap, the same body in every weapon setup.
GG = "#showtooltip\n/castsequence reset=7 Ghostly Strike, Garrote"
gg_bodies = [
    run("ghostlyGarrote, bag mode", {"0 7": DAGGER}, {16: SWORD, 17: SWORD}, opts=("ghostlyGarrote",)),
    run("ghostlyGarrote, hand mode", {}, {16: SWORD, 17: DAGGER}, opts=("ghostlyGarrote",)),
    run("ghostlyGarrote, nothing in bags", {}, {16: SWORD}, opts=("ghostlyGarrote",)),
]
assert all(b["WS Ghostly"] == GG for b in gg_bodies)
assert {n: b for n, b in gg_bodies[0].items() if n != "WS Ghostly"} == {n: b for n, b in bag_sword.items() if n != "WS Ghostly"}
ggs = run("ghostlyGarrote + startAttack", {"0 7": DAGGER}, {16: SWORD, 17: SWORD}, opts=("ghostlyGarrote", "startAttack"))
assert ggs["WS Ghostly"] == "#showtooltip\n/startattack\n/castsequence reset=7 Ghostly Strike, Garrote"

# riposte: Riposte before Sinister Strike and Hemorrhage, those two only; default bodies unchanged.
assert bag_sword["WS Sinister"] == "#showtooltip Sinister Strike\n/cast Sinister Strike\n/equipslot [equipped:Daggers] 16 0 7"
rb = run("riposte, bag mode", {"0 7": DAGGER}, {16: SWORD, 17: SWORD}, opts=("riposte",))
assert rb["WS Sinister"] == "#showtooltip Sinister Strike\n/cast Riposte\n/cast Sinister Strike\n/equipslot [equipped:Daggers] 16 0 7"
assert rb["WS Hemorrhage"] == "#showtooltip Hemorrhage\n/cast Riposte\n/cast Hemorrhage\n/equipslot [equipped:Daggers] 16 0 7"
RIPOSTE_MACROS = ("WS Sinister", "WS Hemorrhage")
assert {n: b for n, b in rb.items() if n not in RIPOSTE_MACROS} == {n: b for n, b in bag_sword.items() if n not in RIPOSTE_MACROS}
rh = run("riposte + startAttack, hand mode", {}, {16: SWORD, 17: DAGGER}, opts=("riposte", "startAttack"))
assert rh["WS Sinister"] == "#showtooltip Sinister Strike\n/startattack\n/cast Riposte\n/cast Sinister Strike\n/equipslot 16 Vileblood Scimitar of the 100% Monkey"
assert rh["WS Hemorrhage"] == "#showtooltip Hemorrhage\n/startattack\n/cast Riposte\n/cast Hemorrhage\n/equipslot 16 Vileblood Scimitar of the 100% Monkey"
rd = run("riposte + hemoDagger, bag mode", {"0 7": DAGGER}, {16: SWORD, 17: SWORD}, opts=("riposte", "hemoDagger"))
assert rd["WS Hemorrhage"] == "#showtooltip Hemorrhage\n/equipslot [noequipped:Daggers] 16 0 7\n/cast Riposte\n/cast Hemorrhage"

# hemoDagger: the dagger goes in before Hemorrhage and stays; default body unchanged.
assert bag_sword["WS Hemorrhage"] == "#showtooltip Hemorrhage\n/cast Hemorrhage\n/equipslot [equipped:Daggers] 16 0 7"
hb = run("hemoDagger, bag mode", {"0 7": DAGGER}, {16: SWORD, 17: SWORD}, opts=("hemoDagger",))
assert hb["WS Hemorrhage"] == "#showtooltip Hemorrhage\n/equipslot [noequipped:Daggers] 16 0 7\n/cast Hemorrhage"
assert {n: b for n, b in hb.items() if n != "WS Hemorrhage"} == {n: b for n, b in bag_sword.items() if n != "WS Hemorrhage"}
hh = run("hemoDagger + startAttack, hand mode", {}, {16: SWORD, 17: DAGGER}, opts=("hemoDagger", "startAttack"))
assert hh["WS Hemorrhage"] == "#showtooltip Hemorrhage\n/equipslot 16 Edward's Knife\n/startattack\n/cast Hemorrhage"
hn = run("hemoDagger, nothing in bags", {}, {16: SWORD}, opts=("hemoDagger",))
assert hn["WS Hemorrhage"] == "#showtooltip Hemorrhage\n/ws dagger\n/cast Hemorrhage"

# The same templates keep their order when all spell operands come from the client.
g.spellNames = lua.table_from({
    53: "Удар в спину", 703: "Гаррота", 921: "Обшаривание карманов",
    1752: "Коварный удар", 5171: "Мясорубка", 8676: "Внезапный удар",
    14251: "Ответный удар", 14278: "Призрачный удар", 16511: "Кровоизлияние", 2098: "Потрошение",
})
g.daggerType, g.itemSubtype = "Кинжал", "Кинжалы"
ru_gg = run("localized ghostlyGarrote: no swap, names still filled in", {"0 7": DAGGER}, {16: SWORD}, opts=("ghostlyGarrote",))
assert ru_gg["WS Ghostly"] == "#showtooltip\n/castsequence reset=7 Призрачный удар, Гаррота"
ru = run("localized spell names", {"0 7": DAGGER}, {16: SWORD},
         opts=("pickPocket", "riposte", "startAttack", "hemoDagger"))
assert ru["WS Ambush"].endswith("/cast [nocombat] Обшаривание карманов\n/cast Внезапный удар")
assert ru["WS Garrote"].startswith("#showtooltip Гаррота\n/cast [nocombat] Обшаривание карманов\n/cast Гаррота\n")
assert ru["WS Backstab"].endswith("/startattack [nostealth]\n/cast [stealth,nocombat] Обшаривание карманов\n/cast [stealth] Внезапный удар; Удар в спину")
assert ru["WS Backstab"].startswith("#showtooltip Удар в спину\n"), "both names twice do not fit: one fixed icon"
assert ru["WS Sinister"].startswith("#showtooltip Коварный удар\n/startattack\n/cast Ответный удар\n/cast Коварный удар\n")
assert ru["WS Hemorrhage"].endswith("/startattack\n/cast Ответный удар\n/cast Кровоизлияние")
assert ru["WS Slice"].startswith("#showtooltip Мясорубка\n/cast Мясорубка\n")
assert "/castsequence [nostealth] reset=7 Призрачный удар, Внезапный удар\n" in ru["WS Ghostly"]
assert "[noequipped:Кинжалы] 16 0 7" in ru["WS Ambush"]
assert "[equipped:Кинжалы] 16 0 7" in ru["WS Sinister"]
assert all("Daggers" not in body for body in ru.values())
g.spellNames[8676] = None
g.edited = lua.table()
on_event(None, "PLAYER_ENTERING_WORLD")
assert not any(n in g.edited for n in ("WS Ambush", "WS Backstab", "WS Ghostly"))
assert g.edited["WS Garrote"] == ru["WS Garrote"]
g.spellNames = lua.table_from(SPELL_NAMES)
g.daggerType, g.itemSubtype = "Dagger", "Daggers"
on_event(None, "SPELLS_CHANGED")
assert g.edited["WS Ambush"].endswith("/cast [nocombat] Pick Pocket\n/cast Ambush")

# WS Backstab with Pick Pocket and a longer and longer dagger name: first the icon gives way, then
# Pick Pocket, and only then the swap in combat. /ws leaves room for the full body again.
def backstab(name_bytes):
    g.state.names[DAGGER] = "x" * name_bytes
    g.edited, g.chat = lua.table(), lua.table()
    on_event(None, "BAG_UPDATE_DELAYED")
    return g.edited["WS Backstab"], [m for m in g.chat.values() if "WS Backstab: " in m]


run("long dagger names", {}, {16: SWORD, 17: DAGGER}, opts=("pickPocket", "startAttack"))
PICK = "/cast [stealth,nocombat] Pick Pocket\n"
TAIL = f"/startattack [nostealth]\n{PICK}/cast [stealth] Ambush; Backstab"
FULL = "#showtooltip [stealth] Ambush; Backstab\n"
for head, tail, warned in ((FULL, TAIL, False), ("#showtooltip Backstab\n", TAIL, False), ("#showtooltip\n", TAIL, False),
                           ("#showtooltip\n", TAIL.replace(PICK, ""), True)):
    longest = 255 - len(f"{head}/equipslot 16 \n{tail}")
    body, said = backstab(longest)
    assert body == f"{head}/equipslot 16 {'x' * longest}\n{tail}", body
    assert any("left Pick Pocket out" in m for m in said) == warned
body, said = backstab(longest + 1)
assert body == f"{FULL}/ws dagger\n{TAIL}" and "out of combat only" in said[0]
g.state.names[DAGGER] = "Edward's Knife"
g.WeaponSwapDB.pickPocket = g.WeaponSwapDB.startAttack = None

# In hand mode, the limit depends on the actual UTF-8 item name.
run("prepare for byte-limit test", {}, {16: DAGGER, 17: SWORD})
remaining = 255 - len("/equipslot 16 ")
sword = "Я" * (remaining // 2) + "x" * (remaining % 2)
g.state.names[SWORD] = sword
g.edited = lua.table()
on_event(None, "BAG_UPDATE_DELAYED")
assert g.edited["WS Sword"] == "/equipslot 16 " + sword
assert len(g.edited["WS Sword"].encode("utf-8")) == 255
# One byte over: the name gives way to /ws (out of combat only), said once, and the macro is
# still rewritten, so no old body stays behind with a stale bag slot.
g.state.names[SWORD] = sword + "x"
g.edited, g.chat = lua.table(), lua.table()
on_event(None, "BAG_UPDATE_DELAYED")
on_event(None, "BAG_UPDATE_DELAYED")
assert g.edited["WS Sword"] == "/ws sword" and "WS Backstab" in g.edited
assert g.edited["WS Sinister"] == "#showtooltip Sinister Strike\n/cast Sinister Strike\n/ws sword"
said = [m for m in g.chat.values() if "WS Sword: " in m]
assert len(said) == 1 and "does not fit (256 bytes, limit 255)" in said[0] and "could not write" not in said[0]
g.SlashCmdList.WEAPONSWAP("")
g.state.create = True
g.edited, g.chat = lua.table(), lua.table()
g.createMacrosClick()
assert g.edited["WS Sword"] == "/ws sword"
assert any("WS Sword: " in m and "does not fit" in m for m in g.chat.values())
g.state.create = False
# A body that is too long with nothing to drop is not written, and says so.
g.itemSubtype = "Я" * 120
g.edited, g.chat = lua.table(), lua.table()
assert run("bag mode, subclass name too long", {"0 7": DAGGER}, {16: SWORD}) == {}
assert any("could not write WS Sword: macro uses" in m for m in g.chat.values())
g.state.create = True
g.createMacrosClick()
assert not any("macros ready" in m for m in g.chat.values())
g.state.create = False
g.daggerType, g.itemSubtype = None, None
assert run("bag mode without a subclass name", {"0 7": DAGGER}, {16: SWORD}) == {}
assert "WS Sword" in run("hand mode does not need a subclass name", {}, {16: DAGGER, 17: SWORD})
# No item data for the dagger: the subclass API's name is the fallback.
g.daggerType = "Dagger"
assert "[noequipped:Dagger] 16 0 7" in run("no item data: the API name", {"0 7": DAGGER}, {16: SWORD})["WS Backstab"]
g.itemSubtype = "Daggers"

# adoptSword: a one-hand non-dagger weapon equipped by hand becomes the sword.
NEW, AXE2H, DAGGER3 = 300, 301, 302
g.state.instant = lua.table_from({NEW: lua.table_from(["INVTYPE_WEAPONMAINHAND", 7]),
                                  AXE2H: lua.table_from(["INVTYPE_2HWEAPON", 1]),
                                  DAGGER3: lua.table_from(["INVTYPE_WEAPON", 15])})
g.state.inv = lua.table_from({16: NEW})
on_event(None, "PLAYER_EQUIPMENT_CHANGED", 16)
assert g.WeaponSwapDB.sword == SWORD, "off by default"
g.WeaponSwapDB.adoptSword = True
for other in (AXE2H, DAGGER3):
    g.state.inv = lua.table_from({16: other})
    on_event(None, "PLAYER_EQUIPMENT_CHANGED", 16)
    assert g.WeaponSwapDB.sword == SWORD, other
g.state.inv = lua.table_from({16: NEW})
on_event(None, "PLAYER_EQUIPMENT_CHANGED", 17)
assert g.WeaponSwapDB.sword == SWORD, "off hand ignored"
on_event(None, "PLAYER_EQUIPMENT_CHANGED", 16)
assert g.WeaponSwapDB.sword == NEW
g.WeaponSwapDB.sword, g.WeaponSwapDB.adoptSword = SWORD, None

# Out-of-combat automatic swap: stealth with the dagger in the off hand.
g.WeaponSwapDB.stealthDagger = True
g.state.inv = lua.table_from({16: SWORD, 17: DAGGER})
g.state.bags = lua.table()
g.state.picked = lua.table()
g.state.stealth = True
on_event(None, "UPDATE_STEALTH")
picked = list(g.state.picked.values())

assert picked == ["inv 17", "inv 16"]

# Same, in combat: nothing may be touched.
g.state.picked = lua.table()
g.state.combat = True
on_event(None, "UPDATE_STEALTH")
assert len(list(g.state.picked.values())) == 0
g.state.combat = False

# Two identical swords, dagger MH, spare in the bag: the bag copy still wins.
g.state.stealth = False
g.WeaponSwapDB.swordLeaveStealth = True
g.state.inv = lua.table_from({16: DAGGER, 17: SWORD})
g.state.bags = lua.table_from({"1 3": SWORD})
g.state.picked = lua.table()
on_event(None, "UPDATE_STEALTH")
picked = list(g.state.picked.values())

assert picked == ["bag 1 3", "inv 16"]

# Neither the opener IDs nor the swap depend on a spell name being available.
g.WeaponSwapDB.swordAfterOpener = True
for spell_id in (53, 25300, 8676, 11269, 1833, 703, 11290):
    g.state.picked = lua.table()
    on_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", spell_id)
    assert list(g.state.picked.values()) == ["bag 1 3", "inv 16"], spell_id
# An id the lists lack (Forever's second Ambush rank 6 id) is an opener by its name.
g.spellNames[462723] = "Ambush"
g.state.picked = lua.table()
on_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 462723)
assert list(g.state.picked.values()) == ["bag 1 3", "inv 16"]
g.state.picked = lua.table()
on_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 1752)
on_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", None)
assert not list(g.state.picked.values())
g.state.combat = True
on_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 11269)
assert not list(g.state.picked.values())
g.state.combat = False

# The energy glow queries the newest learned rank and refreshes when it changes.
lua.execute(r"""
C_Spell.GetSpellPowerCost = function(id)
  state.costID = id
  return { { type = 3, cost = 60 } }
end
ActionButton1 = { action = 1, icon = {}, GetFrameLevel = function() return 1 end }
function GetActionInfo() return "macro" end
function GetActionText() return state.actionText end
function UnitPower() state.powerReads = (state.powerReads or 0) + 1; return 60 end
local CreateStubFrame = CreateFrame
function CreateFrame(kind, ...)
  local frame = CreateStubFrame(kind, ...)
  if kind == "StatusBar" then
    state.glow = frame
    function frame:SetMinMaxValues(low, high) self.cost = high end
    function frame:Show() self.shown = true end
    function frame:Hide() self.shown = false end
  end
  return frame
end
""")
g.state.actionText = "WS Backstab"
g.state.inv = lua.table_from({16: SWORD})
g.handlers[1](None, "PLAYER_LOGIN")
assert g.state.costID == "Backstab", "no listed rank known: the cost is asked by name"
g.state.known = lua.table_from({53: True, 11281: True})
g.handlers[1](None, "SPELLS_CHANGED")
assert g.state.costID == 11281 and g.state.glow.shown and g.state.glow.cost == 60
g.state.known[25300] = True
g.handlers[1](None, "SPELLS_CHANGED")
assert g.state.costID == 25300
g.state.actionText = "WS Ambush"
g.state.known[11269] = True
g.handlers[1](None, "UPDATE_STEALTH")
assert g.state.costID == 11269 and not g.state.glow.shown
g.state.stealth = True
g.handlers[1](None, "UPDATE_STEALTH")
assert g.state.glow.shown
# An energy tick feeds the shown glow without asking the button and the spell cost again.
g.state.costID, g.state.powerReads = None, 0
g.handlers[1](None, "UNIT_POWER_FREQUENT")
assert g.state.costID is None and g.state.powerReads == 1
g.state.stealth = False
g.handlers[1](None, "UPDATE_STEALTH")
g.state.powerReads = 0
g.handlers[1](None, "UNIT_POWER_FREQUENT")
assert g.state.powerReads == 0 and not g.state.glow.shown

# The opener log: on without /ws debug, only around stealth, capped, kept by the next login.
opener_event, db = g.handlers[4], g.WeaponSwapDB
db.debug = None
db.dagger, g.state.now = DAGGER, 100
g.state.inv = lua.table_from({16: DAGGER})


def opener_lines():
    return [] if db.openers is None else [line.split("] ", 1) for line in db.openers.values()]


opener_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 53)
g.hooks.UseAction(1)
assert opener_lines() == [], "nothing is logged out of stealth"
g.state.stealth, g.state.creature = True, "Beast"
opener_event(None, "UPDATE_STEALTH")
opener_event(None, "UNIT_SPELLCAST_FAILED", "player", "guid", 921)
opener_event(None, "UI_ERROR_MESSAGE", 1, "Invalid target")
g.state.actionText = "WS Backstab"
g.hooks.UseAction(1)
# Ambush drops stealth before its own cast event, and with or without UPDATE_STEALTH in between.
g.state.stealth = False
opener_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 8676)
opener_event(None, "UPDATE_STEALTH")
g.state.now = 101
opener_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 8676)
g.state.now = 102
opener_event(None, "UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 53)
assert [what for _, what in opener_lines()] == [
    "failed 921 Pick Pocket", "error: Invalid target", "press WS Backstab",
    "cast 8676 Ambush", "stealth ended", "cast 8676 Ambush"]
assert opener_lines()[0][0].endswith("[nocombat stealth dagger target=Beast"), opener_lines()[0]
on_event(None, "ADDON_LOADED", "WeaponSwap")
assert len(opener_lines()) == 6, "a new session keeps the opener log"
lua.execute("function issecretvalue(v) return v == 'hidden' end")
g.state.stealth, g.state.creature = True, "hidden"
opener_event(None, "UNIT_SPELLCAST_FAILED", "player", "guid", "hidden")
assert opener_lines()[-1][0].endswith("target=<secret>") and opener_lines()[-1][1] == "failed <secret>"
for _ in range(250):
    opener_event(None, "UI_ERROR_MESSAGE", 1, "Out of range")
assert len(opener_lines()) == 200
lua.execute("issecretvalue = nil")
g.state.stealth = False

# Classic Era (1.15.x): Ghostly Strike does not open Ambush there, so no WS Ghostly.
era = L.LuaRuntime(unpack_returned_tuples=True)
era.execute("INTERFACE = 11509")
era.execute(STUBS)
era.globals().spellNames = era.table_from(SPELL_NAMES)
era.execute(ADDON.read_text(encoding="utf-8"))
eg = era.globals()
eg.handlers[2](None, "ADDON_LOADED", "WeaponSwap")
eg.WeaponSwapDB.dagger, eg.WeaponSwapDB.sword = DAGGER, SWORD
eg.state.inv = era.table_from({16: SWORD, 17: SWORD})
eg.state.bags = era.table_from({"0 7": DAGGER})
eg.handlers[2](None, "BAG_UPDATE_DELAYED")
era_macros = set(eg.edited)
assert "WS Ghostly" not in era_macros and "WS Backstab" in era_macros, era_macros
print("ALL OK")
