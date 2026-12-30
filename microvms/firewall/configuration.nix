{ pkgs, ... }:

{
  networking.hostName = "firewall";

  networking.useNetworkd = true;
  systemd.network.enable = true;

  networking.firewall.enable = true;
  networking.enableIPv6 = false;

  networking.nftables.enable = true;
  networking.nftables.tables."haos-access" = {
    family = "inet";
    content = ''
      chain forward {
        type filter hook forward priority filter; policy drop;

        ct state established,related accept

        iifname "eth0" oifname "eth2" \
          ip saddr 192.168.200.217 \
          ip daddr 10.30.0.20 \
          tcp dport 8123 accept

        iifname "eth6" oifname "eth2" \
          ip saddr 10.70.0.2 \
          ip daddr 10.30.0.20 \
          tcp dport 8123 accept
      }
    '';
  };

  boot.kernel.sysctl = {
    # Enable this in the next stage, together with
    # the complete nftables forwarding policy.
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 0;
  };

  systemd.network.networks = {
    # WAN
    "10-wan" = {
      matchConfig.MACAddress = "02:00:00:00:01:01";

      networkConfig = {
        Address = [ "192.168.200.2/24" ];
        Gateway = "192.168.200.1";
        DNS = [ "192.168.200.1" ];
      };
    };

    # DMZ
    "20-dmz" = {
      matchConfig.MACAddress = "02:00:00:00:01:02";

      networkConfig.Address = [
        "10.20.0.1/24"
      ];
    };

    # Internal
    "30-internal" = {
      matchConfig.MACAddress = "02:00:00:00:01:03";

      networkConfig.Address = [
        "10.30.0.1/24"
      ];
    };

    # Management
    "40-mgmt" = {
      matchConfig.MACAddress = "02:00:00:00:01:04";

      networkConfig.Address = [
        "10.40.0.1/24"
      ];
    };

    # WireGuard transit
    "50-vpn" = {
      matchConfig.MACAddress = "02:00:00:00:01:05";

      networkConfig.Address = [
        "10.50.0.1/29"
      ];
    };

    "60-iot" = {
      matchConfig.MACAddress = "02:00:00:00:01:06";

      networkConfig = {
        Address = [ "192.168.60.1/24" ];
        DHCPServer = true;
      };

      dhcpServerConfig = {
        PoolOffset = 100;
        PoolSize = 100;
      };
    };

    # Reverse Proxy
    "70-proxy" = {
      matchConfig.MACAddress = "02:00:00:00:01:07";

      networkConfig.Address = [
        "10.70.0.1/30"
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    iproute2
    nftables
    tcpdump
  ];

  users.users.root = {
    password = "root";
    hashedPassword = null;
  };

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "yes";
      PasswordAuthentication = true;
    };
  };

  networking.firewall.interfaces.eth5.allowedUDPPorts = [ 67 ];

  # NixOS release used when
  # initially deploying this guest.
  system.stateVersion = "26.11";
}
