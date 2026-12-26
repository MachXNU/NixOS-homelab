{config, ...}: {
  imports = [
    ({lib, ...}: {
      options.services.podman.containers = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule ({...}: {
            extraConfig.Unit = {
              Wants = ["sops-nix.service"];
              After = ["sops-nix.service"];
            };
          })
        );
      };
    })
  ];

  config.nps = {
    hostIP4Address = "192.168.1.29";
    hostUid = 1000;
    storageBaseDir = "${config.home.homeDirectory}/stacks";
    externalStorageBaseDir = "${config.home.homeDirectory}/external";

    stacks = {
      homepage.enable = true;

      monitoring = {
        enable = true;
        grafana = {
          oidc.enable = false;
        };
      };
    };
  };
}
