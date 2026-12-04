# 関数の書き方の事例集

## 1. 統合する層に、細部を書いた

### 背景

- ツールのフォルダの default.nix に、パッケージの導入、設定、サービスの定義を直接書いていた。

### レビュー前

```nix
# default.nix
home-manager-wsl =
  { config, lib, pkgs, ... }:
  let
    settings = (pkgs.formats.toml { }).generate "..." { ... };
  in
  {
    home.packages = [ pkgs.greptimedb ];
    systemd.user.services.greptimedb = { ... };
  };
```

### レビュー後

```nix
# default.nix
home-manager-wsl = {
  imports = [
    ./module/base.nix
    ./module/settings.nix
    ./module/service.nix
  ];
};
```

### 指摘理由

- default.nix の責務は、ツールのモジュールの統合と公開である。
- パッケージの導入、設定、サービスの定義は、互いに独立した処理である。
- それぞれの処理は、独立した責務の領域である。
- レビュー前の default.nix は、統合と公開の責務に加えて、これらの責務の領域を持っていた。
- この事例では、各責務の領域に伴うコードが長かった。
- 責務が異なる長いコードが一つのファイルに並ぶと、ファイルの中の見通しが悪くなる。
- 責務が異なり、かつ各責務に伴うコードが長かったことが、それぞれを別のファイルに分けた理由である。

## 2. 記述の順序が、読み手の知るべき順になっていなかった

### 背景

- 設定ファイルの中で、公開、構築、設定の内容の順に記述していた。

### レビュー前

```nix
{
  standaloneSettings =
    (pkgs.formats.toml { }).generate "standalone.toml" {
      storage.data_home = ...;
    };
}
```

### レビュー後

```nix
let
  settings = {
    storage.data_home = ...;
  };
in
{
  standaloneSettings = lib.pipe settings [
    ((pkgs.formats.toml { }).generate "standalone.toml")
  ];
}
```

### 指摘理由

- 設定ファイルの責務は、設定の宣言、構築、公開である。
- この三つは、それぞれ別の責務である。
- 公開は構築に依存し、構築は設定の内容に依存する。
- コードは、読み手に与える情報を管理する手段でもある。
- 記述の順序は、読み手がどの情報をいつ知るかを決める。
- レビュー後は、依存の末端である設定の内容から、構築、公開の順に書いている。
- この順序では、読み手は、定義済みの情報をもとに、新しい処理を順に読める。
- レビュー前は、公開を知るときに構築を知る必要があり、構築を知るときに設定の内容を同時に知る必要があった。
- そのため、読み手はコードを後ろから理解する必要があった。

## 3. 処理が単純な部分を、過剰に分割した

### 背景

- 設定ファイルの構築の手順に、toml と configFile という名前を付けて、段階に分けていた。

### レビュー前

```nix
let
  settings = {
    storage.data_home = ...;
  };

  toml = pkgs.formats.toml { };
  configFile = toml.generate "standalone.toml" settings;
in
{
  standaloneSettings = configFile;
}
```

### レビュー後

```nix
let
  settings = {
    storage.data_home = ...;
  };
in
{
  standaloneSettings = lib.pipe settings [
    ((pkgs.formats.toml { }).generate "standalone.toml")
  ];
}
```

### 指摘理由

- 記述の順序は、設定の内容、構築、公開であり、妥当である。
- 処理を段階に分けて名前を付けると、読み手が追う名前が増える。
- 段階への分割は、処理が複雑で、段階ごとに読むほうが理解しやすいときに、読み手の助けになる。
- この事例では、設定の内容のほかの処理は単純で、一つの式で読み取れる。
- toml と configFile は、どちらも一度しか参照されない途中の値で、単独では意味を持たない。
- そのため、レビュー前の分割は、読み手が追う名前を増やすだけで、理解を助けていなかった。

## 4. 構築の呼び出しを、入れ子の式で書いた

### 背景

- 設定の内容を TOML の設定ファイルに変換する処理を、入れ子の呼び出しで書いていた。

### レビュー前

```nix
standaloneSettings = (pkgs.formats.toml { }).generate "standalone.toml" settings;
```

### レビュー後

```nix
standaloneSettings = lib.pipe settings [
  ((pkgs.formats.toml { }).generate "standalone.toml")
];
```

### 指摘理由

