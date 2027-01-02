{
  # Here, we define the bridges that reside on the host
  # We don't define who connects to them yet
  # (at least not in this file)

  systemd.network.netdevs = {
    "10-br-uplink".netdevConfig = {
      Name = "br-uplink";
      Kind = "bridge";
    };

    "20-br-dmz".netdevConfig = {
      Name = "br-dmz";
      Kind = "bridge";
    };

    "30-br-internal".netdevConfig = {
      Name = "br-internal";
      Kind = "bridge";
    };

    "40-br-mgmt".netdevConfig = {
      Name = "br-mgmt";
      Kind = "bridge";
    };

    "50-br-monitoring" = {
      netdevConfig = {
        Name = "br-monitoring";
        Kind = "bridge";
      };
    };

    "60-br-iot".netdevConfig = {
      Name = "br-iot";
      Kind = "bridge";
    };

    "70-br-proxy".netdevConfig = {
      Name = "br-proxy";
      Kind = "bridge";
    };
  };
}
