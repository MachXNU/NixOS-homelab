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

      microvm.shares = [
        {
          proto = "virtiofs";
          tag = "prometheus-data";
          source = "/drives/local/monitoring/prometheus";
          mountPoint = "/var/lib/prometheus2";
        }
        {
          proto = "virtiofs";
          tag = "loki-data";
          source = "/drives/local/monitoring/loki";
          mountPoint = "/var/lib/loki";
        }
        {
          proto = "virtiofs";
          tag = "grafana-data";
          source = "/drives/local/monitoring/grafana";
          mountPoint = "/var/lib/grafana";
        }
        {
          source = "/run/grafana-secrets";
          mountPoint = "/run/grafana-secrets";
          tag = "grafana-secret-key";
          proto = "virtiofs";
          readOnly = true;
        }
      ];
    };
  };

  users.groups.grafana-secrets = {
    gid = 196;
  };

  systemd.tmpfiles.rules = [
    "d /drives/local/monitoring/prometheus 0750 255 255 - -"
    "d /drives/local/monitoring/loki 0750 2560 2560 - -"
    "d /drives/local/monitoring/grafana 0750 196 999 - -"
  ];
}
