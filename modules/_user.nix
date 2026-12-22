# Shared user-module helpers for Home Manager and Hjem.
{ chordLib }:
{
  targetOptions = lib: {
    zed.extraBindings = lib.mkOption {
      type = lib.types.listOf lib.types.anything;
      default = [ ];
      description = "Additional native Zed keymap entries.";
    };

    helix.extraNormal = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = "Additional Helix normal-mode bindings.";
    };

    vscode = {
      enable = lib.mkEnableOption "projecting `chord.editor` into `$XDG_CONFIG_HOME/Code/User/keybindings.json`";
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Additional native VS Code keybinding entries.";
      };
    };

    ghostty.extraBindings = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Additional native Ghostty keybind strings.";
    };

    kitty.extraBindings = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Additional Kitty `chord = action` bindings.";
    };

    alacritty.extraBindings = lib.mkOption {
      type = lib.types.listOf lib.types.anything;
      default = [ ];
      description = "Additional Alacritty keyboard binding tables.";
    };

    foot.extraBindings = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Additional Foot `action = chord` bindings.";
    };

    herdr = {
      enable = lib.mkEnableOption "projecting `chord.terminal` into `$XDG_CONFIG_HOME/herdr-app/keys.json`";
      extraGlobal = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Additional canonical-chord -> herdr global action entries.";
      };
      extraTerminal = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Additional canonical-chord -> herdr terminal action entries.";
      };
    };

    zellij.enable = lib.mkEnableOption "projecting `chord.terminal` into `$XDG_CONFIG_HOME/zellij/chord.kdl`";

    umbriel.enable = lib.mkEnableOption "projecting `chord.wm` into `$XDG_CONFIG_HOME/umbriel/chord.toml`";

    river.enable = lib.mkEnableOption "projecting `chord.wm` into `$XDG_CONFIG_HOME/river/chord.sh`";
  };

  mkUser =
    {
      cfg,
      lib,
      pkgs,
      supportsMutable ? false,
    }:
    let
      json = pkgs.formats.json { };

      zedKeymap = chordLib.targets.mkZedKeymap {
        inherit (cfg) editor modKey;
        inherit (cfg.targets.zed) extraBindings;
      };

      helixKeys = chordLib.targets.mkHelixKeys {
        inherit (cfg) editor modKey;
        inherit (cfg.targets.helix) extraNormal;
      };

      vscodeKeybindings = chordLib.targets.mkVscodeKeybindings {
        inherit (cfg) editor modKey;
        inherit (cfg.targets.vscode) extraBindings;
      };

      ghosttyKeybinds = chordLib.targets.mkGhosttyKeybinds {
        inherit (cfg) terminal modKey;
        inherit (cfg.targets.ghostty) extraBindings;
      };

      alacrittyKeybinds = chordLib.targets.mkAlacrittyKeybinds {
        inherit (cfg) terminal modKey;
        inherit (cfg.targets.alacritty) extraBindings;
      };

      footKeybinds = chordLib.targets.mkFootKeybinds {
        inherit (cfg) terminal modKey;
        inherit (cfg.targets.foot) extraBindings;
      };

      herdrKeys = chordLib.targets.mkHerdrKeys {
        inherit (cfg) terminal modKey;
        inherit (cfg.targets.herdr) extraGlobal extraTerminal;
      };
      herdrNonEmpty = herdrKeys.global != { } || herdrKeys.terminal != { };

      zellijKdl = chordLib.targets.mkZellijKdl {
        inherit (cfg) terminal modKey;
      };

      umbrielToml = chordLib.targets.mkUmbrielKeybinds {
        inherit (cfg) wm modKey;
      };

      riverSh = chordLib.targets.mkRiverctlBinds {
        inherit (cfg) wm modKey;
      };

      renderCustom =
        t:
        t.render {
          inherit (cfg)
            editor
            terminal
            wm
            modKey
            ;
          inherit lib pkgs chordLib;
        };

      enabledCustom = lib.filterAttrs (_: t: t.enable) cfg.customTargets;

      mkCustomEntry =
        t:
        {
          text = renderCustom t;
        }
        // lib.optionalAttrs (supportsMutable && t.mutable) {
          type = "copy";
          permissions = "0644";
        };

      customXdgFiles = lib.mapAttrs' (_: t: lib.nameValuePair t.xdgConfigFile (mkCustomEntry t)) (
        lib.filterAttrs (_: t: t.xdgConfigFile != null) enabledCustom
      );

      customHomeFiles = lib.mapAttrs' (_: t: lib.nameValuePair t.homeFile (mkCustomEntry t)) (
        lib.filterAttrs (_: t: t.homeFile != null) enabledCustom
      );

      mkJsonFile =
        name: value:
        if supportsMutable then
          lib.mkDefault {
            type = "copy";
            permissions = "0644";
            source = json.generate name value;
          }
        else
          {
            source = lib.mkDefault (json.generate name value);
          };

      xdgFiles = lib.mkMerge [
        (lib.mkIf (cfg.enable && cfg.targets.vscode.enable && vscodeKeybindings != [ ]) {
          "Code/User/keybindings.json" = mkJsonFile "vscode-keybindings.json" vscodeKeybindings;
        })
        (lib.mkIf (cfg.enable && cfg.targets.herdr.enable && herdrNonEmpty) {
          "herdr-app/keys.json" = mkJsonFile "herdr-keys.json" herdrKeys;
        })
        (lib.mkIf (cfg.enable && cfg.targets.zellij.enable && zellijKdl != "") {
          "zellij/chord.kdl".text = lib.mkDefault zellijKdl;
        })
        (lib.mkIf (cfg.enable && cfg.targets.umbriel.enable && umbrielToml != "") {
          "umbriel/chord.toml".text = lib.mkDefault umbrielToml;
        })
        (lib.mkIf (cfg.enable && cfg.targets.river.enable && riverSh != "") {
          "river/chord.sh".text = lib.mkDefault (riverSh + "\n");
        })
        (lib.mkIf (cfg.enable && customXdgFiles != { }) customXdgFiles)
      ];
    in
    {
      inherit
        zedKeymap
        helixKeys
        vscodeKeybindings
        ghosttyKeybinds
        alacrittyKeybinds
        footKeybinds
        herdrKeys
        herdrNonEmpty
        zellijKdl
        umbrielToml
        riverSh
        customHomeFiles
        xdgFiles
        ;
    };
}
