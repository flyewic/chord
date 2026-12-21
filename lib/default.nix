{ lib }:
let
  chords = import ./chords.nix { inherit lib; };
  targets = import ./targets { inherit lib chords; };
in
{
  inherit chords targets;
  inherit (chords)
    parseChord
    normalizeChords
    formatChord
    mkFormatter
    ;
  inherit (targets)
    expandActions
    ;
}
