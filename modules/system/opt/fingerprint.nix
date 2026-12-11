_: {
  local.modules.fingerprint.system = { lib, pkgs, ... }: {
    services.fprintd = {
      enable = true;
      # applying a patch for my fingerprint reader.
      # the existing drivers alredy works, but the pid is not recognized.
      package = pkgs.fprintd.override {
        libfprint = pkgs.libfprint.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            (pkgs.fetchpatch {
              url = "https://gitlab.freedesktop.org/libfprint/libfprint/-/merge_requests/657.patch";
              hash = "sha256-gu/Hz3QHcX8R4OTd7zbd18inUfYj+l2hEo5NZ/+hnWU=";
            })
          ];
        });
      };
    };
    security.pam.services = {
      sudo.fprintAuth = lib.mkDefault false;
      login.fprintAuth = lib.mkDefault false;
      greetd.fprintAuth = lib.mkDefault false;
      sddm.fprintAuth = lib.mkDefault false;
    };
    my.persistence.directories = [ "/var/lib/fprint" ];
  };
}
