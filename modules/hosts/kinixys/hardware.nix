_: {
  local.hardware.kinixys = {
    boot.kernelParams = [
      "i915.force_probe=!a7a1"
      "xe.force_probe=a7a1"
    ];
  };
}
