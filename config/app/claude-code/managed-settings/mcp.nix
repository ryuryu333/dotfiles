{ lib, pkgs }:
let
  mcp = import ../mcp { inherit pkgs; };
in
{
  allowManagedMcpServersOnly = true;
  allowedMcpServers = lib.pipe mcp.serverConfigs [
    builtins.attrValues
    (map (serverConfig: {
      serverCommand = [ serverConfig.command ] ++ serverConfig.args;
    }))
  ];
}
