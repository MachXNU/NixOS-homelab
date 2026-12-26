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

  outputs = { self, nixpkgs, nix-podman-stacks, home-manager, ... }:
    # We define a hostname here because it's used multiple times
    let hostname = "nixos-asustor";
    in {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules =
          [ ({ pkgs, ... }: {
              # Enable flakes experimental feature
              nix = {
                package = pkgs.nixVersions.latest;
                extraOptions = ''
                  experimental-features = nix-command flakes pipe-operators
                '';
                registry.nixpkgs.flake = nixpkgs;
              };

              # Set the hostname
              networking.hostName = "${hostname}";

              # Import our system configuration
              imports = [
                ./hardware-configuration.nix
                ./configuration.nix
              ];
            })

            home-manager.nixosModules.home-manager
            {
              home-manager.extraSpecialArgs = {
                inherit nix-podman-stacks;
              };

              home-manager.users.admin = import ./home-manager/home.nix;
            }
          ];
      };
    };
}
