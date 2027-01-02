{
  systemd.network.networks = {

    # Physical NIC joins the uplink bridge.
    "10-physical" = {
      matchConfig.Name = "enp2s0";
      networkConfig.Bridge = "br-uplink";
    };

    "20-uplink" = {
      matchConfig.Name = "br-uplink";

      networkConfig = {
        DHCP = "ipv4";
      };
    };

    "30-wifi" = {
      matchConfig.Name = "wlp3s0";
      networkConfig.Bridge = "br-iot";
    };

    "40-br-internal" = {
      matchConfig.Name = "br-internal";
      networkConfig.ConfigureWithoutCarrier = true;
    };

    # Host management connectivity.
    "50-host-management" = {
      matchConfig.Name = "br-mgmt";

      networkConfig.Address = [
        "10.40.0.2/24"
      ];
      networkConfig.ConfigureWithoutCarrier = true;
    };

    "60-br-iot" = {
      matchConfig.Name = "br-iot";
      networkConfig.ConfigureWithoutCarrier = true;
    };

    "70-br-proxy" = {
      matchConfig.Name = "br-proxy";
      networkConfig.ConfigureWithoutCarrier = true;
    };

    "80-br-monitoring" = {
      matchConfig.Name = "br-monitoring";
      networkConfig.ConfigureWithoutCarrier = true;
    };
  };
}