- この式のデータは設定の内容で、処理は TOML の設定ファイルへの変換である。
- 入れ子の呼び出しでは、処理が先に現れ、そのデータが最後に現れる。
- そのため、読み手は、データの流れを式の後ろから前へたどる必要があった。
- pipe では、データが先に現れ、それに対する処理が後に現れる。
- そのため、読み手は、定義済みのデータをもとに、それに対する処理を前から順に読める。

## 5. 一行に、複数の処理を詰め込んだ

### 背景

- 設定ファイルを読み込み、その結果から値を取り出す処理を、名前を二回書かずに済むよう、inherit で一行に書いていた。

### レビュー前

```nix
inherit (import ./settings.nix { inherit config lib pkgs; }) standaloneSettings;
```

### レビュー後

```nix
standaloneSettings = lib.pipe ./settings.nix [
  (file: import file { inherit config lib pkgs; })
  (attrs: attrs.standaloneSettings)
];
```

### 指摘理由

- この処理は、ファイルを読み込んで評価することと、その結果から属性を取り出すことから成る。
- この二つは、それぞれ別の責務である。
- レビュー前の一行は、二つの責務を持っていた。
- これは、一行の責務過多である。
- 名前を二回書かずに済むという書き手の都合が、一行に責務を詰め込ませていた。
- 責務過多の行では、読み手も、責務の境界を、式を分解して読み取る必要がある。
- レビュー後は、各責務が pipe の段階に分かれ、一つの段階が一つの責務を持つ。

## 6. 埋め込む場所の中で、値の取り出しを書いた

### 背景

- 設定ファイルを読み込んだ結果から値を取り出す式を、起動のコマンドの文字列の中に書いていた。

### レビュー前

```nix
settings = import ./settings.nix { inherit config lib pkgs; };
startCommand = ''
  ${lib.getExe pkgs.greptimedb} standalone start \
    --config-file ${settings.standaloneSettings}
'';
```

### レビュー後

```nix
standaloneSettings = lib.pipe ./settings.nix [
  (file: import file { inherit config lib pkgs; })
  (attrs: attrs.standaloneSettings)
];
startCommand = ''
  ${lib.getExe pkgs.greptimedb} standalone start \
    --config-file ${standaloneSettings}
'';
```

### 指摘理由

- コマンドの中の pkgs.greptimedb も、属性の取り出しである。
- pkgs からパッケージを取り出すのは Nix の典型的な書き方で、読み手はその意味と役割を暗黙に理解できる。
- settings.standaloneSettings は、独自のロジックで読み込んだ値から、独自に定義した名前の属性を取り出している。
- そのため、読み手は、その意味と役割を暗黙には理解できない。
- レビュー前は、この取り出しがコマンドの中にあり、読み手はコマンドを読む途中で、それを読み解く必要があった。
- レビュー後は、この取り出しをコマンドより前に済ませ、取り出した値に意味を表す名前を付けている。

## 7. コマンドを、サービスの定義の中で組み立てた

### 背景

- 起動のコマンドを、サービスの定義の中の ExecStart で組み立てていた。

### レビュー前

```nix
{
  systemd.user.services.greptimedb = {
    Service = {
      ExecStart = ''
        ${lib.getExe pkgs.greptimedb} standalone start \
          --config-file ${standaloneSettings}
      '';
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
```

### レビュー後

```nix
let
  startCommand = ''
    ${lib.getExe pkgs.greptimedb} standalone start \
      --config-file ${standaloneSettings}
  '';
in
{
  systemd.user.services.greptimedb = {
    Service = {
      ExecStart = startCommand;
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
```

### 指摘理由

- サービスの定義では、起動のコマンドのほかにも、再起動や常駐などの様々な属性を把握する必要がある。
- 定義の見通しは、各属性が数行に収まっているときに良い。
- 起動のコマンドは、ほかの属性に比べて長い。
- レビュー前は、長いコマンドが定義の中にあり、ほかの属性を把握する妨げになっていた。
- レビュー後は、長いコマンドを定義より前の let に分離し、定義の中の各属性が一行に収まっている。

## 8. コマンドを、文字列の連結の関数で書いた

### 背景

- 起動のコマンドを、語のリストを文字列の連結の関数でつないで組み立てていた。

### レビュー前

```nix
startCommand = lib.concatStringsSep " " [
  (lib.getExe pkgs.greptimedb)
  "standalone"
  "start"
  "--config-file"
  standaloneSettings
];
```

### レビュー後

```nix
startCommand = ''
  ${lib.getExe pkgs.greptimedb} standalone start \
    --config-file ${standaloneSettings}
'';
```

### 指摘理由

