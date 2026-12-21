{ lib, common }:
let
  inherit (common) assertUniqueKeys expandActions;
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
        format = "helix";
        inherit modKey;
        actions = editor;
        table = helixTable;
      });
      normal = (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) entries)) // extraNormal;
    in
    if normal == { } then { } else { inherit normal; };

in
{
  inherit
    mkHelixKeys
    ;
}
