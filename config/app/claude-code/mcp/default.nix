{ pkgs }:
let
  servers = pkgs.lib.pipe (builtins.readDir ./.) [
    (pkgs.lib.filterAttrs (_: type: type == "directory"))
    (builtins.mapAttrs (
      name: _:
      import (./. + "/${name}") {
        inherit (pkgs) lib callPackage;
      }
    ))
  ];
in
pkgs.lib.pipe (builtins.readDir ./.) [
  (pkgs.lib.filterAttrs (_: type: type == "directory"))
  (builtins.mapAttrs (
    name: _:
    pkgs.writeTextFile {
      name = "${name}.json";
      text = builtins.toJSON {
        mcpServers.${name} = import (./. + "/${name}") {
          inherit (pkgs) lib callPackage;
        };
      };
    }
  ))
]
