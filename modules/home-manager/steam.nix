{
  catalog,
  inputs,
  pkgs,
  ...
}:
let
  customProtonGEVersion =
    pVersion: pHash:
    (pkgs.proton-ge-bin.overrideAttrs rec {
      version = pVersion;
      src = pkgs.fetchzip {
        url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/${version}/${version}.tar.gz";
        hash = pHash;
      };
      toolName = pVersion;
      steamDisplayName = pVersion;
    });

  customDWProtonVersion =
    pVersion: pHash:
    (pkgs.dwproton-bin.overrideAttrs rec {
      version = pVersion;
      src = pkgs.fetchzip {
        url = "https://dawn.wine/dawn-winery/dwproton/releases/download/${version}/${version}-x86_64.tar.xz";
        hash = pHash;
      };
      toolName = pVersion;
      steamDisplayName = pVersion;
    });

  swsHost = builtins.elemAt catalog.services.sws.hosts 0;

  fetchFromNas =
    filename: hash:
    pkgs.fetchurl {
      url = "http://${catalog.hosts.${swsHost}.ip}:${catalog.services.sws.portString}/SteamGridDB/${filename}";
      inherit hash;
    };

  buildArtwork =
    game: artworks:
    builtins.mapAttrs (name: _value: fetchFromNas "${game}/${name}.png" artworks.${name}) artworks;

  nikkeDWProton = customDWProtonVersion "dwproton-11.0-17" "sha256-58pd22pNMz+lyp7xYn/nxE6Kere4gh3OiHUwuGsoXfk=";
  nikkeLauncherPath = "/home/justin/.steam/root/steamapps/compatdata/3280867713/pfx/drive_c/NIKKE/Launcher";
in
{
  imports = [ inputs.steam-config-nix.homeModules.default ];

  programs.steam.config = {
    enable = true;
    onSteamRunning = "force-close";

    apps = {
      "526870" = {
        name = "Satisfactory";
        compatTool = customProtonGEVersion "GE-Proton11-3" "sha256-RiCmnUKeZRhPUCgm7fsROKFkAl37+/tYkA47tQtkIF4=";
        rawLaunchOptions = "LD_PRELOAD=\"\" gamescope -f -w 3440 -h 1440 -W 3440 -H 1440 --force-grab-cursor -- %command%";
      };
      #Fix audio with native linux build
      "1609230" = {
        name = "Scarlet Hollow";
        rawLaunchOptions = "SDL_AUDIODRIVER=pulse %command%";
      };
      # Native linux version doesn't detect mouse, might be niri related
      "286160" = {
        name = "Tabletop-Simulator";
        compatTool = "proton_experimental";
      };
      "3224770" = {
        name = "Umamusume-Pretty-Derby ";
        compatTool = customProtonGEVersion "GE-Proton10-3" "sha256-V4znOni53KMZ0rs7O7TuBst5kDSaEOyWUGgL7EESVAU=";
      };
      "4001890" = {
        name = "How To Fish";
        compatTool = pkgs.proton-ge-bin;
      };
      "4512570" = {
        name = "A Game About Chopping Trees";
        compatTool = pkgs.proton-ge-bin;
      };
      "1091500" =
        let
          cpArgs = "--launcher-skip --intro-skip";
        in
        {
          name = "Cyberpunk 2077";
          rawLaunchOptions = "sh -c 'if [ -n \"$GAMESCOPE_WAYLAND_DISPLAY\" ]; then PROTON_ENABLE_WAYLAND=1 PROTON_ENABLE_HDR=1 \"$@\" ${cpArgs}; else \"$@\" ${cpArgs}; fi' -- %command%";
          compatTool = pkgs.proton-ge-bin;
        };
    };
    nonSteamApps = {
      "Goddess of Victory: NIKKE" = {
        target = nikkeLauncherPath + "/nikke_launcher.exe";
        seed = "Nikke";
        compatTool = nikkeDWProton;
        allowOverlay = false;
        # rawLaunchOptions = "PATH=/run/current-system/sw/bin:$PATH PROTON_ENABLE_WAYLAND=1 PROTON_USE_NTSYNC=0 %command%";
        artwork = buildArtwork "Nikke" {
          cover = "sha256-eXLkEqwvQPcSmexQWfAomYRJhL4dHNas0dygk07PIXY=";
          header = "sha256-dMf4z/PYLV1jFt95VdcT9Ju10kdTmhXvF9ljnLlcoMA=";
          hero = "sha256-laf/AlJzoueQ5ceOKHatlZeyNJMWsy7eFfZMGexR5Xg=";
          logo = "sha256-DDXSVmjPI9tE4cPL9G3MOQ3158tg/6I8oxPQZQjd9bg=";
          icon = "sha256-VIRL00ZrMMq4dRWdTAQQn6Khik6Z8cJ797/wugWhCVI=";
        };
      };
      "Goddess of Victory: NIKKE Launcher Update" = {
        target = "/home/justin/Downloads/nikkeminiloader_oG7STxbESBb.wg.intl.exe";
        startIn = nikkeLauncherPath;
        compatTool = nikkeDWProton;
        allowOverlay = false;
      };
      # "Goddess of Victory: NIKKE Launcher Update 16" = {
      #   target = "/home/justin/Downloads/nikkeminiloader_oG7STxbESBb.wg.intl.exe";
      #   seed = "Nikke";
      #   compatTool = nikkeDWProton;
      #   allowOverlay = false;
      # };

      # V2.0.5 broken due to bad translation file, next release will contain fix
      # "Katawa Shoujo: Re-Engineered" = {
      #   target = pkgs.katawa-shoujo-re-engineered;
      #   artwork = buildArtwork "Katawa_Shoujo_Re-Engineered" {
      #     cover = "sha256-XnOi9YEUsvU0RBRu02YbgRQrEJhVue6yI3t8iVv0npo=";
      #     header = "sha256-/3ebfa83n8RwvvNv9RtibRokHy7zQD+hDcKOAnTBHEo=";
      #     hero = "sha256-TxvCHvggRyZuFl6kPhrSp85oFMVY2Ilh2x3UYK0sEJM=";
      #     logo = "sha256-FsobjwJzqwWFSAi2DDwh7csaiwj7pcX8/gD4AVmhxsE=";
      #     icon = "sha256-6ZDOXAQAP/JiJY2Zl5MVccfGj/sHRzjMadGz/p5eLqA=";
      #   };
      # };
    };
  };
}
