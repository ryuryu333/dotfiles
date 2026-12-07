# 本体のエージェントが応答を終えようとしたときに、そのセッションの目印が立っていれば、終えるのを止めて、変えたファイルの見直しを求める。

marker_directory=$1

hook_input=$(cat)

session_id=$(jq --raw-output '.session_id' <<<"$hook_input")
if [[ ! -e $marker_directory/$session_id ]]; then
  exit 0
fi

reason="ファイルを最後に変えた後に、ファイルの全体を Read していません。"
reason+="変えたファイルそれぞれの全体を、offset と limit を付けずに Read で読んでください。"
reason+="そのうえで、implementation-procedure skill の見直しの工程を行ってから、応答を終えてください。"

jq --null-input --arg reason "$reason" '{
  decision: "block",
  reason: $reason
}'
