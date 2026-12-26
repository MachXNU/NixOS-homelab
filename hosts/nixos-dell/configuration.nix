{
  networking.useDHCP = false;
  
  imports = [
    ./microvms.nix
    ./host-bridges-connections.nix
    ./bridges.nix
  ];
}
