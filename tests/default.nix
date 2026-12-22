{
  lib,
  pkgs,
  chordLib,
  self,
}:
let
  fixtures = import ./_fixtures.nix;
in
lib.runTests (
  (import ./chords.nix { inherit chordLib fixtures; })
  // (import ./targets.nix { inherit lib chordLib fixtures; })
  // (import ./modules.nix {
    inherit
      lib
      pkgs
      self
      fixtures
      ;
  })
)
