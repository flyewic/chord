{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords mkFormatter;
  inherit (chords.keys) literalPunctuationKeys xkbMediaKeys;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;

  format = mkFormatter {
    name = "alacritty";
    modMap = {
      super = "Super";
      ctrl = "Control";
      alt = "Alt";
      shift = "Shift";
    };
    upperAlpha = true;
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = literalPunctuationKeys // {
      return = "Enter";
      enter = "Enter";
      space = "Space";
      tab = "Tab";
      escape = "Escape";
      backspace = "Backspace";
      delete = "Delete";
      up = "ArrowUp";
      down = "ArrowDown";
      left = "ArrowLeft";
      right = "ArrowRight";
      pageup = "PageUp";
      pagedown = "PageDown";
      home = "Home";
      end = "End";
    };
    join = { mods, key, ... }: {
      inherit key;
      mods = lib.concatStringsSep "|" mods;
    };
  };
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
        formatter = format { inherit modKey; };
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
    format
    mkAlacrittyKeybinds
    ;
}
