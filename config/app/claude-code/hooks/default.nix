{ lib, pkgs }:
let
  denyWebfetchPermissionPrompt = import ./deny-webfetch-permission-prompt { inherit pkgs; };
  guideWebfetchContinuation = import ./guide-webfetch-continuation { inherit pkgs; };
  injectSubagentRules = import ./inject-subagent-rules { inherit lib pkgs; };
  removeEmptyClaudeDirectory = import ./remove-empty-claude-directory { inherit pkgs; };
  unreadChange = import ./unread-change { inherit lib pkgs; };
in
{
  PreToolUse = [
    {
      matcher = "WebFetch";
      hooks = [
        {
          type = "command";
          command = lib.getExe guideWebfetchContinuation;
        }
      ];
    }
  ];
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
  SubagentStart = [
    {
      hooks = [
        {
          type = "command";
          inherit (injectSubagentRules) command;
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
  SessionEnd = [
    {
      hooks = [
        {
          type = "command";
          command = lib.getExe removeEmptyClaudeDirectory;
        }
      ];
    }
  ];
}
