# dotfiles

マシン設定、ユーザー環境、Claude Code の設定、GCP などを、宣言的に管理するリポジトリである。

## 構成

リポジトリは、扱う対象ごとにフォルダを分けている。

- config: マシンの状態
- infra: GitHub と GCP の状態
- telemetry: Claude Code のテレメトリーを扱う作業場所
- dev: このリポジトリで作業するための道具と検査

config は、さらに次のフォルダに分かれる。

- config/host: WSL、macOS、Windows のシステム環境
- config/user: ユーザー環境
- config/app: アプリごとの設定

## 手動操作が必要なこと

Nix をインストールする。
インストーラは、[NixOS/nix-installer](https://github.com/NixOS/nix-installer) を前提とする。
環境の適用と更新は、`task` コマンドで行う。
初回の環境の適用のみ、専用のタスクを用いる。

Claude Code のテレメトリーのデータベースは、初回のみ作成する。

Docker のインストールとルートレス化は、手動で行う。
手順は、config/app/docker/README.md にある。
Docker を使うためのそれ以外の設定は、Nix で管理する。
