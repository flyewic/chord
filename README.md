# chord

Declarative, cross-app keymaps for NixOS, [Hjem](https://github.com/feel-co/hjem) (+ [hjem-rum](https://github.com/snugnug/hjem-rum)), and [Home Manager](https://github.com/nix-community/home-manager), with native [`nix-splice`](https://github.com/flyewic/nix-splice) integration.

Write your shared muscle-memory bindings once in canonical chord syntax (`"ctrl+up"`, `"alt+a"`, `"mod+return"`, `"audio_up"`) and project them into editors, terminals, and Wayland compositors.

## Quick Start

```nix
inputs.chord = {
  url = "github:flyewic/chord";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
{ inputs, ... }:
{
  imports = [ inputs.chord.nixosModules.default ];

  chord = {
    enable = true;
    modKey = "super";

    editor = {
      paragraphUp = "ctrl+up";
      paragraphDown = "ctrl+down";
      hover = "alt+a";
      toggleSidebar = "ctrl+shift+b";
    };

    terminal = {
      copy = "ctrl+shift+c";
      paste = "ctrl+shift+v";
      splitRight = [ "alt+n" "ctrl+shift+o" ];
    };

    wm = {
      overview = [ "mod+d" "mod+tab" ];
      closeWindow = "mod+q";
      exec = [
        { key = "mod+return"; cmd = [ "foot" ]; desc = "Open Terminal"; }
      ];
    };
  };
}
```

## Targets

- **Editors**: `zed` (`rum.programs.zed.keymap` / `programs.zed-editor.userKeymaps`), `vscode` (`keybindings.json`), `neovim` (`chord.lib.targets.mkNeovimLua`)
- **Terminals**: `ghostty` (`settings.keybind`), `herdr` (`herdr-app/keys.json`)
- **Compositors**: `umbriel` (`umbriel/chord.toml`), plus `niri` (`niriBinds`) and `hyprland` (`hyprlandLuaBinds`) via `splice.vars.chord`

## Custom App Targets

Wire any unsupported app in a few lines with `chord.customTargets`, `chord.lib.mkFormatter`, and `chord.lib.expandActions`:

```nix
chord.customTargets.helix = {
  xdgConfigFile = "helix/chord.toml";
  render = { editor, modKey, lib, chordLib, ... }:
    let
      fmt = chordLib.mkFormatter {
        sep = "-";
        modMap = { ctrl = "C"; alt = "A"; shift = "S"; };
      } { inherit modKey; };
      entries = chordLib.expandActions {
        formatter = fmt;
        actions = editor;
        table = {
          hover = "hover";
          paragraphUp = "goto_prev_paragraph";
        };
      };
    in
    "[keys.normal]\n" + lib.concatMapStringsSep "\n" (e: ''"${e.key}" = "${e.spec}"'') entries + "\n";
};
```

## Checks

```bash
nix fmt
nix flake check
```

## License

Apache-2.0
