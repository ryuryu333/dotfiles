{
  pkgs,
  llm-agents,
  appArgs,
  ...
}:
{
  programs.codex = {
    enable = true;
    package = appArgs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex;
    settings = {
      model = "gpt-6.2-sol";
      model_reasoning_effort = "high";
      web_search = "live";
      developer_instructions = builtins.readFile ../instructions.md;
    };
  };
}
