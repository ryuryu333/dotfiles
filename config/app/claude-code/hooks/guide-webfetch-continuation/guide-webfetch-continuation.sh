# WebFetch を呼ぶ前に、途中で切れた原文の続きを読む方法を、Claude に伝える。

message="WebFetch は、長いページの原文を途中で切り、その続きを要約に置き換える。"
message+="原文が切れた位置は、結果の注記「The verbatim page text stops here, N of M characters in」の N で、ページの先頭からの文字数である。"
message+="同じ URL で offset に N を指定すると、切れた位置の続きから原文を読める。"
message+="結果の先頭行が案内する offset は、要約に置き換えた範囲の後ろを指す。"
message+="そのため、その値で続きを読むと、要約に置き換えた範囲の原文を読み飛ばす。"
message+="要約に置き換えた部分は、根拠にしない。"
message+="答えに要る箇所が、原文で読んだ範囲の外にあるときは、offset で続きを読み、原文で確かめる。"

jq --null-input --arg message "$message" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    additionalContext: $message
  }
}'
