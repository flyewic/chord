# Shared `chord.*` options for NixOS, Hjem, and Home Manager.
{ chordLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.chord;
  hasSplice = options ? splice && options.splice ? vars;

  chordOpt =
    desc:
    lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
      default = null;
      description = desc;
    };

  execEntryType = lib.types.submodule {
    options = {
      key = lib.mkOption {
        type = lib.types.either lib.types.str (lib.types.listOf lib.types.str);
        description = "Canonical chord string (or list of alias chords).";
      };
      cmd = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = "Command and arguments to spawn.";
      };
      desc = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional human-readable label (used by Niri hotkey overlay, etc.).";
      };
      locked = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow triggering while screen is locked (e.g. audio/brightness keys).";
      };
      repeat = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow key repeat when held down.";
      };
    };
  };

  customTargetType = lib.types.submodule {
    options = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to emit this custom target's file.";
      };
      xdgConfigFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Destination path relative to `$XDG_CONFIG_HOME` (mutually exclusive with `homeFile`).";
      };
      homeFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Destination path relative to `$HOME` (mutually exclusive with `xdgConfigFile`).";
      };
      mutable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Write as a mutable copy (`type = \"copy\"`) in Hjem instead of a store symlink.";
      };
      render = lib.mkOption {
        type = lib.types.functionTo lib.types.str;
        description = "Function `{ editor, terminal, wm, modKey, lib, pkgs, chordLib } -> string` producing the file content.";
      };
    };
  };

  enabledCustom = lib.filterAttrs (_: t: t.enable) cfg.customTargets;
  xdgPaths = lib.mapAttrsToList (_: t: t.xdgConfigFile) (
    lib.filterAttrs (_: t: t.xdgConfigFile != null) enabledCustom
  );
  homePaths = lib.mapAttrsToList (_: t: t.homeFile) (
    lib.filterAttrs (_: t: t.homeFile != null) enabledCustom
  );

  vars = chordLib.targets.mkSpliceVars {
    inherit (cfg)
      editor
      terminal
      wm
      modKey
      ;
  };
