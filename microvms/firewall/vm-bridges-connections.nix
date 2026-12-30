{
  # Here, we connect the firewall VM's interfaces
  # to the host's bridges

  # only the firewall VM connections are defined here

  systemd.network.networks = {
    # Firewall WAN.
    "30-fw-wan" = {
      matchConfig.Name = "vm-fw-wan";
      networkConfig.Bridge = "br-uplink";
    };

    # Firewall DMZ.
    "40-fw-dmz" = {
      matchConfig.Name = "vm-fw-dmz";
      networkConfig.Bridge = "br-dmz";
    };

    # Firewall Internal.
    "41-fw-internal" = {
      matchConfig.Name = "vm-fw-internal";
      networkConfig.Bridge = "br-internal";
    };

    # Firewall Management.
    "42-fw-mgmt" = {
      matchConfig.Name = "vm-fw-mgmt";
      networkConfig.Bridge = "br-mgmt";
    };

    # Firewall VPN transit.
    "43-fw-vpn" = {
      matchConfig.Name = "vm-fw-vpn";
      networkConfig.Bridge = "br-vpn";
    };

    # Firewall IoT
    "44-fw-iot" = {
      matchConfig.Name = "vm-fw-iot";
      networkConfig.Bridge = "br-iot";
    };

    # Firewall Reverse Proxy
    "45-fw-proxy" = {
      matchConfig.Name = "vm-fw-proxy";
      networkConfig.Bridge = "br-proxy";
    };
  };
}
