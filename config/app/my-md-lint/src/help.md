# my-md-lint

my-md-lint は、Markdown を検査するコマンドである。
markdownlint-cli2 と textlint を、同梱した設定で順に実行する。
検査の規約は同梱したものだけを使い、利用側の設定ファイルは読まない。
どちらかのツールが指摘を出したときは、終了コードを 1 にする。

## 使い方

引数には、検査する Markdown のファイルを、1 つ以上並べて渡す。
--help を渡すと、この使い方を表示する。
--version を渡すと、markdownlint-cli2 と textlint の版を表示する。
--rules を渡すと、同梱した設定とカスタムルールを表示する。
--packages を渡すと、同梱したパッケージの宣言を表示する。
--lock を渡すと、同梱したパッケージのロックファイルを表示する。

## 情報源

このコマンドは、 https://github.com/ryuryu333/dotfiles の config/app/my-md-lint で定めている。
どの時点のものかは、利用側の flake.lock に記録された、この入力のリビジョンで分かる。
