{ lib }:
let
  chords = import ./chords.nix { inherit lib; };
  targetsPkg = import ./targets { inherit lib chords; };
  inherit (targetsPkg) formats;

  formatChord =
    {
      format,
      modKey ? "super",
    }:
    if formats ? ${format} then
      formats.${format} { inherit modKey; }
    else
      throw "chord: unknown target format '${format}'";

  # Public `expandActions` accepts either `formatter` or built-in `format` name.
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
    targetsPkg.expandActions {
      formatter = fmt;
      inherit actions table;
    };

  targets = (builtins.removeAttrs targetsPkg [ "formats" ]) // {
    inherit expandActions;
  };
in
{
  inherit
    chords
    formats
    targets
    formatChord
    expandActions
    ;
  inherit (chords)
    parseChord
    normalizeChords
    mkFormatter
    ;
}
