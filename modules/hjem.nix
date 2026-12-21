# Hjem module for chord.
{ chordLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.chord;
  json = pkgs.formats.json { };

  hasRumZed = options ? rum && options.rum ? programs && options.rum.programs ? zed;
  rumZedEnabled = hasRumZed && config.rum.programs.zed.enable;

  hasRumGhostty = options ? rum && options.rum ? programs && options.rum.programs ? ghostty;
  rumGhosttyEnabled = hasRumGhostty && config.rum.programs.ghostty.enable;

  hasSplice = options ? splice && options.splice ? vars;

  zedKeymap = chordLib.targets.mkZedKeymap {
    inherit (cfg) editor modKey;
    extraBindings = cfg.targets.zed.extraBindings;
  };

  ghosttyKeybinds = chordLib.targets.mkGhosttyKeybinds {
    inherit (cfg) terminal modKey;
    extraBindings = cfg.targets.ghostty.extraBindings;
  };

  vscodeKeybindings = chordLib.targets.mkVscodeKeybindings {
    inherit (cfg) editor modKey;
    extraBindings = cfg.targets.vscode.extraBindings;
  };

  herdrKeys = chordLib.targets.mkHerdrKeys {
    inherit (cfg) terminal modKey;
    inherit (cfg.targets.herdr) extraGlobal extraTerminal;
  };

  umbrielToml = chordLib.targets.mkUmbrielKeybinds {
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
      inherit lib chordLib;
    };

  enabledCustom = lib.filterAttrs (_: t: t.enable) cfg.customTargets;

  customXdgFiles = lib.mapAttrs' (
    _: t:
    lib.nameValuePair t.xdgConfigFile (
      {
        text = renderCustom t;
      }
      // lib.optionalAttrs t.mutable {
        type = "copy";
        permissions = "0644";
      }
    )
  ) (lib.filterAttrs (_: t: t.xdgConfigFile != null) enabledCustom);

  customHomeFiles = lib.mapAttrs' (
    _: t:
    lib.nameValuePair t.homeFile (
      {
        text = renderCustom t;
      }
      // lib.optionalAttrs t.mutable {
        type = "copy";
        permissions = "0644";
      }
    )
  ) (lib.filterAttrs (_: t: t.homeFile != null) enabledCustom);
in
{
  key = "chord-hjem";
  imports = [ (import ./shared.nix { inherit chordLib; }) ];

  options.chord.targets = {
    zed = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && rumZedEnabled;
        description = "Project `chord.editor` into `rum.programs.zed.keymap`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Additional native Zed keymap entries appended after chord bindings.";
      };
    };

    ghostty = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && rumGhosttyEnabled;
        description = "Project `chord.terminal` into `rum.programs.ghostty.settings.keybind`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Additional native Ghostty keybind strings.";
      };
    };

    vscode = {
      enable = lib.mkEnableOption "projecting `chord.editor` into `$XDG_CONFIG_HOME/Code/User/keybindings.json`";
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Additional native VS Code keybinding entries.";
      };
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

    umbriel = {
      enable = lib.mkEnableOption "projecting `chord.wm` into `$XDG_CONFIG_HOME/umbriel/chord.toml`";
    };

    splice.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hasSplice;
      description = "Expose `config.chord.vars` as `splice.vars.chord` when `nix-splice` is loaded.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasRumZed {
      rum.programs.zed.keymap = lib.mkIf (
        cfg.enable && cfg.targets.zed.enable && zedKeymap != [ ]
      ) zedKeymap;
    })

    (lib.optionalAttrs hasRumGhostty {
      rum.programs.ghostty.settings.keybind = lib.mkIf (
        cfg.enable && cfg.targets.ghostty.enable && ghosttyKeybinds != [ ]
      ) ghosttyKeybinds;
    })

    (lib.mkIf (cfg.enable && cfg.targets.vscode.enable && vscodeKeybindings != [ ]) {
      xdg.config.files."Code/User/keybindings.json" = {
        type = "copy";
        permissions = "0644";
        source = json.generate "vscode-keybindings.json" vscodeKeybindings;
      };
    })

    (lib.mkIf (cfg.enable && cfg.targets.herdr.enable) {
      xdg.config.files."herdr-app/keys.json" = {
        type = "copy";
        permissions = "0644";
        source = json.generate "herdr-keys.json" herdrKeys;
      };
    })

    (lib.mkIf (cfg.enable && cfg.targets.umbriel.enable && umbrielToml != "") {
      xdg.config.files."umbriel/chord.toml".text = umbrielToml;
    })

    (lib.mkIf (cfg.enable && customXdgFiles != { }) {
      xdg.config.files = customXdgFiles;
    })

    (lib.optionalAttrs (options ? files) {
      files = lib.mkIf (cfg.enable && customHomeFiles != { }) customHomeFiles;
    })

    (lib.optionalAttrs hasSplice {
      splice.vars.chord = lib.mkIf (cfg.enable && cfg.targets.splice.enable) (lib.mkDefault cfg.vars);
    })
  ];
}
