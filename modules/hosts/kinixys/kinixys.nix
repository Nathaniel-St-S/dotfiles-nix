_: {
  local.hosts.kinixys = {
    stateVersion = "25.11";
    disk = "/dev/disk/by-id/nvme-CT500P2SSD8_2222E6376D22";
    kernel = "latest";
    facterReport = ./facter.json;

    profiles = [
      "shell"
      "graphical"
      "workstation"
      "laptop"
    ];
    modules = [ "fingerprint" ];
  };
}
