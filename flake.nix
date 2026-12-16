{
  description = "Build AEL (Agentic Engineering Language) from source with Nix";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          ael = pkgs.callPackage ./package.nix { };
        in
        {
          inherit ael;
          default = ael;
        }
      );

      checks = forAllSystems (system: {
        smoke = nixpkgs.legacyPackages.${system}.callPackage ./tests/smoke.nix {
          inherit (self.packages.${system}) ael;
        };
      });

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.nix-update
              pkgs.actionlint
            ];
          };
        }
      );
    };
}
