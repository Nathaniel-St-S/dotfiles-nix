{ lib, ... }:
{
  perSystem = { pkgs, ... }: {
    apps.install = {
      type = "app";
      program = lib.getExe (
        pkgs.writeShellApplication {
          name = "install-host";
          runtimeInputs = with pkgs; [
            nushell
            age
            openssh
            sshpass
            git
            nixos-anywhere
          ];
          text = ''exec nu ${./install.nu} "$@"'';
        }
      );
    };
  };
}
