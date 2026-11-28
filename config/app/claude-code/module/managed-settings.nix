{ lib, pkgs, ... }:
let
  managedSettings = {
    strictPluginOnlyCustomization = [ "hooks" ];
    hooks = import ../hooks { inherit lib pkgs; };
  };
in
{
  environment.etc."claude-code/managed-settings.json".text = builtins.toJSON managedSettings;
}
