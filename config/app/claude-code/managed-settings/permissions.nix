{ lib }:
let
  webfetchAllowedDomains = lib.pipe (builtins.readFile ../webfetch-allowed-domain-list.txt) [
    (lib.splitString "\n")
    (builtins.filter (line: line != ""))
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
    allow = map (domain: "WebFetch(domain:${domain})") webfetchAllowedDomains;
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
    ];
  };
}
