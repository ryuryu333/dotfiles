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
