{ lib, pkgs }:
{
  strictPluginOnlyCustomization = [ "hooks" ];
  hooks = import ./hooks.nix { inherit lib pkgs; };
}
