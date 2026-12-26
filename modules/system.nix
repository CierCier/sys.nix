{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  compat = import ./compat.nix { inherit pkgs; };
in
{
  # Bootloader.
  boot.loader.systemd-boot = {
    enable = lib.mkForce false;
    consoleMode = "max";
    configurationLimit = 15;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };

  # CachyOS kernel. The pinned overlay also supplies the matching NVIDIA driver.
  nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

  # The kernel is built without INTEL_IOMMU_DEFAULT_ON, so VT-d needs opting in.
  boot.kernelParams = [ "intel_iommu=on" ];

  # Additional kernel modules for hardware support
  boot.kernelModules = [
    "i2c-dev"
    "asus-wmi-sensors"
    "intel_rapl_msr"
  ];

  # rtw89 driver quirks for RTL8852BE
  boot.extraModprobeConfig = ''
    options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y
    options rtw89_core disable_ps_mode=y
  '';

  # Hibernate support
  boot.resumeDevice = "/dev/disk/by-uuid/89475b0b-7721-473d-a985-66971b61de4d";

  systemd.sleep.settings = {
    Sleep = {
      HibernateDelaySec = "1800";
    };
  };

  boot.tmp = {
    useTmpfs = true;
    cleanOnBoot = true;
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (!subject.local || !subject.active || subject.user != "cier") {
        return;
      }
      if (action.id == "org.freedesktop.login1.hibernate" ||
          action.id == "org.freedesktop.login1.hibernate-multiple-sessions" ||
          action.id == "org.freedesktop.login1.hibernate-ignore-inhibit") {
        return polkit.Result.YES;
      }
    });
  '';

  # Enable networking
  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
    settings = {
      connectivity.interval = 0;
    };
  };

  networking.wireless.iwd = {
    enable = true;
    settings = {
      Network = {
        EnablePowerSave = false;
      };
      General = {
        RoamScanInterval = 0;
        RoamRetryInterval = 0;
      };
    };
  };

  services.ddccontrol.enable = true;
  hardware.i2c.enable = true;

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [
        "1.1.1.1#one.one.one.one"
        "8.8.8.8#dns.google"
      ];
      FallbackDNS = [
        "1.0.0.1#one.one.one.one"
      ];
      DNSSEC = "allow-downgrade";
      DNSOverTLS = "true";
      Domains = [ "~." ];
    };
  };
  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  users.users."cier" = {
    isNormalUser = true;
    description = "cier";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "keyd"
      "adbusers"
      "cups"
      "libvirtd"
      "kvm"
	  "i2c" #needed for ddcutil
    ];
    shell = pkgs.fish;
  };

  # KVM/libvirt provides hardware-accelerated guests; virtio devices and host
  # CPU passthrough are selected per VM in virt-manager.
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;
      vhostUserPackages = [ pkgs.virtiofsd ];
    };
  };
  virtualisation.spiceUSBRedirection.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "@wheel"
    ];
    # nix.optimise.automatic handles daily deduplication without slowing builds
    extra-substituters = [
      "https://hyprland.cachix.org"
      "https://cache.lantian.pub/lantian" # nix-cachyos-kernel
    ];
    extra-trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    ];
  };
  # ESP32 / ttyACMx auto a+rw
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="tty", SUBSYSTEMS=="usb", ATTRS{idVendor}=="10c4|303a|1a86", MODE="0666"
  '';

  # Rescue kit and root-level tools only. Everything the dotfiles run lives in
  # ~/.dots (nix profile: cier-env).
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    jujutsu
    curl
    foot # fallback terminal if the user profile is broken

    # Common utilities the base system lacks (coreutils, findutils, grep, sed,
    # awk, tar, xz, less, strace, rsync and iproute2 are already in the base)
    binutils # strings, objdump, nm, readelf, ld, ar
    file
    lsof
    psmisc # killall, pstree, fuser
    htop
    tree
    unzip
    zip
    jq
    bc
    gnumake
    dnsutils # dig, nslookup
    traceroute

    bubblewrap
    compat.ldconfig-wrapper
    keyd
    postgresql
  ];

  environment.sessionVariables = {
    EDITOR = "nvim";
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_CACHE_HOME = "$HOME/.cache";
  };

  programs.fuse.enable = true;
  programs.xfconf.enable = true;

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  # Disabled: unused and adds ~3.1s to boot (2s startup_delay + liquidctl probe).
  programs.coolercontrol.enable = false;
  services.openssh = {
    enable = false;
    settings = {
      PermitRootLogin = "no";
      # Kept on per your choice: no ~/.ssh/authorized_keys exists yet,
      # so key-only would lock you out. Flip to false after adding a key.
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      X11Forwarding = false;
      MaxAuthTries = 3;
      LoginGraceTime = "30s";
      MaxSessions = 2;
      AllowUsers = [ "cier" ];
    };
  };
  # Brute-force protection for SSH (default sshd jail, auto sets LogLevel VERBOSE)
  services.fail2ban.enable = false;

  services.logind.settings = {
    Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
      HandlePowerKey = "ignore";
    };
  };

  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        "main" = {
          "leftmeta+leftshift+f23" = "rightcontrol";
        };
      };
    };
  };

  services.cloudflare-warp.enable = true;

  services.tailscale = {
    enable = true;
    openFirewall = true;
  };
  # Required for Tailscale: strict RPF breaks WireGuard peer paths
  networking.firewall.checkReversePath = "loose";
  # SMART monitoring (autodetect covers nvme0n1)
  services.smartd.enable = true;
  # Monthly btrfs scrub on all btrfs mounts (/, /home, /nix share device)
  services.btrfs.autoScrub.enable = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
      flags = [ "--all" ];
    };
  };
  # Was enabled but never initialized (`waydroid status` uninitialized);
  # disabled per your call to save resources. Re-enable + `waydroid init` if needed.
  virtualisation.waydroid.enable = false;

  services.printing = {
    enable = true;
    drivers = [
      pkgs.gutenprint
      pkgs.brlaser
      pkgs.brscan4
    ];
  };

  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.brscan4 ];
  };

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    53317 # localsend
  ];
  networking.firewall.allowedUDPPorts = [
    53317 # localsend
  ];
  # Expose T3Code (3773) only on private networks (RFC1918, IPv6 ULA/link-local, Tailscale)
  networking.firewall.extraCommands = ''
    for subnet in 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16; do
      iptables -w -A nixos-fw -s "$subnet" -p tcp --dport 3773 -j nixos-fw-accept
      iptables -w -A nixos-fw -s "$subnet" -p udp --dport 3773 -j nixos-fw-accept
    done
    for subnet in fc00::/7 fe80::/10; do
      ip6tables -w -A nixos-fw -s "$subnet" -p tcp --dport 3773 -j nixos-fw-accept
      ip6tables -w -A nixos-fw -s "$subnet" -p udp --dport 3773 -j nixos-fw-accept
    done
    ip46tables -A nixos-fw -i tailscale0 -p tcp --dport 3773 -j nixos-fw-accept
    ip46tables -A nixos-fw -i tailscale0 -p udp --dport 3773 -j nixos-fw-accept
  '';
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Disabled: run PostgreSQL per-project instead of as an always-on daemon.
  services.postgresql.enable = false;

  programs.nix-ld.enable = true;
  system.activationScripts.usrShareZoneinfo = ''
    mkdir -p /usr/share
    ln -sfn /etc/zoneinfo /usr/share/zoneinfo
  '';

  systemd.tmpfiles.rules = [
    "L+ /lib/ld-musl-x86_64.so.1 - - - - ${pkgs.musl}/lib/ld-musl-x86_64.so.1"
    "L+ /bin/bash - - - - ${pkgs.bash}/bin/bash"
    "L+ /sbin/ldconfig - - - - ${compat.ldconfig-wrapper}/bin/ldconfig"
  ];
  programs.nix-ld.libraries =
    (with pkgs; [
      stdenv.cc.cc.lib # libstdc++.so.6 (glibc)
      musl # libc.musl-x86_64.so.1
      zlib
      libffi
      libxml2
      openssl
      curl
      glib
      nss
      nspr
      expat
      fontconfig
      freetype
      libGL
      libGLU
      libdrm
      libxkbcommon
      wayland
      libx11
      libxext
      libxrandr
      libxcursor
      libxi
      libxinerama
      libxrender
      libxfixes
      libxdamage
      libxcomposite
      libxtst
      libxscrnsaver
      libxcb
      libxau
      libxdmcp
      pulseaudio
      alsa-lib
      sqlite
      icu
      icu78
      libgcc.lib
      libevdev
      udev
      vulkan-loader
      fuse
      libICE
      libSM
      gtk4
      gtk4-layer-shell
      libsoup_3
      json-glib
      libadwaita
      libxcrypt
      libxcrypt-legacy
      libgbm
      atk
      at-spi2-core
      cairo
      cups
      gtk3
      pango
      dbus
      portaudio
	  ncurses
    ])
    ++ [
      config.hardware.nvidia.package
    ];

  programs.direnv = {
    enable = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
  };

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/etc/nixos";
  };

  nix.optimise = {
    automatic = true;
    dates = [ "03:00" ];
  };

  # Prevent Intel I2C controller (touchpad) from entering runtime suspend
  # Fixes "i2c_designware controller timed out" on ASUS Vivobook 16 V3607VU
  systemd.services.fix-touchpad-i2c = {
    description = "Prevent touchpad I2C controller from suspending";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-udev-settle.service" ];
    unitConfig.ConditionPathExists = "/sys/devices/pci0000:00/0000:00:19.0/i2c_designware.1/power/control";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bash}/bin/sh -c '${pkgs.coreutils}/bin/tee /sys/bus/pci/devices/0000:00:19.0/power/control /sys/devices/pci0000:00/0000:00:19.0/i2c_designware.1/power/control > /dev/null <<< on'";
    };
  };

}
