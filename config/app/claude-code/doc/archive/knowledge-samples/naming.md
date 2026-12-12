# 命名の事例集

## 1. 公開する値の名前に、使う側の視点を持ち込んだ

### 背景

- 設定ファイルを渡す値に、それを使うサービスの名前空間で名前を付けていた。

### レビュー前

```nix
services.greptimedb.configFile = ...;
```

### レビュー後

```nix
greptimedb.standalone.configFile = ...;
```

### 指摘理由

- 設定ファイルの責務は、設定の宣言、構築、公開である。
- 公開する設定の名前は、その設定が何であるかを表す。
- この名前は、設定ファイルから見た設定を表す。
- 実体の依存関係では、サービスがスタンドアロン用の設定に依存する。
- レビュー前の名前は、使い手のサービスから見た視点で付けられていた。
- そのため、実体の依存関係に反して、設定ファイルがサービスの知識に暗黙に依存していた。

## 2. 文脈からわかるツール名を、名前に含めた

### 背景

- greptimedb のフォルダの中の設定ファイルが公開する値に、ツール名を含む名前を付けていた。

### レビュー前

```nix
greptimedb.standalone.configFile = ...;
```

### レビュー後

```nix
standaloneSettings = ...;
```

### 指摘理由

- 設定ファイルは、greptimedb のフォルダの中の内部のモジュールである。
- フォルダは、その中のものが greptimedb に属することを表す。
- 内部のモジュールの名前は、フォルダの文脈の上で、そのモジュールが公開するものが何であるかを表す。
- 公開する値は、スタンドアロン用の設定である。
- レビュー前の名前は、フォルダが表している greptimedb を、名前の中で重ねて表していた。
- 同じ文脈の上で、設定ファイルの中の settings という名前は、一意に意味が定まる。

## 3. 生成するファイルの名前を、置き場所の都合で付けた

### 背景

- Nix のストアに生成する設定ファイルに、ストアの中で見分けやすいようにツール名を含む名前を付けていた。

### レビュー前

```nix
generate "greptimedb-standalone.toml" settings
```

### レビュー後

```nix
generate "standalone.toml" settings
```

### 指摘理由

- 生成するファイルは、GreptimeDB の standalone 用の設定ファイルである。
- このファイルの名前は、GreptimeDB が定める標準の名前で、そのファイルが何であるかを表す。
- GreptimeDB では、standalone 用の設定の例の名前は standalone.example.toml である。
- ファイルの置き場所は、Nix のストアの責務である。
- レビュー前の名前は、ストアの中での見分けやすさという、置き場所の都合を含んでいた。
- そのため、設定ファイルの名前が、ストアの責務に依存していた。

## 4. コマンドの文字列に、動作の名前を付けた

### 背景

- サービスが起動のときに実行するコマンドの文字列に、名前を付けていた。

### レビュー前

