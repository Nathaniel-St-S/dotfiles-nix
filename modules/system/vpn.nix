{ inputs, ... }:
{
  flake.modules.nixos.vpn =
    { pkgs, config, ... }:
    {
      # age.secrets.protonvpn-wg-key.file =
      #   "${inputs.secrets}/vpns/proton.age";
      #
      # networking.wg-quick.interfaces.protonvpn = {
      #   address = [ "10.2.0.2/32" "2a07:b944::2:2/128" ];
      #   dns = [ "10.2.0.1" "2a07:b944::2:1" ];
      #   privateKeyFile = config.age.secrets.protonvpn-wg-key.path;
      #
      #   peers = [{
      #     publicKey = "+X9DFBhm20MXz/f6H2uoApgNF+ZMmizfUXp0uW2XZiQ=";
      #     endpoint = "146.70.45.82:51820";
      #     allowedIPs = [ "0.0.0.0/0" "::/0" ];
      #     persistentKeepalive = 25;
      #   }];
      # };
      services.mullvad-vpn = {
        enable = true;
        package = pkgs.mullvad-vpn;
      };
      environment.systemPackages = [ pkgs.mullvad ];
      networking.nameservers = [
        "1.1.1.1"
        "1.0.0.1"
      ];
      systemd.services.mullvad-daemon.postStart =
        let
          mullvad = config.services.mullvad-vpn.package;
        in
        ''
          while ! ${mullvad}/bin/mullvad status >/dev/null; do sleep 1; done
          ${mullvad}/bin/mullvad auto-connect set on
        '';
    };
}
