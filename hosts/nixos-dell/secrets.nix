_: {
  age.secrets = {
    wifi-ap-password.file = ../../secrets/networking/NixOS-IoT-password.age;
    wireguard-private-key = {
      file = ../../secrets/wireguard/private-key.age;
      path = "/run/wireguard-secrets/private-key";
      symlink = false;
    };
    grafana-secret-key = {
      file = ../../secrets/monitoring/grafana-secret-key.age;
      path = "/run/grafana-secrets/secret-key";
      symlink = false;
      owner = "root";
      group = "grafana-secrets";
      mode = "0440";
    };
  };
}
