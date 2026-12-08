# Docker daemon on every host (native dockerd on pepper too, no Docker Desktop).
{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      virtualisation.docker.enable = true;
      users.users."richard".extraGroups = [ "docker" ];
      environment.systemPackages = [ pkgs.lazydocker ];
      # Containers (Docker's 172.16.0.0/12 bridge range) reach a host service on 11320.
      networking.firewall.extraCommands = ''
        iptables -A nixos-fw -p tcp -s 172.16.0.0/12 --dport 11320 -j nixos-fw-accept
      '';
    };
}
