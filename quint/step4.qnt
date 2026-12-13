module step4 {
  // 仕様 4: 餌に「何匹めか」を付けて送る。あげた魚がもういなければ、エラーにする。
  pure val FISHES = Set(1, 2, 3)    // 選べるお魚の種類
  pure val GOAL = 20                // 育成完了までに食べる餌
  pure def min(a, b) = if (a < b) a else b

  // まだ届いていない餌。no は何匹めにあげたか、n は餌の数
  // id は、同じ数を続けてあげた 2 回を区別するための番号
  type Request = { id: int, no: int, n: int }

  var fish: int                     // いま育てている種類(0 は、選択画面)
  var no: int                       // 何匹めの個体か
  var fed: int                      // その個体が食べた餌
  var grown: int                    // 最後に育成完了した個体が食べた餌
  var inbox: Set[Request]           // まだ届いていない餌
  var result: str                   // 最後に届いた餌がどうなったか

  action init = all { fish' = 0, no' = 0, fed' = 0, grown' = 0, inbox' = Set(), result' = "まだ届いていない" }

  // 3 種類から 1 匹選ぶ。毎回、新しい個体として登場する
  action choose(f) = all {
    fish == 0,
    no < 4,                         // 調べる範囲を区切る: 4 匹めまで
    fish' = f, no' = no + 1, fed' = 0,
    grown' = grown, inbox' = inbox, result' = result,
  }
  // 画面で餌をあげる。まだ届いていない
  action tapFeed(n) = all {
    fish != 0,
    inbox.size() < 2,               // 調べる範囲を区切る: 届いていない餌は 2 つまで
    inbox' = inbox.union(Set({ id: if (inbox.exists(r => r.id == 1)) 2 else 1, no: no, n: n })),
    fish' = fish, no' = no, fed' = fed, grown' = grown, result' = result,
  }
  // 餌がサーバーに届く
  action receive(r) = {
    val error = fish == 0 or r.no != no  // 魚が選ばれていないか、あげた魚ではない
    val eats = fish != 0 and not(error)
    val total = min(GOAL, fed + r.n)
    val done = eats and total >= GOAL
    all {
      inbox' = inbox.exclude(Set(r)),
      fish' = if (done) 0 else fish,
      fed' = if (done) 0 else if (eats) total else fed,
      grown' = if (done) total else grown,
      result' = if (error) "エラー"
        else if (fish == 0) "食べる魚がいない"
        else if (r.no != no) "別の魚が食べた"
        else "あげた魚が食べた",
      no' = no,
    }
  }

  action step = any {
    nondet f = FISHES.oneOf() choose(f),
    nondet n = Set(1, 2, 3).oneOf() tapFeed(n),
    all { inbox != Set(), nondet r = inbox.oneOf() receive(r) },
  }

  // 育成完了に要る量より、多くは食べない
  val notOverfed = grown <= GOAL
  // 届いた餌は、あげた魚が食べるか、エラーになる
  val rightEater = result != "食べる魚がいない" and result != "別の魚が食べた"
  // わざと破らせて、育成完了までたどり着けることを確かめる
  val neverGrown = grown == 0
}
