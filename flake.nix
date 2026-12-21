{
  description = "Declarative, cross-app keymaps for NixOS, Hjem, and Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-splice = {
      url = "github:flyewic/nix-splice";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-splice,
    }:
    let
      inherit (nixpkgs) lib;
      spliceLib = nix-splice.lib;
      chordLib = import ./lib { inherit lib spliceLib; };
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
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
