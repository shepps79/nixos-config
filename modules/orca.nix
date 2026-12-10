# Orca: IDE for running AI coding agents in parallel (stablyai/orca).
# Not in nixpkgs (pkgs.orca is the GNOME screen reader); uses the upstream AppImage.
# shortcut: pinned version, bump version + hash by hand for updates.
{
  flake.nixosModules.orca =
    { pkgs, ... }:
    let
      pname = "orca-ide";
      version = "1.4.304";
      src = pkgs.fetchurl {
        url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
        hash = "sha256-xHAPk1TyJv5B9hAOQtoo+aHRVOred0PLsVGmQcBLVyw=";
      };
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
