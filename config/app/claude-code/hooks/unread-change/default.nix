{ lib, pkgs }:
let
  mkCommand =
    scriptName:
    let
      scriptFile = ./${scriptName}.sh;
      scriptPackage = pkgs.writeShellApplication {
        name = scriptName;
        runtimeInputs = [ pkgs.jq ];
        text = builtins.readFile scriptFile;
      };
      executable = lib.getExe scriptPackage;
      markerDirectory = "/tmp/claude-code-unread-change";
    in
    "${executable} ${markerDirectory}";
in
{
  markCommand = mkCommand "mark-unread-change";
  clearCommand = mkCommand "clear-unread-change";
  blockStopCommand = mkCommand "block-stop-on-unread-change";
}
