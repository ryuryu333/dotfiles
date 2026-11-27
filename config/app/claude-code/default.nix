{
  lib,
  pkgs,
  llm-agents,
  ...
}:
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
        allow = import ./permissions-allow.nix { inherit lib; };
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
        network.deniedDomains = [ "*" ];
      };
      hooks = import ./hooks.nix { inherit lib pkgs; };
    };
    skills = ./skills;
    rulesDir = ./rules;
    outputStyles = import ./output-styles.nix { inherit lib; };
  };
}
