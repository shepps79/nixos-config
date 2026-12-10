# KDE second screen over RDP (krdpserver virtual monitor), viewed from Windows with FreeRDP.
# Port, interfaces and LAN live here only; the `second-screen` command and the firewall share them.
{
  flake.nixosModules.plasma =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      port = "3390";
      interfaces = [
        "enp0s31f6"
        "wlp0s20f3"
      ];
      subnet = "192.168.0.0/24";
    in
    {
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "second-screen";
          text = ''
            set -E
            PORT=${port}
            SUBNET=${subnet}
            DEFAULT_INTERFACE=${builtins.head interfaces}
          ''
          + builtins.readFile ./_second-screen.sh;
        })
      ];

      networking.firewall.extraCommands = ''
        for interface in ${lib.concatStringsSep " " interfaces}; do
          iptables -w -A nixos-fw -i "$interface" -s ${subnet} \
            -p tcp --dport ${port} -j nixos-fw-accept
          ${lib.optionalString (config.networking.firewall.checkReversePath != false) ''
            # Traffic can arrive over Wi-Fi while its return route uses Ethernet.
            # Exempt only local RDP traffic from this LAN, not forwarded traffic.
            iptables -w -t mangle -I nixos-fw-rpfilter 1 -i "$interface" \
              -s ${subnet} -p tcp --dport ${port} \
              -m addrtype --dst-type LOCAL -j RETURN
          ''}
        done
      '';
    };
}
