{
  lib,
  pkgs,
  chordLib,
  self,
}:
let
  inherit (chordLib) parseChord formatChord targets;

  fails = expr: !(builtins.tryEval (builtins.deepSeq expr expr)).success;

  sampleEditor = {
    paragraphUp = "ctrl+up";
    paragraphDown = "ctrl+down";
    hover = "alt+a";
    toggleSidebar = "ctrl+shift+b";
  };

  sampleTerminal = {
    copy = "ctrl+shift+c";
    paste = "ctrl+shift+v";
    splitRight = [
      "alt+n"
      "ctrl+shift+o"
    ];
    paneClose = "alt+x";
  };

  sampleWm = {
    overview = [
      "mod+d"
      "mod+tab"
    ];
    closeWindow = "mod+q";
    focusLeft = [
      "mod+left"
      "mod+h"
    ];
    exec = [
      {
        key = "mod+return";
        cmd = [ "foot" ];
        desc = "Open Terminal";
      }
      {
        key = "audio_up";
        cmd = [
          "noctalia"
          "msg"
          "volume-up"
          "3"
        ];
        locked = true;
        repeat = true;
      }
    ];
  };

  hjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      self.hjemModules.default
      {
        options = {
          rum.programs = {
            zed = {
              enable = lib.mkEnableOption "zed";
              keymap = lib.mkOption {
                type = lib.types.listOf lib.types.anything;
                default = [ ];
              };
            };
            ghostty = {
              enable = lib.mkEnableOption "ghostty";
              settings.keybind = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
              };
            };
          };
          files = lib.mkOption {
            type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
            default = { };
          };
          xdg.config.files = lib.mkOption {
            type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
            default = { };
          };
          splice.vars = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        config = {
          rum.programs.zed.enable = true;
          rum.programs.ghostty.enable = true;
          chord = {
            enable = true;
            editor = sampleEditor;
            terminal = sampleTerminal;
            wm = sampleWm;
            targets.umbriel.enable = true;
            targets.herdr = {
              enable = true;
              extraGlobal."ctrl+p" = "mod.open:bar";
            };
            customTargets.helix = {
              xdgConfigFile = "helix/chord.toml";
              render =
                {
                  editor,
                  modKey,
                  lib,
                  chordLib,
                  ...
                }:
                let
                  helixFmt = chordLib.mkFormatter {
                    sep = "-";
                    modMap = {
                      ctrl = "C";
                      alt = "A";
                      shift = "S";
                    };
                  } { inherit modKey; };
                  entries = chordLib.expandActions {
                    formatter = helixFmt;
                    actions = editor;
                    table = {
                      hover = "hover";
                      paragraphUp = "goto_prev_paragraph";
                    };
                  };
                in
                "[keys.normal]\n" + lib.concatMapStringsSep "\n" (e: ''"${e.key}" = "${e.spec}"'') entries + "\n";
            };
          };
        };
      }
    ];
  };
