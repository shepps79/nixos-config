{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        binutils
        bun
        devcontainer
        dotnet-sdk_11
        gcc
        gnumake
        maven
        pipx
        pkg-config
        python3
        shellcheck
        uv
        yamllint
      ];
    };
}
