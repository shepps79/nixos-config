# QEMU: machine emulator and virtualizer, for every target architecture.
{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.qemu ];
    };
}
