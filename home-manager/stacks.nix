{ config, ... }: {
  imports = [
    ({ lib, ... }: {
      options.services.podman.containers = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule (
            { ... }: {
              extraConfig.Unit = {
                Wants = [ "sops-nix.service" ];
                After = [ "sops-nix.service" ];
              };
            }
          )
        );
      };
    })
  ];

  config.nps = {
    hostUid = 1000;
    storageBaseDir = "${config.home.homeDirectory}/stacks";
    externalStorageBaseDir = "${config.home.homeDirectory}/external";

    stacks = {
      homepage.enable = true;

      lldap = {
        enable = true;
        baseDn = "DC=nixhomelab,DC=com";
        jwtSecretFile = config.age.secrets.lldap-jwtSecret.path;
        keySeedFile = config.age.secrets.lldap-keySeed.path;
        adminPasswordFile = config.age.secrets.lldap-adminPassword.path;
        bootstrap = {
          cleanUp = true;
          users = {
            mach = {
              email = "mach@nixhomelab.com";
              displayName = "Mach";
              password_file = config.age.secrets.users-mach-password.path;
              groups = with config.nps.stacks; [
                #immich.oidc.adminGroup
                #paperless.oidc.userGroup
              ];
            };
          };
        };
      };
    };
  };
}
