-- TOC Notes: Alterna la mano derecha entre una daga y una espada guardadas. /ws muestra la ayuda.
if GetLocale() ~= "esMX" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "Daga (Puñalada / Emboscada)",
  ["Sword"] = "Espada",
  -- Grey text in an empty item slot.
  ["drag here"] = "arrastra aquí",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "Arrastra aquí una daga",
  ["Drag a sword here"] = "Arrastra aquí una espada",
  ["Left-click: equip  ·  Right-click: clear"] = "Clic izquierdo: equipar  ·  Clic derecho: quitar",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "Crear/actualizar",
  ["click Create / update first."] = "primero haz clic en Crear/actualizar.",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "Arrastra a tu barra de acción",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "Daga al entrar en sigilo",
  ["Sword when leaving stealth"] = "Espada al salir del sigilo",
  ["Sword when combat ends"] = "Espada al terminar el combate",
  ["Sword after the opener"] = "Espada tras el ataque inicial",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "Robar antes de Emboscada y Garrote",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "/startattack en las macros de golpe",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly: Golpe fantasmal solo, sin daga",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly: Golpe fantasmal y luego Garrote",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage: Contestación primero",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage: primero equipa la daga",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "Una espada equipada a mano pasa a ser la espada",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "Registro de depuración (/reload lo guarda)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "la daga",
  ["sword"] = "la espada",
  ["%s not set. Type /ws and drag it into the window."] = "%s no está asignada. Escribe /ws y arrástrala a la ventana.",
  -- %s is an item name.
  ["%s is not in your bags."] = "%s no está en tus bolsas.",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "objeto %d",
  ["not set"] = "sin asignar",
  ["cannot create macros in combat."] = "no se pueden crear macros en combate.",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "no se pudo crear %s: no quedan espacios de macro de personaje.",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "no se pudo escribir %s: %s.",
  ["dagger subclass name unavailable"] = "nombre de la subclase de daga no disponible",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "nombre de hechizo no disponible para %s",
  ["macro uses %d bytes (limit %d)"] = "la macro usa %d bytes (límite %d)",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "%s no cabe (%d bytes, límite %d), así que solo se cambia fuera de combate",
  ["dagger and sword both equipped: the macros swap your hands."] = "daga y espada equipadas: las macros intercambian tus manos.",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "no hay ninguna daga ni espada de repuesto en tus bolsas, y no llevas una en cada mano; las macros solo cambiarán de arma fuera de combate.",
  ["macros ready. Drag them from the window to your action bar."] = "macros listas. Arrástralas desde la ventana a tu barra de acción.",
  ["debug ON (log cleared; /reload saves it to disk)"] = "depuración ACTIVADA (registro borrado; /reload lo guarda en disco)",
  ["debug OFF"] = "depuración DESACTIVADA",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws abre la ventana  ·  /ws dagger | /ws sword la equipa  ·  /ws debug alterna el registro",
}
