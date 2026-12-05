{ lib, pkgs }:
let
  webfetchAllowedDomains = lib.pipe (builtins.readFile ../webfetch-allowed-domain-list.txt) [
    (lib.splitString "\n")
    (builtins.filter (line: line != ""))
  ];

  mcp = import ../mcp { inherit pkgs; };
  mcpNames = builtins.attrNames mcp.serverConfigs;

  unusedTools = [
    "NotebookEdit"
    "LSP"
    "Monitor"
    "PowerShell"
    "Grep"
    "Glob"
  ];

  vscodeExtensionTools = [
    "mcp__claude-vscode__getDiagnostics"
    "mcp__ide__getDiagnostics"
    "mcp__ide__executeCode"
  ];
in
{
  allowManagedPermissionRulesOnly = true;
  permissions = {
    disableBypassPermissionsMode = "disable";
    disableAutoMode = "disable";
    denyInsteadOfPrompting = true;
    blockWritesOutsideWorkingDirectories = true;
    blockReadsOutsideWorkingDirectories = true;
    allow =
      map (domain: "WebFetch(domain:${domain})") webfetchAllowedDomains
      ++ lib.pipe mcpNames [
        (map (mcpName: "mcp__${mcpName}"))
      ];
    deny = [
      # 環境変数のファイル。見本は除外する
      "Read(.env)"
      "Read(.env.*)"
      "Read(!.env.example)"
      "Read(!.env.sample)"
      "Read(!.env.template)"

      # 秘密の情報を置くフォルダ
      "Read(**/secrets/**)"
      "Read(**/credentials/**)"

      # 鍵や証明書のファイル
      "Read(*.pem)"
      "Read(*.key)"
      "Read(*.p12)"
      "Read(*.pfx)"

      # SSH の鍵と設定
      "Read(**/.ssh/**)"

      "Edit(**/.git/**)"
      "Read(**/.direnv/**)"
      "Read(**/.terraform/**)"
      "RemoteTrigger"
      "EnterPlanMode"
      "AskUserQuestion"
    ]
    ++ unusedTools
    ++ vscodeExtensionTools;
  };
}
