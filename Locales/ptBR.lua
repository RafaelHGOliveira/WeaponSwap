-- TOC Notes: Alterna a mão principal entre uma adaga e uma espada salvas. /ws para ajuda.
if GetLocale() ~= "ptBR" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "Adaga (Punhalada pelas Costas / Emboscar)",
  ["Sword"] = "Espada",
  -- Grey text in an empty item slot.
  ["drag here"] = "arraste aqui",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "Arraste uma adaga aqui",
  ["Drag a sword here"] = "Arraste uma espada aqui",
  ["Left-click: equip  ·  Right-click: clear"] = "Botão esquerdo: equipar  ·  Botão direito: limpar",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "Criar/atualizar",
  ["click Create / update first."] = "clique em Criar/atualizar primeiro.",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "Arraste para a barra de ações",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "Adaga ao entrar em furtividade",
  ["Sword when leaving stealth"] = "Espada ao sair da furtividade",
  ["Sword when combat ends"] = "Espada ao fim do combate",
  ["Sword after the opener"] = "Espada após o golpe inicial",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "Bater Carteira antes de Emboscar e Garrote",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "/startattack nas macros de golpe",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly: só Golpe Fantasmagórico, sem adaga",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly: Golpe Fantasmagórico, depois Garrote",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage: Ripostar primeiro",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage: equipar a adaga antes",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "Espada equipada à mão passa a ser a espada",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "Registro de depuração (/reload o salva)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "adaga",
  ["sword"] = "espada",
  ["%s not set. Type /ws and drag it into the window."] = "%s não definida. Digite /ws e arraste-a para a janela.",
  -- %s is an item name.
  ["%s is not in your bags."] = "%s não está nas suas bolsas.",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "item %d",
  ["not set"] = "não definido",
  ["cannot create macros in combat."] = "não é possível criar macros em combate.",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "não foi possível criar %s: os espaços de macro do personagem estão cheios.",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "não foi possível gravar %s: %s.",
  ["dagger subclass name unavailable"] = "nome da subclasse de adaga indisponível",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "nome da magia indisponível para %s",
  ["macro uses %d bytes (limit %d)"] = "a macro usa %d bytes (limite %d)",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "%s não cabe (%d bytes, limite %d), então a troca só ocorre fora de combate",
  ["dagger and sword both equipped: the macros swap your hands."] = "adaga e espada equipadas: as macros trocam as armas de mão.",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "nenhuma adaga ou espada reserva nas suas bolsas, e elas não estão uma em cada mão; as macros só trocam fora de combate.",
  ["macros ready. Drag them from the window to your action bar."] = "macros prontas. Arraste-as da janela para a barra de ações.",
  ["debug ON (log cleared; /reload saves it to disk)"] = "depuração ATIVADA (registro limpo; /reload o grava no disco)",
  ["debug OFF"] = "depuração DESATIVADA",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws abre a janela  ·  /ws dagger | /ws sword equipa a arma  ·  /ws debug alterna o registro",
}
