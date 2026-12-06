_: {
  flake.modules.ssh.system = { config, ... }: {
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
        AllowUsers = [ config.my.username ];
        MaxAuthTries = 3;
        MaxSessions = 10;
        ClientAliveInterval = 120;
        ClientAliveCountMax = 10;
      };
      hostKeys = [
        {
          path = "/persist/etc/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
        {
          path = "/persist/etc/ssh/ssh_host_rsa_key";
          type = "rsa";
          bits = 4096;
        }
      ];
    };
  };
}
