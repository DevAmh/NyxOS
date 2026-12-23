{
  inputs,
  slamSrc ? inputs.slam,
  diskoSrc ? inputs.disko,
  self
}:

{
  modules ? [ ]
}:

rec {
  slam = import slamSrc {
    system = "x86_64-linux";
    # nixpkgs overlays
    overlays = [(
      final: prev: {
        pawprint = final.callPackage (self + /pkgs/pawprint) {};
      }
    )];

    # Extend the pkgs.alt namespace here.
    altOverlays = {};
  };

  inher          #exec "${config.finit.package}/libexec/finit/tmpfiles" "$@"
it (slam) pkgs lib;

  os = slam.evalSlam {

    # List of initial modules.
    modules = [
      ./configuration.nix
      ./system/disko.nix
      ./system/nixos-compat.nix
      ./disko-compat.nix
    ] ++ modules;

  };

  # Expose the system configuration.
  inherit (os) config;

  # Expose the toplevel of the system closure.
  inherit (config.system.build) toplevel;
}
