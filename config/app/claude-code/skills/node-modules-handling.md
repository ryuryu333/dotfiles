---
name: node-modules-handling
description: node_modules の中のものを読むか消すときや、パッケージの版を確かめるときや、モジュールが見つからないときに使用し、Nix の開発環境が作る node_modules の扱いを提供する。
---

# node_modules の扱い

## node_modules の中身

node_modules は、Nix の開発環境が作るフォルダである。
道具は、設定ファイルが import するパッケージを、node_modules から解決する。
node_modules の中のパッケージは、Nix のストアへのリンクであり、ストアの中身として扱う。
道具が実行のときに node_modules の中に作るキャッシュは、ストアへのリンクではないため、消してよい。

## パッケージの版と依存

パッケージの版と、依存の依存は、package-lock.json で確かめる。

## 見つからないモジュール

モジュールが見つからないときは、そのモジュールが package-lock.json に載っているかを確かめる。
載っていれば、原因は Nix の開発環境の構築にあるとして扱う。
