rules_directory="$1"

mapfile -t rule_files < <(find "$rules_directory" -type f -name '*.md' | LC_ALL=C sort)

context=""
for rule_file in "${rule_files[@]}"; do
  context+="$(cat "$rule_file")"$'\n\n'
done

jq --null-input --arg context "$context" '{
  hookSpecificOutput: {
    hookEventName: "SubagentStart",
    additionalContext: $context
  }
}'
