{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:
buildNpmPackage (finalAttrs: {
  pname = "actual-budget-mcp";
  version = "0.13.0";

  src = fetchFromGitHub {
    owner = "henfrydls";
    repo = "actual-budget-mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bV/ugHMLzQ80faMqGTFy5imeH4dvVtgTpLG7BOfkfr4=";
  };

  npmDepsHash = "sha256-4HBfbyhGAutcSsbEdATxDq4DFVbwy6jd0E2iLQJ4jYc=";

  meta = {
    description = "MCP server for Actual Budget";
    homepage = "https://github.com/henfrydls/actual-budget-mcp";
    license = lib.licenses.mit;
    mainProgram = "actual-budget-mcp";
  };
})
