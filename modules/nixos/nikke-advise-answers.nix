{ catalog, lib, ... }:
let
  cfg = catalog.services.nikke-advise-answers;
  stateDir = "/state/nikke-advise-answers";
in
lib.mkIf cfg.isEnabled {
  services.nikke-advise-answers = {
    enable = cfg.isEnabled;
    inherit (cfg) port;
    dbPath = stateDir + "/db.sqlite";
  };

  #this runs after the intial service systemd service so rebuild needs to be done twice to successfully rebuild
  #consider a custom config option that another modules reads from and creates the state for it
  systemd.tmpfiles.settings.nikke-advise-answers."${stateDir}".d = {
    user = "nikke-advise-answers";
    group = "nikke-advise-answers";
    mode = "0775";
  };
}
