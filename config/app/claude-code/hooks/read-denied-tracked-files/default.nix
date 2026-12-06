{ lib, pkgs }:
let
  readDenyPatterns = lib.pipe ../../managed-settings/permission [
    (path: import path { inherit lib pkgs; })
    (attrs: attrs.permissions.deny)
    (builtins.filter (lib.hasPrefix "Read("))
    (map (lib.removePrefix "Read("))
    (map (lib.removeSuffix ")"))
  ];

  homePrefix = "~/";
  anyDepthUnderHomePrefix = "${homePrefix}**/";

  # リポジトリがホームの下にあれば、ホームの下の任意の深さに当たるパターンは、リポジトリの中でも任意の深さに当たる。
  repositoryPatterns = lib.pipe readDenyPatterns [
    (builtins.filter (lib.hasPrefix anyDepthUnderHomePrefix))
    (map (lib.removePrefix homePrefix))
  ];

  patternFile = pkgs.writeText "read-deny-patterns" (lib.concatLines repositoryPatterns);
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
