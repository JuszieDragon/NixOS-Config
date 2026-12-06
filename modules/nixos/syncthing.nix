{
  catalog,
  config,
  inputs,
  lib,
  ...
}:
let
  hostname = config.networking.hostName;
  cfg = catalog.services.syncthing;
  secrets = config.age.secrets;
in
lib.mkIf cfg.isEnabled {
  age.secrets = {
    gui-password = {
      file = inputs.self + /secrets/syncthing/gui-password.age;
      owner = "justin";
    };
    syncthing-cert = {
      file = inputs.self + /secrets/syncthing/${hostname}-cert.age;
      owner = "justin";
    };
    syncthing-key = {
      file = inputs.self + /secrets/syncthing/${hostname}-key.age;
      owner = "justin";
    };
  };

  services.syncthing = {
    enable = true;
    user = "justin";
    group = "users";
    dataDir = "/home/justin";
    guiAddress = "0.0.0.0:${cfg.portString}";
    guiPasswordFile = secrets.gui-password.path;
    key = secrets.syncthing-key.path;
    cert = secrets.syncthing-cert.path;
    settings = {
      gui.user = "justin";
      devices = {
        "revachol" = {
          id = catalog.hosts.revachol.syncthingId;
        };
        "eden" = {
          id = catalog.hosts.eden.syncthingId;
        };
        "soul-matrix" = {
          id = catalog.hosts.soul-matrix.syncthingId;
        };
      };
      folders = {
        "prism-launcher-instances" = {
          devices = [
            "revachol"
            "eden"
            "soul-matrix"
          ];
          ignorePatterns = [
            ".gitignore"
            "**.log"
          ];
        };
      };
    };
  };

  systemd.services.syncthing = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
  };
}
