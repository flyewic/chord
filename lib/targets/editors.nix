# Editor keymap target generators (Zed, VS Code, Neovim, Helix).
{ lib, common }:
let
  inherit (common) assertUniqueKeys expandActions;
  # ---------- Editors ----------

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
        format = "zed";
        inherit modKey;
        actions = editor;
        table = zedWorkspaceTable;
      };
      edEntries = expandActions {
        format = "zed";
        inherit modKey;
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

  neovimTable = {
    paragraphUp = {
      modes = [
        "n"
        "v"
      ];
      rawRhs = "{";
      desc = "Jump to previous paragraph";
    };
    paragraphDown = {
      modes = [
        "n"
        "v"
      ];
      rawRhs = "}";
      desc = "Jump to next paragraph";
    };
    hover = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.hover";
      desc = "LSP hover";
    };
    gotoDefinition = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.definition";
      desc = "LSP goto definition";
    };
    findReferences = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.references";
      desc = "LSP references";
    };
    rename = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.rename";
      desc = "LSP rename";
    };
    codeAction = {
      modes = [
        "n"
        "v"
      ];
      luaRhs = "vim.lsp.buf.code_action";
      desc = "LSP code action";
    };
    format = {
      modes = [ "n" ];
      luaRhs = "function() vim.lsp.buf.format({ async = true }) end";
      desc = "Format buffer";
    };
    nextDiagnostic = {
      modes = [ "n" ];
      luaRhs = "function() vim.diagnostic.jump({ count = 1 }) end";
      desc = "Next diagnostic";
    };
    prevDiagnostic = {
      modes = [ "n" ];
      luaRhs = "function() vim.diagnostic.jump({ count = -1 }) end";
      desc = "Previous diagnostic";
    };
    save = {
      modes = [
        "n"
        "i"
      ];
      rawRhs = "<cmd>w<cr>";
      desc = "Save buffer";
    };
    splitRight = {
      modes = [ "n" ];
      rawRhs = "<cmd>vsplit<cr>";
      desc = "Split right";
    };
    splitDown = {
      modes = [ "n" ];
      rawRhs = "<cmd>split<cr>";
      desc = "Split down";
    };
    tabNext = {
      modes = [ "n" ];
      rawRhs = "<cmd>bnext<cr>";
      desc = "Next buffer";
    };
    tabPrev = {
      modes = [ "n" ];
      rawRhs = "<cmd>bprevious<cr>";
      desc = "Previous buffer";
    };
    tabClose = {
      modes = [ "n" ];
      rawRhs = "<cmd>bdelete<cr>";
      desc = "Close buffer";
    };
  };

  mkNeovimLua =
    {
      editor ? { },
      modKey ? "super",
      extraLua ? "",
    }:
    let
      entries = expandActions {
        format = "neovim";
        inherit modKey;
        actions = editor;
        table = neovimTable;
      };
      renderEntry =
        e:
        let
          modesLua = "{ ${lib.concatMapStringsSep ", " builtins.toJSON e.spec.modes} }";
          rhs = if e.spec ? luaRhs then e.spec.luaRhs else builtins.toJSON e.spec.rawRhs;
        in
        "vim.keymap.set(${modesLua}, ${builtins.toJSON e.key}, ${rhs}, { silent = true, desc = ${builtins.toJSON e.spec.desc} })";
      body = lib.concatStringsSep "\n" (map renderEntry entries);
    in
    lib.concatStringsSep "\n" (
      builtins.filter (s: s != "") [
        body
        extraLua
      ]
    );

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
    mkZedKeymap
    mkVscodeKeybindings
    mkNeovimLua
    mkHelixKeys
    ;
}
