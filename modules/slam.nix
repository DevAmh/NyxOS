{
  inputs,
  slamSrc ? inputs.slam,
  diskoSrc ? inputs.disko
}:

{
  modules ? [ ]
}:

rec {
  slam = import slamSrc {
    system = "x86_64-linux";
    # nixpkgs overlays
    overlays = [];

    # Extend the pkgs.alt namespace here.
    altOverlays = {};
  };

  inherit (slam) pkgs lib;

  os = slam.evalSlam {

    # List of initial modules.
    modules = [
      ./configuration.nix
      "${diskoSrc}/module.nix"
      ./disko-compat.nix
    ] ++ modules;

  };

  # Expose the system configuration.
  inherit (os) config;

  # Expose the toplevel of the system closure.
  inherit (config.system.build) toplevel;
}
