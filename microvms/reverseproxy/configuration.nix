{ pkgs, ... }:

{
  networking.hostName = "reverseproxy";

  networking.useNetworkd = true;
  systemd.network.enable = true;

  networking.firewall.enable = true;
  networking.enableIPv6 = false;

  networking.nftables.enable = true;

  boot.kernel.sysctl = {
    # Enable this in the next stage, together with
    # the complete nftables forwarding policy.
    "net.ipv4.ip_forward" = 0;
    "net.ipv6.conf.all.forwarding" = 0;
  };

  systemd.network.networks = {
    # HOME-facing interface
    "10-proxy-wan" = {
      matchConfig.Name = "eth0";

      address = [ "192.168.200.3/24" ];

      routes = [
        { Gateway = "192.168.200.1"; }
      ];
    };

    # Dedicated connection to firewall MicroVM
    "20-proxy-firewall" = {
      matchConfig.Name = "eth1";

      address = [ "10.70.0.2/30" ];

      routes = [
        # Traefik → Home Assistant
        {
          Destination = "10.30.0.20/32";
          Gateway = "10.70.0.1";
        }
        # Traefik → WireGuard clients (return traffic)
        {
          Destination = "10.60.0.0/24";
          Gateway = "10.70.0.1";
        }
      ];
    };

    "30-mgmt" = {
      matchConfig.MACAddress = "02:00:00:00:03:03";

      networkConfig = {
        Address = [ "10.40.0.4/24" ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    iproute2
    nftables
    tcpdump
    curl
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

  services.traefik = {
    enable = true;

    staticConfigOptions = {
      entryPoints.web = {
        address = "192.168.200.3:80";
      };
    };

    dynamicConfigOptions.http = {
      routers.homeassistant = {
        rule = "Host(`homeassistant.home.arpa`)";
        entryPoints = [ "web" ];
        service = "homeassistant";
      };

      services.homeassistant.loadBalancer.servers = [
        { url = "http://10.30.0.20:80"; }
      ];
    };
  };

  networking.firewall.interfaces.eth0.allowedTCPPorts = [ 80 ];

  # NixOS release used when
  # initially deploying this guest.
  system.stateVersion = "26.11";
}
