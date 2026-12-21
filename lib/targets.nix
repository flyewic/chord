# Target keymap generators for editors, terminals, compositors, and nix-splice.
{ lib, chords }:
let
  inherit (chords) normalizeChords formatChord;

  # Quote an argument only when it is empty or contains whitespace/shell metacharacters.
  escapeArg =
    a: if a != "" && builtins.match "[A-Za-z0-9_@%+=:,./-]+" a != null then a else lib.escapeShellArg a;

  formatCmd =
    ctx: cmd:
    if cmd == [ ] then
      throw "chord: ${ctx} exec entry has an empty 'cmd' list"
    else
      lib.concatMapStringsSep " " escapeArg cmd;

  # Assert that a list of entries contains no duplicate keys according to `keyFn`.
  assertUniqueBy =
    keyFn: targetName: entries:
    let
      step =
        seen: e:
        let
          k = keyFn e;
        in
        if seen ? ${k} then
          throw "chord: duplicate key '${k}' in ${targetName} target (conflicts between '${seen.${k}}' and '${e.action or k}')"
        else
          seen // { ${k} = e.action or k; };
      _ = lib.foldl' step { } entries;
    in
    builtins.seq _ entries;

  assertUniqueKeys = assertUniqueBy (e: e.key);

  # Normalize `Mod+` to resolved `modKey` so `mod+q` and `super+q` (with `modKey = "super"`)
  # are caught as duplicates in Umbriel and Niri.
  resolveModPrefix =
    modKey: key:
    let
      resolved = if modKey == "alt" then "Alt+" else "Super+";
    in
    lib.replaceStrings [ "Mod+" ] [ resolved ] key;

  # Expand an action attrset (`{ actionName = chordOrList; }`) using a mapping table
  # (`{ actionName = targetSpec; }`) into a list of `{ key, spec, action }`.
  expandActions =
    {
      format ? null,
      formatter ? null,
      modKey ? "super",
      actions,
      table,
    }:
    let
      fmt =
        if formatter != null then
          formatter
        else if format != null then
          formatChord { inherit format modKey; }
        else
          throw "chord: expandActions requires either 'format' or 'formatter'";
    in
    lib.concatLists (
      lib.mapAttrsToList (
        actionName: chordVal:
        if table ? ${actionName} then
          map (c: {
            action = actionName;
            key = fmt c;
            spec = table.${actionName};
          }) (normalizeChords chordVal)
        else
          [ ]
      ) actions
    );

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

  # ---------- Terminals & Multiplexers ----------

  ghosttyTable = {
    copy = "copy_to_clipboard";
    paste = "paste_from_clipboard";
    splitRight = "new_split:right";
    splitDown = "new_split:down";
    paneClose = "close_surface";
    paneZoom = "toggle_split_zoom";
    focusLeft = "goto_split:left";
    focusDown = "goto_split:bottom";
    focusUp = "goto_split:top";
    focusRight = "goto_split:right";
    tabNew = "new_tab";
    tabClose = "close_tab";
    tabNext = "next_tab";
    tabPrev = "previous_tab";
    zoomIn = "increase_font_size:1";
    zoomOut = "decrease_font_size:1";
    zoomReset = "reset_font_size";
    scrollPageUp = "scroll_page_up";
    scrollPageDown = "scroll_page_down";
    clearScrollback = "clear_screen";
    newWindow = "new_window";
  };

  mkGhosttyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      entries = assertUniqueKeys "ghostty" (expandActions {
        format = "ghostty";
        inherit modKey;
        actions = terminal;
        table = ghosttyTable;
      });
    in
    (map (e: "${e.key}=${e.spec}") entries) ++ extraBindings;

  kittyTable = {
    copy = "copy_to_clipboard";
    paste = "paste_from_clipboard";
    splitRight = "launch --location=vsplit";
    splitDown = "launch --location=hsplit";
    paneClose = "close_window";
    paneZoom = "toggle_layout stack";
    focusLeft = "neighboring_window left";
    focusDown = "neighboring_window bottom";
    focusUp = "neighboring_window top";
    focusRight = "neighboring_window right";
    paneSwapLeft = "move_window left";
    paneSwapDown = "move_window bottom";
    paneSwapUp = "move_window top";
    paneSwapRight = "move_window right";
    tabNew = "new_tab";
    tabClose = "close_tab";
    tabNext = "next_tab";
    tabPrev = "previous_tab";
    zoomIn = "change_font_size all +1.0";
    zoomOut = "change_font_size all -1.0";
    zoomReset = "change_font_size all 0";
    search = "show_scrollback";
    scrollPageUp = "scroll_page_up";
    scrollPageDown = "scroll_page_down";
    clearScrollback = "clear_terminal scrollback active";
    newWindow = "new_os_window";
  };

  mkKittyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? { },
    }:
    let
      entries = assertUniqueKeys "kitty" (expandActions {
        format = "kitty";
        inherit modKey;
        actions = terminal;
        table = kittyTable;
      });
    in
    (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) entries)) // extraBindings;

  mkKittyMapList = args: lib.mapAttrsToList (k: v: "${k} ${v}") (mkKittyKeybinds args);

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

  herdrGlobalTable = {
    splitRight = "pane.split:right";
    splitDown = "pane.split:down";
    paneClose = "pane.close";
    paneZoom = "pane.zoom";
    focusLeft = "pane.go:left";
    focusDown = "pane.go:down";
    focusUp = "pane.go:up";
    focusRight = "pane.go:right";
    paneSwapLeft = "pane.swap:left";
    paneSwapDown = "pane.swap:down";
    paneSwapUp = "pane.swap:up";
    paneSwapRight = "pane.swap:right";
    tabNew = "tab.new";
    tabClose = "tab.close";
    tabNext = "tab.next";
    tabPrev = "tab.prev";
    zoomIn = "app.zoom_in";
    zoomOut = "app.zoom_out";
    zoomReset = "app.zoom_reset";
  };

  herdrTerminalTable = {
    copy = "terminal.copy";
    paste = "terminal.paste";
  };

  mkHerdrKeys =
    {
      terminal ? { },
      modKey ? "super",
      extraGlobal ? { },
      extraTerminal ? { },
    }:
    let
      globalEntries = assertUniqueKeys "herdr (global)" (expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrGlobalTable;
      });
      termEntries = assertUniqueKeys "herdr (terminal)" (expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrTerminalTable;
      });
      formatExtra = lib.mapAttrs' (
        k: v:
        lib.nameValuePair (formatChord {
          format = "herdr";
          inherit modKey;
        } k) v
      );
    in
    {
      global =
        (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) globalEntries))
        // (formatExtra extraGlobal);
      terminal =
        (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) termEntries))
        // (formatExtra extraTerminal);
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
        format = "zellij";
        inherit modKey;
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

  # ---------- Compositors / Window Managers ----------

  umbrielTable = {
    overview = {
      action = "overview-toggle";
      repeat = false;
    };
    closeWindow = {
      action = "window-close";
      repeat = false;
    };
    maximize = {
      action = "window-toggle-maximize";
      repeat = false;
    };
    fullscreen = {
      action = "window-toggle-fullscreen";
      repeat = false;
    };
    toggleFloat = {
      action = "window-toggle-floating";
      repeat = false;
    };
    quit = {
      action = "session-quit";
    };
    focusLeft = {
      action = "window-focus-left";
    };
    focusDown = {
      action = "window-focus-down";
    };
    focusUp = {
      action = "window-focus-up";
    };
    focusRight = {
      action = "window-focus-right";
    };
    moveLeft = {
      action = "column-move-left";
    };
    moveDown = {
      action = "window-move-down";
    };
    moveUp = {
      action = "window-move-up";
    };
    moveRight = {
      action = "column-move-right";
    };
    focusMonitorLeft = {
      action = "output-focus-left";
    };
    focusMonitorDown = {
      action = "output-focus-down";
    };
    focusMonitorUp = {
      action = "output-focus-up";
    };
    focusMonitorRight = {
      action = "output-focus-right";
    };
    moveToMonitorLeft = {
      action = "column-move-to-output-left";
    };
    moveToMonitorDown = {
      action = "column-move-to-output-down";
    };
    moveToMonitorUp = {
      action = "column-move-to-output-up";
    };
    moveToMonitorRight = {
      action = "column-move-to-output-right";
    };
    workspaceNext = {
      action = "workspace-next";
    };
    workspacePrev = {
      action = "workspace-previous";
    };
    moveToWorkspaceNext = {
      action = "column-move-to-workspace-next";
    };
    moveToWorkspacePrev = {
      action = "column-move-to-workspace-previous";
    };
  };

  mkUmbrielKeybinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "umbriel";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = umbrielTable;
      };
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "umbriel" item.cmd;
          in
          map (c: {
            action = "exec:${cmdStr}";
            key = formatChord {
              format = "umbriel";
              inherit modKey;
            } c;
            spec = {
              action = "spawn ${cmdStr}";
              repeat = if item.repeat or false then null else false;
              locked = item.locked or false;
            };
          }) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueBy (e: resolveModPrefix modKey e.key) "umbriel" (
        builtinEntries ++ execEntries
      );
      renderVal =
        {
          action,
          repeat ? null,
          locked ? false,
        }:
        if repeat == null && !locked then
          builtins.toJSON action
        else
          let
            parts = [
              "action = ${builtins.toJSON action}"
            ]
            ++ lib.optional (repeat != null) "repeat = ${if repeat then "true" else "false"}"
            ++ lib.optional locked "allow_when_locked = true";
          in
          "{ ${lib.concatStringsSep ", " parts} }";
      allLines = map (e: "${builtins.toJSON e.key} = ${renderVal e.spec}") allEntries;
    in
    if allLines == [ ] then "" else "[keybinds]\n" + lib.concatStringsSep "\n" allLines + "\n";

  niriTable = {
    overview = {
      action = "toggle-overview;";
      repeat = false;
    };
    closeWindow = {
      action = "close-window;";
      repeat = false;
    };
    maximize = {
      action = "maximize-column;";
      repeat = false;
    };
    fullscreen = {
      action = "fullscreen-window;";
      repeat = false;
    };
    toggleFloat = {
      action = "toggle-window-floating;";
      repeat = false;
    };
    quit = {
      action = "quit;";
    };
    focusLeft = {
      action = "focus-column-left;";
    };
    focusDown = {
      action = "focus-window-down;";
    };
    focusUp = {
      action = "focus-window-up;";
    };
    focusRight = {
      action = "focus-column-right;";
    };
    moveLeft = {
      action = "move-column-left;";
    };
    moveDown = {
      action = "move-window-down;";
    };
    moveUp = {
      action = "move-window-up;";
    };
    moveRight = {
      action = "move-column-right;";
    };
    focusMonitorLeft = {
      action = "focus-monitor-left;";
    };
    focusMonitorDown = {
      action = "focus-monitor-down;";
    };
    focusMonitorUp = {
      action = "focus-monitor-up;";
    };
    focusMonitorRight = {
      action = "focus-monitor-right;";
    };
    moveToMonitorLeft = {
      action = "move-column-to-monitor-left;";
    };
    moveToMonitorDown = {
      action = "move-column-to-monitor-down;";
    };
    moveToMonitorUp = {
      action = "move-column-to-monitor-up;";
    };
    moveToMonitorRight = {
      action = "move-column-to-monitor-right;";
    };
    workspaceNext = {
      action = "focus-workspace-down;";
    };
    workspacePrev = {
      action = "focus-workspace-up;";
    };
    moveToWorkspaceNext = {
      action = "move-column-to-workspace-down;";
    };
    moveToWorkspacePrev = {
      action = "move-column-to-workspace-up;";
    };
  };

  mkNiriBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "niri";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = niriTable;
      };
      renderNiriLine =
        {
          key,
          action,
          desc ? null,
          repeat ? null,
          locked ? false,
        }:
        let
          attrs =
            lib.optional (desc != null) "hotkey-overlay-title=${builtins.toJSON desc}"
            ++ lib.optional (repeat == false) "repeat=false"
            ++ lib.optional locked "allow-when-locked=true";
          attrStr = if attrs == [ ] then "" else " " + lib.concatStringsSep " " attrs;
        in
        "    ${key}${attrStr} { ${action} }";
      execEntries = lib.concatLists (
        map (
          item:
          if item.cmd == [ ] then
            throw "chord: niri exec entry has an empty 'cmd' list"
          else
            map (c: {
              action = "exec:${lib.concatStringsSep " " item.cmd}";
              key = formatChord {
                format = "niri";
                inherit modKey;
              } c;
              spec = {
                action = "spawn ${lib.concatMapStringsSep " " builtins.toJSON item.cmd};";
                desc = item.desc or null;
                repeat = if item.repeat or false then null else false;
                locked = item.locked or false;
              };
            }) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueBy (e: resolveModPrefix modKey e.key) "niri" (
        builtinEntries ++ execEntries
      );
      allLines = map (
        e:
        renderNiriLine {
          inherit (e) key;
          inherit (e.spec) action;
          desc = e.spec.desc or null;
          repeat = e.spec.repeat or null;
          locked = e.spec.locked or false;
        }
      ) allEntries;
    in
    lib.concatStringsSep "\n" allLines;

  hyprlandLuaTable = {
    closeWindow = {
      expr = "hl.dsp.window.close()";
    };
    maximize = {
      expr = ''hl.dsp.window.fullscreen({ mode = "maximized" })'';
    };
    fullscreen = {
      expr = "hl.dsp.window.fullscreen()";
    };
    toggleFloat = {
      expr = ''hl.dsp.window.float({ action = "toggle" })'';
    };
    quit = {
      expr = "hl.dsp.exit()";
    };
    focusLeft = {
      expr = ''hl.dsp.focus({ direction = "left" })'';
      repeat = true;
    };
    focusDown = {
      expr = ''hl.dsp.focus({ direction = "down" })'';
      repeat = true;
    };
    focusUp = {
      expr = ''hl.dsp.focus({ direction = "up" })'';
      repeat = true;
    };
    focusRight = {
      expr = ''hl.dsp.focus({ direction = "right" })'';
      repeat = true;
    };
    moveLeft = {
      expr = ''hl.dsp.window.move({ direction = "left" })'';
      repeat = true;
    };
    moveDown = {
      expr = ''hl.dsp.window.move({ direction = "down" })'';
      repeat = true;
    };
    moveUp = {
      expr = ''hl.dsp.window.move({ direction = "up" })'';
      repeat = true;
    };
    moveRight = {
      expr = ''hl.dsp.window.move({ direction = "right" })'';
      repeat = true;
    };
    focusMonitorLeft = {
      expr = ''hl.dsp.focus({ monitor = "left" })'';
    };
    focusMonitorDown = {
      expr = ''hl.dsp.focus({ monitor = "down" })'';
    };
    focusMonitorUp = {
      expr = ''hl.dsp.focus({ monitor = "up" })'';
    };
    focusMonitorRight = {
      expr = ''hl.dsp.focus({ monitor = "right" })'';
    };
    moveToMonitorLeft = {
      expr = ''hl.dsp.window.move({ monitor = "left" })'';
    };
    moveToMonitorDown = {
      expr = ''hl.dsp.window.move({ monitor = "down" })'';
    };
    moveToMonitorUp = {
      expr = ''hl.dsp.window.move({ monitor = "up" })'';
    };
    moveToMonitorRight = {
      expr = ''hl.dsp.window.move({ monitor = "right" })'';
    };
    workspaceNext = {
      expr = ''hl.dsp.focus({ workspace = "e+1" })'';
    };
    workspacePrev = {
      expr = ''hl.dsp.focus({ workspace = "e-1" })'';
    };
    moveToWorkspaceNext = {
      expr = ''hl.dsp.window.move({ workspace = "e+1" })'';
    };
    moveToWorkspacePrev = {
      expr = ''hl.dsp.window.move({ workspace = "e-1" })'';
    };
  };

  mkHyprlandLuaBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "hyprland";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = hyprlandLuaTable;
      };
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "hyprland" item.cmd;
          in
          map (c: {
            action = "exec:${cmdStr}";
            key = formatChord {
              format = "hyprland";
              inherit modKey;
            } c;
            spec = {
              expr = "hl.dsp.exec_cmd(${builtins.toJSON cmdStr})";
              locked = item.locked or false;
              repeat = item.repeat or false;
            };
          }) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueKeys "hyprlandLua" (builtinEntries ++ execEntries);
      allLines = map (
        e:
        let
          opts =
            lib.optional (e.spec.locked or false) "locked = true"
            ++ lib.optional (e.spec.repeat or false) "repeating = true";
          optStr = if opts == [ ] then "" else ", { ${lib.concatStringsSep ", " opts} }";
        in
        "hl.bind(${builtins.toJSON e.key}, ${e.spec.expr}${optStr})"
      ) allEntries;
    in
    lib.concatStringsSep "\n" allLines;

  # Native Hyprland `.conf` bindings (`{ bind; bindl; binde; bindel; }`).
  hyprlandConfTable = {
    closeWindow = {
      disp = "killactive,";
    };
    maximize = {
      disp = "fullscreen, 1";
    };
    fullscreen = {
      disp = "fullscreen, 0";
    };
    toggleFloat = {
      disp = "togglefloating,";
    };
    quit = {
      disp = "exit,";
    };
    focusLeft = {
      disp = "movefocus, l";
      repeat = true;
    };
    focusDown = {
      disp = "movefocus, d";
      repeat = true;
    };
    focusUp = {
      disp = "movefocus, u";
      repeat = true;
    };
    focusRight = {
      disp = "movefocus, r";
      repeat = true;
    };
    moveLeft = {
      disp = "movewindow, l";
      repeat = true;
    };
    moveDown = {
      disp = "movewindow, d";
      repeat = true;
    };
    moveUp = {
      disp = "movewindow, u";
      repeat = true;
    };
    moveRight = {
      disp = "movewindow, r";
      repeat = true;
    };
    focusMonitorLeft = {
      disp = "focusmonitor, l";
    };
    focusMonitorDown = {
      disp = "focusmonitor, d";
    };
    focusMonitorUp = {
      disp = "focusmonitor, u";
    };
    focusMonitorRight = {
      disp = "focusmonitor, r";
    };
    workspaceNext = {
      disp = "workspace, e+1";
    };
    workspacePrev = {
      disp = "workspace, e-1";
    };
    moveToWorkspaceNext = {
      disp = "movetoworkspace, e+1";
    };
    moveToWorkspacePrev = {
      disp = "movetoworkspace, e-1";
    };
  };

  mkHyprlandBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      toHyprParts =
        c:
        let
          raw = formatChord {
            format = "hyprland";
            inherit modKey;
          } c;
          parts = lib.splitString " + " raw;
          len = builtins.length parts;
        in
        {
          mods = lib.concatStringsSep " " (lib.take (len - 1) parts);
          key = lib.last parts;
        };
      classify =
        {
          locked ? false,
          repeat ? false,
        }:
        if locked && repeat then
          "bindel"
        else if locked then
          "bindl"
        else if repeat then
          "binde"
        else
          "bind";
      builtinRaw = lib.concatLists (
        lib.mapAttrsToList (
          actionName: chordVal:
          if hyprlandConfTable ? ${actionName} then
            let
              spec = hyprlandConfTable.${actionName};
            in
            map (
              c:
              let
                p = toHyprParts c;
              in
              {
                kind = classify { repeat = spec.repeat or false; };
                line = "${p.mods}, ${p.key}, ${spec.disp}";
              }
            ) (normalizeChords chordVal)
          else
            [ ]
        ) (builtins.removeAttrs wm [ "exec" ])
      );
      execRaw = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "hyprland" item.cmd;
          in
          map (
            c:
            let
              p = toHyprParts c;
            in
            {
              kind = classify {
                locked = item.locked or false;
                repeat = item.repeat or false;
              };
              line = "${p.mods}, ${p.key}, exec, ${cmdStr}";
            }
          ) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      all = builtinRaw ++ execRaw;
      byKind = kind: map (x: x.line) (builtins.filter (x: x.kind == kind) all);
    in
    {
      bind = byKind "bind";
      bindl = byKind "bindl";
      binde = byKind "binde";
      bindel = byKind "bindel";
    };

  riverTable = {
    closeWindow = "close";
    fullscreen = "toggle-fullscreen";
    toggleFloat = "toggle-float";
    quit = "exit";
    focusLeft = "focus-view left";
    focusDown = "focus-view down";
    focusUp = "focus-view up";
    focusRight = "focus-view right";
    moveLeft = "swap left";
    moveDown = "swap down";
    moveUp = "swap up";
    moveRight = "swap right";
    focusMonitorLeft = "focus-output left";
    focusMonitorDown = "focus-output down";
    focusMonitorUp = "focus-output up";
    focusMonitorRight = "focus-output right";
    moveToMonitorLeft = "send-to-output left";
    moveToMonitorDown = "send-to-output down";
    moveToMonitorUp = "send-to-output up";
    moveToMonitorRight = "send-to-output right";
  };

  mkRiverctlBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = map (e: e // { mode = "normal"; }) (expandActions {
        format = "river";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = riverTable;
      });
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "river" item.cmd;
            # River's `normal` and `locked` modes are mutually exclusive, so `locked = true`
            # binds in both modes to keep media/brightness keys working while unlocked.
            modes =
              if item.locked or false then
                [
                  "normal"
                  "locked"
                ]
              else
                [ "normal" ];
            repeatFlag = lib.optionalString (item.repeat or false) "-repeat ";
          in
          lib.concatLists (
            map (
              c:
              let
                k = formatChord {
                  format = "river";
                  inherit modKey;
                } c;
              in
              map (mode: {
                action = "exec:${cmdStr}";
                key = k;
                inherit mode;
                line = "riverctl map ${repeatFlag}${mode} ${k.mods} ${k.key} spawn ${lib.escapeShellArg cmdStr}";
              }) modes
            ) (normalizeChords item.key)
          )
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueBy (e: "${e.mode}:${e.key.mods}+${e.key.key}") "river" (
        (map (
          e: e // { line = "riverctl map normal ${e.key.mods} ${e.key.key} ${e.spec}"; }
        ) builtinEntries)
        ++ execEntries
      );
    in
    lib.concatStringsSep "\n" (map (e: e.line) allEntries);

  swayTable = {
    closeWindow = "kill";
    fullscreen = "fullscreen toggle";
    toggleFloat = "floating toggle";
    quit = "exit";
    focusLeft = "focus left";
    focusDown = "focus down";
    focusUp = "focus up";
    focusRight = "focus right";
    moveLeft = "move left";
    moveDown = "move down";
    moveUp = "move up";
    moveRight = "move right";
    workspaceNext = "workspace next";
    workspacePrev = "workspace prev";
  };

  mkSwayBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "sway";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = swayTable;
      };
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "sway" item.cmd;
            lockedFlag = lib.optionalString (item.locked or false) "--locked ";
          in
          map (
            c:
            let
              key = formatChord {
                format = "sway";
                inherit modKey;
              } c;
            in
            {
              action = "exec:${cmdStr}";
              inherit key;
              line = "bindsym ${lockedFlag}${key} exec ${cmdStr}";
            }
          ) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueKeys "sway" (
        (map (e: e // { line = "bindsym ${e.key} ${e.spec}"; }) builtinEntries) ++ execEntries
      );
    in
    lib.concatStringsSep "\n" (map (e: e.line) allEntries);

  # ---------- Splice Vars ----------

  mkSpliceVars =
    {
      editor ? { },
      terminal ? { },
      wm ? { },
      modKey ? "super",
    }:
    {
      inherit modKey;
      neovimLua = mkNeovimLua { inherit editor modKey; };
      zellijKdl = mkZellijKdl { inherit terminal modKey; };
      umbrielToml = mkUmbrielKeybinds { inherit wm modKey; };
      niriBinds = mkNiriBinds { inherit wm modKey; };
      hyprlandLuaBinds = mkHyprlandLuaBinds { inherit wm modKey; };
      riverBinds = mkRiverctlBinds { inherit wm modKey; };
      swayBinds = mkSwayBinds { inherit wm modKey; };
    };
in
{
  inherit
    expandActions
    mkZedKeymap
    mkVscodeKeybindings
    mkNeovimLua
    mkHelixKeys
    mkGhosttyKeybinds
    mkKittyKeybinds
    mkKittyMapList
    mkAlacrittyKeybinds
    mkFootKeybinds
    mkHerdrKeys
    mkZellijKdl
    mkUmbrielKeybinds
    mkNiriBinds
    mkHyprlandBinds
    mkHyprlandLuaBinds
    mkRiverctlBinds
    mkSwayBinds
    mkSpliceVars
    ;
}
