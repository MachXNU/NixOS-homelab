{
  microvm.vms.internal = {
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
          id = "vm-int-internal";
          mac = "02:00:00:00:02:01";
        }
        {
          type = "tap";
          id = "vm-int-mgmt";
          mac = "02:00:00:00:02:02";
        }
      ];
    };
  };
}
