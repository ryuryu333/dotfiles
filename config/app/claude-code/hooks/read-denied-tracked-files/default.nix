{ lib, pkgs }:
let
  permissions = import ../../managed-settings/permissions.nix { inherit lib pkgs; };
  readDenyPatterns = lib.pipe permissions.permissions.deny [
    (builtins.filter (lib.hasPrefix "Read("))
    (map (lib.removePrefix "Read("))
    (map (lib.removeSuffix ")"))
  ];
  patternFile = pkgs.writeText "read-deny-patterns" (lib.concatLines readDenyPatterns);
  scriptPackage = pkgs.writeShellApplication {
    name = "report-read-denied-tracked-files";
    runtimeInputs = [
      pkgs.git
      pkgs.jq
    ];
    text = builtins.readFile ./report-read-denied-tracked-files.sh;
  };
in
"${lib.getExe scriptPackage} ${patternFile}"
