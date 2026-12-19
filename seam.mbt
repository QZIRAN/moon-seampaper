///|
/// Result for a single straight trim line in global artwork coordinates.
#derive(Eq, Debug)
pub(all) enum Decision {
  Cut(Int32)
  Blocked
  InvalidInput
}

///|
/// Select the integer nearest the exact midpoint of [lo, hi], preferring
/// smaller coordinates on ties. Protected ranges include both endpoints.
/// All coordinates must be in 0..=1_000_000_000 in one common unit.
pub fn choose_cut(
  lo : Int32,
  hi : Int32,
  marks : Array[(Int32, Int32)],
) -> Decision {
  if lo < 0 || hi < lo || hi > 1_000_000_000 {
    return InvalidInput
  }
  let spans = marks.copy()
  for span in spans {
    let (a, b) = span
    if a < 0 || b < a || b > 1_000_000_000 {
      return InvalidInput
    }
  }
  spans.sort_by_key(fn(span) { span.0 })
  // Before each span, [cursor, a) is free. After the midpoint, the
  // first free coordinate beats every later one.
  let mid = lo + (hi - lo) / 2
  let mut cursor = lo
  let mut left = None
  for span in spans {
    let (a, b) = span
    if a > hi {
      break
    }
    if cursor < a {
      if cursor > mid {
        break
      }
      if mid < a {
        return Cut(mid)
      }
      left = Some(a - 1)
    }
    if b >= cursor {
      cursor = b + 1
    }
  }
  if cursor <= mid {
    return Cut(mid)
  }
  match left {
    None => if cursor <= hi { Cut(cursor) } else { Blocked }
    Some(x) =>
      if cursor > hi || x - lo >= hi - cursor {
        Cut(x)
      } else {
        Cut(cursor)
      }
  }
}
