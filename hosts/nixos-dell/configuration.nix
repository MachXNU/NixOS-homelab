{
  networking.useDHCP = false;

  imports = [
    ./secrets.nix
    ./microvms.nix
    ./host-bridges-connections.nix
    ./bridges.nix
    ./wifi-ap.nix
    ./dns.nix
  ];
}
