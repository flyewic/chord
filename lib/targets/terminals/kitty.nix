{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;
  kittyTable = {
    copy = "copy_to_clipboard";
    paste = "paste_from_clipboard";
    splitRight = "launch --location=vsplit";
    splitDown = "launch --location=hsplit";
    paneClose = "close_window";
    paneZoom = "toggle_layout stack";
    focusLeft = "neighboring_window left";
    focusDown = "neighboring_window bottom";
    focusUp = "neighboring_window top";
    focusRight = "neighboring_window right";
    paneSwapLeft = "move_window left";
    paneSwapDown = "move_window bottom";
    paneSwapUp = "move_window top";
    paneSwapRight = "move_window right";
    tabNew = "new_tab";
    tabClose = "close_tab";
    tabNext = "next_tab";
    tabPrev = "previous_tab";
    zoomIn = "change_font_size all +1.0";
    zoomOut = "change_font_size all -1.0";
    zoomReset = "change_font_size all 0";
    search = "show_scrollback";
    scrollPageUp = "scroll_page_up";
    scrollPageDown = "scroll_page_down";
    clearScrollback = "clear_terminal scrollback active";
    newWindow = "new_os_window";
  };

  mkKittyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? { },
    }:
    let
      entries = assertUniqueKeys "kitty" (expandActions {
        format = "kitty";
        inherit modKey;
        actions = terminal;
        table = kittyTable;
      });
    in
    (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) entries)) // extraBindings;

  mkKittyMapList = args: lib.mapAttrsToList (k: v: "${k} ${v}") (mkKittyKeybinds args);

in
{
  inherit
    mkKittyKeybinds
    mkKittyMapList
    ;
}
