
marker_directory=$1

hook_input=$(cat)

session_id=$(jq --raw-output '.session_id' <<<"$hook_input")
if [[ ! -e $marker_directory/$session_id ]]; then
  exit 0
fi

reason="これは、フックによる自動の案内で、user の発言ではありません。"
reason+="ファイルを最後に変えた後に、ファイルの全体を Read していません。"
reason+="変えたファイルそれぞれの全体を、offset と limit を付けずに Read で読んでください。"
reason+="そのうえで、implementation-procedure skill の見直しの工程を行ってから、応答を終えてください。"
reason+="応答を終えるときは、この案内の前に示した回答を参照せずに、見直しの結果を含めた回答の全体を、改めて示してください。"

jq --null-input --arg reason "$reason" '{
  decision: "block",
  reason: $reason
}'
