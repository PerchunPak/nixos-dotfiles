{ ... }:
final: prev: {
  zellij-unwrapped =
    assert (prev.zellij-unwrapped.version == "0.46.0");
    prev.zellij-unwrapped.overrideAttrs (old: rec {
      version = "0.46.1";
      src = final.fetchFromGitHub {
        owner = "zellij-org";
        repo = "zellij";
        tag = "v${version}";
        hash = "sha256-sLH3ox4DY6JkrQAaI8IxnA7or1458gF4nEKBuPuQPI8=";
      };
      cargoDeps = final.rustPlatform.fetchCargoVendor {
        inherit src;
        hash = "sha256-qkXg4Vt+x3r1zka5htPtlO28B6bh+oiKGsinCdBASFA=";
      };
      buildInputs = old.buildInputs ++ [ final.aws-lc ];
    });
}
