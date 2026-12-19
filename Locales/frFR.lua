-- TOC Notes: Alterne la main droite entre une dague et une épée enregistrées. /ws pour l'aide.
if GetLocale() ~= "frFR" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "Dague (Attaque sournoise / Embuscade)",
  ["Sword"] = "Épée",
  -- Grey text in an empty item slot.
  ["drag here"] = "glisser ici",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "Glissez une dague ici",
  ["Drag a sword here"] = "Glissez une épée ici",
  ["Left-click: equip  ·  Right-click: clear"] = "Clic gauche : équiper  ·  Clic droit : vider",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "Créer / màj",
  ["click Create / update first."] = "cliquez d'abord sur Créer / màj.",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "Glissez vers votre barre d'actions",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "Dague en entrant en camouflage",
  ["Sword when leaving stealth"] = "Épée en quittant le camouflage",
  ["Sword when combat ends"] = "Épée à la fin du combat",
  ["Sword after the opener"] = "Épée après l'attaque d'ouverture",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "Vol à la tire avant Embuscade et Garrot",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "/startattack dans les macros d'attaque",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly : Frappe fantomatique, sans dague",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly : Frappe fantomatique, puis Garrot",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage : Riposte d'abord",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage : dague en main d'abord",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "Une épée équipée à la main devient l'épée",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "Journal de débogage (/reload l'enregistre)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "dague",
  ["sword"] = "épée",
  ["%s not set. Type /ws and drag it into the window."] = "%s non définie. Tapez /ws et glissez-la dans la fenêtre.",
  -- %s is an item name.
  ["%s is not in your bags."] = "%s n'est pas dans vos sacs.",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "objet %d",
  ["not set"] = "non défini",
  ["cannot create macros in combat."] = "impossible de créer des macros en combat.",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "impossible de créer %s : les emplacements de macros du personnage sont pleins.",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "impossible d'écrire %s : %s.",
  ["dagger subclass name unavailable"] = "nom du type d'arme dague indisponible",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "nom du sort indisponible pour %s",
  ["macro uses %d bytes (limit %d)"] = "la macro utilise %d octets (limite : %d)",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "%s ne tient pas (%d octets, limite : %d) : l'échange ne se fait qu'hors combat",
  ["dagger and sword both equipped: the macros swap your hands."] = "dague et épée équipées : les macros les échangent entre vos mains.",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "aucune dague ni épée de rechange dans vos sacs, et pas une de chaque en main : les macros n'échangeront qu'hors combat.",
  ["macros ready. Drag them from the window to your action bar."] = "macros prêtes. Glissez-les de la fenêtre vers votre barre d'actions.",
  ["debug ON (log cleared; /reload saves it to disk)"] = "débogage activé (journal vidé ; /reload l'enregistre sur le disque)",
  ["debug OFF"] = "débogage désactivé",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws ouvre la fenêtre  ·  /ws dagger | /ws sword équipe l'arme  ·  /ws debug bascule le journal",
}
