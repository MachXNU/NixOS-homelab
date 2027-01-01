{ pkgs, ... }:

{
  networking.hostName = "internal";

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
    # Internal
    "10-internal" = {
      matchConfig.MACAddress = "02:00:00:00:02:01";

      networkConfig = {
        Address = [ "10.30.0.10/24" ];
        Gateway = "10.30.0.1";
        DNS = [ "1.1.1.1" ];
      };
    };

    "20-mgmt" = {
      matchConfig.MACAddress = "02:00:00:00:02:02";

      networkConfig = {
        Address = [ "10.40.0.3/24" ];
      };
    };
  };

  services.coredns = {
    enable = true;

    config = ''
      .:53 {
        bind 10.30.0.10

        hosts {
          192.168.200.3 homeassistant.home.arpa
          fallthrough
        }

        forward . 192.168.200.1
        cache 300
        errors
      }
    '';
  };

  networking.firewall.interfaces.eth0 = {
    allowedUDPPorts = [ 53 ];
    allowedTCPPorts = [ 53 ];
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
