# テレメトリーの DB の表とターン

- この文書の内容は、2026-12-04 に、DB の記録を読んで確かめたものである。
- 確かめていないことは「未調査」、記録から確かめる手段がないことは「確かめられない」と書く。
- 何が記録されるかは、config/app/claude-code/module/telemetry.nix の設定と、Claude Code の版で変わる。

## テーブル

- Claude Code のテレメトリーは、GreptimeDB の claude_code データベースに入る。
- opentelemetry_logs は、ログの表である。
- opentelemetry_traces は、トレースの表である。
- opentelemetry_traces_operations は、サービス名、スパンの種類、スパン名の組を、組ごとに 1 行持つ。
  - timestamp は、すべて 2100-01-01 09:00:00 である。
- opentelemetry_traces_services は、サービス名を 1 行持つ。
  - timestamp は、すべて 2100-01-01 09:00:00 である。
- claude_code_ で始まる 6 つの表は、メトリクスの表である。
- greptime_physical_table は、メトリクスの 6 表の列をすべて持つ表である。
  - __table_id の列の値は、information_schema.tables で、メトリクスの 6 表の table_id に当たる。

## ターン

- ターンとは、Claude が入力を受けてから、応答を返して止まるまでである。
- 入力とは、user の発言や、バックグラウンドの作業の完了の通知のように、Claude がターンを始めるきっかけになるものである。
- 一つのターンは、トレースの claude_code.interaction のスパン一つに当たる。
  - trace_id ごとに、claude_code.interaction はちょうど一つある。
  - claude_code.interaction のない trace は、親のない claude_code.llm_request だけの trace である。
- 途中の入力とは、ログの user_prompt の delivery.mode が mid_turn の入力である。
  - 途中の入力は、実行中のターンの claude_code.interaction を指し、新しいターンを作らない。

