{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;
  ghosttyTable = {
    copy = "copy_to_clipboard";
    paste = "paste_from_clipboard";
    splitRight = "new_split:right";
    splitDown = "new_split:down";
    paneClose = "close_surface";
    paneZoom = "toggle_split_zoom";
    focusLeft = "goto_split:left";
    focusDown = "goto_split:bottom";
    focusUp = "goto_split:top";
    focusRight = "goto_split:right";
    tabNew = "new_tab";
    tabClose = "close_tab";
    tabNext = "next_tab";
    tabPrev = "previous_tab";
    zoomIn = "increase_font_size:1";
    zoomOut = "decrease_font_size:1";
    zoomReset = "reset_font_size";
    scrollPageUp = "scroll_page_up";
    scrollPageDown = "scroll_page_down";
    clearScrollback = "clear_screen";
    newWindow = "new_window";
  };

  mkGhosttyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      entries = assertUniqueKeys "ghostty" (expandActions {
        format = "ghostty";
        inherit modKey;
        actions = terminal;
        table = ghosttyTable;
      });
    in
    (map (e: "${e.key}=${e.spec}") entries) ++ extraBindings;

in
{
  inherit
    mkGhosttyKeybinds
    ;
}
