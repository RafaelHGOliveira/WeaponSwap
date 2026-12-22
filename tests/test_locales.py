# /// script
# requires-python = ">=3.10"
# dependencies = ["lupa"]
# ///
"""Checks every Locales/<locale>.lua against the text WeaponSwap.lua asks for, and the macro
bodies the addon writes with that client's real spell names (tests/locales/<locale>.json,
taken from the client's SpellName and ItemSubClass tables).
Run: uv run tests/test_locales.py [-v] [locale ...]   (no locale: all of them)

Importing test_macros runs it first (it prints its own ALL OK) and lends its API stubs.
A translation may leave keys out (they stay English, -v lists them); it may not carry a key
the addon no longer uses, change the %s / %d of a key, or be loaded by another client language.
"""
import itertools
import json
import pathlib
import re
import sys

sys.dont_write_bytecode = True  # no tests/__pycache__ from the import below
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import test_macros as base  # noqa: E402

L = base.L
ROOT = base.ADDON.parent
VERBOSE = "-v" in sys.argv
wanted = [a for a in sys.argv[1:] if not a.startswith("-")]

source = base.ADDON.read_text(encoding="utf-8")
KEYS = set(re.findall(r'L\["((?:[^"\\]|\\.)*)"\]', source))
assert len(KEYS) > 30, "the L[\"...\"] keys were not found in WeaponSwap.lua"
OPTIONS = ("pickPocket", "startAttack", "ghostlyAlone", "ghostlyGarrote", "riposte", "hemoDagger")
SETUPS = {  # title: (bags, inventory)
    "bag, sword in hand": ({"0 7": base.DAGGER}, {16: base.SWORD, 17: base.SWORD}),
    "bag, dagger in hand": ({"1 3": base.SWORD}, {16: base.DAGGER, 17: base.SWORD}),
    "one in each hand": ({}, {16: base.SWORD, 17: base.DAGGER}),
    "nothing in the bags": ({}, {16: base.SWORD}),
    "bag, another dagger in the off hand": ({"0 7": base.DAGGER}, {16: base.SWORD, 17: base.DAGGER2}),
}
MACROS = 9
toc = (ROOT / "WeaponSwap.toc").read_text(encoding="utf-8")


def runtime(client):
    lua = L.LuaRuntime(unpack_returned_tuples=True)
    lua.execute(base.STUBS)
    lua.execute(f'function GetLocale() return "{client}" end')
    load = lua.eval("function(code, ns) return assert((loadstring or load)(code))('WeaponSwap', ns) end")
    return lua, load


