_: {
  local.modules.nautilus.home =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    lib.mkIf (config.my.defaults.fileManager == "nautilus") {
      home.packages = [ pkgs.nautilus ];

      my.persistence.directories = [
        ".local/share/nautilus"
      ];
    };
}
