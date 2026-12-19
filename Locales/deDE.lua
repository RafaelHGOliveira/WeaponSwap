-- TOC Notes: Wechselt die Waffenhand zwischen einem gespeicherten Dolch und einem gespeicherten Schwert. /ws für Hilfe.
if GetLocale() ~= "deDE" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "Dolch (Meucheln / Hinterhalt)",
  ["Sword"] = "Schwert",
  -- Grey text in an empty item slot.
  ["drag here"] = "hierher ziehen",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "Einen Dolch hierher ziehen",
  ["Drag a sword here"] = "Ein Schwert hierher ziehen",
  ["Left-click: equip  ·  Right-click: clear"] = "Linksklick: anlegen  ·  Rechtsklick: entfernen",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "Erstellen/Update",
  ["click Create / update first."] = "zuerst auf Erstellen/Update klicken.",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "Auf Eure Aktionsleiste ziehen",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "Dolch beim Betreten der Verstohlenheit",
  ["Sword when leaving stealth"] = "Schwert beim Verlassen der Verstohlenheit",
  ["Sword when combat ends"] = "Schwert nach Kampfende",
  ["Sword after the opener"] = "Schwert nach dem Eröffnungsangriff",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "Taschendiebstahl vor Hinterhalt und Erdrosseln",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "/startattack in den Angriffsmakros",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly: Geisterhafter Stoß ohne Dolch",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly: Geisterhafter Stoß, dann Erdrosseln",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage: Riposte zuerst",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage: erst Dolch anlegen",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "Von Hand angelegtes Schwert wird das Schwert",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "Debug-Protokoll (/reload speichert es)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "Dolch",
  ["sword"] = "Schwert",
  ["%s not set. Type /ws and drag it into the window."] = "%s nicht festgelegt. Mit /ws das Fenster öffnen und den Gegenstand hineinziehen.",
  -- %s is an item name.
  ["%s is not in your bags."] = "%s ist nicht in Euren Taschen.",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "Gegenstand %d",
  ["not set"] = "nicht festgelegt",
  ["cannot create macros in combat."] = "Makros können nicht im Kampf erstellt werden.",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "%s konnte nicht erstellt werden: Alle Charaktermakro-Plätze sind belegt.",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "%s konnte nicht geschrieben werden: %s.",
  ["dagger subclass name unavailable"] = "Name der Dolch-Waffenklasse nicht verfügbar",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "Zaubername für %s nicht verfügbar",
  ["macro uses %d bytes (limit %d)"] = "Makro belegt %d Bytes (Limit %d)",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "%s passt nicht hinein (%d Bytes, Limit %d), daher wird nur außerhalb des Kampfes gewechselt",
  ["dagger and sword both equipped: the macros swap your hands."] = "Dolch und Schwert sind beide angelegt: Die Makros wechseln Eure Waffen.",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "Kein Dolch oder Ersatzschwert in Euren Taschen gefunden, und nicht je eine Waffe in jeder Hand; die Makros wechseln nur außerhalb des Kampfes.",
  ["macros ready. Drag them from the window to your action bar."] = "Makros bereit. Zieht sie aus dem Fenster auf Eure Aktionsleiste.",
  ["debug ON (log cleared; /reload saves it to disk)"] = "Debug AN (Protokoll geleert; /reload speichert es auf der Festplatte)",
  ["debug OFF"] = "Debug AUS",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws öffnet das Fenster  ·  /ws dagger | /ws sword legt die Waffe an  ·  /ws debug schaltet das Protokoll um",
}
