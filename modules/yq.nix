# yq: command-line YAML/JSON/XML processor with jq-like syntax (mikefarah/yq).
{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.yq-go ];
    };
}
