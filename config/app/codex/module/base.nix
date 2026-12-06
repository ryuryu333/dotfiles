{
  pkgs,
  llm-agents,
  ...
}:
{
  programs.codex = {
    enable = true;
    package = llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex;
    rules.default = ../rules/default.rules;
    settings = {
      model = "gpt-6.2-sol";
      model_reasoning_effort = "high";
      personality = "pragmatic";
      web_search = "live";
      default_permissions = ":workspace";
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";
      developer_instructions = builtins.readFile ../instructions.md;
    };
  };
}
