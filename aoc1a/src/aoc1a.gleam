import gleam/dict
import gleam/int
import gleam/list
import gleam/string

pub fn main() {
  let nums =
    input |> string.trim |> string.split("\n") |> list.map(parse_int_ok)
  let num_counts =
    list.fold(from: dict.new(), over: nums, with: fn(acc, num) {
      case acc |> dict.get(num) {
        Ok(count) -> acc |> dict.insert(num, count + 1)
        Error(_) -> acc |> dict.insert(num, 1)
      }
    })
  let num_counts =
    num_counts
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
  // |> list.reverse
  echo num_counts
  echo case num_counts {
    [a, b, c, ..] -> a.0 * b.0 * c.0
    _ -> panic as "short"
  }
}

fn parse_int_ok(n) {
  let assert Ok(num) = int.parse(n)
  num
}

const input = todo
