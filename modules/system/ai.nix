{
  inputs,
  slamSrc ? inputs.slam,
  diskoSrc ? inputs.disko
}:

{
  modules ? [ ],
  diskoConfig ? null   # path to a disk-config.nix
}:

rec {
  slam = import slamSrc {
    system = "x86_64-linux";
    overlays = [];
    altOverlays = {};
  };

  inherit (slam) pkgs lib;

  disko = import diskoSrc { inherit lib; };
  layout = import diskoConfig;

  os = slam.evalSlam {
    modules = [
      ./configuration.nix
    ]
    ++ lib.optional (diskoConfig != null) {
      fileSystems = (disko.config layout).fileSystems;
    }
    ++ modules;
  };

  inherit (os) config;
  inherit (config.system.build) toplevel;

  # Wipes, formats and mounts the disks in diskoConfig.
  diskoScript = disko._cliDestroyFormatMount layout pkgs;
  anywhereDisko = disko.diskoScript layout pkgs;
}
