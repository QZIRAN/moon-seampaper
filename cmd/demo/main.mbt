///|
fn main {
  // 0.1 mm ticks. A registration mark crosses the center of a 10 mm overlap.
  match @seampaper.choose_cut(1900, 2000, [(1940, 1960)]) {
    Cut(x) => println("Trim at x = \{x} ticks (0.1 mm each)")
    Blocked => println("No safe line")
    InvalidInput => println("Check the coordinates")
  }
}
