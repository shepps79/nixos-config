# Orca: IDE for running AI coding agents in parallel (stablyai/orca).
# Not in nixpkgs (pkgs.orca is the GNOME screen reader); uses the upstream AppImage
# from the `orca` flake input, which bin/update bumps to the newest release.
{ inputs, ... }:

{
  flake.nixosModules.orca =
    { pkgs, ... }:
    let
      pname = "orca-ide";
      # The file input carries no version, so take it from the locked release URL.
      version = builtins.head (
        builtins.match ".*/download/v([^/]+)/.*"
          (builtins.fromJSON (builtins.readFile ../flake.lock)).nodes.orca.locked.url
      );
      src = inputs.orca;
      contents = pkgs.appimageTools.extractType2 { inherit pname version src; };
    in
    {
      environment.systemPackages = [
        (pkgs.appimageTools.wrapType2 {
          inherit pname version src;
          extraInstallCommands = ''
            install -Dm444 ${contents}/orca-ide.desktop -t $out/share/applications
            substituteInPlace $out/share/applications/orca-ide.desktop \
              --replace-fail 'Exec=AppRun' 'Exec=orca-ide'
            cp -r ${contents}/usr/share/icons $out/share
          '';
        })
      ];
    };
}
