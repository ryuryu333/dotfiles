# テレメトリーの DB のログとトレースの結び付き

- この文書の内容は、2026-12-04 に、DB の記録を読んで確かめたものである。
- 確かめていないことは「未調査」、記録から確かめる手段がないことは「確かめられない」と書く。
- この文書は、overview.md、logs.md、traces.md の内容を前提にする。

## スパンによる結び付き

- ログの trace_id と span_id は、どれもトレースのスパンと一致する。
- ログの span_id が指すのは、そのイベント自身のスパンではなく、記録した時点で実行中のスパンである。
  - user_prompt: claude_code.interaction
  - tool_decision: claude_code.tool.blocked_on_user
  - skill_activated: Skill の claude_code.tool.execution
  - subagent_completed: Agent か SendMessage の claude_code.tool.execution
  - 本体のエージェントの api_request、assistant_response、tool_result、hook_execution_start、hook_execution_complete: claude_code.interaction
  - サブエージェントの api_request、assistant_response、tool_result、hook_execution_start、hook_execution_complete: そのサブエージェントを動かす Agent か SendMessage の claude_code.tool.execution
  - PermissionRequest の hook の hook_execution_start と hook_execution_complete: claude_code.tool.blocked_on_user
  - trace_id を持つ permission_mode_changed と retention_sweep: claude_code.interaction
- そのため、サブエージェントの記録の trace_id は、そのサブエージェントを動かした Agent か SendMessage の呼び出しのターンを指す。
  - バックグラウンドのサブエージェントの subagent_completed のように、prompt.id が別のターンを指す記録でも、trace_id で、動かした呼び出しのターンにたどれる。

## ID による結び付き

- ツール呼び出しは、tool_use_id で、tool_decision、tool_result、claude_code.tool が一つずつ結び付く。
- API の要求は、request_id で、api_request と claude_code.llm_request が一つずつ結び付く。

