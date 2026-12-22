# テレメトリーの DB のログ

この文書の内容は、2026-12-04 に、DB の記録を読んで確かめたものである。
確かめていないことは「未調査」、記録から確かめる手段がないことは「確かめられない」と書く。
この文書は、overview.md で定めた言葉を使う。

## 列

timestamp は、記録の時刻である。
接続の時間帯が Asia/Tokyo のため、timestamp は JST で表示される。
body は、イベントの名前で、claude_code.user_prompt のように、「claude_code.」を頭に付けた名前である。
log_attributes は、イベントの属性を持つ JSON である。
trace_id と span_id は、トレースのスパンを指す。
plugin_loaded、mcp_server_connection、managed_settings_resolved、hook_registered では、trace_id と span_id はすべて空である。
retention_sweep と permission_mode_changed では、trace_id と span_id の多くが空である。
scope_version は、Claude Code の版である。
resource_attributes は、host.arch、os.type、os.version、service.name、service.version、wsl.version を持つ JSON である。
trace_flags は、trace_id があるとき 1、ないとき 0 である。
severity_text、severity_number、scope_name、scope_attributes、scope_schema_url、resource_schema_url は、すべての行で同じ値か空である。

## 共通の属性

すべてのイベントが、次の属性を持つ。
event.name は、body から「claude_code.」を除いた名前である。
event.timestamp は、Z の付いた UTC の時刻の文字列である。
event.sequence は、イベントの番号で、起動のたびに 0 から数え直す数である。
session.id は、セッションの ID である。
app.version、app.entrypoint、terminal.type は、Claude Code の版、起動元、端末の種類を表す。
anthropic.plan、anthropic.provider、anthropic.custom_base_url は、契約と API の接続先を表す。
organization.id、user.id、user.email、user.account_id、user.account_uuid は、user と組織を識別する値である。

vcs.owner.name、vcs.provider.name、vcs.repository.name、vcs.repository.url.full は、managed_settings_resolved を除くすべてのイベントが持つ。
prompt.id は、次のものを除くイベントが持つ。

- hook_registered、managed_settings_resolved、plugin_loaded のすべて
- mcp_server_connection と retention_sweep の一部

agent_id は、サブエージェントのイベントだけが持つ。

## 属性の値の形

属性の名前には、session.id のように点を含むものがある。
tool_input と tool_parameters の値は、JSON を中に持つ文字列である。
数を表す属性が、数で入るか文字列で入るかは、イベントごとに違う。
たとえば、duration_ms は、tool_result と mcp_server_connection では文字列、api_request と subagent_completed では数である。

## prompt.id

ターンの入力、ツール呼び出し、応答の記録は、そのターンの prompt.id を持つ。
途中の入力は、実行中のターンの prompt.id を持つ。
そのため、1 つの prompt.id に、2 つの user_prompt の属する場合がある。
バックグラウンドのサブエージェントの subagent_completed には、起動したターンではなく、記録した時点で最新のターンの prompt.id を持つものがある。
未調査: バックグラウンドのサブエージェントの、subagent_completed 以外の記録の prompt.id。

## user_prompt

prompt に、入力の全文がある。
prompt_text も、同じ値を持つ。
prompt_length は、prompt の長さを表す文字列である。
IDE で選んでいた範囲と、開いていたファイルの情報は、prompt に含まれない。
バックグラウンドの作業の完了の通知は、\<task-notification> で始まる。
delivery.mode は、途中の入力だけが持つ。
スラッシュコマンドの入力は、command_name と command_source を持つ。
スラッシュコマンドの入力の記録は、1 件だけである。

## assistant_response

response に、応答の全文がある。
response_length は、response の長さを表す数である。
query_source は、応答を返した要求の種類で、次の値をとる。
query_source の sdk は、本体のエージェントの要求を表す。
query_source の、agent:builtin: で始まる値は、サブエージェントの要求を表す。
query_source の web_fetch_apply は、WebFetch の実行の中で、取得した内容をモデルで処理する要求を表す。
query_source の generate_session_title は、セッションの題名を作る要求を表し、そのときの response は題名を持つ JSON である。
query_source の compact は、コンパクションの要求を表し、そのときの response は要約の全文である。

未調査: どの要求に assistant_response が記録されるかの条件。

## api_request

API への 1 つの要求を表す。
属性は、次のとおりである。

- model
- effort
- speed
- query_source
- request_id
- client_request_id
- duration_ms
- ttft_ms
- cost_usd
- cost_usd_micros
- input_tokens
- output_tokens
- cache_read_tokens
- cache_creation_tokens
- cache_creation_5m_tokens
- cache_creation_1h_tokens

要求によって、agent_id、agent.name、skill.name、mcp_server.name、mcp_tool.name も持つ。
query_source が web_fetch_apply の要求は、agent_id を持ち、agent.name を持たない。

## tool_decision

ツール呼び出しの許可の判定を表す。
decision は、accept か reject である。
source は、判定の出どころで、config か hook である。
そのほかに、tool_name、tool_source（builtin か mcp）、tool_use_id、request_id、permission_mode を持つ。
Bash、Agent、Skill、MCP のツールの記録は、tool_parameters も持つ。
request_id は、そのツール呼び出しを含んだ要求の api_request の request_id と同じ値である。
確かめられない: source が config の reject が、拒否の規則に当たったものか、許可を求める代わりに拒否されたものか。
属性には、この 2 つの区別がない。

