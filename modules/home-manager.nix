# Home Manager module for chord.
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

  hasHmProg =
    name: options ? programs && options.programs ? ${name} && options.programs.${name} ? enable;

  hmEnabled = name: hasHmProg name && config.programs.${name}.enable;

  hasHmWm =
    name:
    options ? wayland
    && options.wayland ? windowManager
    && options.wayland.windowManager ? ${name}
    && options.wayland.windowManager.${name} ? enable;

  hmWmEnabled = name: hasHmWm name && config.wayland.windowManager.${name}.enable;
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

  kittyKeybinds = chordLib.targets.mkKittyKeybinds {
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

  hyprlandBinds = chordLib.targets.mkHyprlandBinds {
    inherit (cfg) wm modKey;
  };

  riverSh = chordLib.targets.mkRiverctlBinds {
    inherit (cfg) wm modKey;
  };

  swayBinds = chordLib.targets.mkSwayBinds {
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
    _: t: lib.nameValuePair t.xdgConfigFile { text = renderCustom t; }
  ) (lib.filterAttrs (_: t: t.xdgConfigFile != null) enabledCustom);

  customHomeFiles = lib.mapAttrs' (_: t: lib.nameValuePair t.homeFile { text = renderCustom t; }) (
    lib.filterAttrs (_: t: t.homeFile != null) enabledCustom
  );
in
{
  key = "chord-home-manager";
  imports = [ (import ./shared.nix { inherit chordLib; }) ];

  options.chord.targets = {
    zed = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && hmEnabled "zed-editor";
        description = "Project `chord.editor` into `programs.zed-editor.userKeymaps`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Additional native Zed keymap entries.";
      };
    };

    helix = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && hmEnabled "helix";
        description = "Project `chord.editor` into `programs.helix.settings.keys`.";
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
        default = cfg.autoEnable && hmEnabled "ghostty";
        description = "Project `chord.terminal` into `programs.ghostty.settings.keybind`.";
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
        default = cfg.autoEnable && hmEnabled "kitty";
        description = "Project `chord.terminal` into `programs.kitty.keybindings`.";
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
        default = cfg.autoEnable && hmEnabled "alacritty";
        description = "Project `chord.terminal` into `programs.alacritty.settings.keyboard.bindings`.";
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
        default = cfg.autoEnable && hmEnabled "foot";
        description = "Project `chord.terminal` into `programs.foot.settings.key-bindings`.";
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

    hyprland = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && hmWmEnabled "hyprland";
        description = "Project `chord.wm` into `wayland.windowManager.hyprland.settings`.";
      };
    };

    river = {
      enable = lib.mkEnableOption "projecting `chord.wm` into `$XDG_CONFIG_HOME/river/chord.sh`";
    };

    sway = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && hmWmEnabled "sway";
        description = "Project `chord.wm` into `wayland.windowManager.sway.extraConfig`.";
      };
    };

    splice.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hasSplice;
      description = "Expose `config.chord.vars` as `splice.vars.chord` when `nix-splice` is loaded.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (hasHmProg "zed-editor") {
      programs.zed-editor.userKeymaps = lib.mkIf (
        cfg.enable && cfg.targets.zed.enable && zedKeymap != [ ]
      ) (lib.mkBefore zedKeymap);
    })

    (lib.optionalAttrs (hasHmProg "helix") {
      programs.helix.settings.keys = lib.mkIf (
        cfg.enable && cfg.targets.helix.enable && helixKeys != { }
      ) (lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) helixKeys);
    })

    (lib.optionalAttrs (hasHmProg "ghostty") {
      programs.ghostty.settings.keybind = lib.mkIf (
        cfg.enable && cfg.targets.ghostty.enable && ghosttyKeybinds != [ ]
      ) (lib.mkBefore ghosttyKeybinds);
    })

    (lib.optionalAttrs (hasHmProg "kitty") {
      programs.kitty.keybindings = lib.mkIf (
        cfg.enable && cfg.targets.kitty.enable && kittyKeybinds != { }
      ) (lib.mapAttrs (_: lib.mkDefault) kittyKeybinds);
    })

    (lib.optionalAttrs (hasHmProg "alacritty") {
      programs.alacritty.settings.keyboard.bindings = lib.mkIf (
        cfg.enable && cfg.targets.alacritty.enable && alacrittyKeybinds != [ ]
      ) (lib.mkBefore alacrittyKeybinds);
    })

    (lib.optionalAttrs (hasHmProg "foot") {
      programs.foot.settings.key-bindings = lib.mkIf (
        cfg.enable && cfg.targets.foot.enable && footKeybinds != { }
      ) (lib.mapAttrs (_: lib.mkDefault) footKeybinds);
    })

    (lib.optionalAttrs (hasHmWm "hyprland") {
      wayland.windowManager.hyprland.settings = lib.mkIf (cfg.enable && cfg.targets.hyprland.enable) {
        bind = lib.mkIf (hyprlandBinds.bind != [ ]) (lib.mkBefore hyprlandBinds.bind);
        bindl = lib.mkIf (hyprlandBinds.bindl != [ ]) (lib.mkBefore hyprlandBinds.bindl);
        binde = lib.mkIf (hyprlandBinds.binde != [ ]) (lib.mkBefore hyprlandBinds.binde);
        bindel = lib.mkIf (hyprlandBinds.bindel != [ ]) (lib.mkBefore hyprlandBinds.bindel);
      };
    })

    (lib.optionalAttrs (hasHmWm "sway") {
      wayland.windowManager.sway.extraConfig = lib.mkIf (
        cfg.enable && cfg.targets.sway.enable && swayBinds != ""
      ) (lib.mkBefore swayBinds);
    })

    (lib.mkIf (cfg.enable && cfg.targets.vscode.enable && vscodeKeybindings != [ ]) {
      xdg.configFile."Code/User/keybindings.json".source = lib.mkDefault (
        json.generate "vscode-keybindings.json" vscodeKeybindings
      );
    })

    (lib.mkIf (cfg.enable && cfg.targets.herdr.enable && herdrNonEmpty) {
      xdg.configFile."herdr-app/keys.json".source = lib.mkDefault (
        json.generate "herdr-keys.json" herdrKeys
      );
    })

    (lib.mkIf (cfg.enable && cfg.targets.zellij.enable && zellijKdl != "") {
      xdg.configFile."zellij/chord.kdl".text = lib.mkDefault zellijKdl;
    })

    (lib.mkIf (cfg.enable && cfg.targets.umbriel.enable && umbrielToml != "") {
      xdg.configFile."umbriel/chord.toml".text = lib.mkDefault umbrielToml;
    })

    (lib.mkIf (cfg.enable && cfg.targets.river.enable && riverSh != "") {
      xdg.configFile."river/chord.sh".text = lib.mkDefault (riverSh + "\n");
    })

    (lib.mkIf (cfg.enable && customXdgFiles != { }) {
      xdg.configFile = customXdgFiles;
    })

    (lib.mkIf (cfg.enable && customHomeFiles != { }) {
      home.file = customHomeFiles;
    })

    (lib.optionalAttrs hasSplice {
      splice.vars.chord = lib.mkIf (cfg.enable && cfg.targets.splice.enable) (
        lib.mapAttrs (_: lib.mkDefault) cfg.vars
      );
    })
  ];
}
