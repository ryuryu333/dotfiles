{ pkgs }:
pkgs.writeShellApplication {
  name = "remove-empty-claude-directory";
  runtimeInputs = [ pkgs.findutils ];
  text = builtins.readFile ./remove-empty-claude-directory.sh;
}
