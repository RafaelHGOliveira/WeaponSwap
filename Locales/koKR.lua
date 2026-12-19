-- TOC Notes: 저장한 단검과 도검 사이에서 주장비를 교체합니다. /ws 입력 시 도움말.
if GetLocale() ~= "koKR" then return end
local _, ns = ...
ns.L = {
  -- Window: labels above the two item slots. "Backstab" and "Ambush" are spells: use the client's names.
  ["Dagger (Backstab / Ambush)"] = "단검 (기습 / 매복)",
  ["Sword"] = "도검",
  -- Grey text in an empty item slot.
  ["drag here"] = "여기로 끌기",
  -- Tooltip of an empty item slot, and its second line.
  ["Drag a dagger here"] = "단검을 여기로 끌어 놓으십시오",
  ["Drag a sword here"] = "도검을 여기로 끌어 놓으십시오",
  ["Left-click: equip  ·  Right-click: clear"] = "왼쪽 클릭: 장착  ·  오른쪽 클릭: 지우기",
  -- Button, 116 pixels wide: about 16 Latin letters fit. The chat line below names the same button.
  ["Create / update"] = "생성 / 갱신",
  ["click Create / update first."] = "먼저 생성 / 갱신 버튼을 누르십시오.",
  -- Tooltip of a macro icon in the window.
  ["Drag to your action bar"] = "행동 단축바로 끌어 놓으십시오",

  -- Option labels (tick boxes), one line each in a 390 pixel wide window, small font: keep them
  -- about as long as the English. "opener" is the first attack from stealth.
  ["Dagger when entering stealth"] = "은신 시작 시 단검 장착",
  ["Sword when leaving stealth"] = "은신 해제 시 도검 장착",
  ["Sword when combat ends"] = "전투 종료 시 도검 장착",
  ["Sword after the opener"] = "선제 공격 후 도검 장착",
  -- Spells: Pick Pocket, Ambush, Garrote.
  ["Pick Pocket before Ambush and Garrote"] = "매복, 목조르기 전에 훔치기",
  -- /startattack is a game command: keep it. "strike macros" are the macros that cast an attack.
  ["/startattack in the strike macros"] = "공격 매크로에 /startattack 포함",
  -- "WS Ghostly", "WS Sinister", "WS Hemorrhage" are macro names: keep them exactly.
  -- Spells: Ghostly Strike, Garrote, Riposte.
  ["WS Ghostly: Ghostly Strike alone, no dagger"] = "WS Ghostly: 그림자 일격만, 단검 없이",
  ["WS Ghostly: Ghostly Strike, then Garrote"] = "WS Ghostly: 그림자 일격 후 목조르기",
  ["WS Sinister, WS Hemorrhage: Riposte first"] = "WS Sinister, WS Hemorrhage: 반격 먼저",
  -- The macro puts the dagger in the hand before it casts.
  ["WS Hemorrhage: dagger in first"] = "WS Hemorrhage: 단검 먼저 장착",
  -- A sword the player equips without the addon is saved as "the sword" of the addon.
  ["A sword you equip by hand becomes the sword"] = "직접 장착한 도검을 저장된 도검으로",
  -- /reload is a game command: keep it.
  ["Debug log (/reload saves it)"] = "디버그 기록 (/reload 시 저장)",

  -- Chat lines, printed after the addon's name. They start in lower case in English.
  -- "dagger" and "sword" fill the %s of the next line and stand before " = <item name>".
  ["dagger"] = "단검",
  ["sword"] = "도검",
  ["%s not set. Type /ws and drag it into the window."] = "%s 미설정. /ws 입력 후 창으로 끌어 놓으십시오.",
  -- %s is an item name.
  ["%s is not in your bags."] = "소지품에 없음: %s.",
  -- Stand-ins for an item name: an item whose name has not loaded (%d is its id), and no item.
  ["item %d"] = "아이템 %d",
  ["not set"] = "미설정",
  ["cannot create macros in combat."] = "전투 중에는 매크로를 만들 수 없습니다.",
  -- %s is a macro name such as WS Backstab.
  ["could not create %s: character macro slots are full."] = "%s 생성 실패: 캐릭터 매크로 칸이 가득 찼습니다.",
  -- First %s is a macro name, second %s is one of the three reasons below.
  ["could not write %s: %s."] = "%s 작성 실패: %s.",
  ["dagger subclass name unavailable"] = "단검 무기 분류 이름을 알 수 없음",
  -- %s is a spell id (a number).
  ["spell name unavailable for %s"] = "주문 이름을 알 수 없음: %s",
  ["macro uses %d bytes (limit %d)"] = "매크로가 %d바이트 사용 (제한 %d)",
  -- Printed after "<macro name>: ". %s is an item name too long for the macro.
  ["%s does not fit (%d bytes, limit %d), so it swaps out of combat only"] = "너무 긴 이름 %s (%d바이트, 제한 %d): 전투 중이 아닐 때만 교체됩니다",
  ["dagger and sword both equipped: the macros swap your hands."] = "단검과 도검을 모두 장착 중: 매크로가 양손 무기를 서로 바꿉니다.",
  ["no dagger or spare sword found in your bags, and they are not one in each hand; the macros will only swap out of combat."] = "소지품에서 단검이나 여분의 도검을 찾을 수 없고 양손에 하나씩 장착하지도 않았습니다. 매크로는 전투 중이 아닐 때만 교체합니다.",
  ["macros ready. Drag them from the window to your action bar."] = "매크로 준비 완료. 창에서 행동 단축바로 끌어 놓으십시오.",
  ["debug ON (log cleared; /reload saves it to disk)"] = "디버그 켜짐 (기록 초기화됨, /reload 시 디스크에 저장)",
  ["debug OFF"] = "디버그 꺼짐",
  -- /ws, /ws dagger, /ws sword and /ws debug are commands: keep them exactly, translate the rest.
  ["/ws opens the window  ·  /ws dagger | /ws sword equips it  ·  /ws debug toggles the log"] = "/ws 창 열기  ·  /ws dagger | /ws sword 장착  ·  /ws debug 기록 켜기/끄기",
}
