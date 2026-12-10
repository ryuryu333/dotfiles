# Claude Code の設定

## 指示と設定の元のファイル

Claude Code の設定と、Claude への指示は、このフォルダで定める。

Claude への指示は、種類ごとに次のフォルダに置く。

- 出力スタイル: output-styles
- skill: skills
- rule: rules
- サブエージェント: agents

module の下のファイルは、user のスコープの設定と、出力スタイル、skill、rule を、home-manager で配る。

managed settings は、managed-settings の下で定め、module/managed-settings.nix が配る。
権限、サンドボックス、フック、MCP の許可は、managed settings に入る。
フックの中身は、hooks に置く。

MCP サーバーの定義は、mcp の下に置く。
セッションに MCP を渡すのは、リポジトリのルートの dev/default.nix が定める devshell である。
devshell は、渡す MCP の定義を、環境変数で Claude Code の起動ラッパーに示す。
起動ラッパーは、process-wrapper で定め、その定義を Claude Code に渡す。

Linux では、/usr などを managed settings の Read の拒否で塞ぎ、Nix のストアの外の道具を Claude に使わせない。
Claude に使わせる道具のうち、devshell が渡さないものは、起動ラッパーが PATH の先頭に足す。

## 検討と事例の記録

doc/considerations.md には、検討中の事項を置く。
doc/archive/considerations には、結論が出た検討事項を、一件ずつファイルにして置く。
doc/knowledge-samples には、レビュー指摘の事例を置く。
doc/archive/knowledge-samples には、指示に反映した事例を置く。

## レビュー指摘の反映

実運用でのレビュー指摘を、指示に継続して反映する。

### 反映先の役割分担

rule には、基礎概念を置く。
skill には、具体的な注意点を置く。
サブエージェントには、成果物をどのように見ていくかという、レビューの具体的な方法を置く。
サブエージェントは、その方法の中で、rule と skill を使う。

### 記録

レビュー指摘は、次の手順で記録する。

1. リポジトリのルートの telemetry フォルダで作業し、MCP を使って、レビュー指摘を見つける。
2. 見つけたレビュー指摘を、doc/knowledge-samples に事例として記録する。

### 反映

記録した事例を、doc/archive/knowledge-samples の事例と照らす。

一致する事例がないときは、次の手順で反映する。

1. 記録した事例を、役割分担に沿って、rule、skill、サブエージェントに反映する。
2. 反映した事例を、doc/archive/knowledge-samples に移す。

一致する事例があるときは、次の手順で、反映した箇所を見直す。

1. doc/archive/knowledge-samples の中の一致した事例を反映した箇所を、rule、skill、サブエージェントの中から特定する。
2. 反映した箇所が意図どおりに働かなかった原因を、user と議論する。
3. 議論をもとに、反映した箇所をどう見直すかを、user と検討する。
