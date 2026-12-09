import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn main() {
  // if exactly two traces Connected, must connect them
  // otherwise idk
  input_c
  |> string.split("\n")
  |> list.map(string.to_graphemes)
  |> list.index_fold(
    from: dict.new(),
    with: fn(outer_acc, row: List(String), y: Int) {
      list.index_fold(
        from: outer_acc,
        over: row,
        with: fn(inner_acc, char, x: Int) {
          let char = case char {
            "#" -> Obstructed
            "-" -> LeftRight
            "|" -> UpDown
            "7" -> LeftDown
            "F" -> RightDown
            "J" -> LeftUp
            "L" -> RightUp
            "." -> DamagedTrace
            _ -> panic
          }
          inner_acc |> dict.insert(Point(x:, y:), char)
        },
      )
    },
  )
  |> solve
  |> count
  |> echo
}

fn count(grid: Dict(Point, Square)) {
  //io.println("count")
  //print(grid)
  let assert Ok(max_x) =
    grid
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(a.0.x, b.0.x) })
    |> list.reverse
    |> list.first
  let assert Ok(max_y) =
    grid
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(a.0.y, b.0.y) })
    |> list.reverse
    |> list.first
  int.range(from: 0, to: max_y.0.y + 1, with: 0, run: fn(outer_acc, y) {
    int.range(from: 0, to: max_x.0.x + 1, with: outer_acc, run: fn(inner_acc, x) {
      let assert Ok(v) = grid |> dict.get(Point(x:, y:))
      let position_factor = 1 + y + { 1000 * x}
      inner_acc + { position_factor * value(v)}
    })
  })
}

fn value(v: Square) -> Int {
  case v {
    Obstructed -> 0
    LeftRight -> 3
    UpDown -> 2
    LeftDown -> 7
    RightDown -> 5
    LeftUp -> 13
    RightUp -> 11
    DamagedTrace -> 0
  }
}

fn print(grid: Dict(Point, Square)) {
  io.println("grid:")
  let assert Ok(max_x) =
    grid
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(a.0.x, b.0.x) })
    |> list.reverse
    |> list.first
  let assert Ok(max_y) =
    grid
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(a.0.y, b.0.y) })
    |> list.reverse
    |> list.first
  int.range(from: 0, to: max_y.0.y + 1, with: Nil, run: fn(_acc, y) {
    int.range(from: 0, to: max_x.0.x + 1, with: Nil, run: fn(_acc, x) {
      let assert Ok(v) = grid |> dict.get(Point(x:, y:))
      v |> to_letter |> io.print
    })
    io.println("")
  })
}

fn to_letter(x: Square) {
  case x {
    Obstructed -> "#"
    LeftRight -> "-"
    UpDown -> "|"
    LeftDown -> "7"
    RightDown -> "F"
    LeftUp -> "J"
    RightUp -> "L"
    DamagedTrace -> "."
  }
}

fn solve(grid: Dict(Point, Square)) {
  // print(grid)
  // Error(grid) meaning we found at least one damaged trace to replace
  // so we might not be done and need to recurse and fold again
  let grid =
    dict.fold(from: Ok(grid), over: grid, with: fn(acc, pt, value) {
      case value {
        DamagedTrace -> {
          let left = grid |> dict.get(Point(pt.x - 1, pt.y))
          let right = grid |> dict.get(Point(pt.x + 1, pt.y))
          let below = grid |> dict.get(Point(pt.x, pt.y + 1))
          let above = grid |> dict.get(Point(pt.x, pt.y - 1))
          // so if exactly two are Connected to this, clearly should connect them
          // or, if only *could* be Connected to some two adj squares
          // for example corner obviously
          // or if Connected to left and definitely not to top/right, must be LeftUp
          let left_connected = case left {
            Error(_) -> Nope
            Ok(v) ->
              case v {
                LeftRight | RightDown | RightUp -> Connected
                DamagedTrace -> Maybe
                _ -> Nope
              }
          }
          let right_connected = case right {
            Error(_) -> Nope
            Ok(v) ->
              case v {
                LeftRight | LeftDown | LeftUp -> Connected
                DamagedTrace -> Maybe
                _ -> Nope
              }
          }
          let below_connected = case below {
            Error(_) -> Nope
            Ok(v) ->
              case v {
                LeftUp | RightUp | UpDown -> Connected
                DamagedTrace -> Maybe
                _ -> Nope
              }
          }
          let above_connected = case above {
            Error(_) -> Nope
            Ok(v) ->
              case v {
                LeftDown | RightDown | UpDown -> Connected
                DamagedTrace -> Maybe
                _ -> Nope
              }
          }
          let this_square = case
            left_connected,
            right_connected,
            below_connected,
            above_connected
          {
            // if two adj connected, then obviously ok connect to those two
            Connected, Connected, _, _ -> LeftRight
            Connected, _, Connected, _ -> LeftDown
            Connected, _, _, Connected -> LeftUp
            _, Connected, Connected, _ -> RightDown
            _, Connected, _, Connected -> RightUp
            _, _, Connected, Connected -> UpDown
            // if only two adj COULD be connected, then those two
            _, _, Nope, Nope -> LeftRight
            _, Nope, _, Nope -> LeftDown
            _, Nope, Nope, _ -> LeftUp
            Nope, _, _, Nope -> RightDown
            Nope, _, Nope, _ -> RightUp
            Nope, Nope, _, _ -> UpDown
            // if one adj is connected and only one other could be connected, then those two
            // Connected, Maybe, Nope, Nope | Maybe, Connected, Nope, Nope ->
            //   LeftRight
            // Nope, Maybe, Connected, Nope | Nope, Connected, Maybe, Nope ->
            //   LeftDown
            //   Nope, Nope, Connected, Nope | Nope, Connected, Maybe, Nope ->
            //     LeftDown
            _, _, _, _ -> DamagedTrace
          }
          case this_square {
            DamagedTrace -> acc
            _ -> {
              let acc =
                case acc {
                  Ok(acc) -> acc
                  Error(acc) -> acc
                }
                |> dict.insert(pt, this_square)
              Error(acc)
            }
          }
        }
        _ -> acc
      }
    })
  case grid {
    Ok(grid) -> grid
    Error(grid) -> solve(grid)
  }
}

type Adj {
  Connected
  Nope
  Maybe
}

type Point {
  Point(x: Int, y: Int)
}

type Square {
  Obstructed
  LeftRight
  UpDown
  LeftDown
  RightDown
  LeftUp
  RightUp
  DamagedTrace
}

const input =
  "...#..
......
F...F.
L..7..
......
...#.."

const input_b =
  "..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
.........."
