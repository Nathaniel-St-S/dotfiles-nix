_: {
  local.modules.zram.system = { lib, ... }: {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = lib.mkDefault 50;
      priority = 100;
    };
  };
}
