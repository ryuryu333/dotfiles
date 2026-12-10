---
name: nix-conventions
description: Nix のコードを書くときや見直すときに使用し、Nix のコードの規約を提供する。
---

# Nix のコードの規約

## 名前の書き方

変数、関数、引数、属性の名前は、lowerCamelCase で書く。
パッケージの属性名は、lowerCamelCase にせず、pname と同じにする。
設定値のように外部に渡すものの名前は、渡す先が決めた名前のとおりに書く。
ファイルとフォルダの名前は、kebab-case で書く。
