import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

pub fn main() {
  let btns =
    input
    |> string.split(" ")
    |> list.map(fn(btn) {
      let btn = btn |> string.replace("[", "") |> string.replace("]", "")
      case btn {
        "oct" -> Octal
        "bksp" -> Backspace
        "*" <> n -> Multiply(parse_int_ok(n))
        "/" <> n -> Divide(parse_int_ok(n))
        _ ->
          case btn |> string.split("->") {
            [n] -> Append(parse_int_ok(n))
            [a, b] -> Replace(each: a, with: b)
            _ -> panic
          }
      }
    })
  let previous_reachable = set.new() |> set.insert(0)
  echo try_pushing_btns(previous_reachable, btns, 3)
}

fn try_pushing_btns(reached: Set(Int), btns: List(Ops), pushes_remaining: Int) {
  case pushes_remaining {
    0 -> reached |> set.to_list |> int.sum
    _ -> {
      let reached =
        list.fold(from: set.new(), over: btns, with: fn(outer_acc, btn) {
          set.fold(
            from: outer_acc,
            over: reached,
            with: fn(inner_acc, previous_num) {
              inner_acc |> set.insert(run_operation(previous_num, btn))
            },
          )
        })
      let pushes_remaining = pushes_remaining - 1
      echo reached
      try_pushing_btns(reached, btns, pushes_remaining)
    }
  }
}

fn run_operation(previous: Int, btn: Ops) -> Int {
  case btn {
    Append(num:) -> { previous * 10 } + num
    Multiply(num:) -> previous * num
    Divide(num:) -> previous / num
    Replace(each:, with:) ->
      previous |> int.to_string |> string.replace(each:, with:) |> parse_int_ok
    Octal -> previous |> int.to_base8 |> parse_int_ok
    // technically could parse backspace as divide I guess but will want this for viz later
    Backspace -> previous / 10
  }
}

fn parse_int_ok(n) {
  let assert Ok(num) = int.parse(n)
  num
}

const input = "[9] [*9] [/2] [1->9] [oct] [bksp]"

pub type Ops {
  Append(num: Int)
  Multiply(num: Int)
  Divide(num: Int)
  Replace(each: String, with: String)
  Octal
  Backspace
}
