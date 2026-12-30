{
  systemd.tmpfiles.rules = [
    "d /var/lib/libvirt/images 0755 root root -"
  ];

  services.haos = {
    enable = true;
    user = "admin";

    networking.enable = false;

    guest = {
      enable = true;
      bridge = "br-internal";

      memoryMB = 4096;
      vcpus = 2;
      diskSizeGB = 32;
    };
  };
}
