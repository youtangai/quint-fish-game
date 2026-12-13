module step2 {
  // 仕様 2: 食べるのは、育成完了まで。余った餌は失われる。
  pure val FISHES = Set(1, 2, 3)    // 選べるお魚の種類
  pure val GOAL = 5                 // 育成完了までに食べる餌。ゲームでは 20。手順を短くするため 5 に縮める
  pure def min(a, b) = if (a < b) a else b

  var fish: int                     // いま育てている種類(0 は、選択画面)
  var fed: int                      // その個体が食べた餌
  var grown: int                    // 最後に育成完了した個体が食べた餌

  action init = all { fish' = 0, fed' = 0, grown' = 0 }

  // 3 種類から 1 匹選ぶ。毎回、新しい個体として登場する
  action choose(f) = all {
    fish == 0,
    fish' = f, fed' = 0, grown' = grown,
  }
  // 餌をあげる。育成完了したら、すぐ選択画面に移る
  action feed(n) = {
    val total = min(GOAL, fed + n)
    all {
      fish != 0,
      fish' = if (total >= GOAL) 0 else fish,
      fed' = if (total >= GOAL) 0 else total,
      grown' = if (total >= GOAL) total else grown,
    }
  }

  action step = any {
    nondet f = FISHES.oneOf() choose(f),
    nondet n = Set(1, 2, 3).oneOf() feed(n),
  }

  // 育成完了に要る量より、多くは食べない
  val notOverfed = grown <= GOAL
  // わざと破らせて、育成完了までたどり着けることを確かめる
  val neverGrown = grown == 0
}
