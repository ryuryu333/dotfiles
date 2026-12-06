{
  programs.codex = {
    rules.default = ../rules/default.rules;
    settings = {
      default_permissions = "local-dev";
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";

      permissions.local-dev = {
        extends = ":workspace";
        filesystem = {
          ":root" = "deny";
          ":minimal" = "read";
          "~/.vscode-server/extensions" = "read";
          ":slash_tmp" = "deny";
          ":tmpdir" = "deny";
          "/nix/store" = "deny";
          "/nix/var/nix/daemon-socket" = "deny";

          "~/.ssh" = "deny";
          "~/.azure" = {
            "accessTokens.json" = "deny";
            "config" = "deny";
            "msal_token_cache*" = "deny";
            "service_principal_entries*" = "deny";
          };
          "~/.config/gh/hosts.yml" = "deny";
          "~/.config/gcloud" = {
            "application_default_credentials.json" = "deny";
            "credentials.db*" = "deny";
            "access_tokens.db*" = "deny";
            "legacy_credentials" = "deny";
          };
          "~/.codex/auth.json" = "deny";
          "~/credentials" = "deny";
          "~/secrets" = "deny";
          glob_scan_max_depth = 10;
          ":workspace_roots" = {
            ".env" = "deny";
            "**/*.env" = "deny";
            "**/.env.*" = "deny";
            "**/secrets" = "deny";
            "**/secrets/**" = "deny";
            "**/secrets.*" = "deny";
            "**/credentials" = "deny";
            "**/credentials/**" = "deny";
            "**/credentials.*" = "deny";
            "**/*.pem" = "deny";
            "**/*.key" = "deny";
            "**/*.p12" = "deny";
            "**/*.pfx" = "deny";
          };
        };
      };

      shell_environment_policy = {
        ignore_default_excludes = false;
        filters = {
          SSH_AUTH_SOCK = "exclude";
          "*PASSWORD*" = "exclude";
        };
      };
    };
  };
}
