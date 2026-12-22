<p align="center"><img src="https://raw.githubusercontent.com/RafaelHGOliveira/WeaponSwap/main/Media/logo-256.png" width="256" height="256" alt="Rogue WeaponSwap"></p>

*Dagger for the opener, sword for the rest of the fight.*

On WoW Forever, Backstab and Ambush need a dagger in the main hand. Rogue WeaponSwap keeps a dagger and a sword ready and moves them for you: the dagger goes in when you stealth, the sword comes back after the opener, and one key press swaps in the middle of a fight. You pick the two weapons once by dragging them into a small window. No item names to type, no bags to open.

## At a glance

- **Opener macros:** WS Backstab and WS Ambush put the dagger in, then strike. WS Ghostly opens out of stealth with Ghostly Strike, then Ambush.
- **Swap back on the hit:** WS Garrote, WS Sinister, WS Hemorrhage, WS Slice and WS Eviscerate use Garrote, Sinister Strike, Hemorrhage, Slice and Dice or Eviscerate and put the sword back on the same press. One checkbox adds `/startattack` to WS Sinister, WS Hemorrhage and, out of stealth, WS Backstab and WS Ghostly.
- **More options, off by default:** WS Ghostly becomes Ghostly Strike alone, for solo play where the target faces you and Ambush cannot land, or Ghostly Strike then Garrote (with Dirty Deeds, from the front). A sword you equip by hand becomes the saved sword. WS Sinister and WS Hemorrhage cast Riposte before their strike. WS Hemorrhage puts the dagger in first, for 145% weapon damage.
- **Works in combat:** the macros use the game's own `/equipslot`, which Forever allows in combat.
- **Automatic swaps out of combat:** dagger when you stealth, sword after the opener, when stealth drops, or when the fight ends. Each one is a checkbox.
- **Two identical swords:** a main-hand and an off-hand copy of the same sword are fine. The macros pick the copy in your bags, never the one in your off hand.
- **Sword and dagger in both hands:** with the sword in the main hand and the dagger in the off hand, the macros swap your hands instead.
- **Two daggers and a sword:** keep a second dagger in the off hand while the main hand swaps between the other dagger and the sword.
- **Any client language:** the macros use your client's own spell names. The window and chat text are translated into German, Spanish, French, Korean, Brazilian Portuguese, Russian and Chinese (Simplified and Traditional). The translations are machine-made: corrections are welcome on GitHub.
- **Debug log:** one checkbox records swaps, casts and error messages, for bug reports.

## Getting started

1. Type `/ws` to open the window.
2. Drag your dagger onto the top slot and your sword onto the bottom one.
3. Click **Create / update**. This creates nine character macros.
4. Drag the macro icons from the window onto your action bar.
5. Tick the automatic swaps you want.

The macros keep themselves up to date. When your bags change or you drag in a new weapon, the addon rewrites them as soon as you are out of combat.

## The macros

| Macro | One press |
|---|---|
| WS Backstab | dagger in if needed, then Ambush in stealth, Backstab out of it |
| WS Ambush | dagger in if needed, then Ambush |
| WS Garrote | Garrote, then sword back if the dagger is in |
| WS Sinister | Sinister Strike, then sword back if the dagger is in |
| WS Hemorrhage | Hemorrhage, then sword back if the dagger is in |
| WS Slice | Slice and Dice, then sword back if the dagger is in |
| WS Eviscerate | Eviscerate, then sword back if the dagger is in |
| WS Sword | sword back |
| WS Ghostly | out of stealth: Ghostly Strike and dagger in, then Ambush on the next press |

Backstab and Ambush need the dagger before they can hit. If the sword is in, the first press swaps (which starts the global cooldown) and the next press hits.

## Works with Rogue Poison

[Rogue Poison](https://github.com/RafaelHGOliveira/RoguePoison) is a companion addon. When a weapon has no poison, it shows a bar at the top of the screen with the poisons in your bags, and a click coats that weapon. It reads the dagger and sword saved in WeaponSwap, so it also watches the one waiting in your bags: poison it there and it comes out poisoned at the next swap. Each addon works without the other.

## Slash commands

- `/ws`: open or close the window (`/WS` works too)
- `/ws dagger`, `/ws sword`: equip one, out of combat
- `/ws debug`: turn the debug log on or off
- `/ws help`: list the commands

## FAQ

**Why doesn't the sword come back on its own in combat?**
Forever does not let an addon swap gear in combat by itself. After an opener from stealth it still works, because the game reports the cast a moment before it flags you as in combat. If a mob pulls you first, press WS Sinister or WS Slice, or let "Sword when combat ends" do it.

**WS Backstab looks greyed out while I hold the sword.**
The game greys out Backstab without a dagger, even though the macro swaps first. Press it anyway: it swaps, and the next press hits. Forever hides your energy value from addons, so the addon cannot recolor the button.

**Something went wrong. What do I send?**
Tick Debug log, reproduce the problem and `/reload`. Then attach `WTF\Account\YOUR_ACCOUNT\YOUR_REALM\YOUR_CHARACTER\SavedVariables\WeaponSwap.lua` to an issue on GitHub.

## Supported versions

WoW Forever (1.60.1). Other Classic clients are untested.

## Feedback and source

Bug reports, ideas and source code: [github.com/RafaelHGOliveira/WeaponSwap](https://github.com/RafaelHGOliveira/WeaponSwap). MIT license.

## Support

<a href="https://buymeacoffee.com/rafaelh9six"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" height="42"></a>
<a href="https://ko-fi.com/rafaelh9six"><img src="https://storage.ko-fi.com/cdn/kofi2.png?v=3" alt="Support me on Ko-fi" height="42"></a>
