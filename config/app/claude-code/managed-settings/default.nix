{ lib, pkgs }:
lib.mergeAttrsList [
  (import ./hooks.nix { inherit lib pkgs; })
  (import ./mcp.nix)
  (import ./remote-control.nix)
  (import ./sandbox.nix)
]
