{
  buildLinux,
  fetchFromGitHub,
  lib,
  linuxKernel,
  ...
}:

buildLinux rec {
  pname = "linux-th1520";
  version = "7.3.5";
  modDirVersion = version;

  src = fetchFromGitHub {
    owner = "moeleak";
    repo = "linux";
    rev = "9993584e03ab922cd26e42b7916921268964ae92"; # revyos/7.3.y on 2026-11-29
    sha256 = "sha256-rQwsBvS7iBYsJtoxq69DHsbKVF39A6BaJpfvpiVa82o=";
  };

  defconfig = "debian_defconfig";

  kernelPatches = with linuxKernel.kernelPatches; [
    bridge_stp_helper
    request_key_helper
  ];

  # Rust, as RevyOS's own builds have it (also with GCC), which nixpkgs leaves
  # off for riscv64 with GCC. The TH1520 PWM driver, which drives the fan, is
  # written in Rust.
  features.rust = true;

  structuredExtraConfig = with lib.kernel; {
    # Off: it registers a driver named cpufreq-dt, as CPUFREQ_DT does, and
    # whichever of the two loads second logs "Driver 'cpufreq-dt' is already
    # registered, aborting...". Rust being on, the config generator answers m.
    CPUFREQ_DT_RUST = no;
    DRM_POWERVR = module;

    # Built in, as the fixed regulators of the USB ports and of the USB hub
    # are switched by a GPIO of the SoC and by one of an I2C expander: as
    # modules they load half a minute into the boot, long after the kernel
    # has warned that both regulators still wait for their supplier
    # ("deferred probe pending"), and after dwc3 has bound, which then
    # cannot be linked to the hub's regulator ("Failed to create device
    # link").
    GPIO_DWAPB = yes;
    GPIO_PCA953X = yes;
    I2C_DESIGNWARE_PLATFORM = yes;
    PSTORE = yes;
    PWM_TH1520 = module;

    # Off: GCC writes the absolute source path of each UBSAN check into the
    # kernel, and nixpkgs keeps the source in the dev output, so the
    # uncompressed Image would refer to dev, which refers to it.
    UBSAN = no;
  };

  extraMeta = {
    branch = "revyos/7.3.y";
    platforms = [ "riscv64-linux" ];
  };
}
