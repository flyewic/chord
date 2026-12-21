# Canonical chord parser, validator, and per-application key serializers.
{ lib }:
let
  validModifiers = [
    "mod"
    "super"
    "ctrl"
    "alt"
    "shift"
  ];

  # Canonical modifier sort order for deterministic serialization.
  modOrder = {
    mod = 0;
    super = 1;
    ctrl = 2;
    alt = 3;
    shift = 4;
  };

  # Canonical key metadata per target format.
  # Keys not in this table must be single alphanumeric ASCII characters (`a`..`z`, `0`..`9`) or `f1`..`f12`.
  specialKeys = {
    return = {
      zed = "enter";
      vscode = "enter";
      neovim = "CR";
      helix = "ret";
      herdr = "enter";
      ghostty = "enter";
      kitty = "enter";
      alacritty = "Enter";
      foot = "Return";
      zellij = "Enter";
      umbriel = "Return";
      niri = "Return";
      hyprland = "RETURN";
      river = "Return";
      sway = "Return";
    };
    enter = {
      zed = "enter";
      vscode = "enter";
      neovim = "CR";
      helix = "ret";
      herdr = "enter";
      ghostty = "enter";
      kitty = "enter";
      alacritty = "Enter";
      foot = "Return";
      zellij = "Enter";
      umbriel = "Return";
      niri = "Return";
      hyprland = "RETURN";
      river = "Return";
      sway = "Return";
    };
    space = {
      zed = "space";
      vscode = "space";
      neovim = "Space";
      helix = "space";
      herdr = "space";
      ghostty = "space";
      kitty = "space";
      alacritty = "Space";
      foot = "space";
      zellij = "Space";
      umbriel = "Space";
      niri = "Space";
      hyprland = "SPACE";
      river = "space";
      sway = "space";
    };
    tab = {
      zed = "tab";
      vscode = "tab";
      neovim = "Tab";
      helix = "tab";
      herdr = "tab";
      ghostty = "tab";
      kitty = "tab";
      alacritty = "Tab";
      foot = "Tab";
      zellij = "Tab";
      umbriel = "Tab";
      niri = "Tab";
      hyprland = "TAB";
      river = "Tab";
      sway = "Tab";
    };
    escape = {
      zed = "escape";
      vscode = "escape";
      neovim = "Esc";
      helix = "esc";
      herdr = "escape";
      ghostty = "escape";
      kitty = "escape";
      alacritty = "Escape";
      foot = "Escape";
      zellij = "Esc";
      umbriel = "Escape";
      niri = "Escape";
      hyprland = "ESCAPE";
      river = "Escape";
      sway = "Escape";
    };
    backspace = {
      zed = "backspace";
      vscode = "backspace";
      neovim = "BS";
      helix = "backspace";
      herdr = "backspace";
      ghostty = "backspace";
      kitty = "backspace";
      alacritty = "Backspace";
      foot = "BackSpace";
      zellij = "Backspace";
      umbriel = "BackSpace";
      niri = "BackSpace";
      hyprland = "BACKSPACE";
      river = "BackSpace";
      sway = "BackSpace";
    };
    delete = {
      zed = "delete";
      vscode = "delete";
      neovim = "Del";
      helix = "del";
      herdr = "delete";
      ghostty = "delete";
      kitty = "delete";
      alacritty = "Delete";
      foot = "Delete";
      zellij = "Delete";
      umbriel = "Delete";
      niri = "Delete";
      hyprland = "DELETE";
      river = "Delete";
      sway = "Delete";
    };
    up = {
      zed = "up";
      vscode = "up";
      neovim = "Up";
      helix = "up";
      herdr = "up";
      ghostty = "up";
      kitty = "up";
      alacritty = "ArrowUp";
      foot = "Up";
      zellij = "Up";
      umbriel = "Up";
      niri = "Up";
      hyprland = "UP";
      river = "Up";
      sway = "Up";
    };
    down = {
      zed = "down";
      vscode = "down";
      neovim = "Down";
      helix = "down";
      herdr = "down";
      ghostty = "down";
      kitty = "down";
      alacritty = "ArrowDown";
      foot = "Down";
      zellij = "Down";
      umbriel = "Down";
      niri = "Down";
      hyprland = "DOWN";
      river = "Down";
      sway = "Down";
    };
    left = {
      zed = "left";
      vscode = "left";
      neovim = "Left";
      helix = "left";
      herdr = "left";
      ghostty = "left";
      kitty = "left";
      alacritty = "ArrowLeft";
      foot = "Left";
      zellij = "Left";
      umbriel = "Left";
      niri = "Left";
      hyprland = "LEFT";
      river = "Left";
      sway = "Left";
    };
    right = {
      zed = "right";
      vscode = "right";
      neovim = "Right";
      helix = "right";
      herdr = "right";
      ghostty = "right";
      kitty = "right";
      alacritty = "ArrowRight";
      foot = "Right";
      zellij = "Right";
      umbriel = "Right";
      niri = "Right";
      hyprland = "RIGHT";
      river = "Right";
      sway = "Right";
    };
    pageup = {
      zed = "pageup";
      vscode = "pageup";
      neovim = "PageUp";
      helix = "pageup";
      herdr = "pageup";
      ghostty = "page_up";
      kitty = "page_up";
      alacritty = "PageUp";
      foot = "Page_Up";
      zellij = "PageUp";
      umbriel = "Page_Up";
      niri = "Page_Up";
      hyprland = "PAGE_UP";
      river = "Page_Up";
      sway = "Prior";
    };
    pagedown = {
      zed = "pagedown";
      vscode = "pagedown";
      neovim = "PageDown";
      helix = "pagedown";
      herdr = "pagedown";
      ghostty = "page_down";
      kitty = "page_down";
      alacritty = "PageDown";
      foot = "Page_Down";
      zellij = "PageDown";
      umbriel = "Page_Down";
      niri = "Page_Down";
      hyprland = "PAGE_DOWN";
      river = "Page_Down";
      sway = "Next";
    };
    home = {
      zed = "home";
      vscode = "home";
      neovim = "Home";
      helix = "home";
      herdr = "home";
      ghostty = "home";
      kitty = "home";
      alacritty = "Home";
      foot = "Home";
      zellij = "Home";
      umbriel = "Home";
      niri = "Home";
      hyprland = "HOME";
      river = "Home";
      sway = "Home";
    };
    end = {
      zed = "end";
      vscode = "end";
      neovim = "End";
      helix = "end";
      herdr = "end";
      ghostty = "end";
      kitty = "end";
      alacritty = "End";
      foot = "End";
      zellij = "End";
      umbriel = "End";
      niri = "End";
      hyprland = "END";
      river = "End";
      sway = "End";
    };
    comma = {
      zed = ",";
      vscode = ",";
      neovim = ",";
      helix = ",";
      herdr = ",";
      ghostty = "comma";
      kitty = ",";
      alacritty = ",";
      foot = "comma";
      zellij = ",";
      umbriel = "Comma";
      niri = "Comma";
      hyprland = "comma";
      river = "comma";
      sway = "comma";
    };
    period = {
      zed = ".";
      vscode = ".";
      neovim = ".";
      helix = ".";
      herdr = ".";
      ghostty = "period";
      kitty = ".";
      alacritty = ".";
      foot = "period";
      zellij = ".";
      umbriel = "Period";
      niri = "Period";
      hyprland = "period";
      river = "period";
      sway = "period";
    };
    slash = {
      zed = "/";
      vscode = "/";
      neovim = "/";
      helix = "/";
      herdr = "/";
      ghostty = "slash";
      kitty = "/";
      alacritty = "/";
      foot = "slash";
      zellij = "/";
      umbriel = "Slash";
      niri = "Slash";
      hyprland = "slash";
      river = "slash";
      sway = "slash";
    };
    question = {
      zed = "?";
      vscode = "?";
      neovim = "?";
      helix = "?";
      herdr = "?";
      ghostty = "question";
      kitty = "?";
      alacritty = "?";
      foot = "question";
      zellij = "?";
      umbriel = "Question";
      niri = "Question";
      hyprland = "question";
      river = "question";
      sway = "question";
    };
    backslash = {
      zed = "\\";
      vscode = "\\";
      neovim = "\\";
      helix = "\\";
      herdr = "\\";
      ghostty = "backslash";
      kitty = "\\";
      alacritty = "\\";
      foot = "backslash";
      zellij = "\\";
      umbriel = "Backslash";
      niri = "Backslash";
      hyprland = "backslash";
      river = "backslash";
      sway = "backslash";
    };
    semicolon = {
      zed = ";";
      vscode = ";";
      neovim = ";";
      helix = ";";
      herdr = ";";
      ghostty = "semicolon";
      kitty = ";";
      alacritty = ";";
      foot = "semicolon";
      zellij = ";";
      umbriel = "Semicolon";
      niri = "Semicolon";
      hyprland = "semicolon";
      river = "semicolon";
      sway = "semicolon";
    };
    apostrophe = {
      zed = "'";
      vscode = "'";
      neovim = "'";
      helix = "'";
      herdr = "'";
      ghostty = "apostrophe";
      kitty = "'";
      alacritty = "'";
      foot = "apostrophe";
      zellij = "'";
      umbriel = "Apostrophe";
      niri = "Apostrophe";
      hyprland = "apostrophe";
      river = "apostrophe";
      sway = "apostrophe";
    };
    grave = {
      zed = "`";
      vscode = "`";
      neovim = "`";
      helix = "`";
      herdr = "`";
      ghostty = "grave_accent";
      kitty = "`";
      alacritty = "`";
      foot = "grave";
      zellij = "`";
      umbriel = "Grave";
      niri = "Grave";
      hyprland = "grave";
      river = "grave";
      sway = "grave";
    };
    minus = {
      zed = "-";
      vscode = "-";
      neovim = "-";
      helix = "minus";
      herdr = "-";
      ghostty = "minus";
      kitty = "minus";
      alacritty = "-";
      foot = "minus";
      zellij = "-";
      umbriel = "Minus";
      niri = "Minus";
      hyprland = "minus";
      river = "minus";
      sway = "minus";
    };
    equal = {
      zed = "=";
      vscode = "=";
      neovim = "=";
      helix = "=";
      herdr = "=";
      ghostty = "equal";
      kitty = "equal";
      alacritty = "=";
      foot = "equal";
      zellij = "=";
      umbriel = "Equal";
      niri = "Equal";
      hyprland = "equal";
      river = "equal";
      sway = "equal";
    };
    plus = {
      zed = "+";
      vscode = "+";
      neovim = "+";
      helix = "+";
      herdr = "+";
      ghostty = "plus";
      kitty = "plus";
      alacritty = "+";
      foot = "plus";
      zellij = "+";
      umbriel = "Plus";
      niri = "Plus";
      hyprland = "plus";
      river = "plus";
      sway = "plus";
    };
    bracketleft = {
      zed = "[";
      vscode = "[";
      neovim = "[";
      helix = "[";
      herdr = "[";
      ghostty = "bracket_left";
      kitty = "[";
      alacritty = "[";
      foot = "bracketleft";
      zellij = "[";
      umbriel = "BracketLeft";
      niri = "BracketLeft";
      hyprland = "bracketleft";
      river = "bracketleft";
      sway = "bracketleft";
    };
    bracketright = {
      zed = "]";
      vscode = "]";
      neovim = "]";
      helix = "]";
      herdr = "]";
      ghostty = "bracket_right";
      kitty = "]";
      alacritty = "]";
      foot = "bracketright";
      zellij = "]";
      umbriel = "BracketRight";
      niri = "BracketRight";
      hyprland = "bracketright";
      river = "bracketright";
      sway = "bracketright";
    };
    print = {
      zed = "print";
      vscode = "printscreen";
      herdr = "print";
      ghostty = "print_screen";
      kitty = "print_screen";
      foot = "Print";
      umbriel = "Print";
      niri = "Print";
      hyprland = "PRINT";
      river = "Print";
      sway = "Print";
    };
    screenshot = {
      umbriel = "XF86SelectiveScreenshot";
      niri = "XF86SelectiveScreenshot";
      hyprland = "XF86SelectiveScreenshot";
      river = "XF86SelectiveScreenshot";
      sway = "XF86SelectiveScreenshot";
    };
    launch1 = {
      umbriel = "XF86Launch1";
      niri = "XF86Launch1";
      hyprland = "XF86Launch1";
      river = "XF86Launch1";
      sway = "XF86Launch1";
    };
    audio_up = {
      umbriel = "XF86AudioRaiseVolume";
      niri = "XF86AudioRaiseVolume";
      hyprland = "XF86AudioRaiseVolume";
      river = "XF86AudioRaiseVolume";
      sway = "XF86AudioRaiseVolume";
    };
    audio_down = {
      umbriel = "XF86AudioLowerVolume";
      niri = "XF86AudioLowerVolume";
      hyprland = "XF86AudioLowerVolume";
      river = "XF86AudioLowerVolume";
      sway = "XF86AudioLowerVolume";
    };
    audio_mute = {
      umbriel = "XF86AudioMute";
      niri = "XF86AudioMute";
      hyprland = "XF86AudioMute";
      river = "XF86AudioMute";
      sway = "XF86AudioMute";
    };
    mic_mute = {
      umbriel = "XF86AudioMicMute";
      niri = "XF86AudioMicMute";
      hyprland = "XF86AudioMicMute";
      river = "XF86AudioMicMute";
      sway = "XF86AudioMicMute";
    };
    media_play = {
      umbriel = "XF86AudioPlay";
      niri = "XF86AudioPlay";
      hyprland = "XF86AudioPlay";
      river = "XF86AudioPlay";
      sway = "XF86AudioPlay";
    };
    media_pause = {
      umbriel = "XF86AudioPause";
      niri = "XF86AudioPause";
      hyprland = "XF86AudioPause";
      river = "XF86AudioPause";
      sway = "XF86AudioPause";
    };
    media_next = {
      umbriel = "XF86AudioNext";
      niri = "XF86AudioNext";
      hyprland = "XF86AudioNext";
      river = "XF86AudioNext";
      sway = "XF86AudioNext";
    };
    media_prev = {
      umbriel = "XF86AudioPrev";
      niri = "XF86AudioPrev";
      hyprland = "XF86AudioPrev";
      river = "XF86AudioPrev";
      sway = "XF86AudioPrev";
    };
    brightness_up = {
      umbriel = "XF86MonBrightnessUp";
      niri = "XF86MonBrightnessUp";
      hyprland = "XF86MonBrightnessUp";
      river = "XF86MonBrightnessUp";
      sway = "XF86MonBrightnessUp";
    };
    brightness_down = {
      umbriel = "XF86MonBrightnessDown";
      niri = "XF86MonBrightnessDown";
      hyprland = "XF86MonBrightnessDown";
      river = "XF86MonBrightnessDown";
      sway = "XF86MonBrightnessDown";
    };
  };

  isAlphaNum = s: builtins.match "^[a-z0-9]$" s != null;
  isFunctionKey = s: builtins.match "^f([1-9]|1[0-2])$" s != null;

  validateKey =
    raw:
    if isAlphaNum raw || isFunctionKey raw || (specialKeys ? ${raw}) then
      raw
    else
      throw "chord: unknown key '${raw}'";

  # Parse a canonical chord string (e.g. "ctrl+shift+b", "mod+return", "audio_up").
  parseChord =
    raw:
    let
      lower = lib.toLower (lib.strings.trim raw);
      parts = builtins.filter (p: p != "") (lib.splitString "+" lower);
      len = builtins.length parts;
      rawMods = lib.take (len - 1) parts;
      rawKey = lib.last parts;
      checkedMods = map (
        m:
        if builtins.elem m validModifiers then
          m
        else
          throw "chord: unknown modifier '${m}' in '${raw}' (expected one of: ${lib.concatStringsSep ", " validModifiers})"
      ) rawMods;
      uniqueMods = lib.unique checkedMods;
      sortedMods = builtins.sort (a: b: modOrder.${a} < modOrder.${b}) uniqueMods;
    in
    if len == 0 then
      throw "chord: empty chord string"
    else
      {
        inherit raw;
        mods = sortedMods;
        key = validateKey rawKey;
      };

  # Normalize a chord option value (`null`, string, or list of strings) into a list of parsed chords.
  normalizeChords =
    v:
    if v == null then
      [ ]
    else if builtins.isString v then
      [ (parseChord v) ]
    else if builtins.isList v then
      map parseChord v
    else
      throw "chord: expected null, string, or list of strings, got ${builtins.typeOf v}";

  formatKey =
    format: key:
    if specialKeys ? ${key} then
      if specialKeys.${key} ? ${format} then
        specialKeys.${key}.${format}
      else
        throw "chord: key '${key}' is not supported by target format '${format}'"
    else if isFunctionKey key then
      if
        builtins.elem format [
          "umbriel"
          "niri"
          "hyprland"
          "river"
          "neovim"
          "helix"
          "alacritty"
          "foot"
          "zellij"
          "sway"
        ]
      then
        lib.toUpper key
      else
        key
    else if
      builtins.elem format [
        "umbriel"
        "niri"
        "hyprland"
        "alacritty"
      ]
    then
      lib.toUpper key
    else
      key;

  formatMod =
    {
      format,
      modKey ? "super",
    }:
    m:
    let
      resolved = if m == "mod" then modKey else m;
    in
    if format == "zed" || format == "herdr" then
      resolved
    else if format == "vscode" || format == "ghostty" || format == "kitty" then
      if resolved == "super" && format == "vscode" then "meta" else resolved
    else if format == "neovim" then
      {
        super = "D";
        ctrl = "C";
        alt = "A";
        shift = "S";
      }
      .${resolved}
    else if format == "helix" then
      {
        super = "C";
        ctrl = "C";
        alt = "A";
        shift = "S";
      }
      .${resolved}
    else if format == "alacritty" then
      {
        super = "Super";
        ctrl = "Control";
        alt = "Alt";
        shift = "Shift";
      }
      .${resolved}
    else if format == "foot" then
      {
        super = "Mod4";
        ctrl = "Control";
        alt = "Mod1";
        shift = "Shift";
      }
      .${resolved}
    else if format == "zellij" then
      {
        super = "Super";
        ctrl = "Ctrl";
        alt = "Alt";
        shift = "Shift";
      }
      .${resolved}
    else if format == "umbriel" || format == "niri" then
      if m == "mod" then
        "Mod"
      else
        {
          super = "Super";
          ctrl = "Ctrl";
          alt = "Alt";
          shift = "Shift";
        }
        .${resolved}
    else if format == "hyprland" then
      {
        super = "SUPER";
        ctrl = "CTRL";
        alt = "ALT";
        shift = "SHIFT";
      }
      .${resolved}
    else if format == "river" then
      {
        super = "Super";
        ctrl = "Control";
        alt = "Alt";
        shift = "Shift";
      }
      .${resolved}
    else if format == "sway" then
      {
        super = "Mod4";
        ctrl = "Ctrl";
        alt = "Mod1";
        shift = "Shift";
      }
      .${resolved}
    else
      throw "chord: unknown target format '${format}'";

  # Serialize a parsed chord (or raw chord string) into a target format string (or attrset for river/alacritty).
  formatChord =
    {
      format,
      modKey ? "super",
    }:
    chordInput:
    let
      c = if builtins.isString chordInput then parseChord chordInput else chordInput;
      rawMods = if builtins.elem "mod" c.mods then builtins.filter (m: m != modKey) c.mods else c.mods;
      mods = lib.unique (map (formatMod { inherit format modKey; }) rawMods);
      key = formatKey format c.key;
    in
    if format == "zed" || format == "herdr" || format == "helix" then
      lib.concatStringsSep "-" (mods ++ [ key ])
    else if
      format == "vscode"
      || format == "ghostty"
      || format == "kitty"
      || format == "foot"
      || format == "sway"
      || format == "umbriel"
      || format == "niri"
    then
      lib.concatStringsSep "+" (mods ++ [ key ])
    else if format == "zellij" then
      lib.concatStringsSep " " (mods ++ [ key ])
    else if format == "hyprland" then
      lib.concatStringsSep " + " (mods ++ [ key ])
    else if format == "river" then
      {
        mods = if mods == [ ] then "None" else lib.concatStringsSep "+" mods;
        inherit key;
      }
    else if format == "alacritty" then
      {
        inherit key;
        mods = lib.concatStringsSep "|" mods;
      }
    else if format == "neovim" then
      if mods == [ ] && (isAlphaNum c.key || builtins.stringLength key == 1) then
        key
      else
        "<${lib.concatStringsSep "-" (mods ++ [ key ])}>"
    else
      throw "chord: unknown target format '${format}'";

  # Build a custom chord serializer for any user-defined application.
  mkFormatter =
    {
      sep ? "+",
      modMap ? {
        super = "super";
        ctrl = "ctrl";
        alt = "alt";
        shift = "shift";
      },
      keyMap ? { },
      upperAlpha ? false,
      wrap ? (s: s),
    }:
    {
      modKey ? "super",
    }:
    chordInput:
    let
      c = if builtins.isString chordInput then parseChord chordInput else chordInput;
      rawMods =
        if (modMap ? mod) && builtins.elem "mod" c.mods then
          builtins.filter (m: m != modKey) c.mods
        else
          c.mods;
      mods = lib.unique (
        map (
          m:
          if m == "mod" && (modMap ? mod) then
            modMap.mod
          else
            let
              resolved = if m == "mod" then modKey else m;
            in
            modMap.${resolved} or resolved
        ) rawMods
      );
      key =
        if keyMap ? ${c.key} then
          keyMap.${c.key}
        else if upperAlpha && isAlphaNum c.key then
          lib.toUpper c.key
        else
          c.key;
    in
    wrap (lib.concatStringsSep sep (mods ++ [ key ]));
in
{
  inherit
    validModifiers
    parseChord
    normalizeChords
    formatChord
    mkFormatter
    ;
}
