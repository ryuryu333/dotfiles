# dotfiles

マシン設定、ユーザー環境、Claude Code の設定、GCP などを、宣言的に管理するリポジトリである。

## 構成

リポジトリは、扱う対象ごとにフォルダを分けている。
config は、マシンの状態を管理する。
infra は、GitHub と GCP の状態を管理する。
telemetry は、Claude Code のテレメトリーを扱う作業場所である。
dev は、このリポジトリで作業するための道具と検査を置く。

config は、さらに 3 つのフォルダに分かれる。
config/host は、WSL、macOS、Windows のシステム環境を管理する。
config/user は、ユーザー環境を管理する。
config/app は、アプリごとの設定を管理する。

## 手動操作が必要なこと

Nix をインストールする。
インストーラは、[NixOS/nix-installer](https://github.com/NixOS/nix-installer) を前提とする。
環境の適用と更新は、`task` コマンドで行う。

Claude Code のテレメトリーのデータベースは、初回のみ作成する。

Docker のインストールとルートレス化は、手動で行う。
手順は、config/app/docker/README.md にある。
Docker を使うためのそれ以外の設定は、Nix で管理する。
