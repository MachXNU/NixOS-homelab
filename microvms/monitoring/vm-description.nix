{
  microvm.vms.monitoring = {
    config = {
      imports = [
        ./configuration.nix
      ];

      microvm.hypervisor = "qemu";
      microvm.vcpu = 1;
      microvm.mem = 1024;

      microvm.interfaces = [
        {
          type = "tap";
          id = "vm-mon-mon";
          mac = "02:00:00:00:05:01";
        }
        {
          type = "tap";
          id = "vm-mon-mgmt";
          mac = "02:00:00:00:05:02";
        }
      ];
    };
  };
}
