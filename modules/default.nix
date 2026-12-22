{inputs, ...}:
{

  imports = [
    ./boot
  ];




  system.nixos.distroName = "NyxOS";
  system.nixos.distroId = "nyx";
}
