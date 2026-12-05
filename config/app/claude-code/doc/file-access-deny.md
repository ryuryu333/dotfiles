# ファイルとフォルダへのアクセスの拒否

## 方針

拒否は、Claude への指示ではなく、システムの設定で行う。
作業ディレクトリの中では、Claude に自由にさせる。

## 前提

対象の OS は、WSL の Linux と macOS である。
Claude Code を使う作業ディレクトリは、ホームディレクトリの配下に限る。
拒否の設定は、すでに有効にしている次の制限を土台にする。

- サンドボックスの強制
- 作業ディレクトリの外の読み書きの禁止

## 目的

作業ディレクトリの中と外を問わず、機密のファイルとフォルダの読み書きを防ぐ。
作業ディレクトリの中で、ファイルを作ったり変えたりして、制限を抜けることを防ぐ。
使わない機能はオフにする。

## 仕組み

### 権限ルール

#### OS に共通する仕様

##### 止める操作

Read の拒否は、Read ツールを止める。
同じパスへの Write と Edit も、新しいファイルを作ることを含めて止める。
同じパスのファイルを Artifact で送ることも止める。
Artifact が同じパスにファイルを保存することは止めない。
Grep と Glob への Read の拒否の適用は、公式に best-effort とされている。

Edit の拒否は、ファイルを書き換える組み込みのツールすべてを止める。

Bash には、Claude Code が解析できるコマンドとリダイレクトにだけ効くので、境界として扱えない。

##### パスの基準

- // で始まるパスは、ファイルシステムのルートを基準にする。
- ~/ で始まるパスは、ホームディレクトリを基準にする。
- / で始まるパスは、設定の置き場所を基準にする。
- 何も付けないパスと、./ で始まるパスは、今の作業ディレクトリを基準にする。

##### 当たる深さ

書式は gitignore と同じで、* は一つの階層の中で、** は階層をまたいで当たる。
スラッシュを含まないファイル名は、作業ディレクトリの下のどの深さにも当たる。
拒否で secrets/** のように書いたパターンは、作業ディレクトリの下のどの深さの secrets フォルダにも当たる。

##### 否定

! で始まる拒否のパターンは、同じ設定元で前に並んだ、作業ディレクトリを基準にするルールから、当たるパスを除く。
! で始まるパターンは、続く記号によらず、作業ディレクトリを基準にする。
フォルダごと拒否した中のパスは、否定で戻せない。

##### 評価の順序

拒否、確認、許可の順に評価し、最初に当たったもので決まる。
許可で、拒否の例外は作れない。

##### シンボリックリンク

リンクのパスとリンク先のどちらかが拒否に当たれば、拒否する。

//、~/、/ で始まる拒否のパターンを、リンクのフォルダを通して書くと、そのフォルダの実際の場所にも当たる。
たとえば macOS では、//etc/** の拒否が /private/etc の下にも当たる。

##### 作業ディレクトリの外の読み書きの禁止

blockReadsOutsideWorkingDirectories は、ファイルを扱う組み込みのツールで、作業ディレクトリの外の読み取りを止める。
Claude Code 自身が要るファイルは除く。
Bash は止めない。

blockWritesOutsideWorkingDirectories は、Write、Edit、NotebookEdit のツールで、作業ディレクトリの外への書き込みを止める。
EnterWorktree と ExitWorktree のツールを、外すか、呼び出しを拒んで止める。
Bash、MCP のツール、フックが動かすプログラムは止めない。

追加の作業ディレクトリに加えた場所は、作業ディレクトリと同じ扱いになる。

### サンドボックス

#### OS に共通する仕様

##### 止める対象

Bash のコマンドと、そこから起動したプロセスを止める。
組み込みのツール、フック、MCP サーバーは、サンドボックスの外で動く。

##### 読み取り

既定では、いくつかの場所を除き、どこでも読める。
denyRead は、読み取りを止める。
allowRead は、denyRead の範囲の中で、読み取りを戻す。
二つが重なるときは、狭い方のパスの設定が勝つ。

##### 書き込み

既定では、作業ディレクトリとその下、追加の作業ディレクトリ、$TMPDIR が指す一時フォルダにだけ書ける。
allowWrite は、書ける場所を足す。
denyWrite は、書ける場所の中で、書き込みを止める。

##### 保護されたパス

保護されたパスは、allowWrite でも書けない。

- 作業ディレクトリとその上では、.claude の設定ファイルと、skills、agents、commands、hooks のフォルダ、.mcp.json などを保護する。
- 作業ディレクトリでは、シェルの起動ファイル、.gitconfig、.vscode と .idea のフォルダ、.git の中の hooks と config を保護する。
- ~/.claude の大部分と、~/.claude.json を保護する。

##### パスの基準

- / と // で始まるパスは、ファイルシステムのルートを基準にする。
- ~/ で始まるパスは、ホームディレクトリを基準にする。
- 何も付けないパスと、./ で始まるパスは、プロジェクトの設定ではプロジェクトのルートを、ユーザーの設定では ~/.claude を基準にする。

権限ルールとは、/ で始まるパスの意味が違う。

##### 設定の合わせ方

denyRead、allowRead、allowWrite、denyWrite の一覧は、読み込んだ設定ファイルのすべてから合わせる。
allowManagedReadPathsOnly を有効にすると、allowRead だけは、managed settings のものしか使わない。

#### Linux と WSL2 に固有の仕様

##### 実装

bubblewrap を使う。

##### ワイルドカード

denyRead と allowRead では、末尾の /** が効く。
ほかのワイルドカードは、パスの最初のフォルダ名より後でだけ効く。
たとえば /**/*.pem は何も止めない。

