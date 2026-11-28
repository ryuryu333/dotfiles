{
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
      promptSuggestionEnabled = false;
      showTurnDuration = false;
      spinnerTipsEnabled = false;
      preferredNotifChannel = "terminal_bell";
      disableSkillShellExecution = true;
      feedbackSurveyRate = 0;
      feedbackDrafts = "off";
      disableRemoteControl = true;
    };
  };
}
