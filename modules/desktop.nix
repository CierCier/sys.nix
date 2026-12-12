{
  pkgs,
  inputs,
  ...
}:

let
  rhine-labs-theme = pkgs.callPackage ./sddm-theme.nix { };
  appimage-run-icu = pkgs.appimage-run.override {
    extraPkgs = pkgs: [ pkgs.icu ];
  };
in
{
  # Session, login and filesystem pieces only. What runs inside the session
  # lives in ~/.dots (cier-env).
  environment.systemPackages =
    (with pkgs; [
      swayfx
      hyprlock
      uwsm
      ntfs3g
      exfat
      dosfstools
      btrfs-progs
      fcitx5
      fcitx5-gtk
      kdePackages.fcitx5-qt
      gtk4
      portaudio
    ])
    ++ [
      rhine-labs-theme
      appimage-run-icu
    ];

  programs.appimage = {
    enable = true;
    binfmt = true;
    package = appimage-run-icu;
  };


  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
  };
  services.desktopManager.plasma6.enable = true;
  services.displayManager.defaultSession = "hyprland";

  services.upower.enable = true;
  # Disabled: conflicts with asusd on ASUS laptops (both claim platform_profile).
  # asusd + supergfxd own performance/power; upower stays for battery/suspend signals.
  # Mostly-plugged-in case: asusctl profile set to Performance, see gaming.nix.
  services.power-profiles-daemon.enable = false;
  services.gnome.gnome-keyring.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland = {
      enable = true;
      # Override plasma6's default kwin compositor for faster greeter startup.
      compositor = "weston";
    };
    theme = "rhine-labs";
    extraPackages = [
      rhine-labs-theme
      pkgs.qt6.qtmultimedia
      pkgs.qt6.qt5compat
      pkgs.qt6.qtvirtualkeyboard
    ];
  };


  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  programs.fish.enable = true;

  services.udisks2.enable = true;

  # Uncomment this if you want gnome polkit to autostart
  # This will autostart it on EVERY DESKTOP SESSION
  # systemd.user.services.polkit-gnome = {
  #   description = "PolicyKit GNOME Authentication Agent";
  #   after = [ "graphical-session.target" ];
  #   wantedBy = [ "graphical-session.target" ];
  #   serviceConfig = {
  #     Type = "simple";
  #     ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
  #     Restart = "always";
  #     RestartSec = 3;
  #     TimeoutStopSec = 10;
  #   };
  # };

  systemd.user.services.udiskie = {
    description = "udiskie auto-mount";
    after = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.udiskie}/bin/udiskie --automount --notify";
      Restart = "on-failure";
    };
  };
}
