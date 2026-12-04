# セッションが始まったときに、読み取りを禁じたパターンに当たる追跡済みのファイルがあれば、それらがサンドボックスの中の git で削除として出ることを、Claude に伝える。

pattern_file=$1

hook_input=$(cat)

working_directory=$(jq --raw-output '.cwd' <<<"$hook_input")

# リポジトリの設定から、fsmonitor のコマンドを起動させない。
git_command=(git -C "$working_directory" -c core.fsmonitor=false)

if ! "${git_command[@]}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  exit 0
fi

read_denied_files=$("${git_command[@]}" ls-files --cached --ignored --exclude-from="$pattern_file")
if [[ -z $read_denied_files ]]; then
  exit 0
fi

echo "サンドボックスは、次の追跡済みのファイルの読み取りを禁じています。"
echo "そのため、サンドボックスの中の git では、これらのファイルが削除として出ます。"
echo "この削除は、ファイルを消した変更ではないので、変更として扱わないでください。"
echo "$read_denied_files"