- この値は、コマンドライン文字列を表す。
- コマンドライン文字列の内容は、実際に打つコマンドの形で表せる。
- 連結の関数、リストの括弧、語ごとの引用符は、コマンドの内容に意味を足さない記号である。
- レビュー前は、読み手が関数とリストを読み解いてから、コマンドの形を頭の中で組み立て直す必要があった。
- レビュー後は、実際に打つコマンドに近い形で書かれ、読み手はそのままコマンドとして読める。
- 特別な処理が要る値は、コマンドに埋め込む前に分岐や変換を済ませれば、コマンドの中を実際の形に保てる。
- これは、責務の境界を徹底するという考え方を、コマンドの書き方に当てはめたものである。

## 9. 性質の異なる値を、一つの関数で集めた

### 背景

- 統合する層の default.nix が、各アプリのフォルダから、モジュールと flake の出力をそれぞれ集めていた。
- 二つを集める処理を、一つの関数で書いていた。

### レビュー前

```nix
let
  collectApis =
    lib: targetType:
    lib.pipe (importApps lib) [
      (builtins.filter (app: builtins.hasAttr targetType app.value))
      (map (app: {
        inherit (app) name;
        value = app.value.${targetType};
      }))
    ];
in
{
  home-manager-common =
    { lib, ... }:
    {
      imports = map (api: api.value) (collectApis lib "home-manager-common");
    };

  flake-output =
    pkgs:
    builtins.listToAttrs (
      map (api: {
        inherit (api) name;
        value = api.value { inherit pkgs; };
      }) (collectApis pkgs.lib "flake-output")
    );
}
```

### レビュー後

```nix
let
  collectTargetTypeModules =
    lib: targetType:
    lib.pipe (importApps lib) [
      (map (app: app.value))
      (builtins.filter (attrs: builtins.hasAttr targetType attrs))
      (map (attrs: attrs.${targetType}))
    ];

  collectFlakeOutputs =
    pkgs:
    pkgs.lib.pipe (importApps pkgs.lib) [
      (builtins.filter (app: builtins.hasAttr "flake-output" app.value))
      (map (app: {
        inherit (app) name;
        value = app.value.flake-output { inherit pkgs; };
      }))
      builtins.listToAttrs
    ];
in
{
  home-manager-common =
    { lib, ... }:
    {
      imports = collectTargetTypeModules lib "home-manager-common";
    };

  flake-output = collectFlakeOutputs;
}
```

### 指摘理由

- この事例のモジュールと flake の出力は、性質の異なる値である。
- モジュールは、アプリの名前を付けずに imports へ並べる値である。
- flake の出力は、pkgs を渡して呼び出し、アプリの名前を付けて集める値である。
- 二つに共通するのは、アプリのフォルダを見つけて読み込む処理である。
- 読み込んだ後に何を取り出し、どの形で集めるかは、値の性質ごとに異なる。
- レビュー前は、取り出しと集め方までを、一つの関数で扱っていた。
- その関数が返す、アプリの名前と値の組の形は、flake の出力の集め方に合わせたものである。
- そのため、名前を使わないモジュールの側は、組から値を取り出し直していた。
- レビュー後は、共通する読み込みだけを importApps が受け持ち、取り出しと集め方は、値の性質ごとの関数が受け持つ。

## 10. 読み方を決める記述を、それに従う記述の後ろに置いた

### 背景

- 管理設定の MCP の部分を構築する処理で、MCP サーバーの allowlist を作る記述と、管理設定の allowlist だけを有効にする記述を並べていた。
- allowlist を作る記述を書き換え、二つの記述の並びは、書き換える前のまま残した。

### レビュー前

```nix
{
  allowedMcpServers = lib.pipe mcp.serverConfigs [ ... ];
  allowManagedMcpServersOnly = true;
}
```

### レビュー後

```nix
{
  allowManagedMcpServersOnly = true;
  allowedMcpServers = lib.pipe mcp.serverConfigs [ ... ];
}
```

### 指摘理由

- attrset の中の記述の並びは、構築の結果を変えない。
- 記述の並びが決めるのは、読み手がどの情報を先に知り、どの情報を後に知るかである。
- allowManagedMcpServersOnly は、管理設定の allowlist だけを有効にすることを表す。
- これは、allowedMcpServers で作る一覧が、どのような効力を持つかを決める情報である。
- レビュー前は、読み手は、一覧の作り方を読んだ後に、その一覧の効力を知る並びだった。
- レビュー後は、読み手は、一覧の効力を先に知り、そのうえで一覧の作り方を読める。
