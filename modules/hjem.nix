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

  hasRumProg =
    name:
    options ? rum
    && options.rum ? programs
    && options.rum.programs ? ${name}
    && options.rum.programs.${name} ? enable;

  rumEnabled = name: hasRumProg name && config.rum.programs.${name}.enable;
  hasSplice = options ? splice && options.splice ? vars;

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

  kittyMaps = chordLib.targets.mkKittyMapList {
    inherit (cfg) terminal modKey;
    inherit (cfg.targets.kitty) extraBindings;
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
        default = cfg.autoEnable && rumEnabled "zed";
        description = "Project `chord.editor` into `rum.programs.zed.keymap`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Additional native Zed keymap entries appended after chord bindings.";
      };
    };

    helix = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && rumEnabled "helix";
        description = "Project `chord.editor` into `rum.programs.helix.settings.keys`.";
      };
      extraNormal = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional Helix normal-mode bindings.";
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

    ghostty = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && rumEnabled "ghostty";
        description = "Project `chord.terminal` into `rum.programs.ghostty.settings.keybind`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Additional native Ghostty keybind strings.";
      };
    };

    kitty = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && rumEnabled "kitty";
        description = "Project `chord.terminal` into `rum.programs.kitty.settings.map`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Additional Kitty `chord = action` bindings.";
      };
    };

    alacritty = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && rumEnabled "alacritty";
        description = "Project `chord.terminal` into `rum.programs.alacritty.settings.keyboard.bindings`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Additional Alacritty keyboard binding tables.";
      };
    };

    foot = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && rumEnabled "foot";
        description = "Project `chord.terminal` into `rum.programs.foot.settings.key-bindings`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Additional Foot `action = chord` bindings.";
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

    zellij = {
      enable = lib.mkEnableOption "projecting `chord.terminal` into `$XDG_CONFIG_HOME/zellij/chord.kdl`";
    };

    umbriel = {
      enable = lib.mkEnableOption "projecting `chord.wm` into `$XDG_CONFIG_HOME/umbriel/chord.toml`";
    };

    river = {
      enable = lib.mkEnableOption "projecting `chord.wm` into `$XDG_CONFIG_HOME/river/chord.sh`";
    };

    splice.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hasSplice;
      description = "Expose `config.chord.vars` as `splice.vars.chord` when `nix-splice` is loaded.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (hasRumProg "zed") {
      rum.programs.zed.keymap = lib.mkIf (cfg.enable && cfg.targets.zed.enable && zedKeymap != [ ]) (
        lib.mkBefore zedKeymap
      );
    })

    (lib.optionalAttrs (hasRumProg "helix") {
      rum.programs.helix.settings.keys = lib.mkIf (
        cfg.enable && cfg.targets.helix.enable && helixKeys != { }
      ) (lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) helixKeys);
    })

    (lib.optionalAttrs (hasRumProg "ghostty") {
      rum.programs.ghostty.settings.keybind = lib.mkIf (
        cfg.enable && cfg.targets.ghostty.enable && ghosttyKeybinds != [ ]
      ) (lib.mkBefore ghosttyKeybinds);
    })

    (lib.optionalAttrs (hasRumProg "kitty") {
      rum.programs.kitty.settings.map = lib.mkIf (
        cfg.enable && cfg.targets.kitty.enable && kittyMaps != [ ]
      ) (lib.mkBefore kittyMaps);
    })

    (lib.optionalAttrs (hasRumProg "alacritty") {
      rum.programs.alacritty.settings.keyboard.bindings = lib.mkIf (
        cfg.enable && cfg.targets.alacritty.enable && alacrittyKeybinds != [ ]
      ) (lib.mkBefore alacrittyKeybinds);
    })

    (lib.optionalAttrs (hasRumProg "foot") {
      rum.programs.foot.settings.key-bindings = lib.mkIf (
        cfg.enable && cfg.targets.foot.enable && footKeybinds != { }
      ) (lib.mapAttrs (_: lib.mkDefault) footKeybinds);
    })

    (lib.mkIf (cfg.enable && cfg.targets.vscode.enable && vscodeKeybindings != [ ]) {
      xdg.config.files."Code/User/keybindings.json" = lib.mkDefault {
        type = "copy";
        permissions = "0644";
        source = json.generate "vscode-keybindings.json" vscodeKeybindings;
      };
    })

    (lib.mkIf (cfg.enable && cfg.targets.herdr.enable && herdrNonEmpty) {
      xdg.config.files."herdr-app/keys.json" = lib.mkDefault {
        type = "copy";
        permissions = "0644";
        source = json.generate "herdr-keys.json" herdrKeys;
      };
    })

    (lib.mkIf (cfg.enable && cfg.targets.zellij.enable && zellijKdl != "") {
      xdg.config.files."zellij/chord.kdl".text = lib.mkDefault zellijKdl;
    })

    (lib.mkIf (cfg.enable && cfg.targets.umbriel.enable && umbrielToml != "") {
      xdg.config.files."umbriel/chord.toml".text = lib.mkDefault umbrielToml;
    })

    (lib.mkIf (cfg.enable && cfg.targets.river.enable && riverSh != "") {
      xdg.config.files."river/chord.sh".text = lib.mkDefault (riverSh + "\n");
    })

    (lib.mkIf (cfg.enable && customXdgFiles != { }) {
      xdg.config.files = customXdgFiles;
    })

    (lib.optionalAttrs (options ? files) {
      files = lib.mkIf (cfg.enable && customHomeFiles != { }) customHomeFiles;
    })

    (lib.optionalAttrs hasSplice {
      splice.vars.chord = lib.mkIf (cfg.enable && cfg.targets.splice.enable) (
        lib.mapAttrs (_: lib.mkDefault) cfg.vars
      );
    })
  ];
}
