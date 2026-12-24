{
  catalog,
  inputs,
  pkgs,
  ...
}:
let
  modulesRoot = ../../modules/nixos;

  modulesImports = map (module: modulesRoot + module) [
    /desktop.nix
    /feishin.nix
    /wireguard.nix
  ];

  serviceImports = catalog.servicePathsForHost;

in
{
  imports = [
    ./hardware-configuration.nix
    ./shares.nix
    ./syncthing.nix
    ../default.nix
  ]
  ++ modulesImports
  ++ serviceImports;

  boot = {
    kernel.sysctl = {
      "vm.swappiness" = 100;
      "vm.page-cluster" = 0;
      "vm.watermark_scale_factor" = 125; # reclaim earlier, avoid latency cliffs
      "vm.max_map_count" = 1048576; # Proton/DXVK requirement (Fedora/Arch default)
    };
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = false;
    };
  };

  hardware = {
    asahi = {
      enable = true;
      peripheralFirmwareDirectory = inputs.self + /firmware;
    };
    bluetooth.enable = true;
    graphics.enable = true;
  };

  networking = {
    hostName = "eden";
    firewall.enable = false;
    networkmanager = {
      enable = true;
      wifi.backend = "iwd";
    };
  };

  environment.systemPackages = with pkgs; [
    brightnessctl
    foliate
    prismlauncher

    vulkan-tools
    glfw
    openal
    libglvnd
    mesa

    inputs.tangled.packages.${pkgs.stdenv.hostPlatform.system}.cli
  ];

  programs = {
    steam-asahi = {
      enable = true;
      backend = "arm64";
    };
  };

  users = {
    # cleanup logs for steam-asahi
    groups.plugdev = { };
    users = {
      justin.extraGroups = [
        "kvm"
        "video"
        "render"
      ];
      greeter.extraGroups = [
        "render"
        "video"
      ];
    };
  };

  security.pam.services.greetd.enableGnomeKeyring = true;

  # allow old gtk for steam-asahi
  nixpkgs.config = {
    problems.handlers = {
      "gtk+".broken = "warn"; # or "ignore"
    };
  };

  services = {
    libinput.enable = true;
    logind = {
      enable = true;
      settings.Login = {
        HandlePowerKey = "ignore";
        HandlePowerKeyLongPress = "ignore";
        PowerKeyIgnoreInhibited = "yes";
      };
    };
    upower.enable = true;
    power-profiles-daemon.enable = true;
    pipewire = {
      enable = true;
      # Opens UDP ports 6001-6002 if your firewall is enabled
      raopOpenFirewall = true;

      extraConfig.pipewire."10-airplay" = {
        "context.modules" = [
          {
            name = "libpipewire-module-raop-discover";
            # Optional: uncomment and increase if you hear dropouts or glitches
            # args = {
            #   "raop.latency.ms" = 500;
            # };
          }
        ];
      };
    };
  };

  system.stateVersion = "26.11"; # Did you read the comment?
}
