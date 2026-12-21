{ lib, common }:
let
  inherit (common) assertUniqueKeys expandActions;
  vscodeTable = {
    paragraphUp = {
      command = "cursorMove";
      args = {
        to = "prevBlankLine";
      };
      when = "editorTextFocus";
    };
    paragraphDown = {
      command = "cursorMove";
      args = {
        to = "nextBlankLine";
      };
      when = "editorTextFocus";
    };
    selectParagraphUp = {
      command = "cursorMove";
      args = {
        to = "prevBlankLine";
        select = true;
      };
      when = "editorTextFocus";
    };
    selectParagraphDown = {
      command = "cursorMove";
      args = {
        to = "nextBlankLine";
        select = true;
      };
      when = "editorTextFocus";
    };
    hover = {
      command = "editor.action.showHover";
      when = "editorTextFocus";
    };
    gotoDefinition = {
      command = "editor.action.revealDefinition";
      when = "editorHasDefinitionProvider && editorTextFocus";
    };
    findReferences = {
      command = "editor.action.goToReferences";
      when = "editorHasReferenceProvider && editorTextFocus";
    };
    rename = {
      command = "editor.action.rename";
      when = "editorHasRenameProvider && editorTextFocus";
    };
    codeAction = {
      command = "editor.action.quickFix";
      when = "editorHasCodeActionsProvider && editorTextFocus";
    };
    format = {
      command = "editor.action.formatDocument";
      when = "editorHasDocumentFormattingProvider && editorTextFocus";
    };
    commentLine = {
      command = "editor.action.commentLine";
      when = "editorTextFocus";
    };
    nextDiagnostic = {
      command = "editor.action.marker.next";
      when = "editorFocus";
    };
    prevDiagnostic = {
      command = "editor.action.marker.prev";
      when = "editorFocus";
    };
    gotoSymbol = {
      command = "workbench.action.gotoSymbol";
      when = null;
    };
    save = {
      command = "workbench.action.files.save";
      when = null;
    };
    find = {
      command = "actions.find";
      when = "editorFocus";
    };
    replace = {
      command = "editor.action.startFindReplaceAction";
      when = "editorFocus";
    };
    splitRight = {
      command = "workbench.action.splitEditorRight";
      when = null;
    };
    splitDown = {
      command = "workbench.action.splitEditorDown";
      when = null;
    };
    toggleSidebar = {
      command = "workbench.action.toggleSidebarVisibility";
      when = null;
    };
    toggleTerminal = {
      command = "workbench.action.terminal.toggleTerminal";
      when = null;
    };
    commandPalette = {
      command = "workbench.action.showCommands";
      when = null;
    };
    quickOpen = {
      command = "workbench.action.quickOpen";
      when = null;
    };
    searchProject = {
      command = "workbench.action.findInFiles";
      when = null;
    };
    tabNext = {
      command = "workbench.action.nextEditor";
      when = null;
    };
    tabPrev = {
      command = "workbench.action.previousEditor";
      when = null;
    };
    tabClose = {
      command = "workbench.action.closeActiveEditor";
      when = null;
    };
  };

  mkVscodeKeybindings =
    {
      editor ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      entries = expandActions {
        format = "vscode";
        inherit modKey;
        actions = editor;
        table = vscodeTable;
      };
    in
    (map (
      e:
      {
        inherit (e) key;
        inherit (e.spec) command;
      }
      // lib.optionalAttrs (e.spec ? args && e.spec.args != null) { inherit (e.spec) args; }
      // lib.optionalAttrs (e.spec.when != null) { inherit (e.spec) when; }
    ) entries)
    ++ extraBindings;

in
{
  inherit
    mkVscodeKeybindings
    ;
}
