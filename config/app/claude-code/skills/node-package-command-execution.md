---
name: node-package-command-execution
description: Node.js のパッケージが提供するコマンドを実行するときに使用し、Nix の開発環境でのコマンドの呼び方を提供する。
---

# Node.js のパッケージのコマンドの実行

Nix の開発環境が用意した Node.js のパッケージのコマンドは、PATH にある。
そのため、コマンドは、npx を通さず、コマンド名で直接実行する。
これは、開発環境に node があるかどうかによらない。
