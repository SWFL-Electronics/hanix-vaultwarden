{ config, lib, ... }:

let
  settings = config.services.hanix.hanixapp.vaultwarden;
in {
  options.services.hanix.hanixapp.vaultwarden = {
    package = lib.mkOption {
      type = lib.types.package;
      default = null;
    };
    dataPath = lib.mkOption {
      type = lib.types.str;
      default = "/srv/hanix/apps/vaultwarden";
      description = "ZFS-backed Vaultwarden database and attachment path.";
    };
    interface = lib.mkOption {
      type = lib.types.str;
      default = "eth0";
      description = "Private network interface allowed to reach Vaultwarden.";
    };
  };

  config = lib.mkIf settings.enabled {
    assertions = [
      {
        assertion = settings.package != null;
        message = "enabled HaNix Vaultwarden app requires its pinned package";
      }
      {
        assertion = builtins.elem settings.dataPath settings.storage;
        message = "Vaultwarden data must use its declared fleet storage path";
      }
    ];

    services.vaultwarden = {
      enable = true;
      package = settings.package;
      dbBackend = "sqlite";
      config = {
        DATA_FOLDER = settings.dataPath;
        DOMAIN = "https://${settings.web.domain}";
        ROCKET_ADDRESS = "0.0.0.0";
        ROCKET_PORT = settings.port;
        SIGNUPS_ALLOWED = false;
        INVITATIONS_ALLOWED = false;
        WEBSOCKET_ENABLED = true;
      };
    };

    networking.firewall.interfaces.${settings.interface}.allowedTCPPorts = [ settings.port ];
    systemd.services.vaultwarden.wantedBy = lib.mkForce [ ];
    systemd.services.vaultwarden = {
      unitConfig.RequiresMountsFor = [ settings.dataPath ];
      serviceConfig = {
        PrivateUsers = lib.mkForce false;
        ReadWritePaths = [ settings.dataPath ];
      };
    };
    systemd.tmpfiles.rules = [
      "d ${settings.dataPath} 0700 vaultwarden vaultwarden -"
    ];
  };
}
