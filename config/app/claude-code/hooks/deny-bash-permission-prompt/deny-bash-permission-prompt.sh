# Bash の承認の確認が出る場面で、確認の代わりに、拒否と Claude への伝言を返す。

message="Bash の呼び出しを拒否しました。このコマンドは、承認の確認が出る形でした。"
message+="同じコマンドを、形を変えずに再び試さないでください。"
message+="権限の範囲で同じ目的を果たせる方法があれば、それを使ってください。"
message+="なければ、したいことと、確認が出たと考えられる理由を user に伝えて、user の返事を待ってください。"

jq --null-input --arg message "$message" '{
  hookSpecificOutput: {
    hookEventName: "PermissionRequest",
    decision: {
      behavior: "deny",
      message: $message,
      interrupt: false
    }
  }
}'
