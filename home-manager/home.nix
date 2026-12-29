{
  pkgs,
  nix-podman-stacks,
  nvf,
  agenix,
  hostname,
  ...
}:

{
  imports = [
    nix-podman-stacks.homeModules.nps
    nvf.homeModules.default
    agenix.homeManagerModules.default
    ./git.nix
    ./ssh.nix
    ./nvf.nix
    ./stacks.nix
    ../hosts/${hostname}/home.nix
  ];

  home.stateVersion = "26.11";
  home.username = "admin";
  home.homeDirectory = "/home/admin";

  programs.git.enable = true;

  home.packages = [
    agenix.packages.${pkgs.system}.default
  ];
}
