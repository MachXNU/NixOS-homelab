{
  config,
  pkgs,
  nix-podman-stacks,
  hostname,
  ...
}:

{
  imports = [
    nix-podman-stacks.homeModules.nps
    ./git.nix
    ./ssh.nix
    ./stacks.nix
    ../hosts/${hostname}/home.nix
  ];

  home.stateVersion = "26.11";
  home.username = "admin";
  home.homeDirectory = "/home/admin";

  programs.git.enable = true;
}
