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
    };
    skills = ./skills;
    rulesDir = ./rules;
    outputStyles = lib.pipe (builtins.readDir ./output-styles) [
      builtins.attrNames
      (builtins.filter (fileName: lib.hasSuffix ".md" fileName))
      (map (
        fileName:
        let
          name = lib.removeSuffix ".md" fileName;
          path = ./output-styles + "/${fileName}";
        in
        lib.nameValuePair name path
      ))
      builtins.listToAttrs
    ];
  };
}
