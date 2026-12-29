{
  config,
  pkgs,
  nix-podman-stacks,
  nvf,
  hostname,
  ...
}:

{
  imports = [
    nix-podman-stacks.homeModules.nps
    nvf.homeManagerModules.default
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
}
