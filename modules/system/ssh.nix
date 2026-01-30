{ ... }:
{
  flake.modules.nixos.ssh = {
    services.openssh = {
      enable = true;
      allowSFTP = false;
      ports = [ 2227 ];
      authorizedKeysInHomedir = true;
      settings = {
        PasswordAuthentication = false;
        PermitEmptyPasswords = false;
        PubkeyAuthentication = true;
        PermitRootLogin = "no";
        LoginGraceTime = 30;
        KbdInteractiveAuthentication = false;
        Compression = true;
        X11Forwarding = false;
        AllowTCPForwarding = false;
        AllowUsers = [ "nathaniels" ];
        MaxAuthTries = 3;
        MaxSessions = 10;
        ClientAliveInterval = 120;
        ClientAliveCountMax = 10;
      };
    };
  };
}
