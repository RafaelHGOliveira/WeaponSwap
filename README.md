# WeaponSwap

<p align="center"><img src="Media/logo.png" width="200" alt="WeaponSwap logo"></p>

A rogue addon for [WoW Forever](https://www.wowhead.com/forever) that keeps a dagger
in your main hand for the opener and a sword for the rest of the fight. You pick the
two weapons once; after that, macros and automatic swaps move them in and out.

On Forever, Backstab and Ambush need a dagger in the main hand. WeaponSwap puts the
dagger in when you stealth and brings the sword back right after the opener. In the
middle of a fight, one key press swaps for you.

The macros use your client's own spell names, so they are not tied to English. The window
and chat text are translated into German, Spanish, French, Korean, Brazilian Portuguese,
Russian and Chinese (Simplified and Traditional). So far it has been played on the English
and Russian clients only, and the translations are machine-made: reports and corrections
are welcome as an issue or a pull request.

```
 Stealth ──► dagger in ── opener ──► sword back ── Sinister Strike, Slice and Dice ...
              (auto)      Ambush       (auto)
                          Backstab
                          Cheap Shot
                          Garrote

 Stealth drops, no fight ──► sword back (auto)
 Fight ends ──────────────► sword back (auto), or the dagger if you are still stealthed
```

## Install

Get it from [CurseForge](https://www.curseforge.com/wow/addons/rogue-weaponswap)
with the CurseForge app, or by hand:

1. Download the zip from [CurseForge](https://www.curseforge.com/wow/addons/rogue-weaponswap)
   (or this repository).
2. Copy the `WeaponSwap` folder to
   `World of Warcraft\_forever_\Interface\AddOns\WeaponSwap`.
3. Log in, or `/reload` if you are already in game.

## Setup

1. Type `/ws` to open the window.
2. Drag your dagger onto the top slot and your sword onto the bottom one.
3. Click Create / update. This creates nine character macros.
4. Drag the macro icons next to the button onto your action bar.
5. Tick the automatic swaps you want.

```
┌──────────────── WeaponSwap ─────────────────┐
│ [D]  Dagger (Backstab / Ambush)             │
│       Edward's Knife                        │
│ [S]  Sword                                  │
│       Vileblood Scimitar                    │
│ [Create/upd] [B][A][G][S][SS][H][SD][E][GS] │
│ ☑ Dagger when entering stealth              │
│ ☑ Sword when leaving stealth                │
│ ☑ Sword when combat ends                    │
│ ☑ Sword after the opener                    │
│ ☐ Pick Pocket before Ambush and Garrote     │
│ ☐ /startattack in the strike macros         │
│ ☐ WS Ghostly: Ghostly Strike alone, ...     │
│ ☐ WS Ghostly: Ghostly Strike, then Garrote  │
│ ☐ WS Sinister, WS Hemorrhage: Riposte first │
│ ☐ WS Hemorrhage: dagger in first            │
│ ☐ A sword you equip by hand becomes the ... │
│ ☐ Debug log (/reload saves it)              │
└─────────────────────────────────────────────┘
```

Left-click a slot to equip that weapon, right-click to clear it.

## Macros

| Macro | One press |
|---|---|
| WS Backstab | puts the dagger in if it is not there, then Ambush in stealth, Backstab out of it |
| WS Ambush | puts the dagger in if it is not there, then Ambush |
| WS Garrote | Garrote, then puts the sword back if the dagger is in |
| WS Sinister | Sinister Strike, then puts the sword back if the dagger is in |
| WS Hemorrhage | Hemorrhage, then puts the sword back if the dagger is in |
| WS Slice | Slice and Dice, then puts the sword back if the dagger is in |
| WS Eviscerate | Eviscerate, then puts the sword back if the dagger is in |
| WS Sword | puts the sword back |
| WS Ghostly | out of stealth, Ghostly Strike and puts the dagger in, then Ambush on the next press; in stealth, Ambush |

All nine work in combat. Garrote, Sinister Strike, Hemorrhage, Slice and Dice and Eviscerate do not need a dagger, so
those macros hit first and swap after, on the same press. Backstab and Ambush need the
dagger first. If the sword is in, the first press swaps and starts the global
cooldown, and the next press hits.

With "Pick Pocket before Ambush and Garrote" ticked, WS Ambush and WS Garrote cast Pick
Pocket and then the opener on the same press: Pick Pocket has no global cooldown. WS
Backstab does the same in stealth, where it casts Ambush. The opener still needs you behind
the target; Pick Pocket does not, so from the front only Pick Pocket goes off. On a target
already robbed or not humanoid, Pick Pocket shows an error; whether the opener still goes
off on that press is not confirmed in game. Turn on Auto Loot.

With "/startattack in the strike macros" ticked, WS Backstab, WS Sinister, WS Hemorrhage
and WS Ghostly start auto attack before the strike, so auto attack starts even when the
strike fails for lack of energy, or Backstab because you are not behind the target. WS
Backstab and WS Ghostly do it only out of stealth (`/startattack [nostealth]`): in stealth
they cast Ambush, and a swing would break stealth first. WS Slice and WS Eviscerate have none: you use them
mid-fight, with auto attack already on. Hemorrhage hits harder with a dagger on Forever (145% weapon damage instead of
100%, Wowhead tooltip), but by default WS Hemorrhage still puts the sword back, like WS
Sinister. The "WS Hemorrhage: dagger in first" option changes that.

On Forever a failed `/cast` stops the macro: out of stealth, `/cast Ambush` followed by
`/cast Backstab` shows "must be in stealth" and Backstab never goes. So WS Backstab picks
with `[stealth]` instead, and WS Ghostly uses a cast sequence.

WS Ghostly is for openers out of stealth. Ghostly Strike (20 s cooldown) makes the next
Ambush within 7 s skip the Stealth requirement. Macros cannot check for that buff, so
the macro is a cast sequence: the first press casts Ghostly Strike, the next Ambush, and
after 7 s without a press it starts over at Ghostly Strike. While Ghostly Strike is on
cooldown, the press does nothing; use WS Backstab. In stealth it is a plain Ambush.
Ambush and Backstab still need you behind the target. Ghostly Strike goes before the
swap, so with the sword in it hits for 125% weapon damage instead of the dagger's 180%,
but it and the swap share one press.

## More options

Off by default, so an update keeps the macros as they were.

- **WS Sinister, WS Hemorrhage: Riposte first.** WS Sinister and WS Hemorrhage cast Riposte
  (Combat talent, lit up after you parry) before their strike. Not yet confirmed in game:
  since a failed `/cast` stops the macro on Forever, a press while Riposte is not lit up may
  stop the strike and the swap too. If it does, leave this off.

- **WS Hemorrhage: dagger in first.** WS Hemorrhage puts the dagger in, then Hemorrhage,
  for 145% weapon damage instead of 100%. Like WS Backstab, if the sword is in, the first
  press swaps and starts the global cooldown, and the next press hits. The dagger stays
  in until WS Sinister, WS Slice or WS Sword puts the sword back.

- **WS Ghostly: Ghostly Strike alone, no dagger.** Ghostly Strike lets Ambush skip
  Stealth, not the need to be behind the target. Solo the target faces you, so the
  Ambush rarely lands. With this ticked, WS Ghostly is Ghostly Strike and the sword back.
- **WS Ghostly: Ghostly Strike, then Garrote.** The Ghostly Strike buff opens Garrote out
  of Stealth too, and with the Dirty Deeds talent Garrote works from the front. WS Ghostly
  becomes a cast sequence: the first press casts Ghostly Strike, the next Garrote, and
  after 7 s without a press it starts over at Ghostly Strike. It swaps nothing, so both
  hit with the weapon in your main hand. Solo: open with WS Ambush, press WS Ghostly twice,
  and again each time Ghostly Strike is ready, which puts Garrote back up. Untick "Sword
  after the opener" to keep the dagger in after WS Ambush. Ticking this unticks "Ghostly
  Strike alone", and the other way round.
- **A sword you equip by hand becomes the sword.** Equip a new one-hand weapon that is
  not a dagger in the main hand (from the character sheet or the bags) and WeaponSwap
  saves it as the sword, with a line in chat. Two-handers and the off hand are ignored.

## Automatic swaps

| Option | Swaps when |
|---|---|
| Dagger when entering stealth | you stealth |
| Sword when leaving stealth | stealth drops without a fight |
| Sword after the opener | Ambush, Backstab, Cheap Shot or Garrote lands from stealth |
| Sword when combat ends | the fight is over (the dagger instead, if you are still stealthed, e.g. after Vanish) |

After login, `/reload`, a loading screen or a resurrection, and when you tick an
option, WeaponSwap also puts in the weapon those options want right away: the dagger if
you are stealthed and "Dagger when entering stealth" is on, the sword if you are not
stealthed and "Sword when leaving stealth" or "Sword when combat ends" is on.

These only run out of combat, because the game does not let an addon swap gear in
combat on its own. "Sword after the opener" still fires after an opener from
stealth: the game reports the cast a moment before it flags you as in combat. If a mob
pulls you first, it cannot fire. Press WS Sinister or WS Slice then, or let "Sword when
combat ends" bring the sword back.

## How it works

WoW Forever blocks addon code from equipping items in combat, even from a key press.
The game's own macro commands are allowed, so the macros never call the addon. Each
one holds a plain `/equipslot` line:

```
#showtooltip Sinister Strike
/cast Sinister Strike
/equipslot [equipped:Daggers] 16 0 7
```

`16` is the main hand, and `0 7` is the bag slot of the weapon that is not in your
hand. When one weapon goes in, the other drops into the slot it left, so the slot
stays the same from swap to swap. `[equipped:Daggers]` stops the macro from swapping
when you already hold the right weapon.

A bag slot points at one exact item. With two copies of the same sword in main hand
and off hand, equipping by name could grab the off-hand one; the bag slot can't. When
your bags change, WeaponSwap rewrites the slot in the macros as soon as you are out of
combat.

### Sword in the main hand, dagger in the off hand

With only two weapons, one in each hand, there is no bag slot to point at, and
`[equipped:Daggers]` is true whichever hand holds the dagger. In that setup the macros
equip by name, with no conditional:

```
#showtooltip Ambush
/equipslot 16 Edward's Knife
/cast Ambush
```

Putting the off-hand dagger in the main hand swaps the two hands: the sword goes to the
off hand. WS Sinister and WS Sword equip the sword by name the same way, which swaps
them back. The automatic swaps and the window's left-click swap the hands too.

A weapon with a random suffix is written with it, for example
`/equipslot 16 Raider Shortsword of Stamina` (not confirmed in game yet that this swaps it).

### A second dagger in the off hand

`[equipped:Daggers]` looks at both hands, so with a dagger that stays in the off hand it is
always true. The macros then test the other weapon's type instead, for example
`/equipslot [noequipped:One-Handed Swords] 16 0 7` in WS Sinister. The addon picks the
condition again whenever your weapons change, out of combat.

## Works with Rogue Poison

[Rogue Poison](https://github.com/RafaelHGOliveira/RoguePoison) is a companion addon. When a weapon has no poison, it shows a bar at the
top of the screen with the poisons in your bags, and a click coats that weapon. It
reads the dagger and sword saved here, so it also watches the one waiting in your bags:
poison it there, and it comes out poisoned when WeaponSwap swaps it in. Each addon works
without the other.

## Commands

| Command | |
|---|---|
| `/ws` | open or close the window (`/WS` works too) |
| `/ws dagger`, `/ws sword` | equip one, out of combat |
| `/ws debug` | turn the debug log on or off |
| `/ws help` | list the commands |

## Debug log

Tick Debug log (or type `/ws debug`) and WeaponSwap records combat and stealth
changes, each swap and the bag slot it came from, casts, failed casts and the red
error text. It writes nothing to chat. Each login or `/reload` starts a fresh log. After a `/reload`, the previous session (up to 2000 lines) is in
`WTF\Account\<account>\<realm>\<character>\SavedVariables\WeaponSwap.lua`. Paste them
in an issue when something goes wrong.

The same file always holds a short opener log, with Debug log off too: the last 200 macro
presses, casts, failed casts and red errors in stealth or just after it, with the target's
creature type and no names. It is kept from one session to the next.

## Compatibility

Built and tested on WoW Forever (interface 16001) in November 2026. It assumes one
dagger and one or two swords, or a second dagger for the off hand: the weapon not in the main hand waits in the bags, or
the dagger and the sword sit one in each hand. Other Classic clients may work after bumping the interface number in the
`.toc`, but the combat rules above were only checked on Forever.

## Support

<a href="https://buymeacoffee.com/rafaelh9six"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" height="42"></a>
<a href="https://ko-fi.com/rafaelh9six"><img src="https://storage.ko-fi.com/cdn/kofi2.png?v=3" alt="Support me on Ko-fi" height="42"></a>

## License

MIT. See [LICENSE](LICENSE).
