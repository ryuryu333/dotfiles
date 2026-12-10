lib:
let
  isAppDirectory =
    entryName: entryType:
    entryType == "directory" && builtins.pathExists (./. + "/${entryName}/default.nix");

  appApis = lib.pipe (builtins.readDir ./.) [
    (lib.filterAttrs isAppDirectory)
    (builtins.mapAttrs (appName: _: import (./. + "/${appName}")))
  ];
in
{
  get =
    apiName:
    lib.pipe appApis [
      (lib.filterAttrs (_: apis: builtins.hasAttr apiName apis))
      (builtins.mapAttrs (_: apis: apis.${apiName}))
    ];

  find-unexpected-api =
    expectedApis:
    let
      expectedApiNames = builtins.attrNames expectedApis;
    in
    lib.pipe appApis [
      (builtins.mapAttrs (_: apis: removeAttrs apis expectedApiNames))
      (builtins.mapAttrs (_: builtins.attrNames))
      (lib.filterAttrs (_: unexpectedApiNames: unexpectedApiNames != [ ]))
    ];
}
