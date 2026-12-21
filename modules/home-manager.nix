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

  hasHmZed = options ? programs && options.programs ? zed-editor;
  hmZedEnabled = hasHmZed && config.programs.zed-editor.enable;

  hasHmGhostty = options ? programs && options.programs ? ghostty;
  hmGhosttyEnabled = hasHmGhostty && config.programs.ghostty.enable;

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
        default = cfg.autoEnable && hmZedEnabled;
        description = "Project `chord.editor` into `programs.zed-editor.userKeymaps`.";
      };
      extraBindings = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Additional native Zed keymap entries.";
      };
    };

    ghostty = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.autoEnable && hmGhosttyEnabled;
        description = "Project `chord.terminal` into `programs.ghostty.settings.keybind`.";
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
    (lib.optionalAttrs hasHmZed {
      programs.zed-editor.userKeymaps = lib.mkIf (
        cfg.enable && cfg.targets.zed.enable && zedKeymap != [ ]
      ) zedKeymap;
    })

    (lib.optionalAttrs hasHmGhostty {
      programs.ghostty.settings.keybind = lib.mkIf (
        cfg.enable && cfg.targets.ghostty.enable && ghosttyKeybinds != [ ]
      ) ghosttyKeybinds;
    })

    (lib.mkIf (cfg.enable && cfg.targets.vscode.enable && vscodeKeybindings != [ ]) {
      xdg.configFile."Code/User/keybindings.json".source =
        json.generate "vscode-keybindings.json" vscodeKeybindings;
    })

    (lib.mkIf (cfg.enable && cfg.targets.umbriel.enable && umbrielToml != "") {
      xdg.configFile."umbriel/chord.toml".text = umbrielToml;
    })

    (lib.mkIf (cfg.enable && customXdgFiles != { }) {
      xdg.configFile = customXdgFiles;
    })

    (lib.mkIf (cfg.enable && customHomeFiles != { }) {
      home.file = customHomeFiles;
    })

    (lib.optionalAttrs hasSplice {
      splice.vars.chord = lib.mkIf (cfg.enable && cfg.targets.splice.enable) (lib.mkDefault cfg.vars);
    })
  ];
}
