{ pkgs }:
pkgs.writeShellApplication {
  name = "deny-bash-permission-prompt";
  runtimeInputs = [ pkgs.jq ];
  text = builtins.readFile ./deny-bash-permission-prompt.sh;
}
