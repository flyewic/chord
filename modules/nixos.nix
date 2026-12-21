# NixOS module for chord: forwards system `chord` definitions into Hjem and/or Home Manager.
{ chordLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.chord;
  hjemModule = import ./hjem.nix { inherit chordLib; };
  homeManagerModule = import ./home-manager.nix { inherit chordLib; };

  hasHjem = options ? hjem && options.hjem ? extraModules;
  hasHomeManager = options ? home-manager && options.home-manager ? sharedModules;
  hasSplice = options ? splice && options.splice ? vars;

  forwardAttrs = attrs: lib.mapAttrs (_: lib.mkDefault) attrs;

  forwardedChordModule = {
    chord = {
      enable = lib.mkDefault cfg.enable;
    }
    // lib.optionalAttrs cfg.enable {
      autoEnable = lib.mkDefault cfg.autoEnable;
      modKey = lib.mkDefault cfg.modKey;
      editor = forwardAttrs cfg.editor;
      terminal = forwardAttrs cfg.terminal;
      wm = (forwardAttrs (builtins.removeAttrs cfg.wm [ "exec" ])) // {
        exec = lib.mkDefault cfg.wm.exec;
      };
      customTargets = forwardAttrs cfg.customTargets;
    };
  };
in
{
  key = "chord-nixos";
  imports = [ (import ./shared.nix { inherit chordLib; }) ];

  options.chord = {
    hjemIntegration.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically inject `chord.hjemModules.default` and forward system `chord` settings into `hjem.extraModules` when Hjem is loaded.";
    };

    homeManagerIntegration.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically inject `chord.homeManagerModules.default` and forward system `chord` settings into `home-manager.sharedModules` when Home Manager is loaded.";
    };

    targets.splice.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hasSplice;
      description = "Expose `config.chord.vars` as `splice.vars.chord` when `nix-splice` is loaded on NixOS.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasSplice {
      splice.vars.chord = lib.mkIf (cfg.enable && cfg.targets.splice.enable) (lib.mkDefault cfg.vars);
    })

    (lib.optionalAttrs hasHjem {
      hjem.extraModules = lib.mkIf cfg.hjemIntegration.enable [
        hjemModule
        forwardedChordModule
      ];
    })

    (lib.optionalAttrs hasHomeManager {
      home-manager.sharedModules = lib.mkIf cfg.homeManagerIntegration.enable [
        homeManagerModule
        forwardedChordModule
      ];
    })
  ];
}
