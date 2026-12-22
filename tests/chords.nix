{
  chordLib,
  fixtures,
}:
let
  inherit (chordLib) parseChord formatChord targets;
  inherit (fixtures) fails;
in
{
  testParseAndFormatChords = {
    expr = {
      zed = formatChord { format = "zed"; } "ctrl+shift+b";
      vscode = formatChord { format = "vscode"; } "super+shift+p";
      vscodePrint = formatChord { format = "vscode"; } "print";
      neovim = formatChord { format = "neovim"; } "ctrl+up";
      neovimAlt = formatChord { format = "neovim"; } "alt+a";
      neovimPlainPunct = formatChord { format = "neovim"; } "comma";
      ghosttyBracket = formatChord { format = "ghostty"; } "alt+bracketleft";
      footCopy = formatChord { format = "foot"; } "ctrl+shift+c";
      alacrittyCopy = formatChord { format = "alacritty"; } "ctrl+shift+c";
      alacrittyEnter = formatChord { format = "alacritty"; } "return";
      alacrittyPlus = formatChord { format = "alacritty"; } "ctrl+plus";
      helixMinus = formatChord { format = "helix"; } "ctrl+minus";
      helixF2 = formatChord { format = "helix"; } "shift+f2";
      herdrQuestion = formatChord { format = "herdr"; } "ctrl+shift+question";
      umbrielModSuperDedup = formatChord { format = "umbriel"; } "mod+super+a";
      zellijSplit = formatChord { format = "zellij"; } "alt+n";
      umbrielMod = formatChord { format = "umbriel"; } "mod+return";
      hyprlandAltMod = formatChord {
        format = "hyprland";
        modKey = "alt";
      } "mod+shift+e";
      dedupModSuper = formatChord { format = "zed"; } "mod+super+a";
      river = formatChord { format = "river"; } "mod+ctrl+left";
      audio = formatChord { format = "niri"; } "audio_up";
      modOrderNormalized = formatChord { format = "zed"; } "shift+ctrl+b";
    };
    expected = {
      zed = "ctrl-shift-b";
      vscode = "meta+shift+p";
      vscodePrint = "printscreen";
      neovim = "<C-Up>";
      neovimAlt = "<A-a>";
      neovimPlainPunct = ",";
      ghosttyBracket = "alt+bracket_left";
      footCopy = "Control+Shift+c";
      alacrittyCopy = {
        key = "C";
        mods = "Control|Shift";
      };
      alacrittyEnter = {
        key = "Enter";
        mods = "";
      };
      alacrittyPlus = {
        key = "+";
        mods = "Control";
      };
      helixMinus = "C-minus";
      helixF2 = "S-F2";
      herdrQuestion = "ctrl-shift-?";
      umbrielModSuperDedup = "Mod+A";
      zellijSplit = "Alt n";
      umbrielMod = "Mod+Return";
      hyprlandAltMod = "ALT + SHIFT + E";
      dedupModSuper = "super-a";
      river = {
        mods = "Super+Control";
        key = "Left";
      };
      audio = "XF86AudioRaiseVolume";
      modOrderNormalized = "ctrl-shift-b";
    };
  };

  testInvalidChordsAndCollisionsFail = {
    expr = {
      badMod = fails (parseChord "hyper+a");
      badKey = fails (parseChord "ctrl+notakey");
      empty = fails (parseChord "");
      spaces = fails (parseChord "   ");
      dupUmbriel = fails (
        targets.mkUmbrielKeybinds {
          wm = {
            closeWindow = "mod+q";
            quit = "mod+q";
          };
        }
      );
      dupNiriModSuper = fails (
        targets.mkNiriBinds {
          wm = {
            closeWindow = "mod+q";
            quit = "super+q";
          };
        }
      );
      dupHyprland = fails (
        targets.mkHyprlandBinds {
          wm = {
            closeWindow = "mod+q";
            quit = "super+q";
          };
        }
      );
      dupFoot = fails (
        targets.mkFootKeybinds {
          terminal = {
            copy = "ctrl+c";
            paste = "ctrl+c";
          };
        }
      );
      emptyExec = fails (
        targets.mkUmbrielKeybinds {
          wm.exec = [
            {
              key = "mod+return";
              cmd = [ ];
            }
          ];
        }
      );
    };
    expected = {
      badMod = true;
      badKey = true;
      empty = true;
      spaces = true;
      dupUmbriel = true;
      dupNiriModSuper = true;
      dupHyprland = true;
      dupFoot = true;
      emptyExec = true;
    };
  };
}
