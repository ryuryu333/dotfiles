{
  lib,
  python3Packages,
  fetchFromGitHub,
}:
python3Packages.buildPythonApplication rec {
  pname = "greptimedb-mcp-server";
  version = "0.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "GreptimeTeam";
    repo = "greptimedb-mcp-server";
    rev = "v${version}";
    hash = "sha256-Pcb+1QOXDaHSHgoI4q3hZOVvobGoHMtbOWjfygd/7PE=";
  };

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
