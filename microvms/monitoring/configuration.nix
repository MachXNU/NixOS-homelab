{ pkgs, ... }:

{
  imports = [
    ./prometheus.nix
    ./loki.nix
    ./grafana.nix
  ];

  networking.hostName = "monitoring";

  networking.useNetworkd = true;
  systemd.network.enable = true;

  networking.firewall.enable = true;
  networking.enableIPv6 = false;

  networking.nftables.enable = true;

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 0;
    "net.ipv6.conf.all.forwarding" = 0;
  };

  systemd.network.networks = {
    "10-monitoring" = {
      matchConfig.MACAddress = "02:00:00:00:05:01";

      networkConfig = {
        Address = [ "10.50.0.10/24" ];
      };
    };

    "20-mgmt" = {
      matchConfig.MACAddress = "02:00:00:00:05:02";

      networkConfig = {
        Address = [ "10.40.0.5/24" ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    iproute2
    nftables
    tcpdump
    curl
    dig
  ];

  users.users.root = {
    password = "root";
    hashedPassword = null;
  };

  users.groups.grafana.gid = 196;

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
