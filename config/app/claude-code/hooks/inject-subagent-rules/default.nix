{ lib, pkgs }:
let
  scriptPackage = pkgs.writeShellApplication {
    name = "inject-subagent-rules";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.findutils
      pkgs.jq
    ];
    text = builtins.readFile ./inject-subagent-rules.sh;
  };
  executable = lib.getExe scriptPackage;
  rulesDirectory = ../../subagent-rules;
in
{
  command = "${executable} ${rulesDirectory}";
}
