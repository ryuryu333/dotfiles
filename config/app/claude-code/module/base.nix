{
  pkgs,
  llm-agents,
  appArgs,
  ...
}:
{
  programs.claude-code = {
    enable = true;
    package = appArgs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
    settings = {
      language = "japanese";
      axScreenReader = true;
      outputStyle = "self-directed-implementation";
      modelSettings.claude-opus-5-5.effortLevel = "high";
      autoMemoryEnabled = false;
      promptSuggestionEnabled = false;
      showTurnDuration = false;
      spinnerTipsEnabled = false;
      preferredNotifChannel = "terminal_bell";
      feedbackSurveyRate = 0;
      feedbackDrafts = "off";
    };
  };
}
