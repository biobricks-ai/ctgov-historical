{
  description = "ClinicalTrials Historical";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-23.05";
    flake-utils.url = "github:numtide/flake-utils";
    dev-shell.url = "github:biobricks-ai/dev-shell";
  };

  outputs = { self, nixpkgs, flake-utils, dev-shell }:
    let
      perlPkgs = import maint/nixpkg/perl-package.nix;
    in {
      overlays.default = perlPkgs.mkPerlPackagesOverlay nixpkgs;
    } //
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ self.overlays.default ];
        };
      in {
        devShells.default = dev-shell.devShells.${system}.default.overrideAttrs
          (oldAttrs:
            let

              inherit (pkgs.perlPackages) makePerlPath;
              # See stages/cpanfile
              extraPerlPackages = with pkgs.perlPackages; [
                    Moo
                    PathTiny
                    LWP
                    LWPProtocolhttps
                    CpanelJSONXS
                    ListUtilsBy
                    TypeTiny
                    ReturnType
                    CaptureTiny
                    EnvDot
                    failures
                    ObjectUtil
                    TemplateToolkitSimple
                ];
              parallelWithPerlEnv = pkgs.stdenv.mkDerivation {
                name = "parallel-with-perl-env";
                buildInputs = [ pkgs.parallel pkgs.makeWrapper ];
                propagatedBuildInputs = extraPerlPackages;
                unpackPhase = "true";
                installPhase = ''
                  mkdir -p $out/bin
                  makeWrapper ${pkgs.parallel}/bin/parallel $out/bin/parallel \
                    --set PERL5LIB "${with pkgs.perlPackages; makeFullPerlPath (extraPerlPackages)}"
                '';
              };
                in {
            buildInputs =
              [
                parallelWithPerlEnv
              ]
	      ++ (pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.glibcLocales ])
	      ++ oldAttrs.buildInputs
              ;
            env = oldAttrs.env // {
	      LC_ALL = "C.UTF-8";
            };
          });
      });
}
