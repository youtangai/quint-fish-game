# お魚育成ゲームで、仕様の穴を探す

小さなゲームの仕様を [Quint](https://quint.sh/) のモデルにして、穴を見つけては直していく演習です。

- 遊ぶ: https://youtangai.github.io/quint-fish-game/
- `index.html`: 仕様1〜4を切り替えて遊べるゲーム
- `quint/`: 各仕様のモデル（`step2_delay.qnt` は、仕様2に通信の時間を足したもの）

## 動かし方

Node.js が必要です。`verify` には Java も必要です。

```sh
# 壊す（手順をランダムに試す）
npx @informalsystems/quint@0.35.0 run quint/step1.qnt --invariant=notOverfed
npx @informalsystems/quint@0.35.0 run quint/step2_delay.qnt --invariant=rightEater
npx @informalsystems/quint@0.35.0 run quint/step3.qnt --invariant=rightEater

# 確かめる（モデルの範囲で、起こりうる状態をすべて調べる）
npx @informalsystems/quint@0.35.0 verify quint/step4.qnt --invariant=rightEater --backend=tlc
```

ゲームでは餌を20食べると育成完了ですが、モデルでは手順を短くするため5に縮めています。通信の時間を足したモデルは、4匹めまで、届いていない餌は2つまでの範囲で調べています。
