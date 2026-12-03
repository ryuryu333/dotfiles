# 実装の進め方の事例集

## 1. 処理を足したときに、変更した箇所の外への影響を評価しなかった

### 背景

- 統合する層の default.nix は、モジュールを公開していた。
- モジュールを集める関数と、モジュールを受け取る側の種類のリストに、公開 API を表す名前を付けていた。
- この default.nix に、flake の出力を集める関数を足して、公開した。
- この変更は、足した関数の外にある既存の名前を変えなかった。

### レビュー前

```nix
let
  collectTargetTypeApis = lib: targetType: ...;
  collectFlakeOutputs = pkgs: ...;

  apiTypes = [
    "home-manager-common"
    "system-manager"
    "nix-darwin"
  ];
in
builtins.listToAttrs (
  map (targetType: {
    name = targetType;
    value = { lib, ... }: { imports = collectTargetTypeApis lib targetType; };
  }) apiTypes
)
// {
  flake-output = collectFlakeOutputs;
}
```

### レビュー後

```nix
let
  collectTargetTypeModules = lib: targetType: ...;
  collectFlakeOutputs = pkgs: ...;

  moduleTargetTypes = [
    "home-manager-common"
    "system-manager"
    "nix-darwin"
  ];
in
builtins.listToAttrs (
  map (targetType: {
    name = targetType;
    value = { lib, ... }: { imports = collectTargetTypeModules lib targetType; };
  }) moduleTargetTypes
)
// {
  flake-output = collectFlakeOutputs;
}
```

### 指摘理由

- 変更は、変更した箇所の外にあるコードの意味を変えることがある。
- この事例の変更は、collectFlakeOutputs を足し、公開 API に、flake の出力という別の種類を加えた。
- この追加は、変更した箇所の外にある apiTypes と collectTargetTypeApis の意味を変えた。
- この二つは、公開 API の全体を表す名前で、扱うのはモジュールの側だけである。
- 変更の前は、公開 API がモジュールだけで、名前の範囲と中身の範囲が一致していた。
- 変更の後は、名前の範囲が中身より広くなり、並ぶ二つの関数の違いが名前から読み取れなくなった。
- レビュー前の変更は、足した処理だけを評価し、変更した箇所の外への影響を評価していなかった。

## 2. 新しい定義の追加と、既存の関数の乗せ換えを、一つの変更でした

### 背景

- 統合する層の default.nix で、アプリのフォルダを見つけて読み込む処理を、importApps という新しい定義に切り出していた。
- 既存の collectTargetTypeApis は、同じ読み込みを中に持っていた。
- この変更は再設計の途中で、途中の状態で動き続けることは要件になかった。

### レビュー前

一つの変更で、importApps を足し、collectTargetTypeApis をそれに乗せ換えた。

```diff
 let
-  collectTargetTypeApis =
-    lib: targetType:
+  importApps =
+    lib:
     let
       hasApiFile = ...;
     in
     lib.pipe (builtins.readDir ./.) [
       ...
-      (map (directoryName: import (./. + "/${directoryName}")))
+      (map (directoryName: {
+        name = directoryName;
+        value = import (./. + "/${directoryName}");
+      }))
+    ];
+
+  collectTargetTypeApis =
+    lib: targetType:
+    lib.pipe (importApps lib) [
+      (map (app: app.value))
       (builtins.filter (attrs: builtins.hasAttr targetType attrs))
       (map (attrs: attrs.${targetType}))
     ];
```

### レビュー後

一つ目の変更で、importApps だけを足した。

```diff
 let
+  importApps =
+    lib:
+    let
+      hasApiFile = ...;
+    in
+    lib.pipe (builtins.readDir ./.) [
+      ...
+      (map (directoryName: {
+        name = directoryName;
+        value = import (./. + "/${directoryName}");
+      }))
+    ];
+
   collectTargetTypeApis =
```

二つ目の変更で、collectTargetTypeApis を importApps に乗せ換えた。

```diff
   collectTargetTypeApis =
     lib: targetType:
-    let
-      hasApiFile = ...;
-    in
-    lib.pipe (builtins.readDir ./.) [
-      ...
-      (map (directoryName: import (./. + "/${directoryName}")))
+    lib.pipe (importApps lib) [
+      (map (app: app.value))
       (builtins.filter (attrs: builtins.hasAttr targetType attrs))
       (map (attrs: attrs.${targetType}))
     ];
```

### 指摘理由

- importApps の追加と、collectTargetTypeApis の乗せ換えは、目的の異なる二つの変更である。
- 追加は、新しい定義を加えるだけで、既存のコードを変えない。
- 乗せ換えは、既存の関数の中身を、新しい定義を使う形に変える。
- レビュー前の変更は、二つを一つにまとめ、変更の前後で既存の関数が動き続ける形にしていた。
- この事例では、途中の状態で動き続けることは要件になかった。
- そのため、二つをまとめることは、要件にない後方互換を保つことにあたる。
- レビュー後は、追加と乗せ換えを、別の変更にしている。

## 3. まだない実装の約束を、先に公開した

### 背景

- Claude Code の起動ラッパーは、環境変数で受け取った MCP の設定を、Claude Code に渡す予定だった。
- flake の出力に、その環境変数の名前と説明を、mcpConfigVariable として公開していた。
- ラッパーは、まだ作っていなかった。

### レビュー前

```nix
flake-output =
  { pkgs }:
  {
    mcpConfigVariable = {
      name = "CLAUDE_WRAPPER_MCP_CONFIG";
      description = "...";
    };
    mcpConfigs = import ./mcp { inherit pkgs; };
  };
```

