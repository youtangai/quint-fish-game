module step3 {
  // 仕様 3: 餌に「どの種類か」を付けて送る。違う種類には届かない。
  // 画面で餌をあげてから、サーバーに届くまでには時間がかかる。
  pure val FISHES = Set(1, 2, 3)    // 選べるお魚の種類
  pure val GOAL = 5                 // 育成完了までに食べる餌。ゲームでは 20。手順を短くするため 5 に縮める
  pure def min(a, b) = if (a < b) a else b

  // id は、同じ量を続けてあげた 2 回を区別するための番号。no は、何匹めの個体か
  type Request = { id: int, fish: int, no: int, n: int }

  var fish: int                     // いま育てている種類(0 は、選択画面)
  var no: int                       // 何匹めの個体か
  var fed: int                      // その個体が食べた餌
  var grown: int                    // 最後に育成完了した個体が食べた餌
  var inbox: Set[Request]           // まだ届いていない餌
  var wrong: bool                   // 別の個体にあげた餌を食べた(確かめるため)

  action init = all { fish' = 0, no' = 0, fed' = 0, grown' = 0, inbox' = Set(), wrong' = false }

  // 画面で、いま見えている個体に餌をあげる
  action tapFeed(n) = all {
    fish != 0, inbox.size() < 2,
    inbox' = inbox.union(Set({ id: if (inbox.exists(r => r.id == 1)) 2 else 1, fish: fish, no: no, n: n })),
    fish' = fish, no' = no, fed' = fed, grown' = grown, wrong' = wrong,
  }
  // サーバーに届く。受け付けられなかった餌は失われる
  action receive(r) = {
    val ok = fish != 0 and r.fish == fish
    val total = min(GOAL, fed + r.n)
    val done = ok and total >= GOAL
    all {
      inbox' = inbox.exclude(Set(r)),
      fish' = if (done) 0 else fish,
      fed' = if (done) 0 else if (ok) total else fed,
      grown' = if (done) total else grown,
      wrong' = (wrong or (ok and r.no != no)),
      no' = no,
    }
  }
  // 3 種類から 1 匹選ぶ。毎回、新しい個体として登場する
  action choose(f) = all {
    fish == 0,
    no < 4,                         // 調べる範囲を区切る: 4 匹めまで
    fish' = f, no' = no + 1, fed' = 0,
    grown' = grown, inbox' = inbox, wrong' = wrong,
  }

  action step = any {
    nondet n = Set(1, 2, 3).oneOf() tapFeed(n),
    all { inbox != Set(), nondet r = inbox.oneOf() receive(r) },
    nondet f = FISHES.oneOf() choose(f),
  }

  // 育成完了に要る量より、多くは食べない
  val notOverfed = grown <= GOAL
  // ある個体にあげた餌を、別の個体が食べない
  val rightEater = not(wrong)
  // わざと破らせて、育成完了までたどり着けることを確かめる
  val neverGrown = grown == 0
}
