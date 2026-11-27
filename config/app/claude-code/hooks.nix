{ lib, pkgs }:
let
  denyWebfetchPermissionPrompt = import ./hooks/deny-webfetch-permission-prompt { inherit pkgs; };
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
  ];
}
