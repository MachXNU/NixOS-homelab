{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-podman-stacks = {
      url = "github:Tarow/nix-podman-stacks/v0.21.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    haos.url = "github:Kex1016/haos-flake";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      agenix,
      home-manager,
      microvm,
      haos,
      ...
    }:
    let
      hostnames = [
        "nixos-asustor"
        "nixos-dell"
      ];

      mkHost =
        hostname:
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
                ./hosts/${hostname}/configuration.nix
                ./hosts/common/configuration.nix
              ];
            })

            # Common modules
            home-manager.nixosModules.home-manager

            {
              home-manager.extraSpecialArgs = {
                nix-podman-stacks = inputs.nix-podman-stacks;
                nvf = inputs.nvf;
                inherit hostname agenix;
              };

              home-manager.users.admin = import ./home-manager/home.nix;
            }

            microvm.nixosModules.host
            haos.nixosModules.default
            agenix.nixosModules.default
          ];
        };

    in
    {
      nixosConfigurations = nixpkgs.lib.genAttrs hostnames mkHost;
    };
}
