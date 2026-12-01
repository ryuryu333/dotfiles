let
  importApps =
    lib:
    let
      hasApiFile = directoryName: builtins.pathExists (./. + "/${directoryName}/default.nix");
    in
    lib.pipe (builtins.readDir ./.) [
      (lib.filterAttrs (_: type: type == "directory"))
      builtins.attrNames
      (builtins.filter hasApiFile)
      (map (directoryName: {
        name = directoryName;
        value = import (./. + "/${directoryName}");
      }))
    ];

  collectTargetTypeApis =
    lib: targetType:
    let
      hasApiFile = directoryName: builtins.pathExists (./. + "/${directoryName}/default.nix");
    in
    lib.pipe (builtins.readDir ./.) [
      (lib.filterAttrs (_: type: type == "directory"))
      builtins.attrNames
      (builtins.filter hasApiFile)
      (map (directoryName: import (./. + "/${directoryName}")))
      (builtins.filter (attrs: builtins.hasAttr targetType attrs))
      (map (attrs: attrs.${targetType}))
    ];

  apiTypes = [
    "home-manager-common"
    "home-manager-wsl"
    "home-manager-mac"
    "system-manager"
    "nix-darwin"
  ];
in
builtins.listToAttrs (
  map (apiName: {
    name = apiName;
    value =
      { lib, ... }:
      {
        imports = collectTargetTypeApis lib apiName;
      };
  }) apiTypes
)
