# GitHub

Nickel で GitHub の構成を定義し、Terraform JSON を生成して管理する。

## ディレクトリ構成

各ディレクトリとファイルの役割は、次のとおりである。

- src/data: リポジトリ設定などの入力値の管理
- src/schema: 構造と制約の定義
- src/schema/user_input: data での入力の構造と制約
- src/schema/resource: 生成するリソースの構造と制約
- src/schema/tf_json.ncl: Terraform JSON 全体の構造と制約
- src/lib: リソース構築などの関数
- src/util: Utility 関数
- src/main.ncl: data と lib からの設定ファイルの構築
- terraform: Terraform JSON の配置場所

## 設定の流れ

src/data で、管理対象と共通設定を定義する。
次に、task 経由で Terraform 設定ファイルを作成する。
最後に、task 経由で Terraform を実行する。

## 設定項目の追加

src/schema/resource を編集し、リソースごと、項目ごとに構造と制約を定義する。
定義する構造と制約は、型、値の制限、必須と任意の別、初期値である。
型の例は、String、Number、Array である。
値の制限の例は、特定の文字列だけを許すことである。
次に、src/data を編集する。
入力形式が変わる場合は、src/schema/user_input や src/lib も更新する。
