_: {
  local.modules.kde = {
    system = {
      services.desktopManager.plasma6.enable = true;
    };

    home = {
      my.persistence = {
        files = [
          ".config/kdeglobals"
          ".config/kwinrc"
          ".config/kwinoutputconfig.json"
          ".config/plasmarc"
          ".config/plasmashellrc"
          ".config/plasma-org.kde.plasma.desktop-appletsrc"
          ".config/kglobalshortcutsrc"
          ".config/kcminputrc"
          ".config/kxkbrc"
          ".config/kscreenlockerrc"
          ".config/powermanagementprofilesrc"
          ".config/spectaclerc"
          ".config/dolphinrc"
        ];
        directories = [
          ".config/kdedefaults"
          ".local/share/kscreen"
          ".local/share/kwalletd"
          ".local/share/plasma"
          ".local/share/kactivitymanagerd"
          ".local/share/knewstuff3"
        ];
      };
    };
  };
}
