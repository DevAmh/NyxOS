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
      ./system/disko.nix
      ./system/nixos-compat.nix
      inputs.disko.nixosModules.disko
    ] ++ modules;

  };

  # Expose the system configuration.
  inherit (os) config;

  # Expose the toplevel of the system closure.
  inherit (config.system.build) toplevel;
}
