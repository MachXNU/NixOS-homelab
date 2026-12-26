{
  microvm.host.enable = true;

  imports = [
    ../../microvms/firewall/vm-description.nix
    ../../microvms/firewall/vm-bridges-connections.nix
    
    ../../microvms/internal/vm-description.nix
    ../../microvms/internal/vm-bridges-connections.nix
  ];

  microvm.autostart = [
    "firewall"
    "internal"
  ];
}
