# 関数の書き方の事例集

## 11. 公開する関数の戻り値の型に、非公開の型の名前を使った

### 背景

TypeScript のモジュールが、記事の公開日と更新日を作る関数を公開していた。
テストは、この関数の戻り値の型を、記事のメタデータの型から公開日と更新日の欄を取り出した型か null として示していた。
戻り値の型には、モジュールの中だけで定義した非公開の型の名前を使っていた。
この非公開の型の名前は、モジュールの中のほかの 2 か所でも使っていた。
戻り値の型はテストの型と一致しており、型検査とテストは通っていた。

### レビュー前

```ts
type ArticleDays = Pick<
  articleMetadata.ArticleMetadata,
  "publishedDay" | "updatedDay"
>;

export const fromGitHistory = (path: string): ArticleDays | null =>
```

### レビュー後

```ts
type ArticleDays = Pick<
  articleMetadata.ArticleMetadata,
  "publishedDay" | "updatedDay"
>;

export const fromGitHistory = (
  path: string,
): Pick<
  articleMetadata.ArticleMetadata,
  "publishedDay" | "updatedDay"
> | null =>
```

### 指摘理由

公開する関数の宣言は、呼び手との契約である。
戻り値の型は、契約のうち、呼び手が何を受け取るかを表す部分である。
非公開の型の名前は、モジュールの中の知識である。
レビュー前の宣言は、契約を、モジュールの中の知識に依存させていた。
そのため、呼び手は、何が返るかを知るのに、モジュールの中を読む必要があった。
この事例の型検査が確かめていたのは、宣言の型がテストの型と一致することである。
呼び手が宣言だけで何が返るかを知ることができるかは、型検査では確かめられない。
レビュー後の宣言は、テストで示した形の型を直接持ち、呼び手は宣言だけで何が返るかを知ることができる。
非公開の型の名前は、モジュールの中の 2 か所にだけ残り、モジュールの中の知識にとどまる。
