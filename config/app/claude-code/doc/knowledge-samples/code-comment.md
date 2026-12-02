# コードコメントの事例集

## 1. コードから読める内容を、コメントに書いた

### 背景

- MCP サーバーの定義を返すファイルで、返す値の前に、その値が何であるかを説明するコメントを書いていた。

### レビュー前

```nix
let
  package = callPackage ./package.nix { inherit src; };
in
# MCP の設定の JSON に書く、サーバーの定義
{
  type = "stdio";
  command = lib.getExe package;
  args = [ ... ];
}
```

### レビュー後

```nix
let
  package = callPackage ./package.nix { inherit src; };
in
{
  type = "stdio";
  command = lib.getExe package;
  args = [ ... ];
}
```

### 指摘理由

- 返す値が何であるかは、ファイルの置き場所と、値の属性の名前が表す。
- この事例では、ファイルは mcp の下のサーバー名のフォルダにあり、属性の名前は MCP の設定の欄の名前と同じだった。
- そのため、返す値がサーバーの定義であることは、コードから読み取れた。
- レビュー前のコメントは、コードが表す内容を、コードとは別に重ねて表していた。
- 同じ内容を二か所で表すと、一方が変わったときに、もう一方と食い違う余地が生じる。
