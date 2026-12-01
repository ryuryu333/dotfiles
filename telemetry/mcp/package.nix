{
  lib,
  python3Packages,
  src,
}:
let
  pyproject = lib.importTOML "${src}/pyproject.toml";
in
python3Packages.buildPythonApplication {
  pname = pyproject.project.name;
  inherit (pyproject.project) version;
  inherit src;
  pyproject = true;

  build-system = with python3Packages; [
    hatchling
  ];

  dependencies = with python3Packages; [
    aiohttp
    jinja2
    mcp
    mysql-connector-python
    pyyaml
  ];

  pythonImportsCheck = [ "greptimedb_mcp_server" ];

  meta = {
    homepage = "https://github.com/GreptimeTeam/greptimedb-mcp-server";
    description = "MCP server for GreptimeDB";
    license = lib.licenses.mit;
    mainProgram = "greptimedb-mcp-server";
  };
}
