# テレメトリーの DB へのクエリの書き方

- この文書は、db フォルダの文書に書いた DB の構造を前提にする。
- この文書の内容は、2026-12-02 と 2026-12-04 に、クエリを実行して確かめたものである。

## 実行の手段

- クエリは、MCP サーバー greptimedb-mcp-server の execute_sql で実行する。
  - Claude Code のサンドボックスの中からは、DB の HTTP API につなげない。
  - 同じ MCP サーバーのパイプラインとダッシュボードの機能は、使えなかった。
- 結果の行数は、limit で 1 から 10000 の間に決まり、既定は 1000 である。
- 結果のバイト数にも上限がある。
- 結果の形式は、既定の csv のほかに、json と markdown を選べる。
  - 改行を含む長い文章は、json のほうが読みやすい。

## MCP サーバーによる伏せ字と拒否

- 列名に token を含む列の値は、****** に伏せられる。
  - 別名を付ければ、値を読める。
- call を含むクエリは、拒否される。
  - そのため、span_attributes.gen_ai.tool.call.id の列は読めない。

## 値の取り出し

- log_attributes と span_events を文字列にするときは、json_to_string を使う。
  - CAST で文字列にすると、UTF-8 のエラーで失敗する。
- 点を含む属性名は、json_get_string(log_attributes,'$."prompt.id"') のように、引用符で囲んでパスに書く。
  - 囲まずに書くと、空の値が返る。
- tool_input のように JSON を中に持つ文字列は、parse_json を通してから取り出す。
  - 例: json_get_string(parse_json(json_get_string(log_attributes,'tool_input')),'file_path')
- トレースの点を含む列名は、`span_attributes.tool_use_id` のように、バッククォートで囲む。
- 大文字を含む表名は、`claude_code_cost_usage_USD_total` のように、バッククォートで囲む。
- 本体のエージェントの記録だけを選ぶ条件は、json_get_string(log_attributes,'agent_id') IS NULL である。

## 時刻

- WHERE の時刻のリテラルは、JST の時刻として比べられる。
  - 例: timestamp > '2026-12-04 19:00:00'
- 時刻の幅は、INTERVAL '30' MINUTE の形で書く。

## 使える関数と構文

- 正規表現の関数として、regexp_like、regexp_match、regexp_replace が使える。
  - regexp_match は配列を返し、最初の捕獲グループは [1] で取り出す。
  - regexp_match の正規表現に非捕獲グループ (?:...) を入れると、空の値が返る。
- ウィンドウ関数として、row_number、lead、count、sum、min が OVER 付きで使える。
- WITH、LEFT JOIN、UNION ALL、IN の副問い合わせが使える。
- 文字列の関数として、substr、replace、concat、coalesce、trim が使える。
- date_format(timestamp,'%m-%d') で、日付を文字列にできる。

## 結果を小さくする書き方

- 列の一覧は、information_schema.columns から、必要な列だけを選んで取る。
- describe_table は、既定で標本の行を 5 行返すため、列の多い表では出力がとても大きい。
  - include_samples を false にすると、標本の行を返さない。
- 長い文字列は、substr で切ってから返す。
- 改行は、replace(x, chr(10), ' / ') で一行にまとめる。

## 集計を再現できる書き方

- 記録は、調べている間も増える。
  - 比べる集計には、timestamp の上限を固定した条件を入れる。
- ターンの数を数えるときは、途中の入力を除く。
  - 条件は、json_get_string(log_attributes,'$."delivery.mode"') IS NULL である。
  - 除かずに user_prompt と結合すると、一つのターンが二回数えられる。

## クエリの型

### 入力の一覧

```sql
SELECT timestamp,
  json_get_string(log_attributes,'$."prompt.id"') AS pid,
  json_get_string(log_attributes,'$."session.id"') AS sid,
  substr(replace(json_get_string(log_attributes,'prompt'), chr(10), ' / '),1,80) AS pr
FROM claude_code.opentelemetry_logs
WHERE body='claude_code.user_prompt'
  AND json_get_string(log_attributes,'$."delivery.mode"') IS NULL
  AND timestamp BETWEEN '2026-12-04 00:00:00' AND '2026-12-04 23:59:59'
ORDER BY timestamp
```

### 一つのターンのツール呼び出しと、その結果の大きさ

- <prompt.id> を、入力の一覧で得た pid に置き換える。
- ツールの結果の本文は、トレースの span_events にある。

```sql
SELECT l.timestamp,
  json_get_string(l.log_attributes,'tool_name') AS tool,
  json_get_string(l.log_attributes,'success') AS ok,
  substr(coalesce(
    json_get_string(parse_json(json_get_string(l.log_attributes,'tool_input')),'file_path'),
    json_get_string(parse_json(json_get_string(l.log_attributes,'tool_input')),'command'),
    json_get_string(parse_json(json_get_string(l.log_attributes,'tool_input')),'skill')),1,80) AS arg,
  length(json_to_string(t.span_events)) AS out_len
FROM claude_code.opentelemetry_logs l
LEFT JOIN claude_code.opentelemetry_traces t
  ON t.span_name='claude_code.tool'
  AND t.`span_attributes.tool_use_id`=json_get_string(l.log_attributes,'tool_use_id')
WHERE l.body='claude_code.tool_result'
  AND json_get_string(l.log_attributes,'agent_id') IS NULL
  AND json_get_string(l.log_attributes,'$."prompt.id"')='<prompt.id>'
ORDER BY l.timestamp
```

### ある時間の入力と、本体のエージェントの応答

```sql
SELECT timestamp, body,
  substr(replace(coalesce(json_get_string(log_attributes,'prompt'), json_get_string(log_attributes,'response')), chr(10), ' / '),1,300) AS x
FROM claude_code.opentelemetry_logs
WHERE body IN ('claude_code.user_prompt','claude_code.assistant_response')
  AND json_get_string(log_attributes,'agent_id') IS NULL
  AND (json_get_string(log_attributes,'query_source')='sdk' OR body='claude_code.user_prompt')
  AND timestamp BETWEEN '2026-12-03 11:05:00' AND '2026-12-03 11:13:00'
ORDER BY timestamp
```
