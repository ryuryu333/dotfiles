# 関数の書き方の事例集

## 11. コマンドの文字列の中で、実行ファイルを取り出した

### 背景

- hook の設定に渡すコマンドの文字列を、スクリプトのパッケージと、引数にするディレクトリのパスから組み立てていた。

### レビュー前

```nix
let
  scriptPackage = pkgs.writeShellApplication { ... };
  markerDirectory = "/tmp/claude-code-unread-change";
in
"${lib.getExe scriptPackage} ${markerDirectory}"
```

### レビュー後

```nix
let
  scriptPackage = pkgs.writeShellApplication { ... };
  executable = lib.getExe scriptPackage;
  markerDirectory = "/tmp/claude-code-unread-change";
in
"${executable} ${markerDirectory}"
```

### 指摘理由

- この式の処理は、実行ファイルを取り出すこと、引数を決めること、それらをコマンドにすることから成る。
- この三つは、それぞれ別の責務である。
- レビュー前のコマンドの文字列は、コマンドにする責務に加えて、実行ファイルを取り出す責務を持っていた。
- レビュー後は、実行ファイルの取り出しを、コマンドより前の定義に分けている。
- レビュー後のコマンドの文字列は、名前を付けた値を並べ、コマンドにする責務だけを持つ。
