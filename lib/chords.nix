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
      herdr = "enter";
      ghostty = "enter";
      kitty = "enter";
      umbriel = "Return";
      niri = "Return";
      hyprland = "RETURN";
      river = "Return";
    };
    enter = {
      zed = "enter";
      vscode = "enter";
      neovim = "CR";
      herdr = "enter";
      ghostty = "enter";
      kitty = "enter";
      umbriel = "Return";
      niri = "Return";
      hyprland = "RETURN";
      river = "Return";
    };
    space = {
      zed = "space";
      vscode = "space";
      neovim = "Space";
      herdr = "space";
      ghostty = "space";
      kitty = "space";
      umbriel = "Space";
      niri = "Space";
      hyprland = "SPACE";
      river = "space";
    };
    tab = {
      zed = "tab";
      vscode = "tab";
      neovim = "Tab";
      herdr = "tab";
      ghostty = "tab";
      kitty = "tab";
      umbriel = "Tab";
      niri = "Tab";
      hyprland = "TAB";
      river = "Tab";
    };
    escape = {
      zed = "escape";
      vscode = "escape";
      neovim = "Esc";
      herdr = "escape";
      ghostty = "escape";
      kitty = "escape";
      umbriel = "Escape";
      niri = "Escape";
      hyprland = "ESCAPE";
      river = "Escape";
    };
    backspace = {
      zed = "backspace";
      vscode = "backspace";
      neovim = "BS";
      herdr = "backspace";
      ghostty = "backspace";
      kitty = "backspace";
      umbriel = "BackSpace";
      niri = "BackSpace";
      hyprland = "BACKSPACE";
      river = "BackSpace";
    };
    delete = {
      zed = "delete";
      vscode = "delete";
      neovim = "Del";
      herdr = "delete";
      ghostty = "delete";
      kitty = "delete";
      umbriel = "Delete";
      niri = "Delete";
      hyprland = "DELETE";
      river = "Delete";
    };
    up = {
      zed = "up";
      vscode = "up";
      neovim = "Up";
      herdr = "up";
      ghostty = "up";
      kitty = "up";
      umbriel = "Up";
      niri = "Up";
      hyprland = "UP";
      river = "Up";
    };
    down = {
      zed = "down";
      vscode = "down";
      neovim = "Down";
      herdr = "down";
      ghostty = "down";
      kitty = "down";
      umbriel = "Down";
      niri = "Down";
      hyprland = "DOWN";
      river = "Down";
    };
    left = {
      zed = "left";
      vscode = "left";
      neovim = "Left";
      herdr = "left";
      ghostty = "left";
      kitty = "left";
      umbriel = "Left";
      niri = "Left";
      hyprland = "LEFT";
      river = "Left";
    };
    right = {
      zed = "right";
      vscode = "right";
      neovim = "Right";
      herdr = "right";
      ghostty = "right";
      kitty = "right";
      umbriel = "Right";
      niri = "Right";
      hyprland = "RIGHT";
      river = "Right";
    };
    pageup = {
      zed = "pageup";
      vscode = "pageup";
      neovim = "PageUp";
      herdr = "pageup";
      ghostty = "page_up";
      kitty = "page_up";
      umbriel = "Page_Up";
      niri = "Page_Up";
      hyprland = "PAGE_UP";
      river = "Page_Up";
    };
    pagedown = {
      zed = "pagedown";
      vscode = "pagedown";
      neovim = "PageDown";
      herdr = "pagedown";
      ghostty = "page_down";
      kitty = "page_down";
      umbriel = "Page_Down";
      niri = "Page_Down";
      hyprland = "PAGE_DOWN";
      river = "Page_Down";
    };
    home = {
      zed = "home";
      vscode = "home";
      neovim = "Home";
      herdr = "home";
      ghostty = "home";
      kitty = "home";
      umbriel = "Home";
      niri = "Home";
      hyprland = "HOME";
      river = "Home";
    };
    end = {
      zed = "end";
      vscode = "end";
      neovim = "End";
      herdr = "end";
      ghostty = "end";
      kitty = "end";
      umbriel = "End";
      niri = "End";
      hyprland = "END";
      river = "End";
    };
    comma = {
      zed = ",";
      vscode = ",";
      neovim = ",";
      herdr = ",";
      ghostty = "comma";
      kitty = ",";
      umbriel = "Comma";
      niri = "Comma";
      hyprland = "comma";
      river = "comma";
    };
    period = {
      zed = ".";
      vscode = ".";
      neovim = ".";
      herdr = ".";
      ghostty = "period";
      kitty = ".";
      umbriel = "Period";
      niri = "Period";
      hyprland = "period";
      river = "period";
    };
    slash = {
      zed = "/";
      vscode = "/";
      neovim = "/";
      herdr = "/";
      ghostty = "slash";
      kitty = "/";
      umbriel = "Slash";
      niri = "Slash";
      hyprland = "slash";
      river = "slash";
    };
    minus = {
      zed = "-";
      vscode = "-";
      neovim = "-";
      herdr = "-";
      ghostty = "minus";
      kitty = "minus";
      umbriel = "Minus";
      niri = "Minus";
      hyprland = "minus";
      river = "minus";
    };
    equal = {
      zed = "=";
      vscode = "=";
      neovim = "=";
      herdr = "=";
      ghostty = "equal";
      kitty = "equal";
      umbriel = "Equal";
      niri = "Equal";
      hyprland = "equal";
      river = "equal";
    };
    plus = {
      zed = "+";
      vscode = "+";
      neovim = "+";
      herdr = "+";
      ghostty = "plus";
      kitty = "plus";
      umbriel = "Plus";
      niri = "Plus";
      hyprland = "plus";
      river = "plus";
    };
    bracketleft = {
      zed = "[";
      vscode = "[";
      neovim = "[";
      herdr = "[";
      ghostty = "left_bracket";
      kitty = "[";
      umbriel = "BracketLeft";
      niri = "BracketLeft";
      hyprland = "bracketleft";
      river = "bracketleft";
    };
    bracketright = {
      zed = "]";
      vscode = "]";
      neovim = "]";
      herdr = "]";
      ghostty = "right_bracket";
      kitty = "]";
      umbriel = "BracketRight";
      niri = "BracketRight";
      hyprland = "bracketright";
      river = "bracketright";
    };
    print = {
      zed = "print";
      vscode = "print";
      neovim = "Print";
      herdr = "print";
      ghostty = "print_screen";
      kitty = "print_screen";
      umbriel = "Print";
      niri = "Print";
      hyprland = "PRINT";
      river = "Print";
    };
    audio_up = {
      umbriel = "XF86AudioRaiseVolume";
      niri = "XF86AudioRaiseVolume";
      hyprland = "XF86AudioRaiseVolume";
      river = "XF86AudioRaiseVolume";
    };
    audio_down = {
      umbriel = "XF86AudioLowerVolume";
      niri = "XF86AudioLowerVolume";
      hyprland = "XF86AudioLowerVolume";
      river = "XF86AudioLowerVolume";
    };
    audio_mute = {
      umbriel = "XF86AudioMute";
      niri = "XF86AudioMute";
      hyprland = "XF86AudioMute";
      river = "XF86AudioMute";
    };
    mic_mute = {
      umbriel = "XF86AudioMicMute";
      niri = "XF86AudioMicMute";
      hyprland = "XF86AudioMicMute";
      river = "XF86AudioMicMute";
    };
    media_play = {
      umbriel = "XF86AudioPlay";
      niri = "XF86AudioPlay";
      hyprland = "XF86AudioPlay";
      river = "XF86AudioPlay";
    };
    media_pause = {
      umbriel = "XF86AudioPause";
      niri = "XF86AudioPause";
      hyprland = "XF86AudioPause";
      river = "XF86AudioPause";
    };
    media_next = {
      umbriel = "XF86AudioNext";
      niri = "XF86AudioNext";
      hyprland = "XF86AudioNext";
      river = "XF86AudioNext";
    };
    media_prev = {
      umbriel = "XF86AudioPrev";
      niri = "XF86AudioPrev";
      hyprland = "XF86AudioPrev";
      river = "XF86AudioPrev";
    };
    brightness_up = {
      umbriel = "XF86MonBrightnessUp";
      niri = "XF86MonBrightnessUp";
      hyprland = "XF86MonBrightnessUp";
      river = "XF86MonBrightnessUp";
    };
    brightness_down = {
      umbriel = "XF86MonBrightnessDown";
      niri = "XF86MonBrightnessDown";
      hyprland = "XF86MonBrightnessDown";
      river = "XF86MonBrightnessDown";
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
      _ = if len == 0 then throw "chord: empty chord string" else null;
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
    else
      throw "chord: unknown target format '${format}'";

  # Serialize a parsed chord (or raw chord string) into a target format string.
  formatChord =
    {
      format,
      modKey ? "super",
    }:
    chordInput:
    let
      c = if builtins.isString chordInput then parseChord chordInput else chordInput;
      mods = map (formatMod { inherit format modKey; }) c.mods;
      key = formatKey format c.key;
    in
    if format == "zed" || format == "herdr" then
      lib.concatStringsSep "-" (mods ++ [ key ])
    else if format == "vscode" || format == "ghostty" || format == "kitty" then
      lib.concatStringsSep "+" (mods ++ [ key ])
    else if format == "umbriel" || format == "niri" then
      lib.concatStringsSep "+" (mods ++ [ key ])
    else if format == "hyprland" then
      lib.concatStringsSep " + " (mods ++ [ key ])
    else if format == "river" then
      {
        mods = if mods == [ ] then "None" else lib.concatStringsSep "+" mods;
        inherit key;
      }
    else if format == "neovim" then
      if mods == [ ] && isAlphaNum c.key then key else "<${lib.concatStringsSep "-" (mods ++ [ key ])}>"
    else
      throw "chord: unknown target format '${format}'";
  # Build a custom chord serializer for any user-defined application.
  # `modMap` maps canonical modifiers (`super`, `ctrl`, `alt`, `shift`, and optionally `mod`).
  # `keyMap` overrides individual key names; `sep` joins modifiers and key; `wrap` wraps the final string.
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
      mods = map (
        m:
        if m == "mod" && (modMap ? mod) then
          modMap.mod
        else
          let
            resolved = if m == "mod" then modKey else m;
          in
          modMap.${resolved} or resolved
      ) c.mods;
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
