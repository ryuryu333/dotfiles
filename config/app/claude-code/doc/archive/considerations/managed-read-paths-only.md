# サンドボックス内の読み取り許可

## 方針

- managed settings の sandbox.filesystem.allowManagedReadPathsOnly を無効にする。
- 有効にすると、作業ディレクトリの中で済むコマンドも承認の確認に回り、自動で拒否されるためである。
  - managed settings では、作業ディレクトリの外の読み取りを禁じる permissions.blockReadsOutsideWorkingDirectories と、確認を自動で拒否する permissions.denyInsteadOfPrompting を有効にしている。
  - 公式ドキュメントによれば、allowManagedReadPathsOnly を有効にすると、読み取りの禁止はサンドボックス内のコマンドに及ばず、Claude のファイルツールだけが禁止を守る。
  - 公式ドキュメントによれば、シェルのパーサーが追えないコマンドは、作業ディレクトリの外のパスを指していなくても確認を求める。
    - この確認は、サンドボックスが禁止を担っているときは求められない。
  - 有効にしていたとき、task --help のようなコマンドが確認に回り、自動で拒否された。
    - task --help が確認に回った条件は、確かめていない。
    - 公式ドキュメントの二つの記述から、サンドボックスが禁止を担わなくなったことによると推測している。
- 無効にしても、この設定で塞ごうとした抜け道は塞がれたままである。
  - 抜け道とは、プロジェクトの設定に allowRead を書いて、サンドボックス内のコマンドが読める範囲を広げることである。
  - 公式ドキュメントによれば、blockReadsOutsideWorkingDirectories が効いている間は、リポジトリの設定にある allowRead と allowWrite は数えられない。

## 採用しない案

- allowManagedReadPathsOnly を有効のままにする。
  - 塞ごうとした抜け道はほかの設定で塞がれており、作業ディレクトリの中で済むコマンドが動かなくなる損失のほうが大きい。
- 独自のサンドボックスを作る。
  - 今の設定で抜け道は塞がれており、作る理由がない。
  - 今の設定で問題が起きたときに検討する。
