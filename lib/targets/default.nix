# Aggregated chord target generators and nix-splice variable builder.
{ lib, chords }:
let
  common = import ./_common.nix { inherit lib chords; };
  editors = import ./editors.nix { inherit lib common; };
  terminals = import ./terminals.nix { inherit lib chords common; };
  wm = import ./wm.nix { inherit lib chords common; };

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
  wmTargets = wm;
in
{
  inherit (common) expandActions;
  inherit mkSpliceVars;
}
// editors
// terminals
// wm
