{
  # these are settings from Gnome live ISO.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Steam segfaults when it loses the audio server during a switch.
  # Updates apply on the next login
  systemd.user.services = {
    pipewire.restartIfChanged = false;
    pipewire-pulse.restartIfChanged = false;
    wireplumber.restartIfChanged = false;
  };

  # https://youtu.be/Kt0dkXWnaC4
  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=0
  '';
}
