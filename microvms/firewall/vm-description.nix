{ config, ... }:
let
  hostConfig = config;
in
{
  microvm.vms.firewall = {
    config = {
      imports = [
        ./configuration.nix
      ];

      microvm.hypervisor = "qemu";
      microvm.vcpu = 2;
      microvm.mem = 1024;

      microvm.interfaces = [
        {
          type = "tap";
          id = "vm-fw-wan";
          mac = "02:00:00:00:01:01";
        }
        {
          type = "tap";
          id = "vm-fw-dmz";
          mac = "02:00:00:00:01:02";
        }
        {
          type = "tap";
          id = "vm-fw-internal";
          mac = "02:00:00:00:01:03";
        }
        {
          type = "tap";
          id = "vm-fw-mgmt";
          mac = "02:00:00:00:01:04";
        }
        {
          type = "tap";
          id = "vm-fw-iot";
          mac = "02:00:00:00:01:06";
        }
        {
          type = "tap";
          id = "vm-fw-proxy";
          mac = "02:00:00:00:01:07";
        }
      ];
      microvm.shares = [
        {
          source = "/run/wireguard-secrets";
          mountPoint = "/run/wireguard-key";
          tag = "wireguard-key";
          proto = "virtiofs";
        }
      ];
    };
  };
}
