{ lib, pkgs, ... }:
{
  programs.claude-code.settings.hooks = import ../hooks { inherit lib pkgs; };
}
