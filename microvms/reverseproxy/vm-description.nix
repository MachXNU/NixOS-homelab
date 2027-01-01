{
  microvm.vms.reverseproxy = {
    config = {
      imports = [
        ./configuration.nix
      ];

      microvm.hypervisor = "qemu";
      microvm.vcpu = 2;
      microvm.mem = 1024;

      microvm.interfaces = [
        # HOME-facing interface
        {
          type = "tap";
          id = "vm-proxy-wan";
          mac = "02:00:00:00:03:01";
        }

        # Dedicated firewall connection
        {
          type = "tap";
          id = "vm-proxy-fw";
          mac = "02:00:00:00:03:02";
        }

        # Management interface
        {
          type = "tap";
          id = "vm-proxy-mgmt";
          mac = "02:00:00:00:03:03";
        }
      ];
    };
  };
}
