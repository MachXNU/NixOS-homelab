{
  # Here, we connect the internal VM's interfaces
  # to the host's bridges

  # only the internal VM connections are defined here

  systemd.network.networks = {
    # Internal network connection.
    "44-int-int" = {
      matchConfig.Name = "vm-int-internal";
      networkConfig.Bridge = "br-internal";
    };
    # Management network connection.
    "45-int-mgmt" = {
      matchConfig.Name = "vm-int-mgmt";
      networkConfig.Bridge = "br-mgmt";
    };
  };
}
