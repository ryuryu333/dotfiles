# テレメトリーの DB のメトリクス

- この文書の内容は、2026-12-04 に、DB の記録を読んで確かめたものである。
- 確かめていないことは「未調査」、記録から確かめる手段がないことは「確かめられない」と書く。

## 列

- どの表も、greptime_timestamp、greptime_value と、文字列の TAG の列から成る。
- 6 表に共通する TAG は、次のとおりである。
  - session_id、app_version、app_entrypoint、terminal_type
  - anthropic_plan、anthropic_provider
  - organization_id、user_id、user_email、user_account_id、user_account_uuid
  - vcs_owner_name、vcs_provider_name、vcs_repository_name、vcs_repository_url_full
  - job、service_name、service_version
- 表ごとの TAG は、次のとおりである。
  - claude_code_active_time_seconds_total: type
  - claude_code_code_edit_tool_decision_total: decision、source、tool_name、language
  - claude_code_cost_usage_USD_total: model、effort、query_source、agent_name、skill_name、mcp_server_name、mcp_tool_name
  - claude_code_lines_of_code_count_total: model、type
  - claude_code_session_count_total: start_type
  - claude_code_token_usage_tokens_total: model、effort、query_source、agent_name、skill_name、mcp_server_name、mcp_tool_name、type
- claude_code_cost_usage_USD_total は、名前に大文字を含む。

## 値

- claude_code_active_time_seconds_total の greptime_value は、同じ session_id の中で増えたり減ったりし、累計ではない。
- claude_code_code_edit_tool_decision_total の greptime_value の合計は、ログの Edit と Write の tool_decision の数と一致する。
- claude_code_cost_usage_USD_total の greptime_value の合計は、ログの api_request の cost_usd の合計に近い。
- claude_code_session_count_total は、起動のたびに、start_type が fresh か resume の行を持つ。
- 未調査: 各行の greptime_value が、前の送信からの増分かどうか。
- 未調査: claude_code_lines_of_code_count_total と claude_code_token_usage_tokens_total の値と、ログやトレースとの対応。

