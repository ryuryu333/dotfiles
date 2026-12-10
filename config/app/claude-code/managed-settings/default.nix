{ lib, pkgs }:
lib.mergeAttrsList [
  (import ./env.nix)
  (import ./hooks.nix { inherit lib pkgs; })
  (import ./mcp.nix { inherit lib pkgs; })
  (import ./misc.nix)
  (import ./permission { inherit lib pkgs; })
  (import ./sandbox.nix { inherit lib pkgs; })
]
