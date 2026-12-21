{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;
  herdrGlobalTable = {
    splitRight = "pane.split:right";
    splitDown = "pane.split:down";
    paneClose = "pane.close";
    paneZoom = "pane.zoom";
    focusLeft = "pane.go:left";
    focusDown = "pane.go:down";
    focusUp = "pane.go:up";
    focusRight = "pane.go:right";
    paneSwapLeft = "pane.swap:left";
    paneSwapDown = "pane.swap:down";
    paneSwapUp = "pane.swap:up";
    paneSwapRight = "pane.swap:right";
    tabNew = "tab.new";
    tabClose = "tab.close";
    tabNext = "tab.next";
    tabPrev = "tab.prev";
    zoomIn = "app.zoom_in";
    zoomOut = "app.zoom_out";
    zoomReset = "app.zoom_reset";
  };

  herdrTerminalTable = {
    copy = "terminal.copy";
    paste = "terminal.paste";
  };

  mkHerdrKeys =
    {
      terminal ? { },
      modKey ? "super",
      extraGlobal ? { },
      extraTerminal ? { },
    }:
    let
      globalEntries = assertUniqueKeys "herdr (global)" (expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrGlobalTable;
      });
      termEntries = assertUniqueKeys "herdr (terminal)" (expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrTerminalTable;
      });
      formatExtra = lib.mapAttrs' (
        k: v:
        lib.nameValuePair (formatChord {
          format = "herdr";
          inherit modKey;
        } k) v
      );
    in
    {
      global =
        (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) globalEntries))
        // (formatExtra extraGlobal);
      terminal =
        (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) termEntries))
        // (formatExtra extraTerminal);
    };

in
{
  inherit
    mkHerdrKeys
    ;
}
