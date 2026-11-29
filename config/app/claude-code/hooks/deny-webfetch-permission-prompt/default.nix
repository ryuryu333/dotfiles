{ pkgs }:
pkgs.writeShellApplication {
  name = "deny-webfetch-permission-prompt";
  runtimeInputs = [ pkgs.jq ];
  text = builtins.readFile ./deny-webfetch-permission-prompt.sh;
}
