-- TOC Notes: 在儲存的匕首與劍之間切換主手武器。輸入 /ws 查看說明。
if GetLocale() ~= "zhTW" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "匕首 (背刺 / 伏擊)",
  ["Sword"] = "劍",
  -- Grey text in an empty item slot.
  ["drag here"] = "拖曳至此",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "將匕首拖曳至此",
  ["Drag a sword here"] = "將劍拖曳至此",
  ["Left-click: equip  ·  Right-click: clear"] = "左鍵：裝備  ·  右鍵：清除",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "建立 / 更新",
  ["click Create / update first."] = "請先點擊「建立 / 更新」。",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "拖曳至快捷列",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "進入潛行時換匕首",
  ["Sword when leaving stealth"] = "離開潛行時換劍",
  ["Sword when combat ends"] = "戰鬥結束時換劍",
  ["Sword after the opener"] = "起手攻擊後換劍",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "伏擊與絞喉前先使用偷竊",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "攻擊巨集中加入 /startattack",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly: 只用鬼魅攻擊，不換匕首",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly: 鬼魅攻擊後接絞喉",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage: 先使用還擊",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage: 先換上匕首",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "手動裝備的劍會成為設定的劍",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "除錯記錄 (/reload 會儲存)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "匕首",
  ["sword"] = "劍",
  ["%s not set. Type /ws and drag it into the window."] = "尚未設定%s。請輸入 /ws 並將它拖曳到視窗中。",
  -- %s is an item name.
  ["%s is not in your bags."] = "%s不在你的背包中。",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "物品 %d",
  ["not set"] = "未設定",
  ["cannot create macros in combat."] = "無法在戰鬥中建立巨集。",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "無法建立 %s: 角色專用巨集欄位已滿。",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "無法寫入 %s: %s。",
  ["dagger subclass name unavailable"] = "無法取得匕首的武器類型名稱",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "無法取得法術 %s 的名稱",
  ["macro uses %d bytes (limit %d)"] = "巨集使用了 %d 位元組（上限 %d）",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "%s 放不下（%d 位元組，上限 %d），因此只能在戰鬥外換裝",
  ["dagger and sword both equipped: the macros swap your hands."] = "匕首與劍都已裝備：巨集會對調你的雙手武器。",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "背包中找不到匕首或備用的劍，且雙手也不是各持一把；巨集只能在戰鬥外換裝。",
  ["macros ready. Drag them from the window to your action bar."] = "巨集已就緒。請從視窗將它們拖曳到快捷列。",
  ["debug ON (log cleared; /reload saves it to disk)"] = "除錯已開啟 (記錄已清除；/reload 會將記錄存到磁碟)",
  ["debug OFF"] = "除錯已關閉",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws 開啟視窗  ·  /ws dagger | /ws sword 裝備該武器  ·  /ws debug 切換記錄",
}
