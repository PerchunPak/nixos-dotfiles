{
  lib,
  fetchFromGitea,
  python3Packages,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "blender-mcp";
  version = "1.0.3";
  pyproject = true;

  src = fetchFromGitea {
    domain = "projects.blender.org";
    owner = "lab";
    repo = "blender_mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pYeByO4Oi5eyynsJhGVd1vBWXHvhGn+Y5LGit6Kazlw=";
    # Tarball downloads return 403
    forceFetchGit = true;
  };
  sourceRoot = "${finalAttrs.src.name}/mcp";

  build-system = [ python3Packages.setuptools ];

  dependencies =
    with python3Packages;
    [
      docutils
      mcp_1
      pyyaml
    ]
    ++ mcp_1.optional-dependencies.cli;

  # Directory for `BLENDER_SYSTEM_EXTENSIONS`
  postInstall = ''
    mkdir -p $out/share/blender-extensions/system
    cp -r ../addon/blender_mcp_addon $out/share/blender-extensions/system/mcp
  '';

  pythonImportsCheck = [ "blmcp" ];

  meta = {
    description = "Official MCP server for Blender, with its add-on";
    homepage = "https://projects.blender.org/lab/blender_mcp";
    license = lib.licenses.gpl3Plus;
    mainProgram = "blender-mcp";
  };
})