allowWrite と denyWrite では、末尾の /** だけが効く。

##### まだないパス

まだないパスへの allowWrite は効かない。
まだないファイルへの書き込みの拒否は、コマンドが動いている間、その場所に書けない置き場を作って保つ。

##### 読み取りを拒否したフォルダ

中身のない一時的なファイルシステムに置き換わる。
そこに書いた内容は、実際のディスクに残らない。

#### macOS に固有の仕様

##### 実装

Seatbelt を使う。

##### ワイルドカード

denyRead、allowRead、allowWrite、denyWrite のすべてで効く。

##### シンボリックリンク

拒否したパスがシンボリックリンクを通っているときは、実際の場所も拒否する。

### 権限ルールとサンドボックスの関係

#### OS に共通する仕様

##### 移る向きと移り先

Read の拒否は denyRead に、Edit の拒否は denyWrite に、Edit の許可は allowWrite に移る。
Read の許可と、確認のルールは、どこにも移らない。
サンドボックスの設定は、権限ルールの側には移らない。
denyRead は Read ツールを止めない。

##### パスの意味

権限ルールのパスは、移った後は、サンドボックスのパスの書き方で解釈される。
権限ルールでは作業ディレクトリの下のどの深さにも当たる、ファイル名だけの拒否は、サンドボックスでは作業ディレクトリの直下にしか当たらない。
フォルダ名の前に **/ を付けた拒否は、サンドボックスでもどの深さにも当たる。

##### 作業ディレクトリの外の読み取りの禁止

有効にすると、サンドボックスは、ホームディレクトリと、/Users、/home、/root、/Volumes、/mnt、/media、/run/media、/srv の読み取りを拒否する。
そのうえで、作業ディレクトリ、セッションの一時フォルダ、~/.claude のうちコマンドが要る部分、git の全体の設定ファイルは、読み取りを戻す。

##### 作業ディレクトリの外への書き込みの禁止

サンドボックスには何も移さない。
サンドボックスは、既定で、作業ディレクトリなどの決まった場所の外に書かせない。

##### managed settings の Read の拒否

managed settings に Read の拒否を書くと、その場所の下では、リポジトリの設定が読み書きを広げられなくなる。

#### Linux と WSL2 に固有の仕様

##### Edit の拒否のワイルドカード

末尾以外にワイルドカードを含む Edit の拒否は、denyWrite に移っても、Bash の書き込みを止めない。
たとえば、どの深さの .git フォルダの中も指す Edit の拒否は、サブフォルダの .git フォルダへの書き込みを止めない。

## アクセスの経路

経路は、Claude Code のセッションの中で、ファイルを読み、作り、変える処理を指す。
経路は、次の三つの種類に分ける。

- 組み込みの経路は、Claude Code 自身のコードが行う処理である。
- Claude 以外が決める経路は、Claude Code が動かすプログラムが行う処理のうち、中身を Claude 以外が決めたものである。
- Claude が決める経路は、Claude Code が動かすプログラムが行う処理のうち、中身を Claude が決めたものである。

VS Code の拡張機能がファイルに触れる経路は、この節には並べず、手段の節の VS Code の拡張機能への対策の段で扱う。

### 権限ルールで止める経路

- Read、Grep、LSP は、組み込みの経路で、ファイルの中身を読む。
- Glob は、組み込みの経路で、ファイルの名前を読む。
- Artifact は、組み込みの経路で、ファイルを読み、作り、変える。
- Write、EnterWorktree、ExitWorktree は、組み込みの経路で、ファイルを作り、変える。
- Edit と NotebookEdit は、組み込みの経路で、ファイルを変える。

### サンドボックスで止める経路

Bash、Monitor、PowerShell のコマンドと、そこから起動したプロセスは、Claude が決める経路で、ファイルを読み、作り、変える。

### 権限ルールでもサンドボックスでも止まらない経路

