# Target keymap generators for editors, terminals, compositors, and nix-splice.
{ lib, chords }:
let
  inherit (chords) normalizeChords formatChord;

  # Expand an action attrset (`{ actionName = chordOrList; }`) using a mapping table
  # (`{ actionName = targetSpec; }`) into a list of `{ key, spec, action }`.
  # Pass either `format = "zed" | ...` or a custom `formatter` function (`chord -> key`).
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
    hover = "editor::Hover";
    gotoDefinition = "editor::GoToDefinition";
    findReferences = "editor::FindAllReferences";
    rename = "editor::Rename";
    codeAction = "editor::ToggleCodeActions";
    format = "editor::Format";
    commentLine = "editor::ToggleComments";
  };

  zedWorkspaceTable = {
    toggleSidebar = "workspace::ToggleLeftDock";
    toggleTerminal = "terminal_panel::ToggleFocus";
    commandPalette = "command_palette::Toggle";
    quickOpen = "file_finder::Toggle";
    searchProject = "pane::DeploySearch";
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
      toBindings = entries: builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) entries);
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
      bindings = toBindings wsEntries;
    })
    ++ (lib.optional (edEntries != [ ]) {
      context = "Editor";
      bindings = toBindings edEntries;
    })
    ++ extraBindings;

  vscodeTable = {
    paragraphUp = {
      command = "cursorMove";
      when = "editorTextFocus";
    };
    paragraphDown = {
      command = "cursorMove";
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
      // lib.optionalAttrs (e.spec.when != null) { inherit (e.spec) when; }
    ) entries)
    ++ extraBindings;

  neovimTable = {
    paragraphUp = {
      modes = [
        "n"
        "v"
      ];
      rhs = ''"{}"'';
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
      lines = map renderEntry entries;
      body = lib.concatStringsSep "\n" lines;
    in
    lib.concatStringsSep "\n" (
      builtins.filter (s: s != "") [
        body
        extraLua
      ]
    );

  # ---------- Terminals ----------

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
  };

  mkGhosttyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      entries = expandActions {
        format = "ghostty";
        inherit modKey;
        actions = terminal;
        table = ghosttyTable;
      };
    in
    (map (e: "${e.key}=${e.spec}") entries) ++ extraBindings;

  herdrGlobalTable = {
    splitRight = "pane.split:right";
    splitDown = "pane.split:down";
    paneClose = "pane.close";
    paneZoom = "pane.zoom";
    focusLeft = "pane.go:left";
    focusDown = "pane.go:down";
    focusUp = "pane.go:up";
    focusRight = "pane.go:right";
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
      globalEntries = expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrGlobalTable;
      };
      termEntries = expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrTerminalTable;
      };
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
      builtinLines = map (e: "${builtins.toJSON e.key} = ${renderVal e.spec}") builtinEntries;
      execLines = lib.concatLists (
        map (
          item:
          map (
            c:
            let
              key = formatChord {
                format = "umbriel";
                inherit modKey;
              } c;
              cmdStr = lib.concatStringsSep " " item.cmd;
            in
            "${builtins.toJSON key} = ${
              renderVal {
                action = "spawn ${cmdStr}";
                repeat = if item.repeat or false then null else false;
                locked = item.locked or false;
              }
            }"
          ) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allLines = builtinLines ++ execLines;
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
      builtinLines = map (
        e:
        renderNiriLine {
          inherit (e) key;
          inherit (e.spec) action;
          repeat = e.spec.repeat or null;
        }
      ) builtinEntries;
      execLines = lib.concatLists (
        map (
          item:
          map (
            c:
            renderNiriLine {
              key = formatChord {
                format = "niri";
                inherit modKey;
              } c;
              action = "spawn ${lib.concatMapStringsSep " " builtins.toJSON item.cmd};";
              desc = item.desc or null;
              repeat = if item.repeat or false then null else false;
              locked = item.locked or false;
            }
          ) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
    in
    lib.concatStringsSep "\n" (builtinLines ++ execLines);

  hyprlandTable = {
    closeWindow = "hl.dsp.window.close()";
    maximize = ''hl.dsp.window.fullscreen({ mode = "maximized" })'';
    fullscreen = "hl.dsp.window.fullscreen()";
    toggleFloat = ''hl.dsp.window.float({ action = "toggle" })'';
    quit = "hl.dsp.exit()";
    focusLeft = ''hl.dsp.focus({ direction = "left" })'';
    focusDown = ''hl.dsp.focus({ direction = "down" })'';
    focusUp = ''hl.dsp.focus({ direction = "up" })'';
    focusRight = ''hl.dsp.focus({ direction = "right" })'';
    moveLeft = ''hl.dsp.window.move({ direction = "left" })'';
    moveDown = ''hl.dsp.window.move({ direction = "down" })'';
    moveUp = ''hl.dsp.window.move({ direction = "up" })'';
    moveRight = ''hl.dsp.window.move({ direction = "right" })'';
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
        table = hyprlandTable;
      };
      builtinLines = map (e: "hl.bind(${builtins.toJSON e.key}, ${e.spec})") builtinEntries;
      execLines = lib.concatLists (
        map (
          item:
          map (
            c:
            let
              key = formatChord {
                format = "hyprland";
                inherit modKey;
              } c;
              cmdStr = lib.concatStringsSep " " item.cmd;
              opts =
                lib.optional (item.locked or false) "locked = true"
                ++ lib.optional (item.repeat or false) "repeating = true";
              optStr = if opts == [ ] then "" else ", { ${lib.concatStringsSep ", " opts} }";
            in
            "hl.bind(${builtins.toJSON key}, hl.dsp.exec_cmd(${builtins.toJSON cmdStr})${optStr})"
          ) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
    in
    lib.concatStringsSep "\n" (builtinLines ++ execLines);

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
      umbrielToml = mkUmbrielKeybinds { inherit wm modKey; };
      niriBinds = mkNiriBinds { inherit wm modKey; };
      hyprlandLuaBinds = mkHyprlandLuaBinds { inherit wm modKey; };
    };
in
{
  inherit
    expandActions
    mkZedKeymap
    mkVscodeKeybindings
    mkNeovimLua
    mkGhosttyKeybinds
    mkHerdrKeys
    mkUmbrielKeybinds
    mkNiriBinds
    mkHyprlandLuaBinds
    mkSpliceVars
    ;
}
