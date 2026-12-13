# Claude の作業

## フォルダ

config/app にフォルダを持つアプリの設定は、そのフォルダにある。
config/host と config/user は、config/app が集めた設定を、配布先ごとに取り込む。
そのため、config/app にフォルダを持つアプリの設定を探すときは、config/host と config/user を見なくてよい。
config/host と config/user にも、設定を持たずにパッケージを入れるだけの記述がある。
config/host/winget は、config/app を取り込まず、Windows のパッケージを単独で定める。

Claude Code の設定と Claude への指示は、config/app/claude-code にある。
何がどこにあるかは、同じフォルダの CLAUDE.md にある。

telemetry では、Claude Code のテレメトリーを入れた DB にクエリを実行する。
DB を使った調査と振り返りの記録は、telemetry/doc にある。
DB を調べるときの知見は、telemetry/doc/knowledge にある。

## アーカイブ

archive という名前のフォルダには、書いた当時の記録を置く。
明示的な指示がない限り、archive の中は読まない。
archive の中は保守しない。
そのため、archive の中身は、いまの構成とも、中身どうしとも、整合するとは限らない。
archive の中身は、いまの判断の根拠に使わない。

## 検証

ファイルを変えたら、task verify で整形とリントを行う。
task check は、サンドボックスの中では動かない。

## git の差分

config/app/vscode の下の credentials フォルダにある追跡済みのファイルは、削除として出る。
この削除は、変更として扱わない。

@README.md
