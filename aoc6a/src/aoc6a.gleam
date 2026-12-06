import gleam/dict
import gleam/list
import gleam/string

const input =
  "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"

pub fn main() {
  let connections =
    input
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert Ok(#(num, rest)) = line |> string.split_once("-")
      let to = rest |> string.split(",")
      #(num, to)
    })
    |> dict.from_list
  let connections =
    dict.fold(
      from: connections,
      over: connections,
      with: fn(outer_acc, num, to) {
        list.fold(from: outer_acc, over: to, with: fn(inner_acc, goes_to) {
          let assert Ok(have) = inner_acc |> dict.get(num)
          inner_acc |> dict.insert(goes_to, [num, ..have])
        })
      },
    )
  echo connections
}
