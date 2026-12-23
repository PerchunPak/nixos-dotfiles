{ ... }:
final: prev: {
  zellij-unwrapped =
    assert (prev.zellij-unwrapped.version == "0.46.1");
    prev.zellij-unwrapped.overrideAttrs rec {
      version = "0.46.2";
      src = final.fetchFromGitHub {
        owner = "zellij-org";
        repo = "zellij";
        tag = "v${version}";
        hash = "sha256-V1+E8RFsbvfuaE4G4ZEZL+bBwB+qAcjzVQ0SSy3Lmtw=";
      };
      cargoDeps = final.rustPlatform.fetchCargoVendor {
        inherit src;
        hash = "sha256-kvBlfcPbQMytQaU7GcGWIHtadU45lmlgDfXzBbd7j90=";
      };
    };
}
