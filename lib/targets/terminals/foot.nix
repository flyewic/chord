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
    name = "foot";
    sep = "+";
    modMap = {
      super = "Mod4";
      ctrl = "Control";
      alt = "Mod1";
      shift = "Shift";
    };
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = {
      return = "Return";
      enter = "Return";
      space = "space";
      tab = "Tab";
      escape = "Escape";
      backspace = "BackSpace";
      delete = "Delete";
      up = "Up";
      down = "Down";
      left = "Left";
      right = "Right";
      pageup = "Page_Up";
      pagedown = "Page_Down";
      home = "Home";
      end = "End";
      comma = "comma";
      period = "period";
      slash = "slash";
      question = "question";
      backslash = "backslash";
      semicolon = "semicolon";
      apostrophe = "apostrophe";
      grave = "grave";
      minus = "minus";
      equal = "equal";
      plus = "plus";
      bracketleft = "bracketleft";
      bracketright = "bracketright";
      print = "Print";
    };
  };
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
        formatter = format { inherit modKey; };
        actions = terminal;
        table = footTable;
      });
      generated = builtins.seq _ (
        lib.filterAttrs (_: v: v != "") (
          lib.mapAttrs' (
            actionName: footAction:
            let
              chordsList = normalizeChords (terminal.${actionName} or null);
              formatted = map (format { inherit modKey; }) chordsList;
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
    format
    mkFootKeybinds
    ;
}
