{
  self,
  lib,
}:
let
  systemManagerChecks = lib.pipe self.systemConfigs [
    (lib.mapAttrsToList (
      configurationName: configuration: {
        name = "system-manager-${configurationName}";
        value = configuration;
      }
    ))
  ];

  darwinChecks = lib.pipe self.darwinConfigurations [
    (lib.mapAttrsToList (
      configurationName: configuration: {
        name = "nix-darwin-${configurationName}";
        value = configuration.system;
      }
    ))
  ];
in
lib.pipe
  [
    systemManagerChecks
    darwinChecks
  ]
  [
    builtins.concatLists
    (builtins.groupBy (check: check.value.system))
    (builtins.mapAttrs (_: systemChecks: builtins.listToAttrs systemChecks))
  ]
