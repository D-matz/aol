import gleam/dict
import gleam/io
import gleam/list
import gleam/string

pub fn main() {
  let chars = input |> string.to_graphemes |> list.map(to_letter)
  echo go_to_next(currently: R, travel: chars, total: 0)
}

fn to_letter(s: String) {
  case s {
    "r" -> R
    "o" -> O
    "y" -> Y
    "g" -> G
    "b" -> B
    "v" -> V
    _ -> panic
  }
}

type Letter {
  R
  O
  Y
  G
  B
  V
}

fn go_to_next(
  currently on: Letter,
  travel to: List(Letter),
  total distance: Int,
) {
  case to {
    [] -> distance
    [next, ..rest] -> {
      let move = case on, next {
        R, R -> 6
        R, O -> 1
        R, Y -> 2
        R, G -> 3
        R, B -> 4
        R, V -> 5
        O, R -> 5
        O, O -> 6
        O, Y -> 1
        O, G -> 2
        O, B -> 3
        O, V -> 4
        Y, R -> 4
        Y, O -> 5
        Y, Y -> 6
        Y, G -> 1
        Y, B -> 2
        Y, V -> 3
        G, R -> 3
        G, O -> 4
        G, Y -> 5
        G, G -> 6
        G, B -> 1
        G, V -> 2
        B, R -> 2
        B, O -> 3
        B, Y -> 4
        B, G -> 5
        B, B -> 6
        B, V -> 1
        V, R -> 1
        V, O -> 2
        V, Y -> 3
        V, G -> 4
        V, B -> 5
        V, V -> 6
      }
      go_to_next(currently: next, travel: rest, total: distance + move)
    }
  }
}

const input = "roygbv"
// const input = "vbgyor"
// const input = "vvvvvv"
