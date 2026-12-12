{ lib, pkgs }:
{
  env = import ./git-exclude.nix { inherit lib pkgs; };
}
