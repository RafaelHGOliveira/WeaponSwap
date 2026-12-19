-- TOC Notes: Меняет оружие в правой руке между сохранённым кинжалом и мечом. Справка: /ws.
if GetLocale() ~= "ruRU" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "Кинжал (Удар в спину / Внезапный удар)",
  ["Sword"] = "Меч",
  -- Grey text in an empty item slot.
  ["drag here"] = "перетащите сюда",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "Перетащите сюда кинжал",
  ["Drag a sword here"] = "Перетащите сюда меч",
  ["Left-click: equip  ·  Right-click: clear"] = "ЛКМ: надеть  ·  ПКМ: очистить",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "Создать/обновить",
  ["click Create / update first."] = "сначала нажмите «Создать/обновить».",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "Перетащите на панель команд",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "Кинжал при переходе в незаметность",
  ["Sword when leaving stealth"] = "Меч при выходе из незаметности",
  ["Sword when combat ends"] = "Меч после окончания боя",
  ["Sword after the opener"] = "Меч после первой атаки",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "Обшаривание карманов, затем Внезапный удар/Гаррота",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "/startattack в атакующих макросах",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly: только Призрачный удар, без кинжала",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly: Призрачный удар, затем Гаррота",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage: сначала Ответный удар",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage: сперва надеть кинжал",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "Надетый вручную меч становится вашим мечом",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "Журнал отладки (/reload сохраняет его)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "кинжал",
  ["sword"] = "меч",
  ["%s not set. Type /ws and drag it into the window."] = "%s: не задано. Введите /ws и перетащите предмет в окно.",
  -- %s is an item name.
  ["%s is not in your bags."] = "%s нет в ваших сумках.",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "предмет %d",
  ["not set"] = "не задано",
  ["cannot create macros in combat."] = "нельзя создавать макросы в бою.",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "не удалось создать %s: ячейки макросов персонажа заполнены.",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "не удалось записать %s: %s.",
  ["dagger subclass name unavailable"] = "название типа кинжалов недоступно",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "название заклинания %s недоступно",
  ["macro uses %d bytes (limit %d)"] = "макрос занимает %d байт (предел %d)",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "%s не помещается (%d байт, предел %d), поэтому смена работает только вне боя",
  ["dagger and sword both equipped: the macros swap your hands."] = "кинжал и меч надеты: макросы будут менять оружие в руках.",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "в сумках нет кинжала или запасного меча, и они не надеты по одному в каждую руку; макросы будут менять оружие только вне боя.",
  ["macros ready. Drag them from the window to your action bar."] = "макросы готовы. Перетащите их из окна на панель команд.",
  ["debug ON (log cleared; /reload saves it to disk)"] = "отладка ВКЛ (журнал очищен; /reload сохранит его на диск)",
  ["debug OFF"] = "отладка ВЫКЛ",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws открывает окно  ·  /ws dagger | /ws sword надевает его  ·  /ws debug включает и выключает журнал",
}
