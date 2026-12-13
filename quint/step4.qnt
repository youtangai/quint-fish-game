module step4 {
  // 仕様 4: 持っている数より多くは、餌をあげられない。
  pure val FISHES = Set(1, 2, 3)    // 選べるお魚の種類
  pure val GOAL = 20                // 育成完了までに食べる餌
  pure val FOOD = 40                // 最初に持っている餌
  pure def min(a, b) = if (a < b) a else b

  var fish: int                     // いま育てている種類(0 は、選択画面)
  var fed: int                      // いまの個体が食べた餌。次を選ぶと 0 に戻る
  var food: int                     // 持っている餌

  action init = all { fish' = 0, fed' = 0, food' = FOOD }

  // 3 種類から 1 匹選ぶ。毎回、新しい個体として登場する
  action choose(f) = all {
    fish == 0,
    fish' = f, fed' = 0, food' = food,
  }
  // 餌をあげる。育成完了したら、すぐ選択画面に移る
  action feed(n) = all {
    fish != 0,
    n <= food,
    fed' = min(GOAL, fed + n),
    fish' = if (fed + n >= GOAL) 0 else fish,
    food' = food - n,
  }

  action step = any {
    nondet f = FISHES.oneOf() choose(f),
    nondet n = Set(1, 2, 3).oneOf() feed(n),
  }

  // 育成完了に要る量より、多くは食べない
  val notOverfed = fed <= GOAL
  // 持っている餌は、マイナスにならない
  val notNegative = food >= 0
}
