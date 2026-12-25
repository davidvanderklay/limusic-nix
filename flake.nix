{
  description = "Nix flake for the Limusic desktop app";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          limusic = pkgs.callPackage ./package.nix { };
          limusic-beta = pkgs.callPackage ./package-beta.nix { };
        in
        {
          inherit limusic limusic-beta;
          default = limusic;
        }
      );

      apps = forAllSystems (system: {
        default = {
          meta = {
            description = "Limusic desktop app";
          };
          type = "app";
          program = "${toString self.packages.${system}.default}/bin/limusic";
        };
        limusic-beta = {
          meta = {
            description = "Limusic 2.0 beta desktop app";
          };
          type = "app";
          program = "${toString self.packages.${system}.limusic-beta}/bin/limusic-beta";
        };
      });

      checks = forAllSystems (system: {
        limusic = self.packages.${system}.default;
        limusic-beta = self.packages.${system}.limusic-beta;
      });
    };
}
