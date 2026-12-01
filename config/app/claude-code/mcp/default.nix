{ pkgs }:
let
  serverConfigs = pkgs.lib.pipe (builtins.readDir ./.) [
    (pkgs.lib.filterAttrs (_: fileType: fileType == "directory"))
    (builtins.mapAttrs (
      mcpName: _:
      import (./. + "/${mcpName}") {
        inherit (pkgs) lib callPackage;
      }
    ))
  ];
in
{
  inherit serverConfigs;

  mcpConfigs = pkgs.lib.pipe serverConfigs [
    (builtins.mapAttrs (
      mcpName: serverConfig:
      pkgs.writeTextFile {
        name = "${mcpName}.json";
        text = builtins.toJSON {
          mcpServers.${mcpName} = serverConfig;
        };
      }
    ))
  ];
}
