{
  lib,
  pkgs,
  llm-agents,
  ...
}:
let
  denyWebfetchPermissionPrompt = pkgs.writeShellApplication {
    name = "deny-webfetch-permission-prompt";
    runtimeInputs = [ pkgs.jq ];
    text = builtins.readFile ./hooks/deny-webfetch-permission-prompt.sh;
  };
in
{
  programs.claude-code = {
    enable = true;
    package = llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
    settings = {
      language = "japanese";
      axScreenReader = true;
      outputStyle = "discussion";
      permissions = {
        defaultMode = "acceptEdits";
        blockWritesOutsideWorkingDirectories = true;
        blockReadsOutsideWorkingDirectories = true;
        deny = import ./permissions-deny.nix;
      };
      promptSuggestionEnabled = false;
      showTurnDuration = false;
      spinnerTipsEnabled = false;
      preferredNotifChannel = "terminal_bell";
      sandbox = {
        enabled = true;
        autoAllowBashIfSandboxed = true;
        allowUnsandboxedCommands = false;
        failIfUnavailable = true;
      };
      hooks = {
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
      };
    };
    skills = ./skills;
    rulesDir = ./rules;
    outputStyles = import ./output-styles.nix { inherit lib; };
  };
}
