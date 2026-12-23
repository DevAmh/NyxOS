#
# SLAM configuration sample for laptops.
# See "man slam" for options documentation.
#
# It may be necessary to expand the zpool before attempting
# to build a new configuration. An easy way of doing this
# is to add more storge with "zpool add" or "zpool replace".
#
{
  lib,
  pkgs,
  config,
  ...
}:

{
  imports = [
    # Fish support is declared seperately from the system modules.
    pkgs.alt.slam.fish.passthru.services.etc
  ];

  # otherwise disko wont work
  documentation.enable = false;



  # Hopefully enough to access local storage.
  boot.initrd.availableKernelModules = [
    "ahci"
    "nvme"
    "sdhci_pci"
    "sd_mod"
    "uas"
    "usb_storage"
    "virtio_blk"
    "virtio_pci"
    "virtio_scsi"
  ];
  boot.kernelPackages = pkgs.linuxPackages_6_12;
  /*
    # To rename the zpool with the root file-system
    # use the boot.zfs.bindings option.
    # Use "doas zpool get guid" to the current GUID.
    boot.zfs.bindings."«pool label»" = "«pool guid»";

    # Filesystems need to be configured.
    fileSystems = {
      "/" = {
        device = "«pool label»/«slam root»";
        fsType = "zfs";
      };
      "/nix" = {
        device = "«pool label»/nix";
        fsType = "zfs";
      };
      "/boot" = {
        device = "/dev/disk/by-label/EFIBOOT";
        fsType = "vfat";
      };
    };
  */

  environment.etc = {

    "fish/conf.d/slam-hints.fish".text = ''
      # Preload some hints into the history.
      history append \
          'nix-env -i -A pkgs.hello' \
          'npins add forgejo git.informatics.coop nix slam -b trunk' \
          's6-logwatch /var/log/dmesg | s6-tai64ndiff' \
          's6-logwatch /var/log/syslog | s6-tai64ndiff' \
          's6-logwatch /var/log/system-bus | s6-tai64ndiff' \
          's6 live status' \
          's6 live restart dhcpcd' \
          'wpa_cli add_network' \
          'wpa_cli scan' \
          'wpa_cli results' \
          'wpa_cli 0 ssid ""' \
          'wpa_cli 0 psk ""'

    '';

    issue.text = ''
      This is the SLAM scaffold image.
      Login as user "guest" with password "nixos sucks".

      \a
    '';

    motd.text = ''
      Use 'doas' to get root.
      Start sshd with "doas s6 live start sshd".what
      A sample system configuration is at "/etc/slam".
      Good luck.


    '';
  };

  environment.systemPackages = builtins.attrValues {
    inherit (pkgs)
      gitMinimal
      gptfdisk
      nano
      pciutils
      pmutils
      screen
      tmux
      sbctl
      limine
      ;
  };

  doas = {
    enable = true;
    rules = [
      {
        identity = "guest";
        options = [
          "nopass"
        ];
      }
    ];
  };

  hardware = {
    firmware = [ pkgs.linux-firmware ];
    firmwareGlobs = [
      # Include about 100MiB of Intel blobs into the image.
      "iwlwifi-*"
    ];
  };

  # Services you might want.
  services.dhcpcd.enable = true;
  services.getty.enable = true;

  services.nix-daemon = {
    enable = true;
    settings = {
      substituters = [
        "https://narcache.informatics.coop"
        "https://cache.tvl.su"
            "https://nix-community.cachix.org"

            "https://cache.nixos.org/"
      ];
      trusted-public-keys = [
        "narcache.informatics.coop:S7aqboQhIrofJ6Oxc2mqy8rLnrnHOz8nBapwScBzbsE="
        "cache.tvl.su:kjc6KOMupXc1vHVufJUoDUYeLzbwSr9abcAKdn/U1Jk="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ];
      extra-substituters = [
        # https://cache.nixos.org
      ];
      extra-trusted-public-keys = [
        # Not recommended but it can speed things up.
        # "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ];
    };
  };

  services.openssh.enable = true;

  services.wpa_supplicant = {
    enable = true;
    allowAuxiliaryImperativeNetworks = true;
    userControlled.enable = true;
    interfaces = [ "wlan0" ];
  };

  system.s6 = {
    logToConsole = true;

    # Do not require sshd to start at boot.
    rc.services.sshd.ofBundle = lib.mkForce [ ];
  };
  system.serviceManager = "s6";

  users.users.guest = {
    uid = 1000;
    isNormalUser = true;
    group = "users";
    createHome = true;
    home = "/home/guest";
    extraGroups = [
      "wheel"
      "video"
    ];
    initialPassword = "nixos sucks";
    shell = pkgs.alt.slam.fish;
  };
}
