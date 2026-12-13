# お魚育成ゲームで、仕様の穴を探す

小さなゲームの仕様を [Quint](https://quint.sh/) のモデルにして、穴を見つけては直していく演習です。

- 遊ぶ: https://youtangai.github.io/quint-fish-game/
- `index.html`: 仕様1〜5を切り替えて遊べるゲーム
- `quint/`: 仕様1〜5のモデル

## 動かし方

Node.js が必要です。`verify` には Java も必要です。

```sh
# 壊す（手順をランダムに試す）
npx @informalsystems/quint@0.35.0 run quint/step1.qnt --invariant=notOverfed
npx @informalsystems/quint@0.35.0 run quint/step3.qnt --invariant=rightEater
npx @informalsystems/quint@0.35.0 run quint/step4.qnt --invariant=rightEater

# 確かめる（モデルの範囲で、起こりうる状態をすべて調べる）
npx @informalsystems/quint@0.35.0 verify quint/step2.qnt --invariant=notOverfed --backend=tlc
npx @informalsystems/quint@0.35.0 verify quint/step5.qnt --invariant=rightEater --backend=tlc
```

仕様3〜5のモデルは、4匹めまで、届いていない餌は2つまでの範囲で調べています。
