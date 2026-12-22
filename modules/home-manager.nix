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
  userHelpers = import ./_user.nix { inherit chordLib; };
  user = userHelpers.mkUser {
    inherit cfg lib pkgs;
    supportsMutable = false;
  };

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

  kittyKeybinds = chordLib.targets.mkKittyKeybinds {
    inherit (cfg) terminal modKey;
    inherit (cfg.targets.kitty) extraBindings;
  };

  hyprlandBinds = chordLib.targets.mkHyprlandBinds {
    inherit (cfg) wm modKey;
  };

  swayBinds = chordLib.targets.mkSwayBinds {
    inherit (cfg) wm modKey;
  };
in
{
  key = "chord-home-manager";
  imports = [ (import ./shared.nix { inherit chordLib; }) ];

  options.chord.targets = lib.recursiveUpdate (userHelpers.targetOptions lib) {
    zed.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmEnabled "zed-editor";
      description = "Project `chord.editor` into `programs.zed-editor.userKeymaps`.";
    };

    helix.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmEnabled "helix";
      description = "Project `chord.editor` into `programs.helix.settings.keys`.";
    };

    ghostty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmEnabled "ghostty";
      description = "Project `chord.terminal` into `programs.ghostty.settings.keybind`.";
    };

    kitty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmEnabled "kitty";
      description = "Project `chord.terminal` into `programs.kitty.keybindings`.";
    };

    alacritty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmEnabled "alacritty";
      description = "Project `chord.terminal` into `programs.alacritty.settings.keyboard.bindings`.";
    };

    foot.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmEnabled "foot";
      description = "Project `chord.terminal` into `programs.foot.settings.key-bindings`.";
    };

    hyprland.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmWmEnabled "hyprland";
      description = "Project `chord.wm` into `wayland.windowManager.hyprland.settings`.";
    };

    sway.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hmWmEnabled "sway";
      description = "Project `chord.wm` into `wayland.windowManager.sway.extraConfig`.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (hasHmProg "zed-editor") {
      programs.zed-editor.userKeymaps = lib.mkIf (
        cfg.enable && cfg.targets.zed.enable && user.zedKeymap != [ ]
      ) (lib.mkBefore user.zedKeymap);
    })

    (lib.optionalAttrs (hasHmProg "helix") {
      programs.helix.settings.keys = lib.mkIf (
        cfg.enable && cfg.targets.helix.enable && user.helixKeys != { }
      ) (lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) user.helixKeys);
    })

    (lib.optionalAttrs (hasHmProg "ghostty") {
      programs.ghostty.settings.keybind = lib.mkIf (
        cfg.enable && cfg.targets.ghostty.enable && user.ghosttyKeybinds != [ ]
      ) (lib.mkBefore user.ghosttyKeybinds);
    })

    (lib.optionalAttrs (hasHmProg "kitty") {
      programs.kitty.keybindings = lib.mkIf (
        cfg.enable && cfg.targets.kitty.enable && kittyKeybinds != { }
      ) (lib.mapAttrs (_: lib.mkDefault) kittyKeybinds);
    })

    (lib.optionalAttrs (hasHmProg "alacritty") {
      programs.alacritty.settings.keyboard.bindings = lib.mkIf (
        cfg.enable && cfg.targets.alacritty.enable && user.alacrittyKeybinds != [ ]
      ) (lib.mkBefore user.alacrittyKeybinds);
    })

    (lib.optionalAttrs (hasHmProg "foot") {
      programs.foot.settings.key-bindings = lib.mkIf (
        cfg.enable && cfg.targets.foot.enable && user.footKeybinds != { }
      ) (lib.mapAttrs (_: lib.mkDefault) user.footKeybinds);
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

    { xdg.configFile = user.xdgFiles; }

    (lib.mkIf (cfg.enable && user.customHomeFiles != { }) {
      home.file = user.customHomeFiles;
    })
  ];
}
