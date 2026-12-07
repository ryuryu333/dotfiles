# テレメトリーの DB のトレース

- この文書の内容は、2026-12-04 に、DB の記録を読んで確かめたものである。
- 確かめていないことは「未調査」、記録から確かめる手段がないことは「確かめられない」と書く。
- この文書は、overview.md で定めた言葉と、logs.md の内容を前提にする。

## 列

- timestamp と timestamp_end は、スパンの始まりと終わりの時刻である。
  - ログと同じく、JST で表示される。
- span_name は、スパンの種類である。
- parent_span_id は、親のスパンを指す。
- スパンの属性は、span_attributes.session.id のように、属性ごとに一つの列に展開されている。
  - ログの共通の属性のうち、event. で始まるもの以外を、すべてのスパンが持つ。
  - span_attributes.span.type は、span_name から claude_code. を除いた値である。
- span_events は、スパンのイベントを持つ JSON である。
- span_links は、スパンのリンクを持つ JSON である。
- span_status_code と span_status_message は、失敗したスパンの状態を持つ。
- resource_attributes.* の列は、ログの resource_attributes と同じ値を持つ。

## スパンの親子

- claude_code.interaction: ターンで、親を持たない
- claude_code.llm_request: API の要求で、親は claude_code.interaction か claude_code.tool.execution か、なし
- claude_code.tool: ツール呼び出しで、親は claude_code.interaction か claude_code.tool.execution
- claude_code.tool.blocked_on_user: 許可の判定で、親は claude_code.tool
- claude_code.tool.execution: ツールの実行で、親は claude_code.tool
- 本体のエージェントの要求とツール呼び出しの親は、claude_code.interaction である。
- サブエージェントの要求とツール呼び出しの親は、そのサブエージェントを動かす Agent か SendMessage の claude_code.tool.execution である。
- web_fetch_apply の要求の親は、WebFetch の claude_code.tool.execution である。

## サブエージェントの見分け方

- サブエージェントの claude_code.llm_request と claude_code.tool は、span_attributes.agent_id を持つ。
  - Agent の claude_code.tool が持つ agent_id は、呼び出したサブエージェントのもので、起動したサブエージェントのものではない。
- span_attributes.gen_ai.conversation.id は、本体のエージェントのスパンでは session.id、サブエージェントのスパンでは agent_id と同じ値である。
  - claude_code.tool.blocked_on_user と claude_code.tool.execution は agent_id を持たず、gen_ai.conversation.id は親の claude_code.tool のものと同じ値である。

## claude_code.interaction

- span_attributes.user_prompt に、入力の全文がある。
  - ログの user_prompt と違い、IDE で開いていたファイルと選んでいた範囲を、<ide_opened_file> と <ide_selection> の形で含む。
  - 途中の入力は、含まれないことがある。
- interaction.sequence は、1 から始まるターンの番号である。
  - 未調査: resume したセッションの一部で番号が重なる理由。
- span_events は、すべて空である。

## claude_code.llm_request

- span_attributes.request_id は、ログの api_request の request_id と同じ値である。
- ログの api_request にない属性として、stop_reason（tool_use か end_turn）、first_content_ms、llm_request.context（interaction、tool、standalone）、query_source_safe を持つ。
  - query_source_safe は、ログの query_source の区切りの「:」を「.」にした値である。
- stop_reason が end_turn の要求には、どれもログの assistant_response がある。
- stop_reason が tool_use の要求には、ログの assistant_response がないものが多い。
- span_events は、API の要求の試行ごとのイベントを持つ。
- span_links は、link.type が parent_of のリンクを一つ持つ。
  - 確かめられない: リンク先が何か。リンク先の trace_id は、DB のどこにもない。

## claude_code.tool

- span_attributes.tool_use_id は、ログの tool_decision と tool_result の tool_use_id と同じ値である。
- span_attributes.tool_name は、MCP のツールでも、mcp__greptimedb-mcp-server__execute_sql のような完全な名前を持つ。
- ツールによって、次の属性を持つ。
  - Bash: full_command、bash_argv0、bash_command_class
  - Read、Edit、Write: file_path
  - Agent: subagent_type
  - Skill: skill_name
  - MCP のツール: anthropic.mcp.server.name
- span_events の tool.output のイベントに、ツールの結果の本文がある。
  - Bash: bash_command と output
  - Edit: file_path と、行単位の差分を hunk の配列で持つ diff
  - Write: file_path と、ファイルの全文を持つ content
  - Read: file_path と、読んだ範囲の行を行番号なしで持つ content
  - WebFetch と MCP のツール: output
- 次の呼び出しは、tool.output を持たない。
  - Agent、SendMessage、Skill、ToolSearch、TaskStop の呼び出し
  - 拒否された呼び出し
  - 実行に失敗した呼び出し

## claude_code.tool.blocked_on_user

- 属性は、decision、source、duration_ms である。
- decision と source は、ログの tool_decision と同じ値である。
- span_events は、すべて空である。

## claude_code.tool.execution

- 属性は、success、tool_use_id、duration_ms である。
- 失敗したものは、error と error_class も持つ。
  - error_class の値は、Bash の失敗の ShellError、Read の失敗の TelemetrySafeError、中断の AbortError と Error_ERR_CANCELED だった。
- 拒否された呼び出しの claude_code.tool は、claude_code.tool.execution を持たない。
- span_events は、すべて空である。