in
{
  key = "chord-shared";

  options.chord = {
    enable = lib.mkEnableOption "chord declarative cross-app keymaps";

    autoEnable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically enable targets whose host/user programs are enabled.";
    };

    modKey = lib.mkOption {
      type = lib.types.enum [
        "super"
        "alt"
      ];
      default = "super";
      description = "Physical modifier key bound to `mod` in WM keybindings.";
    };

    editor = {
      paragraphUp = chordOpt "Jump to start of paragraph / previous paragraph.";
      paragraphDown = chordOpt "Jump to end of paragraph / next paragraph.";
      selectParagraphUp = chordOpt "Select to start of paragraph / previous paragraph.";
      selectParagraphDown = chordOpt "Select to end of paragraph / next paragraph.";
      hover = chordOpt "Open LSP hover popup.";
      gotoDefinition = chordOpt "LSP go to definition.";
      findReferences = chordOpt "LSP find references.";
      rename = chordOpt "LSP rename symbol.";
      codeAction = chordOpt "LSP code actions / quick fix.";
      format = chordOpt "Format current document.";
      commentLine = chordOpt "Toggle line comment.";
      nextDiagnostic = chordOpt "Jump to next diagnostic.";
      prevDiagnostic = chordOpt "Jump to previous diagnostic.";
      gotoSymbol = chordOpt "Open document symbol outline / picker.";
      save = chordOpt "Save current buffer.";
      find = chordOpt "Find in current file.";
      replace = chordOpt "Find and replace in current file.";
      splitRight = chordOpt "Split editor pane right.";
      splitDown = chordOpt "Split editor pane down.";
      toggleSidebar = chordOpt "Toggle left sidebar / explorer dock.";
      toggleTerminal = chordOpt "Toggle integrated terminal.";
      commandPalette = chordOpt "Open command palette.";
      quickOpen = chordOpt "Quick open file picker.";
      searchProject = chordOpt "Search across project.";
      tabNext = chordOpt "Next editor tab / buffer.";
      tabPrev = chordOpt "Previous editor tab / buffer.";
      tabClose = chordOpt "Close active editor tab / buffer.";
    };

    terminal = {
      copy = chordOpt "Copy terminal selection.";
      paste = chordOpt "Paste from clipboard.";
      splitRight = chordOpt "Split pane to the right.";
      splitDown = chordOpt "Split pane downward.";
      paneClose = chordOpt "Close focused pane.";
      paneZoom = chordOpt "Toggle pane zoom.";
      focusLeft = chordOpt "Focus pane to the left.";
      focusDown = chordOpt "Focus pane below.";
      focusUp = chordOpt "Focus pane above.";
      focusRight = chordOpt "Focus pane to the right.";
      paneSwapLeft = chordOpt "Swap pane left.";
      paneSwapDown = chordOpt "Swap pane down.";
      paneSwapUp = chordOpt "Swap pane up.";
      paneSwapRight = chordOpt "Swap pane right.";
      tabNew = chordOpt "Open new terminal tab.";
      tabClose = chordOpt "Close current terminal tab.";
      tabNext = chordOpt "Switch to next terminal tab.";
      tabPrev = chordOpt "Switch to previous terminal tab.";
      zoomIn = chordOpt "Increase terminal font size.";
      zoomOut = chordOpt "Decrease terminal font size.";
      zoomReset = chordOpt "Reset terminal font size.";
      search = chordOpt "Search terminal scrollback.";
      scrollPageUp = chordOpt "Scroll terminal up one page.";
      scrollPageDown = chordOpt "Scroll terminal down one page.";
      clearScrollback = chordOpt "Clear terminal scrollback.";
      newWindow = chordOpt "Open new terminal window.";
    };

    wm = {
      overview = chordOpt "Toggle compositor overview.";
      closeWindow = chordOpt "Close focused window.";
      maximize = chordOpt "Toggle maximize window / column.";
      fullscreen = chordOpt "Toggle fullscreen window.";
      toggleFloat = chordOpt "Toggle floating window.";
      quit = chordOpt "Quit compositor session.";
      focusLeft = chordOpt "Focus window/column left.";
      focusDown = chordOpt "Focus window down.";
      focusUp = chordOpt "Focus window up.";
      focusRight = chordOpt "Focus window/column right.";
      moveLeft = chordOpt "Move window/column left.";
      moveDown = chordOpt "Move window down.";
      moveUp = chordOpt "Move window up.";
      moveRight = chordOpt "Move window/column right.";
      focusMonitorLeft = chordOpt "Focus monitor left.";
      focusMonitorDown = chordOpt "Focus monitor down.";
      focusMonitorUp = chordOpt "Focus monitor up.";
      focusMonitorRight = chordOpt "Focus monitor right.";
      moveToMonitorLeft = chordOpt "Move window/column to monitor left.";
      moveToMonitorDown = chordOpt "Move window/column to monitor down.";
      moveToMonitorUp = chordOpt "Move window/column to monitor up.";
      moveToMonitorRight = chordOpt "Move window/column to monitor right.";
      workspaceNext = chordOpt "Switch to next workspace.";
      workspacePrev = chordOpt "Switch to previous workspace.";
      moveToWorkspaceNext = chordOpt "Move window/column to next workspace.";
      moveToWorkspacePrev = chordOpt "Move window/column to previous workspace.";
      exec = lib.mkOption {
        type = lib.types.listOf execEntryType;
        default = [ ];
        description = "Custom spawn commands shared across compositors.";
      };
    };

    customTargets = lib.mkOption {
      type = lib.types.attrsOf customTargetType;
      default = { };
      description = "User-defined app targets rendered from `chord.{editor,terminal,wm,modKey}` into `$XDG_CONFIG_HOME` or `$HOME`.";
    };

    targets.splice.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hasSplice;
      description = "Expose `config.chord.vars` as `splice.vars.chord` when `nix-splice` is loaded.";
    };

    vars = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      readOnly = true;
      internal = true;
      default = vars;
      description = "Computed `nix-splice` variables for `chord`.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (options ? assertions) {
      assertions =
        (lib.mapAttrsToList (name: t: {
          assertion = !cfg.enable || ((t.xdgConfigFile != null) != (t.homeFile != null));
          message = "chord.customTargets.${name} must set exactly one of 'xdgConfigFile' or 'homeFile'.";
        }) enabledCustom)
        ++ [
          {
            assertion = !cfg.enable || builtins.length xdgPaths == builtins.length (lib.unique xdgPaths);
            message = "chord.customTargets contains duplicate 'xdgConfigFile' destination paths.";
          }
          {
            assertion = !cfg.enable || builtins.length homePaths == builtins.length (lib.unique homePaths);
            message = "chord.customTargets contains duplicate 'homeFile' destination paths.";
          }
        ];
    })

    (lib.optionalAttrs hasSplice {
      splice.vars.chord = lib.mkIf (cfg.enable && cfg.targets.splice.enable) (
        lib.mapAttrs (_: lib.mkDefault) cfg.vars
      );
    })
  ];
}
