{
  inputs,
  lib,
  dlib,
}:
{
  self,
  registry,
  name,
  host,
}:
let
  pick = kind: names: map (n: registry.${kind}.${n}) names;
in
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs self dlib; };

  modules =
    lib.flatten [
      (pick "profiles" (
        [
          "nixosCore"
          "homeManagerCore"
        ]
        ++ host.profiles
      ))
      (pick "modules" host.modules)

      (lib.optional (registry.hardware ? ${name}) registry.hardware.${name})

      ./vm-variant.nix

      (
        { config, ... }:
        {
          networking.hostName = name;
          system.stateVersion = host.stateVersion;

          nixpkgs.hostPlatform = lib.mkDefault host.system;
          hardware.enableRedistributableFirmware = lib.mkDefault true;
          hardware.facter = lib.mkIf (host.facterReport != null) {
            reportPath = host.facterReport;
            detected.dhcp.enable = lib.mkDefault false;
          };

          my.boot.kernel = lib.mkIf (host.kernel != null) host.kernel;
          my.disk.device = lib.mkIf (host.disk != null) host.disk;

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs dlib; };
            sharedModules = [ inputs.nix-index-database.homeModules.nix-index ] ++ host.homeModules;
            users.${config.my.username} = {
              home = {
                username = config.my.username;
                homeDirectory = "/home/${config.my.username}";
                stateVersion = host.homeStateVersion;
              };
              programs.home-manager.enable = true;
            };
          };
        }
      )
    ]
    ++ host.extraModules;
}
