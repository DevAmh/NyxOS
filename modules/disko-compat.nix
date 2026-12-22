{ config, lib, ... }:

{
  # disko sets this NixOS option, which SLAM doesn't declare.
  options.swapDevices = lib.mkOption {
    type = lib.types.listOf lib.types.attrs;
    default = [ ];
  };

  # Declaring it doesn't activate any swap, so fail loudly if some is configured.
  config.assertions = [
    {
      assertion = config.swapDevices == [ ];
      message = "swap is defined, but disko-compat.nix does not activate it";
    }
  ];
}
