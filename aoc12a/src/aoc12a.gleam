import gleam/dict.{type Dict}
import gleam/io
import gleam/list
import gleam/string
import simplifile

pub fn main() {
  let assert Ok(in) = simplifile.read("input.txt")
  let rooms =
    in
    |> string.split("\n\n\n")
    |> list.fold(from: dict.new(), with: fn(acc, room) {
      let assert [name, recursive, mundane] = room |> string.split("\n\n")
      let assert [_, name, _] = name |> string.split("\"")
      let mundane =
        mundane
        |> parse_grid(fn(char) {
          case char {
            "." -> Empty
            "#" -> Wall
            _ -> panic
          }
        })
        |> Mundane
      let recursive =
        recursive
        |> parse_grid(fn(char) { char })
        |> Recursive
      acc |> dict.insert(name, Room(mundane:, recursive:))
    })
  todo
}

fn parse_grid(lines, point_fn) {
  lines
  |> string.split("\n")
  |> list.map(string.to_graphemes)
  |> list.index_fold(from: dict.new(), with: fn(outer_acc, row, y) {
    list.index_fold(from: outer_acc, over: row, with: fn(inner_acc, char, x) {
      inner_acc |> dict.insert(Point(x:, y:), point_fn(char))
    })
  })
}

type Point {
  Point(x: Int, y: Int)
}

type Square {
  Wall
  Empty
}

type Mundane {
  Mundane(grid: Dict(Point, Square))
}

// dict of string -> Room
type Recursive {
  Recursive(grid: Dict(Point, String))
}

type Room {
  Room(mundane: Mundane, recursive: Recursive)
}
