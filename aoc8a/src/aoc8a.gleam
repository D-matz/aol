import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

pub fn main() {
  let start =
    "krtmwjgn"
    |> string.to_graphemes
    |> list.index_map(fn(char, num) { #(num + 1, char) })
    |> dict.from_list
  //echo start
  // let password_start_at = 1268
  // let password_len = 16

  next(on: start, start: 100_000_000_000_000 + 1268, len: 16, iteration: 1)
  |> list.reverse
  |> string.concat
  |> echo
}

fn next(
  on text: Dict(Int, String),
  start password_start_at: Int,
  len password_len: Int,
  iteration iteration: Int,
) {
  let sz = dict.size(text)
  echo sz
  case sz > { password_len + password_start_at } {
    True -> {
      echo #(sz, password_len + password_start_at)
      get_range(
        in: text,
        from: password_start_at,
        to: password_start_at + password_len,
      )
    }
    False -> {
      //  echo iteration
      let from = iteration
      let to = iteration * 2
      //echo #(from, to)
      let new = get_range(in: text, from:, to:)
      let text = append_range(text, sz, new)
      //echo text
      next(
        on: text,
        start: password_start_at,
        len: password_len,
        iteration: iteration + 1,
      )
    }
  }
}

fn append_range(
  text: Dict(Int, String),
  sz: Int,
  new: List(String),
) -> Dict(Int, String) {
  case new {
    [] -> text
    [first, ..rest] -> {
      let sz = sz + 1
      let text = text |> dict.insert(sz, first)
      append_range(text, sz, rest)
    }
  }
}

fn get_range(in text, from a, to b) {
  int.range(from: a, to: b, with: [], run: fn(acc, num) {
    //    echo num
    let assert Ok(letter) = text |> dict.get(num)
    [letter, ..acc]
  })
}
