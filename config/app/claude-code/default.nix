{
  lib,
  pkgs,
  llm-agents,
  ...
}:
{
  imports = [
    ./module/sandbox.nix
    ./module/permissions.nix
  ];

  programs.claude-code = {
    enable = true;
    package = llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
    settings = {
      language = "japanese";
      axScreenReader = true;
      outputStyle = "discussion";
      promptSuggestionEnabled = false;
      showTurnDuration = false;
      spinnerTipsEnabled = false;
      preferredNotifChannel = "terminal_bell";
      hooks = import ./hooks.nix { inherit lib pkgs; };
    };
    skills = ./skills;
    rulesDir = ./rules;
    outputStyles = import ./output-styles.nix { inherit lib; };
  };
}
