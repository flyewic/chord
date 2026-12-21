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

  # Priority 1100 sits between `lib.mkDefault` (1000) and `lib.mkOptionDefault` (1500),
  # so NixOS-forwarded values beat shared option defaults while yielding cleanly to
  # both `lib.mkDefault` and normal definitions in Hjem/Home Manager.
  mkForward = lib.mkOverride 1100;
  forwardNonNull = attrs: lib.mapAttrs (_: mkForward) (lib.filterAttrs (_: v: v != null) attrs);

  forwardedChordModule = {
    chord = {
      enable = mkForward cfg.enable;
      autoEnable = mkForward cfg.autoEnable;
      modKey = mkForward cfg.modKey;
      editor = forwardNonNull cfg.editor;
      terminal = forwardNonNull cfg.terminal;
      wm =
        (forwardNonNull (builtins.removeAttrs cfg.wm [ "exec" ]))
        // lib.optionalAttrs (cfg.wm.exec != [ ]) {
          exec = lib.mkBefore cfg.wm.exec;
        };
      customTargets = lib.mapAttrs (
        _: t:
        lib.mapAttrs (_: mkForward) {
          inherit (t)
            enable
            xdgConfigFile
            homeFile
            mutable
            render
            ;
        }
      ) cfg.customTargets;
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
      splice.vars.chord = lib.mkIf (cfg.enable && cfg.targets.splice.enable) (
        lib.mapAttrs (_: lib.mkDefault) cfg.vars
      );
    })

    (lib.optionalAttrs hasHjem {
      hjem.extraModules = lib.mkIf cfg.hjemIntegration.enable (
        [ hjemModule ] ++ lib.optional cfg.enable forwardedChordModule
      );
    })

    (lib.optionalAttrs hasHomeManager {
      home-manager.sharedModules = lib.mkIf cfg.homeManagerIntegration.enable (
        [ homeManagerModule ] ++ lib.optional cfg.enable forwardedChordModule
      );
    })
  ];
}
