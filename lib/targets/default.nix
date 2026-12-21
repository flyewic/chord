# Aggregated chord target generators and nix-splice variable builder.
{ lib, chords }:
let
  common = import ./_common.nix { inherit lib chords; };

  editorArgs = { inherit lib common; };
  terminalArgs = { inherit lib chords common; };
  wmArgs = { inherit lib chords common; };

  editors =
    (import ./editors/zed.nix editorArgs)
    // (import ./editors/vscode.nix editorArgs)
    // (import ./editors/neovim.nix editorArgs)
    // (import ./editors/helix.nix editorArgs);

  terminals =
    (import ./terminals/ghostty.nix terminalArgs)
    // (import ./terminals/kitty.nix terminalArgs)
    // (import ./terminals/alacritty.nix terminalArgs)
    // (import ./terminals/foot.nix terminalArgs)
    // (import ./terminals/herdr.nix terminalArgs)
    // (import ./terminals/zellij.nix terminalArgs);

  wmTargets =
    (import ./wm/umbriel.nix wmArgs)
    // (import ./wm/niri.nix wmArgs)
    // (import ./wm/hyprland.nix wmArgs)
    // (import ./wm/river.nix wmArgs)
    // (import ./wm/sway.nix wmArgs);

  mkSpliceVars =
    {
      editor ? { },
      terminal ? { },
      wm ? { },
      modKey ? "super",
    }:
    {
      inherit modKey;
      neovimLua = editors.mkNeovimLua { inherit editor modKey; };
      zellijKdl = terminals.mkZellijKdl { inherit terminal modKey; };
      umbrielToml = wmTargets.mkUmbrielKeybinds { inherit wm modKey; };
      niriBinds = wmTargets.mkNiriBinds { inherit wm modKey; };
      hyprlandLuaBinds = wmTargets.mkHyprlandLuaBinds { inherit wm modKey; };
      riverBinds = wmTargets.mkRiverctlBinds { inherit wm modKey; };
      swayBinds = wmTargets.mkSwayBinds { inherit wm modKey; };
    };
in
{
  inherit (common) expandActions;
  inherit mkSpliceVars;
}
// editors
// terminals
// wmTargets
