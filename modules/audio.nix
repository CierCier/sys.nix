{ pkgs, ... }:

{
  # PipeWire audio server.
  # WirePlumber (session/policy manager) is enabled automatically:
  # services.pipewire.wireplumber.enable defaults to services.pipewire.enable.
  services.pipewire = {
    enable = true;

    # Compatibility layers — NOT enabled by default, must be explicit.
    alsa = {
      enable = true;
      support32Bit = true; # 32-bit ALSA for Wine/Proton games
    };
    pulse.enable = true; # PulseAudio API for desktop apps
    jack.enable = true; # JACK clients connect through PipeWire

    # Low-latency config for game audio
    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.quantum" = 256;
        "default.clock.min-quantum" = 64;
        "default.clock.max-quantum" = 2048;
      };
    };

    # Vault Ai22 playback: 24-bit at 96 kHz, resampling other stream rates.
    wireplumber.extraConfig."91-vault-ai22" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            { "node.name" = "~alsa_output[.]usb-Vault_Vault_Ai22-01[.].*"; }
          ];
          actions = {
            "update-props" = {
              "audio.format" = "S24_3LE";
              "audio.rate" = 96000;
              "audio.allowed-rates" = [
                44100
                48000
                96000
              ];
            };
          };
        }
      ];
    };
    # Audiocular Spark (TTGK 3302:33a7): stereo USB DAC, PCM up to 384 kHz.
    # Altsets: S16_LE / S24_3LE / S32_LE x 2ch @ 8k-384k (verified via
    # /proc/asound/Spark/stream0). Mono mic capture up to 96 kHz.
    # Playback uses an S32_LE container at 384 kHz, resampling other stream rates.
    wireplumber.extraConfig."92-audiocular-spark" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            { "node.name" = "~alsa_output[.]usb-TTGK_Technology_Co[.]_Ltd_Audiocular_Spark-00[.].*"; }
          ];
          actions = {
            "update-props" = {
              "audio.format" = "S32_LE";
              "audio.allowed-rates" = [
                44100
                48000
                96000
                192000
                384000
              ];
            };
          };
        }
      ];
    };
  };

  # Real-time scheduling for audio (prevents crackles/dropouts)
  security.rtkit.enable = true;

  environment.systemPackages = with pkgs; [
    blueman # bluetooth manager; pavucontrol lives in ~/.dots (cier-env)
  ];

  # Bluetooth (primarily for audio devices)
  hardware.bluetooth = {
    enable = true;
    settings.General.Experimental = true; # exposes battery levels to UPower/shell widgets
  };
  services.blueman.enable = true;
}
