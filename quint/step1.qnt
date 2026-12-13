module step1 {
  // 仕様 1: 3 種類から 1 匹選び、餌(1 回に 3 つまで)を 20 食べると育成完了。すぐ選択画面に移る。
  pure val FISHES = Set(1, 2, 3)    // 選べるお魚の種類
  pure val GOAL = 20                // 育成完了までに食べる餌

  var fish: int                     // いま育てている種類(0 は、選択画面)
  var fed: int                      // いまの個体が食べた餌。次を選ぶと 0 に戻る

  action init = all { fish' = 0, fed' = 0 }

  // 3 種類から 1 匹選ぶ。毎回、新しい個体として登場する
  action choose(f) = all {
    fish == 0,
    fish' = f, fed' = 0,
  }
  // 餌をあげる。育成完了したら、すぐ選択画面に移る
  action feed(n) = all {
    fish != 0,
    fed' = fed + n,
    fish' = if (fed + n >= GOAL) 0 else fish,
  }

  action step = any {
    nondet f = FISHES.oneOf() choose(f),
    nondet n = Set(1, 2, 3).oneOf() feed(n),
  }

  // 育成完了に要る量より、多くは食べない
  val notOverfed = fed <= GOAL
  // わざと破らせて、育成完了までたどり着けることを確かめる
  val neverGrown = fed < GOAL
}
