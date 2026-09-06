{
  lib,
  mkShell,
  pkgs,
  stdenv,
  OVMF,
  OVMFFull,
}:
mkShell {
  packages =
    with pkgs;
    (
      [
        cabextract
        cdrtools
        curl
        e2fsprogs
        gawk
        gnugrep
        gnused
        jq
        mtools
        OVMF
        OVMFFull
        pandoc
        pciutils
        procps
        python3
        qemu
        socat
        spice-gtk
        swtpm
        unzip
        util-linux
        wimlib
        xorg.xrandr
        zsync
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [
        mesa-demos
        usbutils
        virtiofsd
      ]
      ++ lib.optionals (lib.meta.availableOn stdenv.hostPlatform passt) [
        passt
      ]
      ++ import ./nix/loader.nix { inherit pkgs; }
    );

  inputsFrom = with pkgs; [
    git
  ];

  shellHook = ''
    ${import ./nix/hooks.nix { inherit pkgs; }}
    echo "**********************************************************************"
    echo "* 'direnv reload' to update '.direnv/bin/quickemu' for testing  *"
    echo "**********************************************************************"
    sed \
      ${lib.optionalString stdenv.hostPlatform.isAarch64 ''
        -e '/AAVMF_CODE.ms.fd/s|ovmfs=(|ovmfs=("${OVMFFull.firmware}","${OVMFFull.variablesMs}" |' \
      ''}${lib.optionalString stdenv.hostPlatform.isx86_64 ''
        -e '/OVMF_CODE_4M.secboot.fd/s|ovmfs=(|ovmfs=("${OVMFFull.firmware}","${OVMFFull.variablesMs}" |' \
        -e '/OVMF_CODE_4M.fd/s|ovmfs=(|ovmfs=("${OVMF.firmware}","${OVMF.variables}" |' \
      ''}${lib.optionalString stdenv.hostPlatform.isDarwin ''
        -e 's|ovmfs=("[$][{]SHARE_PATH}/OVMF/OVMF_CODE_4M.secboot.fd"|ovmfs=("${pkgs.qemu}/share/qemu/edk2-x86_64-secure-code.fd","${pkgs.qemu}/share/qemu/edk2-i386-vars.fd" "''${SHARE_PATH}/OVMF/OVMF_CODE_4M.secboot.fd"|' \
        -e 's|ovmfs=("[$][{]SHARE_PATH}/OVMF/OVMF_CODE_4M.fd"|ovmfs=("${pkgs.qemu}/share/qemu/edk2-x86_64-code.fd","${pkgs.qemu}/share/qemu/edk2-i386-vars.fd" "''${SHARE_PATH}/OVMF/OVMF_CODE_4M.fd"|' \
        -e 's|ovmfs=("/usr/share/AAVMF/AAVMF_CODE.fd"|ovmfs=("${pkgs.qemu}/share/qemu/edk2-aarch64-code.fd","${pkgs.qemu}/share/qemu/edk2-aarch64-vars.fd" "/usr/share/AAVMF/AAVMF_CODE.fd"|' \
      ''} \
      quickemu > $PWD/.direnv/bin/quickemu
    chmod +x $PWD/.direnv/bin/quickemu
  '';
}
