{
  pkgs,
  stdenv,
  fetchFromGitHub,
}:

pkgs.opensbi.overrideAttrs (old: {
  version = "1.6-th1520";

  # https://github.com/revyos/opensbi, OpenSBI 1.6 with the TH1520's
  # platform code, which RevyOS has shipped since 2025-05 in place of its
  # OpenSBI 0.9 fork (revyos/thead-opensbi). U-Boot loads it as
  # fw_dynamic.bin from the boot partition.
  src = fetchFromGitHub {
    owner = "revyos";
    repo = "opensbi";
    rev = "1b8e883a7368676c2bafd6236dfd2dd5edabe067"; # th1520-v1.6 on 2025-12-30
    hash = "sha256-pqLs/a+curcUWW6hE04VT/OzLTwbZcakRk3wCv4See0=";
  };
  patches = [ ];
  makeFlags = pkgs.opensbi.makeFlags ++ [ "FW_PIC=y" ];
})
