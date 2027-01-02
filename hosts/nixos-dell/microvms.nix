{
  microvm.host.enable = true;

  imports = [
    ../../microvms/firewall/vm-description.nix
    ../../microvms/firewall/vm-bridges-connections.nix

    ../../microvms/internal/vm-description.nix
    ../../microvms/internal/vm-bridges-connections.nix

    ../../microvms/HomeAssistant/default.nix

    ../../microvms/reverseproxy/vm-description.nix
    ../../microvms/reverseproxy/vm-bridges-connections.nix

    ../../microvms/monitoring/vm-description.nix
    ../../microvms/monitoring/vm-bridges-connections.nix
  ];

  microvm.autostart = [
    "firewall"
    "internal"
    "reverseproxy"
    "monitoring"
  ];
}
