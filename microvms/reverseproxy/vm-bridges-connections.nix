{
  # Here, we connect the reverse proxy VM's interfaces
  # to the host's bridges

  # only the reverse proxy VM connections are defined here

  systemd.network.networks = {
    # Reverse proxy HOME-facing connection.
    "46-proxy-wan" = {
      matchConfig.Name = "vm-proxy-wan";
      networkConfig.Bridge = "br-uplink";
    };

    # Reverse proxy dedicated firewall connection.
    "47-proxy-fw" = {
      matchConfig.Name = "vm-proxy-fw";
      networkConfig.Bridge = "br-proxy";
    };

    # Reverse proxy to management.
    "48-proxy-mgmt" = {
      matchConfig.Name = "vm-proxy-mgmt";
      networkConfig.Bridge = "br-mgmt";
    };
  };
}
