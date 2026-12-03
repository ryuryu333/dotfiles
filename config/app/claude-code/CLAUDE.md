# 実運用でのレビュー指摘を、指示に継続して反映する

## 反映先の役割分担

- rule には、基礎概念を置く。
- skill には、具体的な注意点を置く。
- サブエージェントには、成果物をどのように見ていくかという、レビューの具体的な方法を置く。
- サブエージェントは、その方法の中で、rule と skill を使う。

## 記録

1. リポジトリのルートの telemetry フォルダで作業し、MCP を使って、レビュー指摘を見つける。
2. 見つけたレビュー指摘を、doc/knowledge-samples に事例として記録する。

## 反映

1. doc/knowledge-samples の事例を、doc/archive/knowledge-samples の事例と照らす。

### 一致する事例がないとき

1. doc/knowledge-samples の事例を、役割分担に沿って、rule、skill、サブエージェントに反映する。
2. 反映した事例を、doc/archive/knowledge-samples に移す。

### 一致する事例があるとき

1. doc/archive/knowledge-samples の中で一致した事例について、それを反映した箇所を、rule、skill、サブエージェントの中から特定する。
2. 反映した箇所が意図どおりに働かなかった原因を、user と議論する。
3. 議論をもとに、反映した箇所をどう見直すかを、user と検討する。
