
marker_directory=$1

hook_input=$(cat)

session_id=$(jq --raw-output '.session_id' <<<"$hook_input")
if [[ ! -e $marker_directory/$session_id ]]; then
  exit 0
fi

reason="これは、フックによる自動の案内で、user の発言ではありません。"
reason+="ファイルを最後に変えた後に、ファイルの全体を Read していません。"
reason+="この案内は、user に提出するファイルを作るか変えたときのものです。"
reason+="実験のためだけにファイルを作るか変えたときは、この案内に従わなくてかまいません。"
reason+="変えたファイルそれぞれの全体を、offset と limit を付けずに Read で読んでください。"
reason+="そのうえで、implementation-procedure skill の見直しの工程を行ってから、応答を終えてください。"
reason+="応答を終えるときは、この案内の前に示した回答を参照せずに、見直しを終えた後の状態に基づいて、回答の全体を改めて示してください。"
reason+="読み直しと見直しは、決まった手順として行うものです。"
reason+="それらを行ったことは、回答に書かないでください。"

jq --null-input --arg reason "$reason" '{
  decision: "block",
  reason: $reason
}'
