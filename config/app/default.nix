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

  collectTargetTypeModules =
    lib: targetType:
    lib.pipe (importApps lib) [
      (map (app: app.value))
      (builtins.filter (attrs: builtins.hasAttr targetType attrs))
      (map (attrs: attrs.${targetType}))
    ];

  collectFlakeOutputs =
    pkgs:
    pkgs.lib.pipe (importApps pkgs.lib) [
      (builtins.filter (app: builtins.hasAttr "flake-output" app.value))
      (map (app: {
        inherit (app) name;
        value = app.value.flake-output { inherit pkgs; };
      }))
      builtins.listToAttrs
    ];

  moduleTargetTypes = [
    "home-manager-common"
    "home-manager-wsl"
    "home-manager-mac"
    "system-manager"
    "nix-darwin"
  ];
in
builtins.listToAttrs (
  map (targetType: {
    name = targetType;
    value =
      { lib, ... }:
      {
        imports = collectTargetTypeModules lib targetType;
      };
  }) moduleTargetTypes
)
// {
  flake-output = collectFlakeOutputs;
}
