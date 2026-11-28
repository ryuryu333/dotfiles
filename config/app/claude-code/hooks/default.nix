{ lib, pkgs }:
let
  denyWebfetchPermissionPrompt = import ./deny-webfetch-permission-prompt { inherit pkgs; };
  denyBashPermissionPrompt = import ./deny-bash-permission-prompt { inherit pkgs; };
in
{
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
}
