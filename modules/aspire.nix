# aspire: .NET Aspire CLI, from Microsoft's own flake.
{ inputs, ... }:

{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        # shortcut: upstream's eng/nix/versions.json still says 13.6.x even at the v17.0.0 tag,
        # so pin the release archive here (x86_64-linux only); drop once upstream bumps it.
        (inputs.aspire.packages.${pkgs.stdenv.hostPlatform.system}.aspire-cli.override {
          manifest = {
            version = "17.0.0";
            releaseTag = "v17.0.0";
            systems.x86_64-linux = {
              rid = "linux-x64";
              archiveName = "aspire-cli-linux-x64-17.0.0.tar.gz";
              url = "https://github.com/microsoft/aspire/releases/download/v17.0.0/aspire-cli-linux-x64-17.0.0.tar.gz";
              hash = "sha512-+SCLUxzDJKhhLR71e8qZFJAUk7QIavjrShgoLEpbazEkbLHOW61R8IqR+xZY1hQ2KHV2aq8DEdg+E2L31E8lOw==";
            };
          };
        })
      ];
    };
}
