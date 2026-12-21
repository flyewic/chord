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
    name = "zellij";
    sep = " ";
    modMap = {
      super = "Super";
      ctrl = "Ctrl";
      alt = "Alt";
      shift = "Shift";
    };
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = literalPunctuationKeys // {
      return = "Enter";
      enter = "Enter";
      space = "Space";
      tab = "Tab";
      escape = "Esc";
      backspace = "Backspace";
      delete = "Delete";
      up = "Up";
      down = "Down";
      left = "Left";
      right = "Right";
      pageup = "PageUp";
      pagedown = "PageDown";
      home = "Home";
      end = "End";
    };
  };
  zellijTable = {
    splitRight = ''NewPane "Right";'';
    splitDown = ''NewPane "Down";'';
    paneClose = "CloseFocus;";
    paneZoom = "ToggleFocusFullscreen;";
    focusLeft = ''MoveFocus "Left";'';
    focusDown = ''MoveFocus "Down";'';
    focusUp = ''MoveFocus "Up";'';
    focusRight = ''MoveFocus "Right";'';
    tabNew = "NewTab;";
    tabClose = "CloseTab;";
    tabNext = "GoToNextTab;";
    tabPrev = "GoToPreviousTab;";
    search = ''SwitchToMode "EnterSearch";'';
  };

  mkZellijKdl =
    {
      terminal ? { },
      modKey ? "super",
    }:
    let
      entries = assertUniqueKeys "zellij" (expandActions {
        formatter = format { inherit modKey; };
        actions = terminal;
        table = zellijTable;
      });
      lines = map (e: "bind ${builtins.toJSON e.key} { ${e.spec} }") entries;
    in
    if lines == [ ] then
      ""
    else
      ''
        keybinds {
            shared_except "locked" {
        ${lib.concatStringsSep "\n" lines}
            }
        }
      '';

in
{
  inherit
    format
    mkZellijKdl
    ;
}
