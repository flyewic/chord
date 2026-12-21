{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;
  footTable = {
    copy = "clipboard-copy";
    paste = "clipboard-paste";
    zoomIn = "font-increase";
    zoomOut = "font-decrease";
    zoomReset = "font-reset";
    search = "search-start";
    scrollPageUp = "scrollback-up-page";
    scrollPageDown = "scrollback-down-page";
    newWindow = "spawn-terminal";
  };

  mkFootKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? { },
    }:
    let
      # Foot INI maps `<action> = <chord1> <chord2>`, and rejects duplicate chords across actions.
      _ = assertUniqueKeys "foot" (expandActions {
        format = "foot";
        inherit modKey;
        actions = terminal;
        table = footTable;
      });
      generated = builtins.seq _ (
        lib.filterAttrs (_: v: v != "") (
          lib.mapAttrs' (
            actionName: footAction:
            let
              chordsList = normalizeChords (terminal.${actionName} or null);
              formatted = map (formatChord {
                format = "foot";
                inherit modKey;
              }) chordsList;
            in
            lib.nameValuePair footAction (lib.concatStringsSep " " formatted)
          ) footTable
        )
      );
    in
    generated // extraBindings;

in
{
  inherit
    mkFootKeybinds
    ;
}
