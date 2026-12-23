{
  # Audio stack for music production. PipeWire itself (ALSA/PulseAudio
  # compatibility) is enabled in modules/nixos/common.nix; this module adds the
  # parts REAPER and yabridge need on top of it.
  #
  # Only the `snake` host imports this. The `nixos` host does not need the
  # music-production audio stack.
  ...
}:
{
  flake.modules.nixos.audio = { ... }: {
    # PipeWire also provides a JACK server. REAPER can use the JACK backend for
    # low-latency monitoring without running a separate jackd. NixOS puts
    # PipeWire's libjack on LD_LIBRARY_PATH for login sessions.
    services.pipewire.jack.enable = true;

    # Wine 9.21 Staging (the version yabridge is pinned to) can use fsync.
    environment.sessionVariables.WINEFSYNC = "1";

    # Realtime scheduling for audio work. Without this, yabridge warns about
    # RLIMIT_RTTIME and plugins can xrun under load.
    #
    # The `realtime` group and membership are defined here because only hosts
    # with the music-production audio stack need them.
    users.groups.realtime = { };
    users.users.siglaz.extraGroups = [ "realtime" ];

    security.pam.loginLimits = [
      {
        domain = "@realtime";
        item = "rtprio";
        value = "95";
      }
      {
        domain = "@realtime";
        item = "memlock";
        value = "unlimited";
      }
    ];
  };
}
