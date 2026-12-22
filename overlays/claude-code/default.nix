{ ... }:
final: prev:
let
  manifest = final.lib.importJSON ./manifest.zst.json;
in
{
  claude-code =
    assert final.lib.assertMsg (final.lib.versionOlder prev.claude-code.version manifest.version)
      "claude-code ${prev.claude-code.version} in nixpkgs is not older than ${manifest.version}, remove this overlay";
    prev.claude-code.override { inherit manifest; };
}
