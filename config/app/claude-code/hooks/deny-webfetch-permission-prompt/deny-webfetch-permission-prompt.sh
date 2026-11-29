# WebFetch の承認の確認が出る場面で、確認の代わりに、拒否と Claude への伝言を返す。

hook_input=$(cat)

url=$(jq --raw-output '.tool_input.url // ""' <<<"$hook_input")

message="WebFetch の呼び出しを拒否しました。URL ${url} のドメインは、WebFetch の許可にありません。"
message+="同じドメインへの呼び出しや、ほかの手段での取得は試さないでください。"
message+="ドメインの許可の追加を user に依頼して、user の返事を待ってください。"
message+="依頼では、ドメイン名と、取得しようとした URL を、それぞれ一行で示してください。"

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
