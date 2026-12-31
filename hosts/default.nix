{ pkgs, ... }: {
  users.users = {
    root.initialPassword = "changeme";
    justin = {
      isNormalUser = true;
      uid = 1000;
      initialPassword = "changeme";
      shell = pkgs.zsh;
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGtlt9IOh+D0TKdQNhD2Gjlvkf4zdgguDuYzAj34Vg9g" # night-city
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIld/b48XwprSugh38a7ENoYchexDL6ANEbnKYWGljoq" # soul-matrix
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICsnE6XhdssoCsALupx4icoKIdwEWqbK7nAZo9PEST6y" # comp
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPsLqXr/dETjYP3ZlWFTn9yZ1euzbl6hFTj9CwXKYlXY" # last-defence-academy
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICsUITUNFkh7hkAuaveCIUfLuFTIasNPLQv3N768eFHq" # revachol
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDy3F+Jlmmceb4aw9mbaaarB+W3+jIBiVX7v8mG8+VBF" # eden
      ];
    };
  };

  time.timeZone = "Australia/Hobart";

  boot.loader.systemd-boot.configurationLimit = 10;

  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "justin"
    ];
    auto-optimise-store = true;
    accept-flake-config = true;
  };

  environment.systemPackages = with pkgs; [
    alacritty.terminfo
    iperf3
    ethtool
    unar
  ];

  services = {
    openssh = {
      enable = true;
      settings.PermitRootLogin = "yes";
    };
  };

  programs = {
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };
      flake = "/home/justin/nixos-config";
    };
    zsh.enable = true;
  };

  age.identityPaths = [ "/home/justin/.ssh/id_ed25519" ];
}
