{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix.url = "github:ryantm/agenix";
    nix-podman-stacks = {
      url = "github:Tarow/nix-podman-stacks/v0.21.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

outputs = inputs@{ self, nixpkgs, home-manager, ... }:
  let
    hostnames = [
      "nixos-asustor"
      "nixos-dell"
    ];

    mkHost = hostname:
      nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = {
          inherit inputs;
        };

        modules = [
          ({ pkgs, ... }: {
            # Set hostname
            networking.hostName = hostname;

            # Host-specific imports
            imports = [
              ./hosts/${hostname}/hardware-configuration.nix
              ./hosts/common/configuration.nix
            ];
          })

          # Common modules
          home-manager.nixosModules.home-manager

          {
            home-manager.extraSpecialArgs = {
              nix-podman-stacks = inputs.nix-podman-stacks;
              inherit hostname;
            };

            home-manager.users.admin = import ./home-manager/home.nix;
          }
        ];
      };

  in {
    nixosConfigurations = nixpkgs.lib.genAttrs hostnames mkHost;
  };
}
