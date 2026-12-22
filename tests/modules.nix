{
  lib,
  pkgs,
  self,
  fixtures,
}:
let
  inherit (fixtures) sampleEditor sampleTerminal sampleWm;

  hjemMockOptions = {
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
  };

  hmMockOptions = {
    options = {
      assertions = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
      };
      programs = {
        zed-editor = {
          enable = lib.mkEnableOption "zed-editor";
          userKeymaps = lib.mkOption {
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
          keybindings = lib.mkOption {
            type = lib.types.attrsOf lib.types.str;
            default = { };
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
      wayland.windowManager = {
        hyprland = {
          enable = lib.mkEnableOption "hyprland";
          settings = {
            bind = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
            };
            bindl = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
            };
            binde = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
            };
            bindel = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
            };
          };
        };
        sway = {
          enable = lib.mkEnableOption "sway";
          extraConfig = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
        };
      };
      xdg.configFile = lib.mkOption {
        type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
        default = { };
      };
      home.file = lib.mkOption {
        type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
        default = { };
      };
      splice.vars = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
      };
    };
  };

  hjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      self.hjemModules.default
      hjemMockOptions
      {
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
          targets = {
            umbriel.enable = true;
            river.enable = true;
            zellij.enable = true;
            herdr = {
              enable = true;
              extraGlobal."ctrl+p" = "mod.open:bar";
            };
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
      }
    ];
  };

  hmEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      self.homeManagerModules.default
      hmMockOptions
      {
        programs = {
          zed-editor = {
            enable = true;
            userKeymaps = [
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
        wayland.windowManager = {
          hyprland.enable = true;
          sway.enable = true;
        };
        splice.vars.chord.extra = "kept";
        chord = {
          enable = true;
          editor = sampleEditor;
          terminal = sampleTerminal;
          wm = sampleWm;
          targets = {
            vscode.enable = true;
            herdr.enable = true;
            zellij.enable = true;
            umbriel.enable = true;
            river.enable = true;
          };
          customTargets.homeDot = {
            homeFile = ".custom-chord";
            render = { modKey, ... }: "mod=${modKey}\n";
          };
        };
      }
    ];
  };

  nixosEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      self.nixosModules.default
      {
        options = {
          assertions = lib.mkOption {
            type = lib.types.listOf lib.types.anything;
            default = [ ];
          };
          splice.vars = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
          hjem.extraModules = lib.mkOption {
            type = lib.types.listOf lib.types.raw;
            default = [ ];
          };
          home-manager.sharedModules = lib.mkOption {
            type = lib.types.listOf lib.types.raw;
            default = [ ];
          };
        };
        config = {
          chord = {
            enable = true;
            modKey = "alt";
            editor = sampleEditor;
            terminal = sampleTerminal;
            wm = sampleWm;
          };
        };
      }
    ];
  };

  forwardedHjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = nixosEval.config.hjem.extraModules ++ [
      hjemMockOptions
      {
        chord = {
          editor.hover = "ctrl+k";
          wm.exec = [
            {
              key = "mod+w";
              cmd = [ "browser" ];
            }
          ];
        };
      }
    ];
  };

  forwardedHmEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = nixosEval.config.home-manager.sharedModules ++ [
      hmMockOptions
    ];
  };
in
{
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

  testHomeManagerIntegration = {
    expr = {
      zedUserOverrideLast =
        (lib.last hmEval.config.programs.zed-editor.userKeymaps).bindings."alt-a" == "user::Override";
      helixAutoEnabled = hmEval.config.chord.targets.helix.enable;
      kittyKeybinding = hmEval.config.programs.kitty.keybindings."alt+n";
      hyprlandAutoEnabled = hmEval.config.chord.targets.hyprland.enable;
      hyprlandHasBindel = builtins.length hmEval.config.wayland.windowManager.hyprland.settings.bindel;
      swayAutoEnabled = hmEval.config.chord.targets.sway.enable;
      swayHasAudio = lib.hasInfix "bindsym --locked XF86AudioRaiseVolume" hmEval.config.wayland.windowManager.sway.extraConfig;
      vscodeWritten = hmEval.config.xdg.configFile ? "Code/User/keybindings.json";
      herdrSymlinkOnly =
        hmEval.config.xdg.configFile."herdr-app/keys.json" ? source
        && !(hmEval.config.xdg.configFile."herdr-app/keys.json" ? type);
      customHomeFileWritten = hmEval.config.home.file.".custom-chord".text == "mod=super\n";
      spliceKeptBoth =
        hmEval.config.splice.vars.chord.extra == "kept" && hmEval.config.splice.vars.chord ? niriBinds;
      assertionsPass = lib.all (a: a.assertion) hmEval.config.assertions;
    };
    expected = {
      zedUserOverrideLast = true;
      helixAutoEnabled = true;
      kittyKeybinding = "launch --location=vsplit";
      hyprlandAutoEnabled = true;
      hyprlandHasBindel = 1;
      swayAutoEnabled = true;
      swayHasAudio = true;
      vscodeWritten = true;
      herdrSymlinkOnly = true;
      customHomeFileWritten = true;
      spliceKeptBoth = true;
      assertionsPass = true;
    };
  };

  testNixosForwardingIntegration = {
    expr = {
      nixosSpliceModKey = nixosEval.config.splice.vars.chord.modKey;
      hjemModulesCount = builtins.length nixosEval.config.hjem.extraModules;
      hmModulesCount = builtins.length nixosEval.config.home-manager.sharedModules;
      hjemForwardedModKey = forwardedHjemEval.config.chord.modKey;
      hjemForwardedParagraphUp = forwardedHjemEval.config.chord.editor.paragraphUp;
      hjemUserOverrideWins = forwardedHjemEval.config.chord.editor.hover;
      hjemExecMergedCount = builtins.length forwardedHjemEval.config.chord.wm.exec;
      hmForwardedEnabled = forwardedHmEval.config.chord.enable;
      hmForwardedModKey = forwardedHmEval.config.chord.modKey;
      hmForwardedParagraphUp = forwardedHmEval.config.chord.editor.paragraphUp;
    };
    expected = {
      nixosSpliceModKey = "alt";
      hjemModulesCount = 2;
      hmModulesCount = 2;
      hjemForwardedModKey = "alt";
      hjemForwardedParagraphUp = "ctrl+up";
      hjemUserOverrideWins = "ctrl+k";
      hjemExecMergedCount = 4;
      hmForwardedEnabled = true;
      hmForwardedModKey = "alt";
      hmForwardedParagraphUp = "ctrl+up";
    };
  };
}
