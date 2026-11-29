{ lib, pkgs }:
{
  strictPluginOnlyCustomization = [ "hooks" ];
  hooks = import ../hooks { inherit lib pkgs; };
  allowManagedHooksOnly = true;
}
