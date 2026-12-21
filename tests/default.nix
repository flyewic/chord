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
    tabPrev = "alt+bracketleft";
    zoomIn = "ctrl+plus";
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
    workspaceNext = "mod+u";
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
      {
        key = "mod+shift+s";
        cmd = [
          "sh"
          "-c"
          "echo hello world"
        ];
      }
    ];
  };

  hjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      self.hjemModules.default
      {
        options = {
          assertions = lib.mkOption {
            type = lib.types.listOf lib.types.anything;
            default = [ ];
          };
          rum.programs = {
            zed = {
              enable = lib.mkEnableOption "zed";
              keymap = lib.mkOption {
                type = lib.types.listOf lib.types.anything;
                default = [ ];
              };
            };
            helix = {
              enable = lib.mkEnableOption "helix";
              settings.keys = lib.mkOption {
                type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
                default = { };
              };
            };
            ghostty = {
              enable = lib.mkEnableOption "ghostty";
              settings.keybind = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
              };
            };
            kitty = {
              enable = lib.mkEnableOption "kitty";
              settings.map = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
              };
            };
            alacritty = {
              enable = lib.mkEnableOption "alacritty";
              settings.keyboard.bindings = lib.mkOption {
                type = lib.types.listOf lib.types.anything;
                default = [ ];
              };
            };
            foot = {
              enable = lib.mkEnableOption "foot";
              settings.key-bindings = lib.mkOption {
                type = lib.types.attrsOf lib.types.str;
                default = { };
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
          rum.programs = {
            zed = {
              enable = true;
              # User entry must land AFTER chord's `mkBefore` entries.
              keymap = [
                {
                  context = "Editor";
                  bindings."alt-a" = "user::Override";
                }
              ];
            };
            helix.enable = true;
            ghostty.enable = true;
            kitty.enable = true;
            alacritty.enable = true;
            foot.enable = true;
          };
          # Extending `splice.vars.chord` must NOT wipe chord's generated vars.
          splice.vars.chord.extra = "kept";
          chord = {
            enable = true;
            editor = sampleEditor;
            terminal = sampleTerminal;
            wm = sampleWm;
            targets.umbriel.enable = true;
            targets.river.enable = true;
            targets.zellij.enable = true;
            targets.herdr = {
              enable = true;
              extraGlobal."ctrl+p" = "mod.open:bar";
            };
            customTargets.customApp = {
              xdgConfigFile = "custom-app/chord.toml";
              render =
                {
                  editor,
                  modKey,
                  lib,
                  pkgs,
                  chordLib,
                  ...
                }:
                let
                  fmt = chordLib.mkFormatter {
                    sep = "-";
                    modMap = {
                      ctrl = "C";
                      alt = "A";
                      shift = "S";
                    };
                  } { inherit modKey; };
                  entries = chordLib.expandActions {
                    formatter = fmt;
                    actions = editor;
                    table = {
                      hover = "hover";
                      paragraphUp = "goto_prev_paragraph";
                    };
                  };
                in
                "# pkgs=${pkgs.stdenv.hostPlatform.system}\n"
                + lib.concatMapStringsSep "\n" (e: ''"${e.key}" = "${e.spec}"'') entries
                + "\n";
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
      vscodePrint = formatChord { format = "vscode"; } "print";
      neovim = formatChord { format = "neovim"; } "ctrl+up";
      neovimAlt = formatChord { format = "neovim"; } "alt+a";
      neovimPlainPunct = formatChord { format = "neovim"; } "comma";
      ghosttyBracket = formatChord { format = "ghostty"; } "alt+bracketleft";
      footCopy = formatChord { format = "foot"; } "ctrl+shift+c";
      alacrittyCopy = formatChord { format = "alacritty"; } "ctrl+shift+c";
      alacrittyEnter = formatChord { format = "alacritty"; } "return";
      alacrittyPlus = formatChord { format = "alacritty"; } "ctrl+plus";
      helixMinus = formatChord { format = "helix"; } "ctrl+minus";
      helixF2 = formatChord { format = "helix"; } "shift+f2";
      herdrQuestion = formatChord { format = "herdr"; } "ctrl+shift+question";
      umbrielModSuperDedup = formatChord { format = "umbriel"; } "mod+super+a";
      zellijSplit = formatChord { format = "zellij"; } "alt+n";
      umbrielMod = formatChord { format = "umbriel"; } "mod+return";
      hyprlandAltMod = formatChord {
        format = "hyprland";
        modKey = "alt";
      } "mod+shift+e";
      dedupModSuper = formatChord { format = "zed"; } "mod+super+a";
      river = formatChord { format = "river"; } "mod+ctrl+left";
      audio = formatChord { format = "niri"; } "audio_up";
      modOrderNormalized = formatChord { format = "zed"; } "shift+ctrl+b";
    };
    expected = {
      zed = "ctrl-shift-b";
      vscode = "meta+shift+p";
      vscodePrint = "printscreen";
      neovim = "<C-Up>";
      neovimAlt = "<A-a>";
      neovimPlainPunct = ",";
      ghosttyBracket = "alt+bracket_left";
      footCopy = "Control+Shift+c";
      alacrittyCopy = {
        key = "C";
        mods = "Control|Shift";
      };
      alacrittyEnter = {
        key = "Enter";
        mods = "";
      };
      alacrittyPlus = {
        key = "+";
        mods = "Control";
      };
      helixMinus = "C-minus";
      helixF2 = "S-F2";
      herdrQuestion = "ctrl-shift-?";
      umbrielModSuperDedup = "Mod+A";
      zellijSplit = "Alt n";
      umbrielMod = "Mod+Return";
      hyprlandAltMod = "ALT + SHIFT + E";
      dedupModSuper = "super-a";
      river = {
        mods = "Super+Control";
        key = "Left";
      };
      audio = "XF86AudioRaiseVolume";
      modOrderNormalized = "ctrl-shift-b";
    };
  };

  testInvalidChordsAndCollisionsFail = {
    expr = {
      badMod = fails (parseChord "hyper+a");
      badKey = fails (parseChord "ctrl+notakey");
      empty = fails (parseChord "");
      spaces = fails (parseChord "   ");
      dupUmbriel = fails (
        targets.mkUmbrielKeybinds {
          wm = {
            closeWindow = "mod+q";
            quit = "mod+q";
          };
        }
      );
      dupNiriModSuper = fails (
        targets.mkNiriBinds {
          wm = {
            closeWindow = "mod+q";
            quit = "super+q";
          };
        }
      );
      dupFoot = fails (
        targets.mkFootKeybinds {
          terminal = {
            copy = "ctrl+c";
            paste = "ctrl+c";
          };
        }
      );
      emptyExec = fails (
        targets.mkUmbrielKeybinds {
          wm.exec = [
            {
              key = "mod+return";
              cmd = [ ];
            }
          ];
        }
      );
    };
    expected = {
      badMod = true;
      badKey = true;
      empty = true;
      spaces = true;
      dupUmbriel = true;
      dupNiriModSuper = true;
      dupFoot = true;
      emptyExec = true;
    };
  };

  testEditorTargets = {
    expr =
      let
        zed = targets.mkZedKeymap { editor = sampleEditor; };
        nvim = targets.mkNeovimLua { editor = sampleEditor; };
        vsc = targets.mkVscodeKeybindings { editor = sampleEditor; };
        helix = targets.mkHelixKeys { editor = sampleEditor; };
        vscParaUp = lib.findFirst (e: e.key == "ctrl+up") { } vsc;
      in
      {
        zedContexts = map (e: e.context) zed;
        zedHover = (lib.findFirst (e: e.context == "Editor") { } zed).bindings."alt-a";
        zedParaUp = (lib.findFirst (e: e.context == "Editor") { } zed).bindings."ctrl-up";
        nvimHasHover = lib.hasInfix ''"<A-a>", vim.lsp.buf.hover'' nvim;
        nvimHasParaUp = lib.hasInfix ''"<C-Up>", "{"'' nvim;
        vscParaUpArgs = vscParaUp.args.to;
        helixHover = helix.normal."A-a";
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
      vscParaUpArgs = "prevBlankLine";
      helixHover = "hover";
    };
  };

  testTerminalAndWmTargets = {
    expr =
      let
        ghostty = targets.mkGhosttyKeybinds { terminal = sampleTerminal; };
        kitty = targets.mkKittyKeybinds { terminal = sampleTerminal; };
        alacritty = targets.mkAlacrittyKeybinds { terminal = sampleTerminal; };
        foot = targets.mkFootKeybinds { terminal = sampleTerminal; };
        zellij = targets.mkZellijKdl { terminal = sampleTerminal; };
        herdr = targets.mkHerdrKeys {
          terminal = sampleTerminal;
          extraGlobal."ctrl+p" = "mod.open:bar";
        };
        umbriel = targets.mkUmbrielKeybinds { wm = sampleWm; };
        niri = targets.mkNiriBinds { wm = sampleWm; };
        hyprLua = targets.mkHyprlandLuaBinds { wm = sampleWm; };
        hyprConf = targets.mkHyprlandBinds { wm = sampleWm; };
        river = targets.mkRiverctlBinds { wm = sampleWm; };
        sway = targets.mkSwayBinds { wm = sampleWm; };
      in
      {
        ghosttyHasBracket = builtins.elem "alt+bracket_left=previous_tab" ghostty;
        kittySplit = kitty."alt+n";
        alacrittyCount = builtins.length alacritty;
        footCopy = foot.clipboard-copy;
        zellijHasSplit = lib.hasInfix ''bind "Alt n" { NewPane "Right"; }'' zellij;
        herdrExtra = herdr.global."ctrl-p";
        herdrCopy = herdr.terminal."ctrl-shift-c";
        umbrielHasHeader = lib.hasPrefix "[keybinds]\n" umbriel;
        umbrielQuotesCmd = lib.hasInfix "spawn sh -c 'echo hello world'" umbriel;
        niriHasSpawn = lib.hasInfix ''Mod+Return hotkey-overlay-title="Open Terminal" repeat=false { spawn "foot"; }'' niri;
        hyprLuaFocusRepeats = lib.hasInfix ''hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }), { repeating = true })'' hyprLua;
        hyprConfAudioBindel = builtins.length hyprConf.bindel;
        riverHasAudioLocked = lib.hasInfix "riverctl map -repeat locked None XF86AudioRaiseVolume spawn" river;
        riverHasAudioNormal = lib.hasInfix "riverctl map -repeat normal None XF86AudioRaiseVolume spawn" river;
        swayHasAudio = lib.hasInfix "bindsym --locked XF86AudioRaiseVolume exec noctalia msg volume-up 3" sway;
      };
    expected = {
      ghosttyHasBracket = true;
      kittySplit = "launch --location=vsplit";
      alacrittyCount = 3;
      footCopy = "Control+Shift+c";
      zellijHasSplit = true;
      herdrExtra = "mod.open:bar";
      herdrCopy = "terminal.copy";
      umbrielHasHeader = true;
      umbrielQuotesCmd = true;
      niriHasSpawn = true;
      hyprLuaFocusRepeats = true;
      hyprConfAudioBindel = 1;
      riverHasAudioLocked = true;
      riverHasAudioNormal = true;
      swayHasAudio = true;
    };
  };

  testHjemIntegration = {
    expr = {
      zedUserOverrideLast =
        (lib.last hjemEval.config.rum.programs.zed.keymap).bindings."alt-a" == "user::Override";
      helixAutoEnabled = hjemEval.config.chord.targets.helix.enable;
      kittyAutoEnabled = hjemEval.config.chord.targets.kitty.enable;
      alacrittyAutoEnabled = hjemEval.config.chord.targets.alacritty.enable;
      footAutoEnabled = hjemEval.config.chord.targets.foot.enable;
      umbrielWritten = hjemEval.config.xdg.config.files ? "umbriel/chord.toml";
      riverWritten = hjemEval.config.xdg.config.files ? "river/chord.sh";
      zellijWritten = hjemEval.config.xdg.config.files ? "zellij/chord.kdl";
      herdrWritten = hjemEval.config.xdg.config.files."herdr-app/keys.json".type == "copy";
      customTargetHasPkgs =
        lib.hasInfix ''"A-a" = "hover"''
          hjemEval.config.xdg.config.files."custom-app/chord.toml".text;
      spliceKeptBoth =
        hjemEval.config.splice.vars.chord.extra == "kept" && hjemEval.config.splice.vars.chord ? niriBinds;
      assertionsPass = lib.all (a: a.assertion) hjemEval.config.assertions;
    };
    expected = {
      zedUserOverrideLast = true;
      helixAutoEnabled = true;
      kittyAutoEnabled = true;
      alacrittyAutoEnabled = true;
      footAutoEnabled = true;
      umbrielWritten = true;
      riverWritten = true;
      zellijWritten = true;
      herdrWritten = true;
      customTargetHasPkgs = true;
      spliceKeptBoth = true;
      assertionsPass = true;
    };
  };
}