```nix
startStandalone = ''
  ${lib.getExe pkgs.greptimedb} standalone start \
    --config-file ${standaloneSettings}
'';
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
- 値の名前は、その値が何であるかを表す。
- startStandalone は、スタンドアロンを開始するという、この値がどう使われるかを表す。
- どう使われるかは、使い手のサービスの知識である。
- レビュー前の名前は、コマンドライン文字列という内容に反して、使い手の知識に依存していた。
- 使い手の知識を知ることは、この値の責務の境界を越える。

## 5. 関数の引数に、受け取るものと関係のない名前を付けた

### 背景

- pipe の一連の処理の途中の段階に、無名関数を置いていた。
- この無名関数は、前の段階で設定ファイルを評価した結果の attrset から、値を取り出す。
- この無名関数の引数に、名前を付けていた。

### レビュー前

```nix
(settings: settings.standaloneSettings)
```

### レビュー後

```nix
(attrs: attrs.standaloneSettings)
```

### 指摘理由

- この関数は、attrset から属性を取り出す。
- 引数の名前は、関数が受け取るものが何であるかを表す。
- この関数が受け取るのは、attrset である。
- settings は、その attrset が設定ファイルから来たという、関数の外の知識を表す。
- レビュー前の名前は、受け取るものの内容に反して、関数の外の知識に依存していた。
- 関数の外の知識を知ることは、この関数の責務の境界を越える。

## 6. 関数の引数に、何であるかを表さない一般的な名前を付けた

### 背景

- MCP の層で、MCP の名前を鍵、サーバーの設定を値とする attrset から、各 MCP の設定の JSON を作っていた。
- builtins.mapAttrs に渡す無名関数の引数と、attrset に、名前を付けていた。

### レビュー前

```nix
configs = pkgs.lib.pipe servers [
  (builtins.mapAttrs (
    name: server:
    pkgs.writeTextFile {
      name = "${name}.json";
      text = builtins.toJSON {
        mcpServers.${name} = server;
      };
    }
  ))
];
```

### レビュー後

```nix
configs = pkgs.lib.pipe serverConfigs [
  (builtins.mapAttrs (
    mcpName: serverConfig:
    pkgs.writeTextFile {
      name = "${mcpName}.json";
      text = builtins.toJSON {
        mcpServers.${mcpName} = serverConfig;
      };
    }
  ))
];
```

### 指摘理由

- 引数の名前は、関数が受け取るものが何であるかを表す。
- この関数が受け取るのは、MCP の名前と、そのサーバーの設定である。
- name は、何の名前であるかを表さない。
- server と servers は、サーバーそのものを表し、受け取る値がサーバーの設定であることを表さない。
- レビュー前の名前では、受け取るものが何であるかは、mapAttrs の仕様と、servers を作る処理をたどらないと読み取れなかった。

## 7. モジュール名と関数名の両方に、同じ概念を入れた

### 背景

TypeScript のコードで、名前付きの import を禁じ、名前空間の import だけを使っていた。
呼ぶ側は、ファイル名に当たるモジュール名と、そのメンバー名を、「モジュール名.メンバー名」の形でつないで書いていた。
記事のモデルに、「/」で区切られた文字列の最後の区切りより後ろから記事 ID を作る関数を足し、そのモジュールと関数に名前を付けていた。

### レビュー前

```ts
articleIdConversion.convertToArticleId(entry.id);
```

### レビュー後

```ts
convertArticleId.fromLastSegment(entry.id);
```

### 指摘理由

関数名は、モジュール名の文脈の上で読まれる。
呼ぶ側では、モジュール名と関数名の組が、関数が何をするかを表す。
この関数は、「/」で区切られた文字列の最後の区切りより後ろから、記事 ID を作る。
レビュー前は、モジュール名と関数名が、どちらも記事 ID への変換を表していた。
そのため、組で読むと、同じ意味を 2 回表していた。
レビュー後は、モジュール名が何を作る変換かを表し、関数名が何から作るかを表す。

## 8. 関数名に、引数を渡す側の知識を含めた

### 背景

記事 ID を作る関数に、名前を付けていた。
この関数は、「/」で区切られた文字列を受け取り、最後の区切りより後ろから記事 ID を作る。
呼ぶ側は、Astro の content collection のエントリの id を、この関数に渡していた。
content collection のエントリの id は、「/」で区切られた文字列である。

### レビュー前

```ts
convertArticleId.fromCollectionId(entry.id);
```

### レビュー後

```ts
convertArticleId.fromLastSegment(entry.id);
```

### 指摘理由

この関数は、受け取った文字列だけから記事 ID を作る。
受け取る文字列が content collection のエントリの id であることは、関数ではなく、それを渡す呼ぶ側が決める。
受け取る文字列の形が content collection のエントリの id の形と一致するのは、結果としてそうなっているだけである。
関数名は、関数の責務の内側で、何から作るかを表す。
レビュー前の名前は、引数がどこから来るかという、呼ぶ側の知識を含んでいた。
そのため、関数名が、関数の責務の境界の外の知識に依存していた。
