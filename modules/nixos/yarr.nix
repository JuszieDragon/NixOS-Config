{
  catalog,
  config,
  lib,
  inputs,
  ...
}:

with lib;

let
  cfg = catalog.services.yarr;

in
{
  age.secrets.yarr.file = inputs.self + /secrets/yarr.age;

  services.yarr = {
    enable = cfg.isEnabled;
    inherit (cfg) port;
    address = "0.0.0.0";
    dbPath = "/state/yarr/storage.db";
    authFilePath = config.age.secrets.yarr.path;
  };

  nixpkgs.overlays = [
    (final: prev: {
      yarr = prev.yarr.overrideAttrs (
        finalAttrs: _prevAttrs: {
          version = "3.0";

          src = prev.fetchFromGitHub {
            owner = "nkanaev";
            repo = "yarr";
            tag = "v${finalAttrs.version}";
            hash = "sha256-s+aXdi3e92A3p2CBLrgal6+34Abzqzs/cNriAi2Q9o4=";
          };

          assets = final.buildNpmPackage {
            pname = "${finalAttrs.pname}-assets";
            inherit (finalAttrs) version src;
            npmDepsHash = "sha256-n/WDaXFB3V/uXLk6zXsWacG+y3QVGM5+t/PHUhgGH1w=";
            dontBuild = true;
            installPhase = ''
              runHook preInstall
              cp -r node_modules "$out"
              runHook postInstall
            '';
          };

          # Override upstream postPatch since bundle.{css,js} no longer exist
          postPatch = "";

          preBuild = ''
            cp -r ${finalAttrs.assets} node_modules
            chmod -R u+w node_modules
            go generate ./src/assets
          '';
        }
      );
    })
  ];
}
