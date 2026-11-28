{
  lib,
  pkgs,
  modulePaths,
  ...
}:
let
  managedSettings = import (modulePaths.appConfig + /claude-code/managed-settings.nix) {
    inherit lib pkgs;
  };
in
{
  config.environment.etc."claude-code/managed-settings.json".text = builtins.toJSON managedSettings;
}
