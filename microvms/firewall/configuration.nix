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

        # WireGuard clients -> CoreDNS
        iifname "wg0" oifname "enp0s6" \
          ip saddr 10.60.0.0/24 \
          ip daddr 10.30.0.10 \
          meta l4proto { tcp, udp } th dport 53 accept

        # Internal CoreDNS -> upstream DNS
        iifname "enp0s6" oifname "enp0s4" \
          ip saddr 10.30.0.10 \
          ip daddr 192.168.200.1 \
          meta l4proto { tcp, udp } th dport 53 accept

        # Home Assistant -> Matter devices on IoT network
        iifname "enp0s6" oifname "enp0s8" \
          ip6 saddr fdf5:6482:d25d:30::/64 \
          ip6 daddr fdf5:6482:d25d:60::/64 \
          meta l4proto { tcp, udp } th dport 5540 accept

        # Existing HOME client -> HAOS
        iifname "enp0s4" oifname "enp0s6" \
          ip saddr 192.168.200.217 \
          ip daddr 10.30.0.20 \
          tcp dport 80 accept

        # Existing reverseproxy -> HAOS
        iifname "enp0s9" oifname "enp0s6" \
          ip saddr 10.70.0.2 \
          ip daddr 10.30.0.20 \
          tcp dport 80 accept

        # HAOS -> public internet only
        iifname "enp0s6" oifname "enp0s4" \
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
        iifname "enp0s6" oifname "enp0s4" \
          ip saddr 10.30.0.20 \
          meta l4proto { tcp, udp } th dport 53 accept

        iifname "enp0s6" oifname "enp0s4" \
          ip saddr 10.30.0.20 \
          tcp dport { 80, 443 } accept

        iifname "enp0s6" oifname "enp0s4" \
          ip saddr 10.30.0.20 \
          udp dport 443 accept

        # WireGuard -> Home Assistant
        iifname "wg0" oifname "enp0s6" \
          ip saddr 10.60.0.0/24 \
          ip daddr 10.30.0.20 \
          tcp dport 80 accept

        # WireGuard reverse proxy
        iifname "wg0" oifname "enp0s4" \
          ip saddr 10.60.0.0/24 \
          ip daddr 192.168.200.3 \
          tcp dport { 80, 443 } accept
        
        # Re-add only for adding Matter devices with phone
        # iifname "enp0s8" oifname "enp0s6" \
        #   ip saddr 192.168.60.0/24 \
        #   ip daddr 10.30.0.20 \
        #   tcp dport 80 accept
      }
    '';
  };
  networking.nftables.tables."haos-nat" = {
    family = "ip";
    content = ''
      chain postrouting {
        type nat hook postrouting priority srcnat; policy accept;

        # Internal CoreDNS and HAOS -> WAN
        oifname "enp0s4" ip saddr { 10.30.0.10, 10.30.0.20 } masquerade
      }
    '';
  };

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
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

      networkConfig = {
        Address = [
          "10.30.0.1/24"
          "fdf5:6482:d25d:30::1/64"
        ];
        IPv6SendRA = true;
      };
      ipv6Prefixes = [
        {
          Prefix = "fdf5:6482:d25d:30::/64";
        }
      ];
    };

    # Management
    "40-mgmt" = {
      matchConfig.MACAddress = "02:00:00:00:01:04";

      networkConfig.Address = [
        "10.40.0.1/24"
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
        IPv6SendRA = true;
      };

      ipv6Prefixes = [
        {
          Prefix = "fdf5:6482:d25d:60::/64";
        }
      ];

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

  services.resolved.settings.Resolve.MulticastDNS = "no";
  services.avahi = {
    enable = true;
    openFirewall = false;

    settings = {
      server = {
        allow-interfaces = [
          "enp0s6"
          "enp0s8"
        ];
        use-ipv4 = false;
        use-ipv6 = true;
      };

      reflector = {
        enable-reflector = true;
      };
    };
  };

  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.60.0.1/24" ];
    listenPort = 51820;
    privateKeyFile = "/run/wireguard-key/private-key";

    peers = [
      # iPhone
      {
        publicKey = "gYfAF9TFc4mTfo8irvkmRGbaPamG/WnXFzFyKQR3yFo=";
        allowedIPs = [ "10.60.0.2/32" ];
      }
      # Aurora J604
      {
        publicKey = "bl4Lv/Pn+6hRbPI+6Ibt7pg30dNORsC+FUrmXLNc3lU=";
        allowedIPs = [ "10.60.0.3/32" ];
      }
    ];
  };

  networking.firewall.interfaces = {
    enp0s4.allowedUDPPorts = [ 51820 ];
    enp0s6.allowedUDPPorts = [ 5353 ];
    enp0s8.allowedUDPPorts = [
      67
      5353
    ];
  };

  environment.systemPackages = with pkgs; [
    iproute2
    nftables
    tcpdump
    wireguard-tools
    dig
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

  # NixOS release used when
  # initially deploying this guest.
  system.stateVersion = "26.11";
}
