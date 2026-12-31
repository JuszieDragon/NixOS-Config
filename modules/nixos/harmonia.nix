{
  catalog,
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = catalog.services.harmonia;
  caddyHostIp = catalog.hosts.${builtins.head catalog.services.caddy.hosts}.ip;
in
lib.mkIf cfg.isEnabled {
  users.users.harmonia = {
    isSystemUser = true;
    group = "harmonia";
  };
  users.groups.harmonia = { };

  age.secrets.harmonia = {
    file = inputs.self + /secrets/harmonia.age;
    owner = "harmonia";
    group = "harmonia";
  };

  systemd = {
    tmpfiles.rules = [
      "d /var/lib/nix-cache-roots 0755 root root -"
      "L+ /nix/var/nix/gcroots - - - - /var/lib/nix-cache-roots"
    ];
  };

  services = {
    harmonia.cache = {
      enable = true;
      settings = {
        sign_key_paths = [ config.age.secrets.harmonia.path ];
        bind = "[::]:${cfg.portString}";
      };
    };
    caddy.virtualHosts."cache.${catalog.domain}".extraConfig = ''
      reverse_proxy ${caddyHostIp}:${cfg.portString} {
        flush_interval -1
      }
    '';
  };
}