def check(locale):
    path = ROOT / "Locales" / f"{locale}.lua"
    lua, load = runtime(locale)
    ns = lua.table()
    load(path.read_text(encoding="utf-8"), ns)
    assert ns.L, f"{locale}: the file did not set ns.L on a {locale} client"
    text = {k: ns.L[k] for k in ns.L}
    unknown = sorted(set(text) - KEYS)
    assert not unknown, f"{locale}: keys WeaponSwap.lua does not use: {unknown}"
    for key, value in text.items():
        assert isinstance(value, str) and value.strip(), f"{locale}: empty text for {key!r}"
        assert "\n" not in value, f"{locale}: line break in {key!r}"
        assert re.findall(r"%[sd]", key) == re.findall(r"%[sd]", value), f"{locale}: %s / %d differ in {key!r}"
        assert not re.search(r"%(?![sd%])", value), f"{locale}: stray % in {key!r}"
    missing = sorted(KEYS - set(text))
    if VERBOSE and missing:
        print(f"{locale}: left in English: {missing}")

    other, load_other = runtime("enUS" if locale != "enUS" else "deDE")
    other_ns = other.table()
    load_other(path.read_text(encoding="utf-8"), other_ns)
    assert not other_ns.L, f"{locale}: the file sets ns.L on another client language"
    assert f"Locales\\{locale}.lua" in toc, f"{locale}: not listed in WeaponSwap.toc"
    assert toc.index(f"Locales\\{locale}.lua") < toc.index("\nWeaponSwap.lua"), f"{locale}: listed after WeaponSwap.lua"

    names = json.loads((ROOT / "tests" / "locales" / f"{locale}.json").read_text(encoding="utf-8"))
    spells = {int(k): v for k, v in names["spells"].items()}
    assert set(base.SPELL_NAMES) <= set(spells), f"{locale}: spell names missing: {sorted(set(base.SPELL_NAMES) - set(spells))}"
    for spell, name in spells.items():
        # A comma splits a /castsequence, a semicolon a conditional, a bracket opens one.
        assert name and not re.search(r"[,;\[\]]", name), f"{locale}: spell {spell} is {name!r}"
    lua.globals().spellNames = lua.table_from(spells)
    lua.globals().createLabel = text.get("Create / update")
    load(source, ns)
    g = lua.globals()
    g.handlers[2](None, "ADDON_LOADED", "WeaponSwap")
    g.WeaponSwapDB.dagger, g.WeaponSwapDB.sword = base.DAGGER, base.SWORD
    g.state.names = lua.table_from({base.DAGGER: "Edward's Knife", base.SWORD: "Vileblood Scimitar of the 100% Monkey"})
    g.SlashCmdList.WEAPONSWAP("")  # the window builds with the translated labels

    # The translation reaches the player: a chat line, and the button with its chat line.
    def said(key):
        return any(text[key] in line for line in g.chat.values())
    g.daggerType = g.itemSubtype = names["dagger"]  # a dagger's subtype is the VerboseName
    g.state.bags, g.state.inv = lua.table_from({"0 7": base.DAGGER}), lua.table_from({16: base.SWORD})
    g.chat = lua.table()
    g.SlashCmdList.WEAPONSWAP("help")
    assert said("/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"), f"{locale}: /ws help is not translated"
    g.state.create = True
    g.createMacrosClick()
    assert said("macros ready. Drag them from the window to your action bar."), f"{locale}: the button's chat line is not translated"
    g.state.create = False
    longest = 0
    g.state.instant = lua.table_from({base.DAGGER2: lua.table_from(["INVTYPE_WEAPON", 15, names["dagger"]]),
                                      base.SWORD: lua.table_from(["INVTYPE_WEAPON", 7, names["sword"]])})
    # The subclass API may return either name; the macros must still name the item's subtype.
    for dagger in {names["dagger"], names.get("dagger_display", names["dagger"])}:
        g.daggerType = dagger
        for (title, (bags, inv)), ticked in itertools.product(
                SETUPS.items(), itertools.product((True, None), repeat=len(OPTIONS))):
            g.state.bags, g.state.inv = lua.table_from(bags), lua.table_from(inv)
            for option, on in zip(OPTIONS, ticked):
                g.WeaponSwapDB[option] = on
            g.edited = lua.table()
            g.handlers[2](None, "BAG_UPDATE_DELAYED")
            bodies = {n: g.edited[n] for n in g.edited}
            assert len(bodies) == MACROS, f"{locale}, {title}, {ticked}: only {sorted(bodies)} were written"
            tested = names["sword"] if inv.get(17) == base.DAGGER2 else names["dagger"]
            base.check_conditions(bodies, tested, f"{locale}, API {dagger!r}, {title}: ")
            for name, body in bodies.items():
                size = len(body.encode("utf-8"))
                assert size <= 255 and "{" not in body, f"{locale}, {title}: {name} is {size} bytes\n{body}"
                longest = max(longest, size)
    print(f"{locale}: {len(text)}/{len(KEYS)} texts, longest macro {longest} bytes")


locales = sorted(p.stem for p in (ROOT / "Locales").glob("*.lua"))
for locale in wanted or locales:
    check(locale)
if not wanted:
    listed = set(re.findall(r"^Locales\\(\w+)\.lua", toc, re.M))
    assert listed == set(locales), f"WeaponSwap.toc lists {sorted(listed)}, Locales/ has {locales}"
print("LOCALES OK")
