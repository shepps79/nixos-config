# NASM: x86/x86-64 assembler.
{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.nasm ];
    };
}
