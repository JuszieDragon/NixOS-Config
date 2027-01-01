_:
let
  username = "justin";
in {
  nixflix = {
    enable = true;
    mediaDir = "/tmp/media";
    stateDir = "/tmp/.state";
    downloadsDir = "/tmp/downloads";
    mediaUsers = [ "justin" ];

    postgres.enable = true;

    sonarr = {
      enable = true;
      anime.enable = true;
      config = {
        hostConfig = {
          # port = 8989;
          inherit username;
          password._secret = config.sops.secrets."sonarr/password".path;
        };
        apiKey._secret = config.sops.secrets."sonarr/api_key".path;
      };
    };

    radarr = {
      enable = true;
      anime.enable = true;
      config = {
        hostConfig = {
          # port = 7878;
          inherit username;
          password._secret = config.sops.secrets."radarr/password".path;
        };
        apiKey._secret = config.sops.secrets."radarr/api_key".path;
      };
    };

    lidarr = {
      enable = true;
      config = {
        hostConfig = {
          # port = 8686;
          inherit username;
          password._secret = config.sops.secrets."lidarr/password".path;
        };
        apiKey._secret = config.sops.secrets."lidarr/api_key".path;
      };
    };

    prowlarr = {
      enable = true;
      config = {
        hostConfig = {
          # port = 9696;
          inherit username;
          password._secret = config.sops.secrets."prowlarr/password".path;
        };
        apiKey._secret = config.sops.secrets."prowlarr/api_key".path;
      };
    };

    recyclarr = {
      enable = true;
      cleanupUnmanagedProfiles = true;
    };

    jellyfin = {
      enable = true;
      apiKey._secret = config.sops.secrets."jellyfin/api_key".path;
      users.justin = {
        policy.isAdministrator = true;
        password._secret = config.sops.secrets."jellyfin/admin_password".path;
      };
      libraries.Music = lib.mkForce null;
    };

    slskd = {
      enable = true;
      inherit username;
      password._secret = config.sops.secrets."slskd/password".path;
      apiKey._secret = config.sops.secrets."slskd/api_key".path;
      settings = {
        # web = {
        #   port = 5030;
        #   ip_address = 0.0.0.0;
        # };
        soulseek = {
          username._secret = config.sops.secrets."soulseek/username".path;
          password._secret = config.sops.secrets."soulseek/password".path;
          # listen_port = 50300;
        };
      };
    };

    aurral = {
      enable = true;
      # port = 3001;
      apiKey._secret = config.sops.secrets."aurral/api_key".path;
      settings.users.admin = {
        inherit username;
        role = "admin";
        password._secret = config.sops.secrets."aurral/password".path;
      };
      # slskd.security.localNetworkBypass.enabled = true;
    };

    navidrome = {
      enable = true;
      users."Justin" = {
        userName = username;
        isAdmin = true;
        password._secret = config.sops.secrets."navidrome/admin_password".path;
      };
      # settings = {
      #   Port = 4533;
      # };
    };

    # pinchflat = {
    #   enable = true;
    #   # port = 8945;
    #   secretsFile = config.sops.secrets."pinchflat/env".path;
    # };
  };
}