in
lib.runTests {
  testParseAndFormatChords = {
    expr = {
      zed = formatChord { format = "zed"; } "ctrl+shift+b";
      vscode = formatChord { format = "vscode"; } "super+shift+p";
      neovim = formatChord { format = "neovim"; } "ctrl+up";
      neovimAlt = formatChord { format = "neovim"; } "alt+a";
      umbrielMod = formatChord { format = "umbriel"; } "mod+return";
      hyprlandAltMod = formatChord {
        format = "hyprland";
        modKey = "alt";
      } "mod+shift+e";
      river = formatChord { format = "river"; } "mod+ctrl+left";
      audio = formatChord { format = "niri"; } "audio_up";
      modOrderNormalized = formatChord { format = "zed"; } "shift+ctrl+b";
    };
    expected = {
      zed = "ctrl-shift-b";
      vscode = "meta+shift+p";
      neovim = "<C-Up>";
      neovimAlt = "<A-a>";
      umbrielMod = "Mod+Return";
      hyprlandAltMod = "ALT + SHIFT + E";
      river = {
        mods = "Super+Control";
        key = "Left";
      };
      audio = "XF86AudioRaiseVolume";
      modOrderNormalized = "ctrl-shift-b";
    };
  };

  testInvalidChordsFail = {
    expr = {
      badMod = fails (parseChord "hyper+a");
      badKey = fails (parseChord "ctrl+notakey");
      empty = fails (parseChord "");
    };
    expected = {
      badMod = true;
      badKey = true;
      empty = true;
    };
  };

  testEditorTargets = {
    expr =
      let
        zed = targets.mkZedKeymap { editor = sampleEditor; };
        nvim = targets.mkNeovimLua { editor = sampleEditor; };
        vsc = targets.mkVscodeKeybindings { editor = sampleEditor; };
      in
      {
        zedContexts = map (e: e.context) zed;
        zedHover = (lib.findFirst (e: e.context == "Editor") { } zed).bindings."alt-a";
        zedParaUp = (lib.findFirst (e: e.context == "Editor") { } zed).bindings."ctrl-up";
        nvimHasHover = lib.hasInfix ''"<A-a>", vim.lsp.buf.hover'' nvim;
        nvimHasParaUp = lib.hasInfix ''"<C-Up>", "{"'' nvim;
        vscCount = builtins.length vsc;
      };
    expected = {
      zedContexts = [
        "Workspace"
        "Editor"
      ];
      zedHover = "editor::Hover";
      zedParaUp = "editor::MoveToStartOfParagraph";
      nvimHasHover = true;
      nvimHasParaUp = true;
      vscCount = 4;
    };
  };

  testTerminalAndWmTargets = {
    expr =
      let
        ghostty = targets.mkGhosttyKeybinds { terminal = sampleTerminal; };
        herdr = targets.mkHerdrKeys {
          terminal = sampleTerminal;
          extraGlobal."ctrl+p" = "mod.open:bar";
        };
        umbriel = targets.mkUmbrielKeybinds { wm = sampleWm; };
        niri = targets.mkNiriBinds { wm = sampleWm; };
        hypr = targets.mkHyprlandLuaBinds { wm = sampleWm; };
      in
      {
        ghosttyHasSplit = builtins.elem "alt+n=new_split:right" ghostty;
        herdrExtra = herdr.global."ctrl-p";
        herdrCopy = herdr.terminal."ctrl-shift-c";
        umbrielHasHeader = lib.hasPrefix "[keybinds]\n" umbriel;
        umbrielHasAudio = lib.hasInfix ''"XF86AudioRaiseVolume" = { action = "spawn noctalia msg volume-up 3", allow_when_locked = true }'' umbriel;
        niriHasSpawn = lib.hasInfix ''Mod+Return hotkey-overlay-title="Open Terminal" repeat=false { spawn "foot"; }'' niri;
        hyprHasAudio = lib.hasInfix ''hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up 3"), { locked = true, repeating = true })'' hypr;
      };
    expected = {
      ghosttyHasSplit = true;
      herdrExtra = "mod.open:bar";
      herdrCopy = "terminal.copy";
      umbrielHasHeader = true;
      umbrielHasAudio = true;
      niriHasSpawn = true;
      hyprHasAudio = true;
    };
  };

  testHjemIntegration = {
    expr = {
      zedAutoEnabled = hjemEval.config.chord.targets.zed.enable;
      zedHasKeymap = builtins.length hjemEval.config.rum.programs.zed.keymap == 2;
      ghosttyAutoEnabled = hjemEval.config.chord.targets.ghostty.enable;
      ghosttyHasSplit = builtins.elem "alt+n=new_split:right" hjemEval.config.rum.programs.ghostty.settings.keybind;
      umbrielWritten = hjemEval.config.xdg.config.files ? "umbriel/chord.toml";
      herdrWritten = hjemEval.config.xdg.config.files."herdr-app/keys.json".type == "copy";
      helixCustomTarget =
        lib.hasInfix ''"A-a" = "hover"''
          hjemEval.config.xdg.config.files."helix/chord.toml".text;
      spliceExposed = hjemEval.config.splice.vars ? chord;
    };
    expected = {
      zedAutoEnabled = true;
      zedHasKeymap = true;
      ghosttyAutoEnabled = true;
      ghosttyHasSplit = true;
      umbrielWritten = true;
      herdrWritten = true;
      helixCustomTarget = true;
      spliceExposed = true;
    };
  };
}
