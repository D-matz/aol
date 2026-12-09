import gleam/dict.{type Dict}
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn main() {
  // if exactly two traces connected, must connect them
  // otherwise idk
  input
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
}

fn count(grid) {
  echo grid
}

fn solve(grid: Dict(Point, Square)) {
  dict.fold(from: Ok(grid), over: grid, with: fn(acc, pt, value) {
    case value {
      DamagedTrace -> {
        let left = grid |> dict.get(Point(pt.x - 1, pt.y))
        let right = grid |> dict.get(Point(pt.x + 1, pt.y))
        let down = grid |> dict.get(Point(pt.x, pt.y + 1))
        let up = grid |> dict.get(Point(pt.x, pt.y - 1))
        idk check 2 connected?
        acc
      }
      _ -> acc
    }
  })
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
