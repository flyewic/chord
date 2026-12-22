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
  userHelpers = import ./_user.nix { inherit chordLib; };
  user = userHelpers.mkUser {
    inherit cfg lib pkgs;
    supportsMutable = true;
  };

  hasRumProg =
    name:
    options ? rum
    && options.rum ? programs
    && options.rum.programs ? ${name}
    && options.rum.programs.${name} ? enable;

  rumEnabled = name: hasRumProg name && config.rum.programs.${name}.enable;

  kittyMaps = chordLib.targets.mkKittyMapList {
    inherit (cfg) terminal modKey;
    inherit (cfg.targets.kitty) extraBindings;
  };
in
{
  key = "chord-hjem";
  imports = [ (import ./shared.nix { inherit chordLib; }) ];

  options.chord.targets = lib.recursiveUpdate (userHelpers.targetOptions lib) {
    zed.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && rumEnabled "zed";
      description = "Project `chord.editor` into `rum.programs.zed.keymap`.";
    };

    helix.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && rumEnabled "helix";
      description = "Project `chord.editor` into `rum.programs.helix.settings.keys`.";
    };

    ghostty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && rumEnabled "ghostty";
      description = "Project `chord.terminal` into `rum.programs.ghostty.settings.keybind`.";
    };

    kitty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && rumEnabled "kitty";
      description = "Project `chord.terminal` into `rum.programs.kitty.settings.map`.";
    };

    alacritty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && rumEnabled "alacritty";
      description = "Project `chord.terminal` into `rum.programs.alacritty.settings.keyboard.bindings`.";
    };

    foot.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && rumEnabled "foot";
      description = "Project `chord.terminal` into `rum.programs.foot.settings.key-bindings`.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (hasRumProg "zed") {
      rum.programs.zed.keymap = lib.mkIf (cfg.enable && cfg.targets.zed.enable && user.zedKeymap != [ ]) (
        lib.mkBefore user.zedKeymap
      );
    })

    (lib.optionalAttrs (hasRumProg "helix") {
      rum.programs.helix.settings.keys = lib.mkIf (
        cfg.enable && cfg.targets.helix.enable && user.helixKeys != { }
      ) (lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) user.helixKeys);
    })

    (lib.optionalAttrs (hasRumProg "ghostty") {
      rum.programs.ghostty.settings.keybind = lib.mkIf (
        cfg.enable && cfg.targets.ghostty.enable && user.ghosttyKeybinds != [ ]
      ) (lib.mkBefore user.ghosttyKeybinds);
    })

    (lib.optionalAttrs (hasRumProg "kitty") {
      rum.programs.kitty.settings.map = lib.mkIf (
        cfg.enable && cfg.targets.kitty.enable && kittyMaps != [ ]
      ) (lib.mkBefore kittyMaps);
    })

    (lib.optionalAttrs (hasRumProg "alacritty") {
      rum.programs.alacritty.settings.keyboard.bindings = lib.mkIf (
        cfg.enable && cfg.targets.alacritty.enable && user.alacrittyKeybinds != [ ]
      ) (lib.mkBefore user.alacrittyKeybinds);
    })

    (lib.optionalAttrs (hasRumProg "foot") {
      rum.programs.foot.settings.key-bindings = lib.mkIf (
        cfg.enable && cfg.targets.foot.enable && user.footKeybinds != { }
      ) (lib.mapAttrs (_: lib.mkDefault) user.footKeybinds);
    })

    { xdg.config.files = user.xdgFiles; }

    (lib.optionalAttrs (options ? files) {
      files = lib.mkIf (cfg.enable && user.customHomeFiles != { }) user.customHomeFiles;
    })
  ];
}
