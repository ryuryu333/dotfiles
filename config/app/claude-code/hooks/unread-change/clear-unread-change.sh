# 本体のエージェントがファイルの全体を読んだら、そのセッションの目印を下ろす。

marker_directory=$1

hook_input=$(cat)

agent_id=$(jq --raw-output '.agent_id // ""' <<<"$hook_input")
if [[ -n $agent_id ]]; then
  exit 0
fi

reads_whole_file=$(jq '.tool_input.offset == null and .tool_input.limit == null' <<<"$hook_input")
if [[ $reads_whole_file != true ]]; then
  exit 0
fi

session_id=$(jq --raw-output '.session_id' <<<"$hook_input")

rm -f "$marker_directory/$session_id"
