{ pkgs }:
let
  mcp = import ../../mcp { inherit pkgs; };
  inherit (mcp) serverConfigs;

  serverNames = builtins.attrNames serverConfigs;
in
{
  inherit serverNames;
}
