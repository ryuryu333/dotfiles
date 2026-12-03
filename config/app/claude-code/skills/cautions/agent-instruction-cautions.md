---
name: agent-instruction-cautions
description: rule、output style、skill など、エージェントへの指示文を書くときや見直すときに使用し、指示文に固有の注意点を提供する。
---

# エージェント指示文を書くときの注意点

- 文章の種類を問わない注意点は、writing-cautions skill に従う。

## 置き場所の選び方

- 指示が当てはまる範囲で選ぶ。
  - rule: すべてのプロジェクトのすべての場面
  - skill: 限られた場面
  - プロジェクトのルートの CLAUDE.md: 一つのプロジェクトのすべての場面
  - フォルダの CLAUDE.md: 一つのフォルダに閉じた作業
- output style には、user が明示的に求めたときだけ書く。
