{ inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/desktop.nix
    ../../modules/ocr.nix
    ../../modules/theme.nix
    ../../modules/apps.nix
    ../../modules/hardware/nvidia.nix
    ../../modules/gaming.nix
    ../../modules/audio.nix
    ../../modules/quickshell.nix
    ../../modules/system.nix
  ];

  networking.hostName = "oilrig";
  system.stateVersion = "26.05";
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

  # noatime is per-mount; Btrfs compress=zstd is filesystem-wide across /, /home,
  # and /nix on the same partition, so use `btrfs property set` on /nix instead.
  fileSystems."/nix".options = [
    "noatime"
  ];

  services.thermald.enable = true;
}
