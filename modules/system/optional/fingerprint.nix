_: {
  flake.modules.fingerprint.system = {
    services.fprintd.enable = true;
    security.pam.services = {
      sudo.fprintAuth = false;
      login.fprintAuth = false;
      greetd.fprintAuth = false;
      sddm.fprintAuth = false;
    };
    my.persistence.directories = [ "/var/lib/fprint" ];
  };
}
