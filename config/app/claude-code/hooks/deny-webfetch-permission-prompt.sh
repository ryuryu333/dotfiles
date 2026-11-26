# WebFetch の承認の確認が出る場面で、確認の代わりに、拒否と Claude への伝言を返す。
# どのドメインを通すかは許可のルールが判断するので、ここでは判断しない。

hook_input=$(cat)

url=$(jq --raw-output '.tool_input.url // ""' <<<"$hook_input")

# スキーム、ユーザー情報の後ろから、パス、クエリ、フラグメント、ポートの前までをホスト名とする。
host_pattern='^[A-Za-z][A-Za-z0-9+.-]*://([^/?#@]*@)?(?<host>\[[^\]]*\]|[^/?#:]+)'
host=$(jq --null-input --raw-output --arg url "$url" --arg pattern "$host_pattern" \
  '$url | (capture($pattern).host // "")')

# ホスト名を取り出せないときは、URL をそのまま示して、user が判断できるようにする。
if [[ -n "$host" ]]; then
  domain_description="ドメイン ${host}"
else
  domain_description="URL ${url} のドメイン"
fi

message="WebFetch の呼び出しを拒否しました。${domain_description} は、WebFetch の許可にありません。"
message+="同じドメインへの呼び出しや、ほかの手段での取得は試さないでください。"
message+="${domain_description} の許可の追加が必要だと user に伝えて、user の返事を待ってください。"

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
