import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

type Line {
  Line(line: Dict(Int, Letter), size: Int)
}

pub fn main() {
  input
  // |> string.split("\n")
  |> string.replace("\n", "")
  |> list.wrap
  // only diff!
  |> list.map(fn(line) { line |> string.to_graphemes |> to_line_dict })
  |> list.fold(from: 0, with: fn(acc, line) { acc + solve_line(line) })
  |> echo
}

fn to_line_dict(line: List(String)) -> Line {
  list.fold(from: Line(dict.new(), 0), over: line, with: fn(acc, letter) {
    let letters = acc.line |> dict.insert(acc.size, to_letter(letter))
    let size = acc.size + 1
    Line(line: letters, size:)
  })
}

fn solve_line(line: Line) -> Int {
  // let ret = try_size(line, 0)
  // echo line
  // echo ret
  try_size(line, 0)
}

fn try_size(line: Line, try_repeat_len: Int) {
  let try_repeat_len = try_repeat_len + 1
  case try_repeat_len == line.size {
    True -> try_repeat_len
    False -> {
      // eg ovyvoovy try size 3
      //    abcabcab
      //    a -> ovv
      //    b -> voy
      //    c -> yo
      // need each to all be same (or any)
      let all_repeat_ok =
        int.range(
          from: 0,
          to: try_repeat_len,
          with: True,
          run: fn(acc, start_at) {
            case acc {
              False -> False
              True -> {
                let vals = line.line |> get_all(start_at:, add: try_repeat_len)
                let unique_letters =
                  vals |> list.filter(fn(x) { x != Any }) |> list.unique
                // echo #(start_at, unique_letters)
                case unique_letters {
                  // after filtering "?" should have only one letter or none (if was all "???")
                  [] | [_] -> True
                  _ -> False
                }
              }
            }
          },
        )
      case all_repeat_ok {
        True -> try_repeat_len
        False -> try_size(line, try_repeat_len)
      }
    }
  }
}

fn get_all(
  line: Dict(Int, Letter),
  start_at index: Int,
  add try_repeat_len: Int,
) -> List(Letter) {
  get_all_loop(line:, start_at: index, add: try_repeat_len, acc_letters: [])
}

fn get_all_loop(
  line line: Dict(Int, Letter),
  start_at index: Int,
  add try_repeat_len: Int,
  acc_letters acc_letters: List(Letter),
) -> List(Letter) {
  case line |> dict.get(index) {
    // didn't get index = end of list
    // could figure this out ahead of time with multiplication or division or something but whatever
    Error(_) -> acc_letters
    Ok(letter) -> {
      let acc_letters = [letter, ..acc_letters]
      let index = index + try_repeat_len
      get_all_loop(line:, start_at: index, add: try_repeat_len, acc_letters:)
    }
  }
}

const input =
  "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r"

type Letter {
  R
  O
  Y
  G
  B
  V
  Any
}

fn to_letter(s: String) {
  case s {
    "r" -> R
    "o" -> O
    "y" -> Y
    "g" -> G
    "b" -> B
    "v" -> V
    "?" -> Any
    _ -> panic
  }
}
