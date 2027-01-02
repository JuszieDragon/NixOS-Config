{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nix-on-droid = {
      url = "github:nix-community/nix-on-droid";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixarr.url = "github:rasmus-kirk/nixarr";

    steam-config-nix = {
      url = "github:different-name/steam-config-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lazyvim = {
      url = "github:pfassina/lazyvim-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kosync = {
      url = "git+https://codeberg.org/cmooon/kosync";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    gallery-dl-latest = {
      url = "git+https://codeberg.org/mikf/gallery-dl?ref=refs/tags/v1.32.22";
      flake = false;
    };

    apple-silicon.url = "github:nix-community/nixos-apple-silicon";

    steam-asahi = {
      url = "github:sm-idk/steam-asahi/feature/arm64-client";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    a2o4-server = {
      # url = "path:/home/justin/Repos/personal/A2O4/A2O4-Server-RS";
      url = "github:JuszieDragon/A2O4-Server-RS";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nikke-advise-answers = {
      # url = "path:/home/justin/Repos/personal/nikke-advise-answers";
      url = "git+https://knot.dragon.luxe/dragon.luxe/nikke-advise-answers";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix.url = "github:numtide/treefmt-nix";

    tangled.url = "git+https://tangled.org/core";

    nixpkgs-patcher.url = "github:gepbird/nixpkgs-patcher";
    nixpkgs-patch-qbittorrent = {
      url = "https://github.com/NixOS/nixpkgs/compare/nixos-unstable...JuszieDragon:nixpkgs:qbittorrent-categories.diff";
      flake = false;
    };
    nixpkgs-patch-yarr = {
      url = "https://github.com/NixOS/nixpkgs/compare/nixos-unstable...JuszieDragon:nixpkgs:yarr-db-path-and-user.diff";
      flake = false;
    };
    nixpkgs-patch-kavita-groups = {
      url = "https://github.com/NixOS/nixpkgs/pull/456789.diff";
      flake = false;
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://noctalia.cachix.org"
      "https://cache.nixos.org?priority=10"
      "https://cache.dragon.luxe?priority=1"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "cache.dragon.luxe-1:uQkOKz0QECas1J1LpL0B+NQ/JD6wT0lyrVMGovuZ8hE="
    ];
  };

  outputs =
    {
      self,
      agenix,
      apple-silicon,
      a2o4-server,
      disko,
      home-manager,
      kosync,
      nikke-advise-answers,
      niri,
      nix-on-droid,
      nixarr,
      nixflix,
      nixpkgs,
      nixpkgs-patcher,
      steam-asahi,
      tangled,
      treefmt-nix,
      ...
    }@inputs:
    let
      eachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];

      # Eval the treefmt modules from ./treefmt.nix
      treefmtEval = eachSystem (
        system: treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} ./treefmt.nix
      );

      catalog-gen =
        host:
        import ./catalog.nix {
          inherit (nixpkgs) lib;
          inherit host;
        };
      default-modules = hostname: _system: catalog: [
        agenix.nixosModules.default

        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            users."justin" = ./hosts/${hostname}/home.nix;
            extraSpecialArgs = { inherit inputs catalog hostname; };
          };
        }

        ./hosts/${hostname}/configuration.nix
      ];
    in
    {
      formatter = eachSystem (system: treefmtEval.${system}.config.build.wrapper);
      # for `nix flake check`
      checks = eachSystem (system: {
        formatting = treefmtEval.${system}.config.build.check self;
      });

      nixosConfigurations = {
        night-city =
          let
            catalog = catalog-gen "night-city";
          in
          nixpkgs.lib.nixosSystem rec {
            system = "x86_64-linux";

            modules = [
              disko.nixosModules.disko
              ./hosts/night-city/disko.nix
            ]
            ++ default-modules "night-city" system catalog;

            specialArgs = { inherit inputs catalog; };
          };

        soul-matrix =
          let
            catalog = catalog-gen "soul-matrix";
          in
          nixpkgs-patcher.lib.nixosSystem rec {
            nixpkgsPatcher.inputs = inputs;

            system = "x86_64-linux";

            modules = [
              a2o4-server.nixosModules.default
              kosync.nixosModules.${system}.default
              nikke-advise-answers.nixosModules.default
              nixarr.nixosModules.default
              tangled.nixosModules.knot-rs
            ]
            ++ default-modules "soul-matrix" system catalog;

            specialArgs = { inherit inputs catalog; };
          };

        last-defence-academy =
          let
            catalog = catalog-gen "last-defence-academy";
          in
          nixpkgs.lib.nixosSystem rec {
            system = "x86_64-linux";

            modules = default-modules "last-defence-academy" system catalog;

            specialArgs = { inherit inputs catalog; };
          };

        revachol =
          let
            catalog = catalog-gen "revachol";
          in
          nixpkgs-patcher.lib.nixosSystem rec {
            nixpkgsPatcher.inputs = inputs;

            system = "x86_64-linux";

            modules = [
              niri.nixosModules.niri
              a2o4-server.nixosModules.default
              nixflix.nixosModules.default

              {
                nixpkgs.overlays = [
                  niri.overlays.niri
                  (_final: prev: {
                    libbluray = prev.libbluray.override {
                      withAACS = true;
                      withBDplus = true;
                    };
                  })
                ];
              }
            ]
            ++ (default-modules "revachol" system catalog);

            specialArgs = { inherit inputs catalog; };
          };

        eden =
          let
            catalog = catalog-gen "eden";
          in
          nixpkgs.lib.nixosSystem rec {
            system = "aarch64-linux";

            modules = [
              apple-silicon.nixosModules.apple-silicon-support
              steam-asahi.nixosModules.default
              niri.nixosModules.niri

              {
                nixpkgs.overlays = [
                  niri.overlays.niri
                  (_final: prev: {
                    aapt = prev.aapt.overrideAttrs (oldAttrs: {
                      meta = (oldAttrs.meta or { }) // {
                        platforms = (oldAttrs.meta.platforms or [ ]) ++ [ "aarch64-linux" ];
                      };
                    });
                  })
                ];
              }
            ]
            ++ (default-modules "eden" system catalog);

            specialArgs = { inherit inputs catalog; };
          };

        mementos =
          let
            name = "mementos";
            catalog = catalog-gen name;
          in
          nixpkgs.lib.nixosSystem rec {
            system = "aarch64-linux";

            modules = [ disko.nixosModules.disko ] ++ (default-modules name system catalog);

            specialArgs = { inherit inputs catalog; };
          };
      };

      nixOnDroidConfigurations.default =
        let
          catalog = catalog-gen "yes";
        in
        nix-on-droid.lib.nixOnDroidConfiguration {
          pkgs = import nixpkgs { system = "aarch64-linux"; };

          modules = [ ./hosts/comp/configuration.nix ];

          extraSpecialArgs = { inherit inputs catalog; };
        };
    };
}
