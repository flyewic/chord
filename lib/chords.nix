# Canonical chord parser, validator, and formatter builder.
{ lib }:
let
  keys = import ./keys.nix;
  inherit (keys) validModifiers modOrder validSpecialKeys;

  isAlphaNum = s: builtins.match "^[a-z0-9]$" s != null;
  isFunctionKey = s: builtins.match "^f([1-9]|1[0-2])$" s != null;
  isSpecialKey = s: builtins.elem s validSpecialKeys;

  validateKey =
    raw:
    if isAlphaNum raw || isFunctionKey raw || isSpecialKey raw then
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

  # Build a chord serializer for any built-in or user-defined application.
  mkFormatter =
    {
      name ? "custom",
      sep ? "+",
      modMap ? {
        super = "super";
        ctrl = "ctrl";
        alt = "alt";
        shift = "shift";
      },
      keyMap ? { },
      upperAlpha ? false,
      upperFn ? false,
      strictSpecialKeys ? false,
      wrap ? (s: s),
      join ? null,
    }:
    {
      modKey ? "super",
    }:
    chordInput:
    let
      c = if builtins.isString chordInput then parseChord chordInput else chordInput;
      rawMods = if builtins.elem "mod" c.mods then builtins.filter (m: m != modKey) c.mods else c.mods;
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
        else if strictSpecialKeys && isSpecialKey c.key then
          throw "chord: key '${c.key}' is not supported by target format '${name}'"
        else if upperFn && isFunctionKey c.key then
          lib.toUpper c.key
        else if upperAlpha && isAlphaNum c.key then
          lib.toUpper c.key
        else
          c.key;
    in
    if join != null then
      join {
        inherit mods key c;
      }
    else
      wrap (lib.concatStringsSep sep (mods ++ [ key ]));
in
{
  inherit
    keys
    validModifiers
    isAlphaNum
    isFunctionKey
    parseChord
    normalizeChords
    mkFormatter
    ;
}
