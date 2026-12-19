///|
test "mark, fully blocked, invalid, and extreme coordinates" {
  assert_eq(@seampaper.choose_cut(1900, 2000, [(1940, 1960)]), Cut(1939))
  assert_eq(@seampaper.choose_cut(3, 6, [(5, 9), (0, 4)]), Blocked)
  assert_eq(@seampaper.choose_cut(1, 1, []), Cut(1))
  assert_eq(@seampaper.choose_cut(4, 3, []), InvalidInput)
  assert_eq(@seampaper.choose_cut(0, 10, [(0, 10), (8, 7)]), InvalidInput)
  assert_eq(@seampaper.choose_cut(-1, 5, []), InvalidInput)
  assert_eq(@seampaper.choose_cut(0, 1_000_000_001, []), InvalidInput)
  assert_eq(
    @seampaper.choose_cut(999_999_999, 1_000_000_000, [(0, 999_999_999)]),
    Cut(1_000_000_000),
  )
}

///|
/// Independent small-domain oracle. Score every allowed tick by doubling
/// the distance to the true midpoint, without sorting or merging spans.
fn enumerate(
  lo : Int32,
  hi : Int32,
  spans : Array[(Int32, Int32)],
) -> @seampaper.Decision {
  let mut best = @seampaper.Blocked
  let mut score = 100
  for x in lo..<(hi + 1) {
    let mut safe = true
    for span in spans {
      if span.0 <= x && x <= span.1 {
        safe = false
      }
    }
    let delta = 2 * x - lo - hi
    let distance = if delta < 0 { -delta } else { delta }
    if safe && distance < score {
      best = Cut(x)
      score = distance
    }
  }
  best
}

///|
test "each window against each ordered pair of closed spans on 0..7" {
  let ranges = []
  for a in 0..<8 {
    for b in a..<8 {
      ranges.push((a, b))
    }
  }
  let mut count = 0
  for window in ranges {
    for first in ranges {
      for second in ranges {
        let spans = [first, second]
        let actual = @seampaper.choose_cut(window.0, window.1, spans)
        assert_eq(actual, enumerate(window.0, window.1, spans))
        assert_eq(spans[0], first)
        count = count + 1
      }
    }
  }
  assert_eq(count, 46656)
}
