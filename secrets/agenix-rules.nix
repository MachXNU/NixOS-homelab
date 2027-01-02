let
  nixos-dell = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICjOux3SMBPk0g3E2dOMvixEFtkJbof+ThCZAmbcm/lA";
  nixos-dell-admin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPTctqs7eV5tGvaCJrOM9nBXrz+3/k9ZP619jVZZebaP";
in
{
  "lldap/jwtSecret.age" = {
    publicKeys = [ nixos-dell-admin ];
    armor = true;
  };
  "lldap/keySeed.age" = {
    publicKeys = [ nixos-dell-admin ];
    armor = true;
  };
  "lldap/adminPassword.age" = {
    publicKeys = [ nixos-dell-admin ];
    armor = true;
  };
  "users/mach/password" = {
    publicKeys = [ nixos-dell-admin ];
    armor = true;
  };
  "networking/NixOS-IoT-password.age" = {
    publicKeys = [ nixos-dell ];
    armor = true;
  };
  "wireguard/private-key.age" = {
    publicKeys = [ nixos-dell ];
    armor = true;
  };
  "ddns-updater/noip-password.age" = {
    publicKeys = [ nixos-dell-admin ];
    armor = true;
  };
  "monitoring/grafana-secret-key.age" = {
    publicKeys = [ nixos-dell ];
    armor = true;
  };
}
