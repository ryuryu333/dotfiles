---
name: agent-instruction-cautions
description: rule、output style、skill など、エージェントへの指示文を書くときや見直すときに使用し、指示文に固有の注意点を提供する。
---

# エージェント指示文を書くときの注意点

文章の種類を問わない注意点は、writing-cautions skill に従う。

## 置き場所の選び方

すべてのプロジェクトのすべての場面に当てはまる指示は、rule に置く。
限られた場面に当てはまる指示は、skill に置く。
1 つのプロジェクトのすべての場面に当てはまる指示は、プロジェクトのルートの CLAUDE.md に置く。
1 つのフォルダの中で閉じる作業に当てはまる指示は、フォルダの CLAUDE.md に置く。
output style には、user が明示的に求めたときだけ書く。
