{ config, ... }:
{
  config.nps.hostIP4Address = "192.168.200.216";

  imports = [
    ./secrets-hm.nix
  ];
}
