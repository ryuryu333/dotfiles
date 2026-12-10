# ユーザー環境の道具の読み取りの拒否

## 目的

Linux で、Claude に、Nix のストアの外の道具を Bash から使わせない。
そのために、managed settings の権限の Read の拒否で、/usr、/opt、/init を塞いだ。

## 起きたこと

拒否を配った後のセッションでは、Bash のコマンドが、true を含めてすべて失敗した。
失敗したコマンドは、「zsh:23: no such file or directory: /proc/self/fd/3」を出し、終了コード 127 で終わった。
3 つの拒否を外して配り直したセッションでは、Bash が動いた。

## 原因

サンドボックスは、Bash のコマンドを、seccomp を掛ける補助プログラムを通して動かす。
補助プログラムは、ファイル記述子 3 で渡され、/proc/self/fd/3 として実行される。
補助プログラムは、Nix のストアの外の動的リンカーと共有ライブラリを要する、動的リンクの ELF である。
動的リンカーは、/lib64/ld-linux-x86-64.so.2 である。
共有ライブラリは、librt.so.1、libc.so.6、ld-linux-x86-64.so.2、libpthread.so.0、libdl.so.2、libm.so.6 である。
RUNPATH と RPATH は持たない。

/lib64 は、usr/lib64 を指す相対のシンボリックリンクである。
/usr の読み取りを拒否すると、サンドボックスの中の /usr は、中身のない一時的なファイルシステムに置き換わる。
そのため、動的リンカーが見えなくなり、補助プログラムの実行が ENOENT で失敗する。
失敗を報告したのは、補助プログラムを起動するシェルである。

## 調べた方法

2026-12-10 に、VS Code の拡張機能の Claude Code 2.1.341 のセッションで、3 つの拒否を外した状態で調べた。

サンドボックスの中では、PID 1 の comm が 3 で、引先頭が apply-seccomp だった。
内側のシェルに渡すコマンドは、ファイル記述子 3 を閉じる処理で始まっていた。
サンドボックスの中からは、PID 1 の実行ファイルとメモリの配置を、権限の不足で読めなかった。

補助プログラムの ELF は、サンドボックスの外から調べた。
サンドボックスの中で眠るだけのコマンドを動かし、その間に、comm が 3 のプロセスの実行ファイルに readelf を掛けた。
眠るコマンドを 3 回動かし、そのたびに別のプロセスを調べた。
3 回とも、実行ファイルは INTERP を持っていた。
動的リンカーのパスと共有ライブラリは、3 回目に調べた。

## 一部の読み取りを戻した後の検証

2026-12-10 に、3 つの拒否を保ったまま、サンドボックスの設定の allowRead で /usr/lib64 と /usr/lib/x86_64-linux-gnu の読み取りを戻し、そのセッションで試した。

### 拒否の効き方

サンドボックスの中の Bash は、コマンドを実行できた。
which git は、Nix のストアの下の git を返した。
/usr/bin/git は、絶対パスで実行すると、ファイルが見つからず、終了コード 127 で失敗した。
ls -la /usr では、lib と lib64 だけが見えた。
ls -la /usr/lib では、x86_64-linux-gnu だけが見えた。
stat -L /lib64/ld-linux-x86-64.so.2 は、動的リンカーの実体を返した。
ls -la /opt では、空のフォルダが見えた。
ls -la /init では、/dev/null と同じキャラクターデバイスが見えた。
Read ツールは、/usr の下のファイルを、権限の設定で拒否した。

### 作業に使う道具

treefmt と、その設定にある nixfmt、statix、deadnix、nixf-diagnose、markdownlint-cli2、textlint は、リポジトリのファイルを検査できた。
task --list は、タスクの一覧を表示できた。
task --dry verify は、検証 task が実行するコマンドを表示できた。
nickel export は、config/host/winget/main.ncl を YAML に書き出せた。