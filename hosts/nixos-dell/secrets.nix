_: {
  age.secrets = {
    wifi-ap-password.file = ../../secrets/networking/NixOS-IoT-password.age;
    wireguard-private-key = {
      file = ../../secrets/wireguard/private-key.age;
      path = "/run/wireguard-secrets/private-key";
      symlink = false;
    };
  };
}
