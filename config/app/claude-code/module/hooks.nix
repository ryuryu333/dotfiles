{ lib, pkgs, ... }:
let
  denyWebfetchPermissionPrompt = import ../hooks/deny-webfetch-permission-prompt { inherit pkgs; };
  denyBashPermissionPrompt = import ../hooks/deny-bash-permission-prompt { inherit pkgs; };
in
{
  programs.claude-code.settings.hooks = {
    PermissionRequest = [
      {
        matcher = "WebFetch";
        hooks = [
          {
            type = "command";
            command = lib.getExe denyWebfetchPermissionPrompt;
          }
        ];
      }
      {
        matcher = "Bash";
        hooks = [
          {
            type = "command";
            command = lib.getExe denyBashPermissionPrompt;
          }
        ];
      }
    ];
  };
}
