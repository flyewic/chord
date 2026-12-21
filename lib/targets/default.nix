# Aggregated chord target generators, format registry, and nix-splice variable builder.
{ lib, chords }:
let
  common = import ./_common.nix { inherit lib chords; };
  args = { inherit lib chords common; };

  apps = {
    # Editors
    zed = import ./editors/zed.nix args;
    vscode = import ./editors/vscode.nix args;
    neovim = import ./editors/neovim.nix args;
    helix = import ./editors/helix.nix args;
    # Terminals & multiplexers
    ghostty = import ./terminals/ghostty.nix args;
    kitty = import ./terminals/kitty.nix args;
    alacritty = import ./terminals/alacritty.nix args;
    foot = import ./terminals/foot.nix args;
    herdr = import ./terminals/herdr.nix args;
    zellij = import ./terminals/zellij.nix args;
    # Compositors / WMs
    umbriel = import ./wm/umbriel.nix args;
    niri = import ./wm/niri.nix args;
    hyprland = import ./wm/hyprland.nix args;
    river = import ./wm/river.nix args;
    sway = import ./wm/sway.nix args;
  };

  formats = lib.mapAttrs (_: app: app.format) apps;
  generators = lib.foldl' (acc: app: acc // (builtins.removeAttrs app [ "format" ])) { } (
    builtins.attrValues apps
  );

  mkSpliceVars =
    {
      editor ? { },
      terminal ? { },
      wm ? { },
      modKey ? "super",
    }:
    {
      inherit modKey;
      neovimLua = apps.neovim.mkNeovimLua { inherit editor modKey; };
      zellijKdl = apps.zellij.mkZellijKdl { inherit terminal modKey; };
      umbrielToml = apps.umbriel.mkUmbrielKeybinds { inherit wm modKey; };
      niriBinds = apps.niri.mkNiriBinds { inherit wm modKey; };
      hyprlandLuaBinds = apps.hyprland.mkHyprlandLuaBinds { inherit wm modKey; };
      riverBinds = apps.river.mkRiverctlBinds { inherit wm modKey; };
      swayBinds = apps.sway.mkSwayBinds { inherit wm modKey; };
    };
in
{
  inherit (common) expandActions;
  inherit formats mkSpliceVars;
}
// generators
