# Claude Code の設定

## 指示と設定の元のファイル

- Claude Code の設定と、Claude への指示は、このフォルダで定める。
- 出力スタイルは output-styles、skill は skills、rule は rules、サブエージェントは agents の下に置く。
- user のスコープの設定と、出力スタイル、skill、rule は、module の下のファイルが home-manager で配る。
- managed settings は、managed-settings の下で定める。
  - 権限、サンドボックス、フック、MCP の許可は、managed settings に入る。
  - フックの中身は hooks、WebFetch で取得してよいドメインは webfetch-allowed-domain-list.txt に置く。
- module/managed-settings.nix が、managed settings を配る。
- MCP サーバーの定義は、mcp の下に置く。
  - セッションに MCP を渡すのは、リポジトリのルートの flake.nix が定める devshell である。

## 検討と事例の記録

- doc/considerations.md には、検討中の事項を置く。
- doc/archive/considerations には、結論が出た検討事項を、一件ずつファイルにして置く。
- doc/file-access-deny.md には、ファイルとフォルダへのアクセスを拒否する設定の方針を置く。
- doc/knowledge-samples には、レビュー指摘の事例を置く。
- doc/archive/knowledge-samples には、指示に反映した事例を置く。

## レビュー指摘の反映

実運用でのレビュー指摘を、指示に継続して反映する。

### 反映先の役割分担

- rule には、基礎概念を置く。
- skill には、具体的な注意点を置く。
- サブエージェントには、成果物をどのように見ていくかという、レビューの具体的な方法を置く。
- サブエージェントは、その方法の中で、rule と skill を使う。

### 記録

1. リポジトリのルートの telemetry フォルダで作業し、MCP を使って、レビュー指摘を見つける。
2. 見つけたレビュー指摘を、doc/knowledge-samples に事例として記録する。

### 反映

1. doc/knowledge-samples の事例を、doc/archive/knowledge-samples の事例と照らす。

#### 一致する事例がないとき

1. doc/knowledge-samples の事例を、役割分担に沿って、rule、skill、サブエージェントに反映する。
2. 反映した事例を、doc/archive/knowledge-samples に移す。

#### 一致する事例があるとき

1. doc/archive/knowledge-samples の中で一致した事例について、それを反映した箇所を、rule、skill、サブエージェントの中から特定する。
2. 反映した箇所が意図どおりに働かなかった原因を、user と議論する。
3. 議論をもとに、反映した箇所をどう見直すかを、user と検討する。
