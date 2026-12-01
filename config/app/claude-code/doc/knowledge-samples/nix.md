# Nix 固有の事例集

## 1. 設定ファイルをホームに置き、サービスに決まった場所を読ませた

### 背景

- 生成した設定ファイルをホームの決まった場所に置き、サービスにその場所の文字列を渡していた。

### レビュー前

```nix
# settings.nix
xdg.configFile."greptimedb/standalone.toml".source = ...;

# service.nix
--config-file ${config.xdg.configHome}/greptimedb/standalone.toml
```

### レビュー後

```nix
# settings.nix
standaloneSettings = ...;

# service.nix
--config-file ${standaloneSettings}
```

### 指摘理由

- デーモンは、起動時に渡された設定に依存する。
- この事例のデーモンには、ホームの設定ファイルを自動で読む仕組みがない。
- このツールの CLI にも、ホームの設定ファイルを自動で読む仕組みがない。
- 設定をホームに置く理由の大きな要素は、ツールの仕組みがホームの設定に依存していることである。
- この事例では、その理由が存在しない。
- そのため、実体の依存関係は、デーモンが設定に直接依存する形である。
- レビュー前は、デーモンと設定の間にホームを挟み、利点のない依存を増やしていた。

## 2. 内部のモジュールの間の受け渡しに、オプションを宣言した

### 背景

- 設定ファイルからサービスへ一つの値を渡すために、home-manager のオプションを宣言していた。

### レビュー前

```nix
options.standaloneSettings = lib.mkOption {
  type = lib.types.path;
  description = "...";
};

config.standaloneSettings = ...;
```

### レビュー後

```nix
standaloneSettings = ...;
```

### 指摘理由

- 渡す値は一つで、受け取るのはツールのフォルダの中のサービスだけである。
- home-manager のオプションは、型、説明、宣言と代入の分離を持つ API である。
- オプションは、すべてのモジュールが共有する一つの名前の木に公開される。
- この仕組みは、値をほかのモジュールに公開し、外から値を設定させるためのものである。
- この事例の値は、ツールのフォルダの外に公開する必要がない。
- レビュー前は、フォルダの中の受け渡しに、外への公開のための API を使っていた。
- これは、受け渡しの規模に対して過剰な設計である。

## 3. 使う側が一つだけの値を、モジュールの仕組みで注入した

### 背景

- 設定ファイルとサービスをどちらもモジュールとして読み込み、サービスはモジュールの config を通して設定を受け取っていた。

### レビュー前

```nix
# default.nix
imports = [
  ./module/settings.nix
  ./module/service.nix
];

# service.nix
--config-file ${config.standaloneSettings}
```

### レビュー後

```nix
# default.nix
imports = [
  ./module/service.nix
];

# service.nix
standaloneSettings = lib.pipe ./settings.nix [
  (file: import file { inherit config lib pkgs; })
  (attrs: attrs.standaloneSettings)
];
```

### 指摘理由

- 依存性の注入は、使う側が、値の出どころを知らずに値を受け取る設計である。
- 注入の利点は、値を使う側が複数あるときや、値を外から差し替えるときに生じる。
- この事例の設定は、ツールのフォルダの中に閉じていて、使うのはサービスだけで、外から差し替えることもない。
- そのため、この事例では注入の利点が生じない。
- 実体の依存関係は、サービスが設定に依存する一方向である。
- レビュー後は、サービスが設定を直接読み込み、この依存関係がそのままコードに現れる。
- 設定は、サービスを知らない。
- レビュー前は、統合する層の default.nix が、サービスの依存先である設定も読み込んでいた。
- レビュー後は、default.nix は、サービスが何に依存するかを知らない。
