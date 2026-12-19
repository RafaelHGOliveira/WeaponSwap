# WeaponSwap

Rogue addon for WoW Forever, published on CurseForge as "Rogue WeaponSwap". The README
says what it does for players; this file is the workflow.

## After each change

1. `uv run tests/test_locales.py` must print `ALL OK` and `LOCALES OK`: it runs
   `tests/test_macros.py` first (`-v` prints every macro body), then checks each translation.
   When a change adds a macro, an option or a weapon setup, add its case to `test_macros.py`.
   The pre-commit hook in `.githooks/` runs it too (enable per clone:
   `git config core.hooksPath .githooks`), and so does `.github/workflows/test.yml` on every
   push and pull request.
2. Commit it, without asking.
3. Copy `WeaponSwap.lua`, `WeaponSwap.toc` and the `Locales` folder to
   `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\WeaponSwap\`.

## Languages

The macros take every spell name and the dagger subclass name from the client (`{spellID}`
tokens in `MACROS`), so they are written in the client's language. A spell written by its
English name in a macro body is a bug on every other client.

Text the player reads is `L["English text"]` in `WeaponSwap.lua`; `Locales/<locale>.lua`
translates it for one client language (deDE, esES, esMX, frFR, koKR, ptBR, ruRU, zhCN, zhTW;
Forever's client data has no Italian). A key a file lacks stays English, so a new text needs
no translation to ship; a key the addon no longer uses fails the test, so delete it from the
nine files. Translations use the client's own spell names and terms, from the `SpellName`,
`ItemSubClass` and `GlobalStrings` tables of `wago.tools` for that locale;
`tests/locales/<locale>.json` holds those spell names, and the test writes every macro with
them and checks the 255-byte limit. The translations were machine-made on 2026-12-19 and no
native speaker has read them. Macro names, `/ws` arguments and macro conditionals are never
translated.

The test runs the real `WeaponSwap.lua` against a stubbed API, so it checks what the
addon writes into the macros. What the game does with a macro is only known from a test
in game.

## Release

Pass `-DryRun` to preview the CurseForge metadata and the exact GitHub arguments.
Run `pwsh -NoProfile -File tests/test_release.ps1` after changing the release script.


`pwsh -NoProfile -File release.ps1 <version> <changelog.md>`. It runs the test, bumps the `.toc`,
commits "Release X", tags, pushes, uploads the `git archive` zip to CurseForge, creates the
GitHub release with the zip attached (Wago project `aNergB62` pulls it, the WowUp Hub installs the zip) and copies the files into the game. Before running anything heavy, check that the game is not
running (see the global instructions).

## CurseForge description

`docs/curseforge.md` is the project page's text and `docs/curseforge.html` the same text for the
page's HTML editor; `tests/test_description.py` (hook, release and CI) fails when they differ.
The upload API does not touch the page: Rafael pastes it, and `release.ps1` says when it changed
since the last tag. Write a placeholder in code as `YOUR_NAME`: the page shows `<name>` there as
`&lt;name&gt;`.

## Debug log

Ask Rafael to tick Debug log, reproduce the problem and `/reload`, then read the log
yourself:
`C:\Program Files (x86)\World of Warcraft\_forever_\WTF\Account\*\*\<character>\SavedVariables\WeaponSwap.lua`.

## Client rules

What Forever allows and blocks (equipping in combat, `/use` vs `/equipslot`, a failed
`/cast` stopping the macro, energy as a secret value) is written in the comments at the
top of `WeaponSwap.lua`, above `MACROS` and above the energy glow, each with the date of
the debug log that showed it. Read them before changing a macro.
