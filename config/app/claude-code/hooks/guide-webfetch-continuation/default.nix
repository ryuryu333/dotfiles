{ pkgs }:
pkgs.writeShellApplication {
  name = "guide-webfetch-continuation";
  runtimeInputs = [ pkgs.jq ];
  text = builtins.readFile ./guide-webfetch-continuation.sh;
}
