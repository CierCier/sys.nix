{
  pkgs,
  ...
}:

{
  # Hardware and boot admin tools. User apps live in ~/.dots (cier-env).
  environment.systemPackages = with pkgs; [
    sbctl
    usbutils
    pciutils
    efibootmgr
    smartmontools
    hdparm
    dmidecode
    lshw
    qemu_kvm
    icu # needed for some libs
  ];

  services.flatpak.enable = true;

}
