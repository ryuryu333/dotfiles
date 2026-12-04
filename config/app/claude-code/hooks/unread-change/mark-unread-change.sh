# 本体のエージェントがファイルを変えたら、そのセッションに、変えた後で全体を読んでいないことを示す目印を立てる。

marker_directory=$1

hook_input=$(cat)

agent_id=$(jq --raw-output '.agent_id // ""' <<<"$hook_input")
if [[ -n $agent_id ]]; then
  exit 0
fi

session_id=$(jq --raw-output '.session_id' <<<"$hook_input")

mkdir -p "$marker_directory"
touch "$marker_directory/$session_id"
