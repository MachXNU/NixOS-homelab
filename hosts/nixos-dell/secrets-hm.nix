{ config, ... }: {
  age.secretsDir = "/run/user/${toString config.nps.hostUid}/agenix";

  age.secrets = {
    lldap-jwtSecret.file = ../../secrets/lldap/jwtSecret.age;
    lldap-keySeed.file = ../../secrets/lldap/keySeed.age;
    lldap-adminPassword.file = ../../secrets/lldap/adminPassword.age;
    users-mach-password.file = ../../secrets/users/mach/password;
    ddnsupdater-noip-password.file = ../../secrets/ddns-updater/noip-password.age;
  };
}
