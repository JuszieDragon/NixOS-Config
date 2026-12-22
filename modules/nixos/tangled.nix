{
  catalog,
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (catalog) domain;
  cfg = catalog.services.tangled;
  stateDir = "/state/tangled/knot";
in
lib.mkIf cfg.isEnabled {
  age.secrets = {
    tangled-knot.file = inputs.self + /secrets/tangled-knot.age;
  };

  services.tangled.knot-rs = {
    enable = true;
    inherit stateDir;
    environmentFile = config.age.secrets.tangled-knot.path;
    settings = {
      server = {
        hostname = "knot.${domain}";
        admins = [ "did:plc:qoleschg3zehryehmlnjqivi" ];
        listen_addr = "127.0.0.1:${cfg.portString}";
      };
      atproto.plc_directory = "https://plc.directory";
      lfs.store_path = stateDir + "/lfs";
      contact.email = "jusziedragon@gmail.com";
    };
  };

  # Ensure the directory exists with proper ownership
  systemd.tmpfiles.rules = [
    "d /state/tangled/knot 0750 knot knot -"
    "d /state/tangled/knot/lfs 0750 knot knot -"
  ];

  # Allow the sandboxed service to write to /state/tangled/knot
  systemd.services.knot-rs.serviceConfig.ReadWritePaths = [ "/state/tangled/knot" ];
}