### レビュー後

```nix
flake-output =
  { pkgs }:
  {
    mcpConfigs = import ./mcp { inherit pkgs; };
  };
```

### 指摘理由

- mcpConfigVariable は、ラッパーが環境変数をどう読むかという約束を、外に示す値である。
- この約束を守るのは、ラッパーの実装である。
- 公開する値は、それが示す約束を守る実装に依存する。
- レビュー前は、ラッパーがない時点で、この値を公開していた。
- その時点の mcpConfigVariable は、どの実装の振る舞いも表していなかった。
- レビュー前は、依存される側のラッパーより先に、依存する側の公開を作っていた。
- レビュー後は、mcpConfigVariable を外し、ラッパーを作るときに、ラッパーと一緒に足している。

## 4. 依存される側のレビューを待たずに、依存する側を作った

### 背景

- MCP の層に、各サーバーの起動の定義を集める servers を足し、それを使う変更を進めていた。
- servers を使うのは、MCP の設定の JSON、MCP サーバーの allowlist、MCP のツールの許可の規則の三つだった。

### レビュー前

```text
提出 1: servers と、それを使う三つを、まとめて作る。
レビュー: servers の側への指摘を受けて直すと、使う三つの側も合わせて変わる。
提出 2: 提出 1 の差分に、指摘を受けた変更が重なる。
```

### レビュー後

```text
提出 1: servers を足す。
レビュー: servers の側への指摘を受けて直す。
提出 2 以降: レビューを終えた servers を使う側を、一つずつ作る。
```

### 指摘理由

- servers は、JSON、allowlist、許可の規則の三つに依存される。
- レビューで依存される側が変わると、それに依存する側も変わる。
- レビュー前は、servers と、それに依存する三つを、servers のレビューの前に作っていた。
- この事例では、レビューを受けた変更が、servers を使う側のファイルにも及んだ。
- その結果、一つの差分の中に、前のレビューで見た部分と、レビューを受けて新しく変わった部分が混ざった。
- 読み手は、どこが新しい変更で、どこがレビュー済みかを、差分から区別できなかった。
- レビュー後は、依存される servers を先に出し、そのレビューが済んでから、依存する側を出している。

## 5. 既存の配置を変えられない前提とし、動かすための回避策を選んだ

### 背景

- VS Code の WSL 側の設定ファイルを、Home Manager で管理する形に移していた。
- 設定ファイルは、宣言的に管理することが要件だった。
- Home Manager には、リポジトリの中のファイルを指すリンクを、宣言的に置く仕組みがある。
- 設定ファイルの置き場所は、Claude が書き換えられるリポジトリの中の場所だった。
- そのため、リンクで置くと、Claude が VS Code の設定を書き換えられた。

### レビュー前

```nix
{ config, lib, ... }:
{
  home.activation.vscodeMachineSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run install -D -m 644 ${../wsl/settings.json} \
      ${config.home.homeDirectory}/.vscode-server/data/Machine/settings.json
  '';
}
```

### レビュー後

```nix
# 設定ファイルを wsl/settings.json から wsl/credentials/settings.json へ移した
{ config, dotfiles, ... }:
{
  home.file.".vscode-server/data/Machine/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/app/vscode/wsl/credentials/settings.json";
}
```

### 指摘理由

- リンクで置くと Claude が書き換えられる、という問題は、設定ファイルの置き場所から生じていた。
- 置き場所は、この変更の中で変えられる構成の一部だった。
- レビュー前は、置き場所を変えられない前提として扱い、その前提のもとで動く手続き的な方法を選んでいた。
- この方法は、宣言的に管理するという要件を手放して、問題を避けるものだった。
- レビュー前は、既存の前提を守ることを、設計の妥当性より優先していた。
- レビュー後は、設定ファイルを、Claude が読めない credentials のフォルダに移し、宣言的なリンクで置いている。
- 問題の原因である置き場所を変えたことで、宣言的なリンクのまま、問題は生じなくなった。

## 6. 必要性と副作用を確かめずに、オプションを使うことを選んだ

### 背景

- Home Manager で、VS Code の設定ファイルを、リポジトリの中のファイルを指すリンクとして置いていた。
- VS Code がリンクを普通のファイルに置き換えた場合に、次の適用でリンクへ戻すために、force を付けていた。
- VS Code がリンクを普通のファイルに置き換えるかは、確かめていなかった。

### レビュー前

```nix
home.file.".vscode-server/data/Machine/settings.json" = {
  source = config.lib.file.mkOutOfStoreSymlink "...";
  force = true;
};
```

### レビュー後

```nix
home.file.".vscode-server/data/Machine/settings.json" = {
  source = config.lib.file.mkOutOfStoreSymlink "...";
};
```

### 指摘理由

- force は、置く先に別のファイルがあるとき、それを消してリンクを置き直すオプションである。
- この事例で force が働くのは、VS Code がリンクを普通のファイルに置き換えた場合だけである。
- レビュー前は、VS Code がそうするかを確かめようとしないまま、force を付けていた。
- そのため、force が必要かどうかは、定まっていなかった。
- force が働くとき、VS Code が書いた中身を、知らせずに消すという副作用がある。
- force がなければ、Home Manager の適用が止まり、置き換えが起きたことがわかる。
- レビュー前は、この副作用も検討していなかった。
- 必要性と副作用を検討したうえでの選択であれば、レビュアーとの違いは、判断の違いにとどまる。
- レビュー前は、検討しないまま選んでいたため、選択そのものに根拠がなかった。
