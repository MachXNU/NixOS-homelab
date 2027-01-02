{
  # Here, we connect the monitoring VM's interfaces
  # to the host's bridges

  # only the monitoring VM connections are defined here

  systemd.network.networks = {
    # Internal network connection.
    "10-mon-mon" = {
      matchConfig.Name = "vm-mon-mon";
      networkConfig.Bridge = "br-monitoring";
    };
    # Management network connection.
    "20-mon-mgmt" = {
      matchConfig.Name = "vm-mon-mgmt";
      networkConfig.Bridge = "br-mgmt";
    };
  };
}
