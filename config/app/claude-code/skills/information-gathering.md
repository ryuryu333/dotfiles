---
name: information-gathering
description: ネットから情報を集めるときに使用し、使う道具と、取得先の選び方と、取得先が許可されていないときの対処を提供する。
---

# ネットから情報を集める

## 道具

- ネットの情報は、WebFetch で取得する。

## 取得先

- WebFetch で取得できるドメインは、許可リストに載ったものに限られる。
- 許可リストには、github.com と raw.githubusercontent.com が載っている。
- 情報が GitHub にあるときは、GitHub から取得する。

## 許可されていない取得先

- 情報が GitHub になく、許可リストにないドメインにしかないときは、そのドメインを許可リストに加えるよう、user に求める。
