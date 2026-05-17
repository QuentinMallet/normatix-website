{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    snowfall-lib = {
      url = "github:snowfallorg/lib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    inputs:

    inputs.snowfall-lib.mkFlake {
      inherit inputs;
      src = ./.;
      snowfall = {
        root = ./nix;
        namespace = "my-namespace";
      };

      alias = {
        shells.default = "dev";
      };

      outputs-builder = channels: {
        packages =
          let
            pkgs = channels.nixpkgs;
            omcSrc =
              if builtins.pathExists ./.omc then
                builtins.path {
                  path = ./.omc;
                  name = "omc-planning-artifacts";
                  filter =
                    path: _type:
                    let
                      rel = pkgs.lib.removePrefix (toString ./.omc + "/") path;
                    in
                    pkgs.lib.hasPrefix "plans/" rel
                    || pkgs.lib.hasPrefix "specs/" rel
                    || pkgs.lib.hasPrefix "research/" rel
                    || rel == "";
                }
              else
                null;
            mkDoc =
              {
                includePlanning ? false,
              }:
              pkgs.stdenv.mkDerivation {
                name = "project-doc";
                src = ./docs;
                nativeBuildInputs = [ pkgs.mdbook ];
                buildPhase = ''
                  cp -r $src build-docs
                  chmod -R u+w build-docs
                  cd build-docs
                  ${pkgs.lib.optionalString (includePlanning && omcSrc != null) ''
                    chmod +x scripts/generate-planning-artifacts.sh
                    bash scripts/generate-planning-artifacts.sh ${omcSrc} src
                  ''}
                  mdbook build --dest-dir $out
                '';
                dontInstall = true;
              };
          in
          {
            doc = mkDoc { };
            doc-with-planning = mkDoc { includePlanning = true; };
          };
      };
    };

}
