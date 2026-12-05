{ lib, pkgs }:
lib.mergeAttrsList [
  (import ./artifact.nix)
  (import ./env.nix)
  (import ./hooks.nix { inherit lib pkgs; })
  (import ./mcp.nix { inherit lib pkgs; })
  (import ./permissions.nix { inherit lib pkgs; })
  (import ./remote-control.nix)
  (import ./sandbox.nix)
  (import ./skills.nix)
]
