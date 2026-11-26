# aspire: .NET Aspire CLI, from Microsoft's own flake.
{ inputs, ... }:

{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        inputs.aspire.packages.${pkgs.stdenv.hostPlatform.system}.aspire-cli
      ];
    };
}
