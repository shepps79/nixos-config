# KDE Plasma 6 on X11. Also enables SDDM, which hyprland and niri register with.
{
  flake.nixosModules.plasma =
    { pkgs, ... }:
    {
      services.xserver.enable = true;

      services.displayManager.sddm.enable = true;
      services.displayManager.sddm.autoNumlock = true;
      services.desktopManager.plasma6.enable = true;

      # autoNumlock only covers the SDDM greeter; Plasma resets it per session. 0 = turn on.
      environment.etc."xdg/kcminputrc".text = ''
        [Keyboard]
        NumLock=0
      '';

      services.xserver.xkb = {
        layout = "za";
        variant = "";
      };

      environment.systemPackages = with pkgs; [
        kdePackages.kate
        kdePackages.kcalc
      ];
    };
}