## tool_result

許可されたツール呼び出しの、実行の結果を表す。
拒否された呼び出しと、実行の途中で中断された呼び出しには、tool_result がない。
失敗した呼び出しには、success が "false" の tool_result がある。
tool_name は、ツールの名前である。
MCP のツールでは、tool_name はどれも mcp_tool になり、サーバーとツールの名前は tool_parameters の mcp_server_name と mcp_tool_name にある。
tool_input は、ツールに渡した引数である。
Read の tool_input は、file_path、offset、limit を持つ。
Edit の tool_input は、file_path、old_string、new_string、replace_all を持つ。
Write の tool_input は、file_path、content を持つ。
Bash の tool_input は、command、description、timeout を持つ。
Agent の tool_input は、description、prompt、subagent_type を持つ。
SendMessage の tool_input は、to、summary、message を持つ。
Skill の tool_input は、skill を持つ。
WebFetch の tool_input は、url、prompt、offset を持つ。
ToolSearch の tool_input は、query、max_results を持つ。
TaskStop の tool_input は、task_id を持つ。
MCP のツールの tool_input は、そのツールの引数を持つ。

tool_input の長い値は、切り詰めて保存され、「…[N chars]」の印が付く。
Agent では大半の記録が、Write では約半数の記録が、切り詰められている。
Read、Skill、ToolSearch、TaskStop では、切り詰められた記録がない。
success は、文字列の "true" か "false" である。
"false" の記録は少なく、Bash のコマンドの失敗と、Read の存在しないファイルだけだった。
"false" の記録は、error と error_type を持つ。
ツールの結果の本文は、ログにはない。
ログにあるのは、tool_result_size_bytes だけである。
tool_input_size_bytes は、引数の UTF-8 のバイト数ではない。
未調査: tool_input_size_bytes が何を数えた値か。

## skill_activated

skill の読み込みを表す。
skill.name は、読み込んだ skill の名前である。
invocation_trigger は、読み込みのきっかけで、claude-proactive、nested-skill、user-slash の値をとる。
claude-proactive の記録は、どれも、ターンかサブエージェントの実行の最初の要求で、Skill ツールを呼んでいた。
nested-skill の記録は、どれも、ツールの結果を受け取った後の要求で、Skill ツールを呼んでいた。
nested-skill の記録には、直前に別の skill を読み込んでいないものもある。
user-slash の記録は、スラッシュコマンドの入力によるもので、Skill ツールの呼び出しを伴わない。
Skill ツールの呼び出しの数は、claude-proactive と nested-skill の数の和と一致する。

## subagent_completed

サブエージェントの実行の完了を表す。
SendMessage で続けた実行の完了も、記録される。
属性は、agent_id、agent_type、agent.source、is_built_in、is_async、model、final_model、model_swapped、duration_ms、total_tokens、total_tool_uses である。
total_tokens は、そのサブエージェントの、記録の時点までの最後の要求の input_tokens、output_tokens、cache_read_tokens、cache_creation_tokens の和である。
total_tool_uses は、同じ agent_id の記録の間で累計されない。
未調査: total_tool_uses が、どの範囲のツール呼び出しを数えた値か。

## hook_registered

hook の登録を表す。
記録にあるのは、managed settings の PermissionRequest の hook だけである。
確かめられない: 実行されている PreToolUse と PostToolUse の hook が、どこで定義されたか。
これらの hook_registered はなく、managed_settings_resolved の settings にもない。

## hook_execution_start と hook_execution_complete

hook の実行の始まりと終わりを表す。
hook_name は、「hook のイベント:ツール名」の形である。
hook_name の例は、PreToolUse:Read、PostToolUse:Edit、PermissionRequest:WebFetch である。
complete は、num_success、num_blocking、num_cancelled、num_non_blocking_error、stdout_chars、additional_context_chars、total_duration_ms などの結果の数を持つ。
complete の結果の数は、文字列で入る。
未調査: start と complete の数が 1 件違う理由。

## plugin_loaded

プラグインの読み込みを表す。
plugin.name、plugin.scope、marketplace.name、enabled_via、has_hooks、has_mcp と、各種の path_count を持つ。

## mcp_server_connection

MCP サーバーへの接続と切断を表す。
server_name、transport_type、server_scope、status（connected か disconnected）、duration_ms を持つ。
prompt.id を持つのは、disconnected の記録だけである。
未調査: duration_ms が、接続と切断のそれぞれで何の時間か。

## managed_settings_resolved

起動のたびに、プロセスの最初のイベントとして記録される。
managed_settings.settings は、managed settings の JSON の文字列である。
この文字列の中では、許可と拒否の規則の中身、コマンド、ドメインが、「[REDACTED]」に置き換えられている。

## permission_mode_changed

権限のモードの変更を表し、from_mode と to_mode を持つ。

## retention_sweep

手元の記録を、保持の期間に従って整理した結果を表す。
period_days、result、transcripts_deleted、files_retained_fresh などを持つ。
未調査: 起動のたびには記録されない理由。
