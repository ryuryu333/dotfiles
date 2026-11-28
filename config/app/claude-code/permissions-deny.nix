[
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
]
