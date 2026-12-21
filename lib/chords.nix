# Canonical chord parser, validator, and per-application key serializers.
{ lib }:
let
  keys = import ./keys.nix;
  inherit (keys) validModifiers modOrder specialKeys;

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
