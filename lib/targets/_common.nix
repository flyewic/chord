# Shared helpers for chord target generators.
{ lib, chords }:
let
  inherit (chords) normalizeChords formatChord;

  # Quote an argument only when it is empty or contains whitespace/shell metacharacters.
  escapeArg =
    a: if a != "" && builtins.match "[A-Za-z0-9_@%+=:,./-]+" a != null then a else lib.escapeShellArg a;

  formatCmd =
    ctx: cmd:
    if cmd == [ ] then
      throw "chord: ${ctx} exec entry has an empty 'cmd' list"
    else
      lib.concatMapStringsSep " " escapeArg cmd;

  # Assert that a list of entries contains no duplicate keys according to `keyFn`.
  assertUniqueBy =
    keyFn: targetName: entries:
    let
      step =
        seen: e:
        let
          k = keyFn e;
        in
        if seen ? ${k} then
          throw "chord: duplicate key '${k}' in ${targetName} target (conflicts between '${seen.${k}}' and '${e.action or k}')"
        else
          seen // { ${k} = e.action or k; };
      _ = lib.foldl' step { } entries;
    in
    builtins.seq _ entries;

  assertUniqueKeys = assertUniqueBy (e: e.key);

  # Normalize `Mod+` to resolved `modKey` so `mod+q` and `super+q` (with `modKey = "super"`)
  # are caught as duplicates in Umbriel and Niri.
  resolveModPrefix =
    modKey: key:
    let
      resolved = if modKey == "alt" then "Alt+" else "Super+";
    in
    lib.replaceStrings [ "Mod+" ] [ resolved ] key;

  # Expand an action attrset (`{ actionName = chordOrList; }`) using a mapping table
  # (`{ actionName = targetSpec; }`) into a list of `{ key, spec, action }`.
  expandActions =
    {
      format ? null,
      formatter ? null,
      modKey ? "super",
      actions,
      table,
    }:
    let
      fmt =
        if formatter != null then
          formatter
        else if format != null then
          formatChord { inherit format modKey; }
        else
          throw "chord: expandActions requires either 'format' or 'formatter'";
    in
    lib.concatLists (
      lib.mapAttrsToList (
        actionName: chordVal:
        if table ? ${actionName} then
          map (c: {
            action = actionName;
            key = fmt c;
            spec = table.${actionName};
          }) (normalizeChords chordVal)
        else
          [ ]
      ) actions
    );

in
{
  inherit
    escapeArg
    formatCmd
    assertUniqueBy
    assertUniqueKeys
    resolveModPrefix
    expandActions
    ;
}
