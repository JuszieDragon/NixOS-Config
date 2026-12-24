{ catalog, pkgs, ... }:

let
  modulesRoot = ../../modules/nixos;

  modulesImports = map (module: modulesRoot + module) [
    /desktop.nix
    /feishin.nix
    /gaming.nix
    /podman.nix
    /scrcpy.nix
    /webhook.nix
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
    #Related to USB PD, should be fine to disable to remove error in logs on boot
    blacklistedKernelModules = [
      "ucsi_acpi"
      # "r8169"
    ];
    # initrd.kernelModules = [ "r8125" ];
    # extraModulePackages = [ config.boot.kernelPackages.r8125 ];
    # kernelModules = [ "r8125" ];
    # loader = {
    #   efi.canTouchEfiVariables = true;
    #   systemd-boot.enable = true;
    # };
    loader = {
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
      grub = {
        enable = true;
        efiSupport = true;
        device = "nodev";
        useOSProber = true;
        extraConfig = /* bash */ ''
          # Detect if drive exists to determine OS to boot
          search --fs-uuid --set switch_drive 1980-01-01-00-00-00-00

          if [ "''${switch_drive}" ] ; then
            # Boot Windows
            set default="2"
          else
            # Boot Linux
            set default="0"
          fi
        '';
      };
      timeout = 0;
    };
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [ "pcie_aspm=off" ];
    # extraModprobeConfig = ''
    # options r8125 aspm=0 eee_enable=0 s5wol=0
    # '';
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024; # 16 GiB (in MiB)
    }
  ];

  powerManagement.scsiLinkPolicy = "max_performance";

  networking = {
    firewall.enable = false;
    hostName = "revachol";
    networkmanager = {
      enable = true;
      settings = {
        device = {
          "wifi.scan-rand-mac-address" = "no";
        };
      };
    };
  };

  nixpkgs.config.allowUnfree = true;

  hardware = {
    bluetooth.enable = true;
    enableAllFirmware = true;
    firmware = [ pkgs.linux-firmware ];
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs.rocmPackages; [
        clr
        clr.icd
        hipblas
        rocblas
      ];
    };
  };

  users.users.justin.extraGroups = [ "dialout" ];

  systemd.services.fix-ethernet-speeds = {
    description = "Fix ethernet throttling by disabling EEE and Tx Flow Control";
    wantedBy = [ "network-pre.target" ];
    before = [ "network.target" ];
    bindsTo = [ "sys-subsystem-net-devices-enp10s0.device" ];

    serviceConfig = {
      Type = "oneshot";
      User = "root";
      ExecStart = [
        # Disable Flow Control
        "${pkgs.ethtool}/bin/ethtool -A enp10s0 rx on tx off"
        # Disable Energy Efficient Ethernet
        "${pkgs.ethtool}/bin/ethtool --set-eee enp10s0 eee off"
        # 2. ADD THESE: Disable TSO and GSO which throttle r8169 throughput
        "${pkgs.ethtool}/bin/ethtool -K enp10s0 tso off gso off"
        # Set max hardware ring buffers for transmission and receive blocks
        "${pkgs.ethtool}/bin/ethtool -G enp10s0 rx 4096 tx 4096 || true"
        # Force off EEE power downs
        "${pkgs.ethtool}/bin/ethtool --set-eee enp10s0 eee off || true"
      ];
    };
  };

  services = {
    xserver.videoDrivers = [ "amdgpu" ];
    # ollama = {
    #   enable = true;
    #   package = pkgs.ollama-rocm;
    #   # Force RDNA3 architecture identification for the 7900 XTX
    #   environmentVariables = {
    #     HSA_OVERRIDE_GFX_VERSION = "11.0.0";
    #   };
    #   rocmOverrideGfx = "11.0.0";
    # };
    # open-webui = {
    #   enable = true;
    #   port = 8912;
    # };
  };

  environment.systemPackages = with pkgs; [
    hydrus
    libreoffice-qt
    prismlauncher
  ];

  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  services.udev.extraRules = ''
    # MOONDROP USB & HID access for WebUSB / WebHID (Sound-Tuning Tool)
    SUBSYSTEM=="usb", ATTRS{idVendor}=="35d8", TAG+="uaccess"
    KERNEL=="hidraw*", ATTRS{idVendor}=="35d8", TAG+="uaccess"
  '';

  system.stateVersion = "25.11"; # Did you read the comment?
}
