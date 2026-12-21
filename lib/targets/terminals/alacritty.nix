{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;
  alacrittyTable = {
    copy = "Copy";
    paste = "Paste";
    zoomIn = "IncreaseFontSize";
    zoomOut = "DecreaseFontSize";
    zoomReset = "ResetFontSize";
    search = "SearchForward";
    scrollPageUp = "ScrollPageUp";
    scrollPageDown = "ScrollPageDown";
    clearScrollback = "ClearHistory";
    newWindow = "CreateNewWindow";
  };

  mkAlacrittyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      entries = assertUniqueBy (e: "${e.key.mods}|${e.key.key}") "alacritty" (expandActions {
        format = "alacritty";
        inherit modKey;
        actions = terminal;
        table = alacrittyTable;
      });
    in
    (map (
      e:
      {
        inherit (e.key) key;
        action = e.spec;
      }
      // lib.optionalAttrs (e.key.mods != "") { inherit (e.key) mods; }
    ) entries)
    ++ extraBindings;

in
{
  inherit
    mkAlacrittyKeybinds
    ;
}
