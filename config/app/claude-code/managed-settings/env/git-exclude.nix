{ lib, pkgs }:
let
  editDenyPatterns = lib.pipe ../permission [
    (path: import path { inherit lib pkgs; })
    (attrs: attrs.permissions.deny)
    (builtins.filter (lib.hasPrefix "Edit("))
    (map (lib.removePrefix "Edit("))
    (map (lib.removeSuffix ")"))
  ];

  excludeFile = pkgs.writeText "git-exclude" (lib.concatLines editDenyPatterns);
in
{
  GIT_CONFIG_COUNT = "1";
  GIT_CONFIG_KEY_0 = "core.excludesFile";
  GIT_CONFIG_VALUE_0 = "${excludeFile}";
}
