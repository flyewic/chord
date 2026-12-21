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
    name = "zed";
    sep = "-";
    strictSpecialKeys = true;
    keyMap = literalPunctuationKeys // {
      return = "enter";
      enter = "enter";
      space = "space";
      tab = "tab";
      escape = "escape";
      backspace = "backspace";
      delete = "delete";
      up = "up";
      down = "down";
      left = "left";
      right = "right";
      pageup = "pageup";
      pagedown = "pagedown";
      home = "home";
      end = "end";
      print = "print";
    };
  };
  zedEditorTable = {
    paragraphUp = "editor::MoveToStartOfParagraph";
    paragraphDown = "editor::MoveToEndOfParagraph";
    selectParagraphUp = "editor::SelectToStartOfParagraph";
    selectParagraphDown = "editor::SelectToEndOfParagraph";
    hover = "editor::Hover";
    gotoDefinition = "editor::GoToDefinition";
    findReferences = "editor::FindAllReferences";
    rename = "editor::Rename";
    codeAction = "editor::ToggleCodeActions";
    format = "editor::Format";
    commentLine = "editor::ToggleComments";
    nextDiagnostic = "editor::GoToDiagnostic";
    prevDiagnostic = "editor::GoToPreviousDiagnostic";
    gotoSymbol = "outline::Toggle";
    find = "buffer_search::Deploy";
    replace = "buffer_search::DeployReplace";
  };

  zedWorkspaceTable = {
    toggleSidebar = "workspace::ToggleLeftDock";
    toggleTerminal = "terminal_panel::ToggleFocus";
    commandPalette = "command_palette::Toggle";
    quickOpen = "file_finder::Toggle";
    searchProject = "pane::DeploySearch";
    save = "workspace::Save";
    splitRight = "pane::SplitRight";
    splitDown = "pane::SplitDown";
    tabNext = "pane::ActivateNextItem";
    tabPrev = "pane::ActivatePreviousItem";
    tabClose = "pane::CloseActiveItem";
  };

  mkZedKeymap =
    {
      editor ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      toBindings =
        ctx: entries:
        builtins.listToAttrs (
          map (e: lib.nameValuePair e.key e.spec) (assertUniqueKeys "zed (${ctx})" entries)
        );
      wsEntries = expandActions {
        formatter = format { inherit modKey; };
        actions = editor;
        table = zedWorkspaceTable;
      };
      edEntries = expandActions {
        formatter = format { inherit modKey; };
        actions = editor;
        table = zedEditorTable;
      };
    in
    (lib.optional (wsEntries != [ ]) {
      context = "Workspace";
      bindings = toBindings "Workspace" wsEntries;
    })
    ++ (lib.optional (edEntries != [ ]) {
      context = "Editor";
      bindings = toBindings "Editor" edEntries;
    })
    ++ extraBindings;

in
{
  inherit
    format
    mkZedKeymap
    ;
}
