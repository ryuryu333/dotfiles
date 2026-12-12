{ lib, pkgs }:
{
  env = lib.mergeAttrsList [
    (import ./git-exclude.nix { inherit lib pkgs; })
    (import ./telemetry-opt-out.nix)
  ];
}
