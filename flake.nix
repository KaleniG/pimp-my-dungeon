{
  description = "Pimp My Dungeon, an iPhone game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        pimp-my-dungeon = pkgs.callPackage ./package.nix { };
        default = pimp-my-dungeon;
      };

      overlays.default = final: _prev: {
        pimp-my-dungeon = final.callPackage ./package.nix { };
      };

      # programs.pimp-my-dungeon.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./pimp-my-dungeon} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
