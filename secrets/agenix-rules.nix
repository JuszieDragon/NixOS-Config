let
  revachol = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHn3vUHi5t6k5W/1P5VdFZtlvZmWbnk/S6qKMXVtBkar";
  #remember agenix uses ~/.ssh by default, not /etc/ssh
  night-city = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGtlt9IOh+D0TKdQNhD2Gjlvkf4zdgguDuYzAj34Vg9g";
  soul-matrix = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIld/b48XwprSugh38a7ENoYchexDL6ANEbnKYWGljoq";
  last-defence-academy = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsLqXr/dETjYP3ZlWFTn9yZ1euzbl6hFTj9CwXKYlXY";
  eden-old = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJR2UrdB3XxtNZVi5Ggz4h+tkvhMb/91VuOkO/O/GCqD";
  eden = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDy3F+Jlmmceb4aw9mbaaarB+W3+jIBiVX7v8mG8+VBF";
  mementos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBK9AIVTPw0c79m2JD7YlsGXvtCYoeMDB5nvaojQANiO";

  servers = [
    night-city
    soul-matrix
    last-defence-academy
    mementos
  ];
  users = [
    revachol
    eden
    eden-old
  ];

  keys = users ++ servers;

  list =
    files:
    builtins.listToAttrs (
      map (name: {
        name = "${name}.age";
        value = {
          publicKeys = keys;
        };
      }) files
    );
  listInSubdir =
    subDir: files:
    builtins.listToAttrs (
      map (name: {
        name = "${subDir}/${name}.age";
        value = {
          publicKeys = keys;
        };
      }) files
    );

in
list [
  "a2o4"
  "caddy"
  "forgejo-admin-password"
  "grafana-key"
  "harmonia"
  "kavita"
  "radicale"
  "radicale-password"
  "restic-server-password"
  "restic-repository-url"
  "romm"
  "romm-db"
  "scrutiny-gotify"
  "share"
  "vpn"
  "wireguard"
  "yarr"
  "tangled-knot"
] // listInSubdir "syncthing" [
  "gui-password"
  "eden-key"
  "eden-cert"
  "soul-matrix-key"
  "soul-matrix-cert"
  "revachol-key"
  "revachol-cert"
] // listInSubdir "nixflix" [
  "sonarr-api-key"
  "sonarr-password"
  "radarr-api-key"
  "radarr-password"
  "lidarr-api-key"
  "lidarr-password"
  "prowlarr-api-key"
  "prowlarr-password"
  "jellyfin-justin-password"
  "jellyfin-api-key"
  "slskd-password"
  "slskd-api-key"
  "soulseek-username"
  "soulseek-password"
  "aurral-api-key"
  "aurral-password"
  "navidrome-justin-password"
  "pinchflat-env"
]
