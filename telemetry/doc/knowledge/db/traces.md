# テレメトリーの DB のトレース

この文書の内容は、2026-12-04 に、DB の記録を読んで確かめたものである。
確かめていないことは「未調査」、記録から確かめる手段がないことは「確かめられない」と書く。
この文書は、overview.md で定めた言葉と、logs.md の内容を前提にする。

## 列

timestamp と timestamp_end は、スパンの始まりと終わりの時刻である。
この 2 つは、ログと同じく、JST で表示される。
span_name は、スパンの種類である。
parent_span_id は、親のスパンを指す。
スパンの属性は、span_attributes.session.id のように、属性ごとに 1 つの列に展開されている。
ログの共通の属性のうち、「event.」で始まるもの以外を、すべてのスパンが持つ。
span_attributes.span.type は、span_name から「claude_code.」を除いた値である。
span_events は、スパンのイベントを持つ JSON である。
span_links は、スパンのリンクを持つ JSON である。
span_status_code と span_status_message は、失敗したスパンの状態を持つ。
resource_attributes.* の列は、ログの resource_attributes と同じ値を持つ。

## スパンの親子

claude_code.interaction は、ターンを表し、親を持たない。
claude_code.llm_request は、API の要求を表し、claude_code.interaction か claude_code.tool.execution を親に持つか、親を持たない。
claude_code.tool は、ツール呼び出しを表し、claude_code.interaction か claude_code.tool.execution を親に持つ。
claude_code.tool.blocked_on_user は、許可の判定を表し、claude_code.tool を親に持つ。
claude_code.tool.execution は、ツールの実行を表し、claude_code.tool を親に持つ。

本体のエージェントの要求とツール呼び出しの親は、claude_code.interaction である。
サブエージェントの要求とツール呼び出しの親は、そのサブエージェントを動かす Agent か SendMessage の claude_code.tool.execution である。
web_fetch_apply の要求の親は、WebFetch の claude_code.tool.execution である。

## サブエージェントの見分け方

サブエージェントの claude_code.llm_request と claude_code.tool は、span_attributes.agent_id を持つ。
Agent の claude_code.tool が持つ agent_id は、呼び出したサブエージェントのもので、起動したサブエージェントのものではない。
span_attributes.gen_ai.conversation.id は、本体のエージェントのスパンでは session.id、サブエージェントのスパンでは agent_id と同じ値である。
claude_code.tool.blocked_on_user と claude_code.tool.execution は agent_id を持たず、gen_ai.conversation.id は親の claude_code.tool のものと同じ値である。

## claude_code.interaction

span_attributes.user_prompt に、入力の全文がある。
この値は、ログの user_prompt と違い、IDE で開いていたファイルと選んでいた範囲を、<ide_opened_file> と <ide_selection> の形で含む。
この値に、途中の入力は含まれないことがある。
interaction.sequence は、1 から始まるターンの番号である。
未調査: resume したセッションの一部で番号が重なる理由。
span_events は、すべて空である。

## claude_code.llm_request

span_attributes.request_id は、ログの api_request の request_id と同じ値である。
ログの api_request にない属性として、stop_reason（tool_use か end_turn）、first_content_ms、llm_request.context（interaction、tool、standalone）、query_source_safe を持つ。
query_source_safe は、ログの query_source の区切りの「:」を「.」にした値である。
stop_reason が end_turn の要求には、どれもログの assistant_response がある。
stop_reason が tool_use の要求の多くは、ログの assistant_response を持たない。
span_events は、API の要求の試行ごとのイベントを持つ。
span_links は、link.type が parent_of のリンクを 1 つ持つ。
確かめられない: リンク先が何か。
リンク先の trace_id は、DB のどこにもない。

## claude_code.tool

span_attributes.tool_use_id は、ログの tool_decision と tool_result の tool_use_id と同じ値である。
span_attributes.tool_name は、MCP のツールでも、mcp__greptimedb-mcp-server__execute_sql のような完全な名前を持つ。
Bash の claude_code.tool は、full_command、bash_argv0、bash_command_class を持つ。
Read、Edit、Write の claude_code.tool は、file_path を持つ。
Agent の claude_code.tool は、subagent_type を持つ。
Skill の claude_code.tool は、skill_name を持つ。
MCP のツールの claude_code.tool は、anthropic.mcp.server.name を持つ。

span_events の tool.output のイベントに、ツールの結果の本文がある。
Bash の tool.output のイベントは、bash_command と output を持つ。
Edit の tool.output のイベントは、file_path と、行単位の差分を hunk の配列で表す diff を持つ。
Write の tool.output のイベントは、file_path と、ファイルの全文である content を持つ。
Read の tool.output のイベントは、file_path と、読んだ範囲の行を行番号なしで並べた content を持つ。
WebFetch と MCP のツールの tool.output のイベントは、output を持つ。

次の呼び出しは、tool.output を持たない。

- Agent、SendMessage、Skill、ToolSearch、TaskStop の呼び出し
- 拒否された呼び出し
- 実行に失敗した呼び出し

## claude_code.tool.blocked_on_user

属性は、decision、source、duration_ms である。
decision と source は、ログの tool_decision と同じ値である。
span_events は、すべて空である。

## claude_code.tool.execution

属性は、success、tool_use_id、duration_ms である。
失敗したものは、error と error_class も持つ。
error_class の値は、Bash の失敗の ShellError、Read の失敗の TelemetrySafeError、中断の AbortError と Error_ERR_CANCELED だった。
拒否された呼び出しの claude_code.tool は、claude_code.tool.execution を持たない。
span_events は、すべて空である。
