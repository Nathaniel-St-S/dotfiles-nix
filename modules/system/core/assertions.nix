_: {
  local.modules.assertions.system =
    { config, lib, ... }:
    let
      user = config.my.username;
      hm = config.home-manager.users.${user};

      preservationOn = (config ? preservation) && config.preservation.enable;

      sysPersist = config.my.persistence;
      hmPersist =
        hm.my.persistence or {
          directories = [ ];
          files = [ ];
        };
      hasPersistence =
        sysPersist.directories != [ ]
        || sysPersist.files != [ ]
        || hmPersist.directories != [ ]
        || hmPersist.files != [ ];

      compositors = hm.my.compositors or [ ];
      hasWM = compositors != [ ];
      hasDE =
        (config.services.desktopManager.gnome.enable or false)
        || (config.services.desktopManager.plasma6.enable or false)
        || (config.services.desktopManager.cosmic.enable or false)
        || (config.services.desktopManager.budgie.enable or false);
      isGraphical = hasWM || hasDE;

      hasDM =
        (config.my.session.displayManager or "none") != "none"
        || (config.services.displayManager.gdm.enable or false)
        || (config.services.displayManager.sddm.enable or false)
        || (config.services.displayManager.noctalia-greeter.enable or false);

      hasDefaults = hm.my ? defaults;
      terminalConfigured = hasDefaults && (hm.my.defaults.terminal != null);
      desktopShell = if hasDefaults then hm.my.defaults.desktopShell else "none";
      noctaliaEnabled = hm.programs.noctalia.enable or false;
    in
    {
      assertions = [
        {
          assertion = !preservationOn || (config.fileSystems ? "/persist");
          message = ''
            preservation is enabled but nothing mounts /persist.
            Import disko or declare fileSystems."/persist".
          '';
        }
        {
          assertion = lib.stringLength config.networking.hostName <= 31;
          message = "hostName '${config.networking.hostName}' exceeds the 31-char limit for GPT partition labels.";
        }
        {
          assertion = !isGraphical || hasDM;
          message = ''
            Host '${config.networking.hostName}' enables a WM or DE, but no display manager is configured.
            Set my.session.displayManager (e.g., "noctalia-greeter", "sddm", or "gdm").
          '';
        }
        {
          assertion = !isGraphical || terminalConfigured;
          message = ''
            Host '${config.networking.hostName}' is graphical, but no default terminal is configured.
            Import the defaults module and set my.defaults.terminal.
          '';
        }
        {
          assertion = !hasWM || (desktopShell != "none");
          message = ''
            Host '${config.networking.hostName}' enables a standalone WM (${lib.concatStringsSep ", " compositors}) without a desktop shell.
            Enable a desktop shell (e.g., noctalia) or explicitly disable a shell.
          '';
        }
        {
          assertion = desktopShell != "noctalia" || noctaliaEnabled;
          message = "my.defaults.desktopShell is \"noctalia\", but programs.noctalia.enable is false.";
        }
      ];

      warnings = lib.optional (sysPersist.warnIfDisabled && hasPersistence && !preservationOn) ''
        my.persistence.* has entries, but preservation is not enabled on '${config.networking.hostName}'.
        Set my.persistence.warnIfDisabled = false; on hosts that intentionally skip impermanence.
      '';
    };
}
