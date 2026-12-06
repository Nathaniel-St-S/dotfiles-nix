{ inputs, ... }:
{
  local.modules.cachyos.system = {
    imports = [ inputs.chaotic.nixosModules.default ];
  };
}
