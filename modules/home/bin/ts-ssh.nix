{ ... }:
{
  flake.modules.homeManager.ts-ssh =
    { pkgs, ... }:
    let
      tailscale-ssh = pkgs.writeShellScriptBin "ts-ssh" ''
        echo "Disconnecting Mullvad..."
        mullvad disconnect

        echo "Enabling Tailscale DNS..."
        sudo tailscale set --accept-dns=true

        echo "Connecting to $1..."
        ssh -p 2227 "$@"

        echo "Disabling Tailscale DNS..."
        sudo tailscale set --accept-dns=false

        echo "Reconnecting Mullvad..."
        mullvad connect
      '';
    in
    {
      home.packages = [ tailscale-ssh ];
    };
}
