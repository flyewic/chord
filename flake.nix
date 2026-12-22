{
  description = "Declarative, cross-app keymaps for NixOS, Hjem, and Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      inherit (nixpkgs) lib;
      chordLib = import ./lib { inherit lib; };
      homeManagerModule = import ./modules/home-manager.nix { inherit chordLib; };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;
    in
    {
      lib = chordLib;

      nixosModules.default = import ./modules/nixos.nix { inherit chordLib; };
      hjemModules.default = import ./modules/hjem.nix { inherit chordLib; };
      homeManagerModules.default = homeManagerModule;
      homeModules.default = homeManagerModule;

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tests = import ./tests {
            inherit
              lib
              pkgs
              chordLib
              self
              ;
          };
        in
        {
          tests =
            if tests == [ ] then
              pkgs.runCommand "chord-tests" { } "touch $out"
            else
              throw "chord test failures:\n${lib.generators.toPretty { } tests}";

          formatting = pkgs.runCommand "chord-formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
            find ${self} -name '*.nix' -exec nixfmt --check {} +
            touch $out
          '';

          statix = pkgs.runCommand "chord-statix" { nativeBuildInputs = [ pkgs.statix ]; } ''
            statix check ${self}
            touch $out
          '';

          deadnix = pkgs.runCommand "chord-deadnix" { nativeBuildInputs = [ pkgs.deadnix ]; } ''
            deadnix --fail ${self}
            touch $out
          '';
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.nixfmt-tree
              pkgs.statix
              pkgs.deadnix
            ];
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
