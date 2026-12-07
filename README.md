# dotfiles

マシン設定、ユーザー環境、Claude Code の設定、GCP などを、宣言的に管理するリポジトリである。

## 構成

- config: マシンの状態
  - host: WSL、macOS、Windows のシステム環境
  - user: ユーザー環境
  - app: アプリごとの設定

- infra: GitHub と GCP の状態

- telemetry: Claude Code のテレメトリーを扱う作業場所

## 手動操作が必要なこと

Nix をインストールする。
インストーラは、[NixOS/nix-installer](https://github.com/NixOS/nix-installer) を前提とする。
環境の適用と更新は、`task` コマンドで行う。
macOS では、初回の環境の適用のみ、専用のタスクを用いる。

Claude Code のテレメトリーのデータベースは、初回のみ作成する。
