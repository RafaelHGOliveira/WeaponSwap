-- TOC Notes: 在已保存的匕首和单手剑之间切换主手武器。输入 /ws 查看帮助。
if GetLocale() ~= "zhCN" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "匕首（背刺/伏击）",
  ["Sword"] = "单手剑",
  -- Grey text in an empty item slot.
  ["drag here"] = "拖到此处",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "将匕首拖到此处",
  ["Drag a sword here"] = "将单手剑拖到此处",
  ["Left-click: equip  ·  Right-click: clear"] = "左键：装备  ·  右键：清除",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "创建/更新",
  ["click Create / update first."] = "请先点击“创建/更新”。",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "拖到动作条上",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "进入潜行时装备匕首",
  ["Sword when leaving stealth"] = "离开潜行时装备单手剑",
  ["Sword when combat ends"] = "战斗结束后装备单手剑",
  ["Sword after the opener"] = "起手攻击后装备单手剑",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "伏击和绞喉前先使用搜索",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "攻击宏中加入 /startattack",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly: 只用鬼魅攻击，不换匕首",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly: 鬼魅攻击后接绞喉",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage: 先用还击",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage: 先换上匕首",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "手动装备的单手剑会成为所用单手剑",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "调试日志(/reload 会保存)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "匕首",
  ["sword"] = "单手剑",
  ["%s not set. Type /ws and drag it into the window."] = "%s尚未设置。输入 /ws 并将其拖入窗口。",
  -- %s is an item name.
  ["%s is not in your bags."] = "%s不在你的背包中。",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "物品 %d",
  ["not set"] = "未设置",
  ["cannot create macros in combat."] = "无法在战斗中创建宏。",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "无法创建 %s: 角色专用宏已满。",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "无法写入 %s: %s。",
  ["dagger subclass name unavailable"] = "无法获取匕首的类别名称",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "无法获取法术 %s 的名称",
  ["macro uses %d bytes (limit %d)"] = "宏占用 %d 字节（上限 %d）",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "%s放不下（%d 字节，上限 %d），因此只能在战斗外换装",
  ["dagger and sword both equipped: the macros swap your hands."] = "匕首和单手剑都已装备：宏会在主副手之间互换。",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "背包中找不到匕首或备用单手剑，两只手也不是各持一把；宏只能在战斗外换装。",
  ["macros ready. Drag them from the window to your action bar."] = "宏已准备好。请从窗口将它们拖到动作条上。",
  ["debug ON (log cleared; /reload saves it to disk)"] = "调试已开启(日志已清空，/reload 会将其存盘)",
  ["debug OFF"] = "调试已关闭",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws 打开窗口  ·  /ws dagger | /ws sword 装备对应武器  ·  /ws debug 开关日志",
}
