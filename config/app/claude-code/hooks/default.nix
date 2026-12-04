{ lib, pkgs }:
let
  denyWebfetchPermissionPrompt = import ./deny-webfetch-permission-prompt { inherit pkgs; };
  unreadChange = import ./unread-change { inherit lib pkgs; };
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
  PostToolUse = [
    {
      matcher = "Edit|Write|NotebookEdit";
      hooks = [
        {
          type = "command";
          command = unreadChange.markCommand;
        }
      ];
    }
    {
      matcher = "Read";
      hooks = [
        {
          type = "command";
          command = unreadChange.clearCommand;
        }
      ];
    }
  ];
  Stop = [
    {
      hooks = [
        {
          type = "command";
          command = unreadChange.blockStopCommand;
        }
      ];
    }
  ];
}
