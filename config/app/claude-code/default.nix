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
    ./module/output-styles.nix
    ./module/skills.nix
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
    rulesDir = ./rules;
  };
}
