# OVMF: UEFI firmware for QEMU, e.g. `qemu-system-x86_64 -bios $OVMF_DIR/OVMF.fd`.
{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      # The firmware lives in FV/, which the system profile doesn't link, so expose the store path.
      environment.variables.OVMF_DIR = "${pkgs.OVMF.fd}/FV";
    };
}
