{ ... }:
final: prev:
let
  inherit (final) lib;
  browserLibraries = with final; [
    alsa-lib
    at-spi2-core
    dbus
    expat
    glib
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    systemd
  ];
in
{
  t3code = prev.t3code.override {
    t3code-unwrapped = prev.t3code.unwrapped.overrideAttrs (
      old:
      {
        # Without these public values the build disables T3 Connect
        preBuild =
          assert lib.assertMsg (
            !lib.hasInfix "cp .env.example .env" (old.preBuild + (old.postPatch or ""))
          ) "nixpkgs already enables T3 Connect, remove preBuild from the t3code overlay";
          old.preBuild
          + ''
            cp .env.example .env
          '';
      }
      // lib.optionalAttrs final.stdenv.hostPlatform.isLinux {
        installPhase =
          builtins.replaceStrings
            [ "--add-flags" ]
            [ "--prefix NIX_LD_LIBRARY_PATH : ${lib.makeLibraryPath browserLibraries} --add-flags" ]
            old.installPhase;
      }
    );
  };
}
