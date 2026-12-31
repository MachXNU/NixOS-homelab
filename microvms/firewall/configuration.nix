{ pkgs, ... }:

{
  networking.hostName = "firewall";

  networking.useNetworkd = true;
  systemd.network.enable = true;

  networking.firewall.enable = true;
  networking.enableIPv6 = true;

  networking.nftables.enable = true;
  networking.nftables.tables."haos-access" = {
    family = "inet";
    content = ''
      chain forward {
        type filter hook forward priority filter; policy drop;

        ct state established,related accept

        # Existing HOME client -> HAOS
        iifname "eth0" oifname "eth2" \
          ip saddr 192.168.200.217 \
          ip daddr 10.30.0.20 \
          tcp dport 80 accept

        # Existing reverseproxy -> HAOS
        iifname "eth6" oifname "eth2" \
          ip saddr 10.70.0.2 \
          ip daddr 10.30.0.20 \
          tcp dport 80 accept

        # HAOS -> public internet only
        iifname "eth2" oifname "eth0" \
          ip saddr 10.30.0.20 \
          ip daddr {
            0.0.0.0/8,
            10.0.0.0/8,
            100.64.0.0/10,
            127.0.0.0/8,
            169.254.0.0/16,
            172.16.0.0/12,
            192.0.0.0/24,
            192.0.2.0/24,
            192.168.0.0/16,
            198.18.0.0/15,
            198.51.100.0/24,
            203.0.113.0/24,
            224.0.0.0/4,
            240.0.0.0/4
          } drop

        # HAOS -> DNS, HTTP, HTTPS
        iifname "eth2" oifname "eth0" \
          ip saddr 10.30.0.20 \
          meta l4proto { tcp, udp } th dport 53 accept

        iifname "eth2" oifname "eth0" \
          ip saddr 10.30.0.20 \
          tcp dport { 80, 443 } accept

        iifname "eth2" oifname "eth0" \
          ip saddr 10.30.0.20 \
          udp dport 443 accept
      }
    '';
  };
  networking.nftables.tables."haos-nat" = {
    family = "ip";
    content = ''
      chain postrouting {
        type nat hook postrouting priority srcnat; policy accept;

        oifname "eth0" ip saddr 10.30.0.20 masquerade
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
        "fdf5:6482:d25d:30::1/64"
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
        Address = [
          "192.168.60.1/24"
          "fdf5:6482:d25d:60::1/64"
        ];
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