フックが動かすプログラム、ローカルの MCP サーバー、LSP サーバー、プラグインのモニター、ステータスラインと apiKeyHelper のコマンド、mod、ユーザーが ! のプロンプトで打ったコマンドは、Claude 以外が決める経路で、ファイルを読み、作り、変える。

## 手段

手段は、次の四つの段に分け、前の段の決定を前提に、後の段を決める。

### 経路のオンオフ

経路ごとに、使えるようにするか、止めるかを決める。

使えるようにする経路は、次のとおりである。

- Read
- Write
- Edit
- Bash
- フックが動かすプログラム
- ローカルの MCP サーバー

managed settings の権限の拒否にツールの名前を書いて止める経路は、次のとおりである。

- NotebookEdit
- LSP
- Artifact
- EnterWorktree
- ExitWorktree
- Monitor
- PowerShell
- Grep
- Glob

managed settings で、strictKnownMarketplaces を空の一覧にし、syncClaudeAiPlugins を無効にして、プラグインを入れられなくすることで止める経路は、次のとおりである。

- LSP サーバー
- プラグインのモニター
- mod

ステータスラインのコマンドは、managed settings で、allowManagedHooksOnly を有効にし、statusLine を定めないことで止める。

apiKeyHelper のコマンドは、Claude が書けない設定ファイルに、定めないことで止める。

ユーザーが ! のプロンプトで打ったコマンドは、使わないが、止める設定がないため、止めない。

### 経路の大まかな制限

使えるようにした経路に、守る対象によらずにかける制限を決める。

組み込みの経路と、Claude が決める経路には、ファイルに触れられる範囲を限る制限をかける。

Read、Write、Edit は、managed settings で、blockReadsOutsideWorkingDirectories と blockWritesOutsideWorkingDirectories を有効にして、作業ディレクトリの中に限る。
Bash は、managed settings で、sandbox.enabled と sandbox.failIfUnavailable を有効にし、sandbox.allowUnsandboxedCommands と sandbox.filesystem.disabled を無効にして、サンドボックスが読み書きを許す場所に限る。
Bash は、さらに、managed settings で、sandbox.enableWeakerNestedSandbox、sandbox.enableWeakerNetworkIsolation、sandbox.allowAppleEvents、sandbox.allowNestedUserNamespaces、sandbox.network.allowAllUnixSockets、sandbox.network.allowLocalBinding を無効にして、サンドボックスを弱めさせない。

組み込みの経路には、さらに、Claude Code が権限のモードごとに扱いを決める保護されたパスへの書き込みを、どのモードでも止める制限をかける。
Write と Edit は、managed settings で、disableBypassPermissionsMode と disableAutoMode を disable にし、denyInsteadOfPrompting を有効にして、そのパスに書かせない。

Claude 以外が決める経路には、動かすプログラムを、managed settings で定めたものに限る制限をかける。
managed settings に定めるプログラムは、Nix のストアに置き、Claude が中身を変えられないようにする。

フックが動かすプログラムは、managed settings で、allowManagedHooksOnly を有効にし、strictPluginOnlyCustomization に hooks を含めて、managed settings のフックに限る。

ローカルの MCP サーバーは、managed settings で、allowManagedMcpServersOnly を有効にし、allowedMcpServers に起動のコマンドと引数を載せたものに限る。

### 個別のルール

守る対象ごとに、どの設定にどのパターンを書くかを決める。

#### 大まかな制限の後に経路ができること

使えるようにした経路のそれぞれについて、どこで何をできるかを示す。

Read は、作業ディレクトリの中を読める。
作業ディレクトリの外については、公式ドキュメントは、Claude Code 自身が要るファイルを読めるままにするとし、その例として、~/.claude の下の skill、プラグイン、rule、agent、コマンドと、CLAUDE.md を挙げる。
2026-12-05 に Claude Code 2.1.336 で行った実験では、作業ディレクトリの外の次のファイルを、承認なしに読めた。

- セッションのスクラッチパッドの中のファイル
- ~/.claude/projects の下の、作業ディレクトリに対応するフォルダにある、ほかのセッションを含む会話の記録

同じ実験では、次のパスは、作業ディレクトリの外の読み取りの禁止で拒否された。

- /etc、/usr、/proc、/sys、/var、/opt、/run、/mnt、/nix の下のファイル
- /tmp の下の、スクラッチパッドの外のファイル
- ~/.claude/projects の下の、別の作業ディレクトリに対応するフォルダの下のパス

### VS Code の拡張機能への対策

VS Code の拡張機能が、ファイルを読み書きしたり、ファイルの中身を Claude に渡したりする形ごとに、止め方を決める。

## 検証

書いた設定が、意図したものを止め、意図しないものを止めないことの確かめ方と、その結果を書く。
