{
  lib,
  hyprlandPlugins,
  fetchFromGitHub,
  cmake,
  wayland-scanner,
  stb,
  systemd,
}:
hyprlandPlugins.mkHyprlandPlugin {
  pluginName = "hyprliquid";
  version = "0.3.0";

  # Every Hyprland release needs a matching commit, see hyprpm.toml upstream
  src = fetchFromGitHub {
    owner = "zaregototsukai";
    repo = "hyprliquid";
    rev = "16abd07344cd97643e3b95e724afc42c7d33c610";
    hash = "sha256-E5rmljTBXUJhiT6QwJvxJVH7Z4BRu/Si7dSdKTyr8tg=";
  };

  # From https://github.com/throughere/.dotfiles, ported to 0.3.0
  patches = [ ./lens.patch ];

  nativeBuildInputs = [
    cmake
    wayland-scanner
  ];
  buildInputs = [
    stb
    systemd
  ];

  # Unique symbols keep the library loaded after Hyprland unloads the plugin
  env.NIX_CFLAGS_COMPILE = "-fno-gnu-unique";

  meta = {
    description = "Liquid Glass, Acrylic, Mica and Aero effects for Hyprland";
    homepage = "https://github.com/zaregototsukai/hyprliquid";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
}
