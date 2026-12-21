{
  lib,
  chords,
  common,
}:
let
  inherit (chords) mkFormatter;
  inherit (chords.keys) literalPunctuationKeys xkbMediaKeys;
  inherit (common) assertUniqueKeys expandActions;

  format = mkFormatter {
    name = "helix";
    sep = "-";
    modMap = {
      super = "C";
      ctrl = "C";
      alt = "A";
      shift = "S";
    };
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = literalPunctuationKeys // {
      return = "ret";
      enter = "ret";
      space = "space";
      tab = "tab";
      escape = "esc";
      backspace = "backspace";
      delete = "del";
      up = "up";
      down = "down";
      left = "left";
      right = "right";
      pageup = "pageup";
      pagedown = "pagedown";
      home = "home";
      end = "end";
      minus = "minus";
    };
  };
  helixTable = {
    paragraphUp = "goto_prev_paragraph";
    paragraphDown = "goto_next_paragraph";
    hover = "hover";
    gotoDefinition = "goto_definition";
    findReferences = "goto_reference";
    rename = "rename_symbol";
    codeAction = "code_action";
    format = ":format";
    commentLine = "toggle_comments";
    nextDiagnostic = "goto_next_diag";
    prevDiagnostic = "goto_prev_diag";
    gotoSymbol = "symbol_picker";
    quickOpen = "file_picker";
    searchProject = "global_search";
    commandPalette = "command_palette";
    save = ":write";
    splitRight = "vsplit";
    splitDown = "hsplit";
    tabNext = "goto_next_buffer";
    tabPrev = "goto_previous_buffer";
    tabClose = ":buffer-close";
  };

  mkHelixKeys =
    {
      editor ? { },
      modKey ? "super",
      extraNormal ? { },
    }:
    let
      entries = assertUniqueKeys "helix" (expandActions {
        formatter = format { inherit modKey; };
        actions = editor;
        table = helixTable;
      });
      normal = (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) entries)) // extraNormal;
    in
    if normal == { } then { } else { inherit normal; };

in
{
  inherit
    format
    mkHelixKeys
    ;
}
