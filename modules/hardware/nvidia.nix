{ config, lib, pkgs, ... }:
{
  # Stop loading nvidia_uvm synchronously in systemd-modules-load.service (~2.5s stall);
  # expose setuid nvidia-modprobe where libcuda expects it so CUDA loads it on demand.
  boot.kernelModules.nvidia_uvm = lib.mkForce false;

  security.wrappers.nvidia-modprobe = {
    owner = "root";
    group = "root";
    setuid = true;
    source = "${pkgs.nvidia-modprobe}/bin/nvidia-modprobe";
  };

  systemd.tmpfiles.rules = [
    "L+ /usr/bin/nvidia-modprobe - - - - /run/wrappers/bin/nvidia-modprobe"
  ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement = {
      enable = true;
      finegrained = true;
    };
    # nvidia-powerd: shift power budget between CPU and GPU under load.
    dynamicBoost.enable = true;
    open = true;
    videoAcceleration = true;
    nvidiaSettings = true;
    # package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
    #   version = "595.99.02";
    #   sha256_64bit = "sha256-6HR3lYv3YwcFSTJL1a1slI66btIQ5EAFs+/4SUD24ew=";
    #   sha256_aarch64 = "sha256-CCqHZTN2KNOZ4yZp2rDcuRJp9pHfRw47k4m4dWnS/2w=";
    #   openSha256 = "sha256-T36x/jx8yQ8l3LFp1rZIrTfcSwbGy8YSAvXOUSptpb4=";
    #   settingsSha256 = "sha256-GYCcnxfKPrTCrsmd25sMyzfC5cqJQJx0c31haooyTYM=";
    #   persistencedSha256 = "sha256-VyKtF/HdHPQrHHK6opSO69M72LmnGZtauuchj9uuje8=";
    # };
    prime = {
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";

      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  services.xserver.videoDrivers = [
    "modesetting"
    "nvidia"
  ];
}
