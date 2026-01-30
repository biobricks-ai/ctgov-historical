let
  # Centralized Perl package mappings for all components
  # Maps Perl package names to their .nix file base names in maint/nixpkg/perl/

  # sorted map
  perlPackageMap = {
    EnvDot                  = "env-dot";
    ExporterTiny            = "exporter-tiny";
    failures                = "failures";
    MooXTraits              = "moox-traits";
    ObjectUtil              = "object-util";
    PathTiny                = "path-tiny";
    ReturnType              = "return-type";
    TemplateToolkitSimple   = "template-toolkit-simple";
    TypeTiny                = "type-tiny";
  };
in {
  inherit perlPackageMap;

  # Function to create the overlay using the centralized package map
  mkPerlPackagesOverlay = nixpkgs: final: prev: {
    perlPackages = prev.perlPackages // (
      nixpkgs.lib.mapAttrs
        (name: nixFile: final.callPackage ./perl/${nixFile}.nix {})
        perlPackageMap
    );
  };
}
