{
  inputs = {
    # nixpkgs repository containing packages and functions.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # System Layer Abstraction Modules
    slam.url = "git+https://git.syndicate-lang.org/synit/slam";
    slam.flake = false;

    # Distributed framework for writing Nix Flakes.
    flake-parts.url = "github:hercules-ci/flake-parts";

    # disko declaritive disk partitioning
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    # pawprint tmpfiles implementation
    pawprint.url = "github:eweOS/pawprint";
    pawprint.flake = false;
  };

  outputs = inputs: with inputs;
  flake-parts.lib.mkFlake {inherit inputs;} {
    imports = [./pkgs];
    flake.lib.slamSystem = import ./modules/slam.nix {
      inherit inputs self;
    };
  };
}
