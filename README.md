# お魚育成ゲームで、仕様の落とし穴を探す

小さなゲームの仕様を [Quint](https://quint.sh/) のモデルにして、仕様の落とし穴を見つけては直していく演習です。

**遊ぶ:** https://youtangai.github.io/quint-fish-game/

画面の上のボタンで仕様1〜4を切り替えられます。仕様1と仕様3には、わざと仕様の落とし穴を残してあります。

## 仕様1〜4

| 仕様 | 決めたこと | 守られてほしいこと（不変条件） | 結果 |
|---|---|---|---|
| [仕様1](quint/step1.qnt) | 最初の仕様 | 20を超えて食べない（`notOverfed`） | ❌ 破れる |
| [仕様2](quint/step2.qnt) | 余った餌は失われる | `notOverfed` | ✅ 破れない |
| [仕様3](quint/step3.qnt) | 餌は最初に40個 | 持っている餌がマイナスにならない（`notNegative`） | ❌ 破れる |
| [仕様4](quint/step4.qnt) | 持っている数より多くはあげられない | `notOverfed` と `notNegative` | ✅ 破れない |

### 仕様1：最初の仕様

- 3種類のお魚から1匹選ぶ。選ぶと、毎回新しい個体が登場する
- 餌は1回に3つまであげられる
- 餌を20食べると育成完了。すぐ選択画面に移る
- 同じ種類を何度選んでもよい

**見つかった仕様の落とし穴:** 19まで食べたお魚に餌を2つあげると、21食べてしまいます。必要以上に餌をあげた場合にどうするかを、書いていませんでした。

### 仕様2：余った餌は失われる

仕様1に、次の決まりを足しました。

- 食べるのは育成完了まで。余った餌は失われる

**結果:** 起こりうる状態をすべて調べて、20を超えて食べることは無くなりました。

### 仕様3：餌は最初に40個

「餌は初期40個で、そこからあげるゲームにしよう」という仕様変更を入れました。

- 餌は最初に40個持っていて、あげるたびに減る

**見つかった仕様の落とし穴:** 残り1個のときに餌を3つあげると、持っている餌が-2個になります。餌が足りないときにどうするかを、書いていませんでした。

### 仕様4：持っている数より多くはあげられない（完成）

仕様3に、次の決まりを足しました。

- 持っている数より多くは、餌をあげられない
- 餌を使い切ったら、ゲーム終了（ゲームの画面だけの決まりで、モデルには書いていません）

**結果:** 起こりうる状態をすべて調べて、`notOverfed` も `notNegative` も破れませんでした。

## モデルの動かし方

Node.js が必要です。`verify` には Java も必要です。

```sh
# 壊す（手順をランダムに試す）
npx @informalsystems/quint@0.35.0 run quint/step1.qnt --invariant=notOverfed
npx @informalsystems/quint@0.35.0 run quint/step3.qnt --invariant=notNegative

# 確かめる（起こりうる状態をすべて調べる）
npx @informalsystems/quint@0.35.0 verify quint/step2.qnt --invariant=notOverfed --backend=tlc
npx @informalsystems/quint@0.35.0 verify quint/step4.qnt --invariant=notOverfed --backend=tlc
npx @informalsystems/quint@0.35.0 verify quint/step4.qnt --invariant=notNegative --backend=tlc
```

`run` はランダムに試すので、出てくる手順は毎回変わります。壊れたときは最後に `[violation]`、壊れなかったときは `[ok]` と出ます。
