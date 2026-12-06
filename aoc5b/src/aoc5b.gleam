import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/list
import gleam/set.{type Set}
import gleam/string
import gleam/time/duration
import gleam/time/timestamp

pub fn main() {
  let start = timestamp.system_time()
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
  let parsed = timestamp.system_time()
  let previous_reachable = set.new() |> set.insert(0)
  echo try_pushing_btns(previous_reachable, set.new(), btns)
  let done = timestamp.system_time()
  echo timestamp.difference(start, parsed) |> duration.to_milliseconds
  echo timestamp.difference(parsed, done) |> duration.to_milliseconds
  echo timestamp.difference(start, done) |> duration.to_milliseconds
}

fn try_pushing_btns(
  new newly_reached: Set(Int),
  previous previously_reached: Set(Int),
  btns btns: List(Ops),
) {
  let old_new_thing = set.union(newly_reached, previously_reached)

  let new_new_thing =
    list.fold(from: set.new(), over: btns, with: fn(outer_acc, btn) {
      set.fold(
        from: outer_acc,
        over: newly_reached,
        with: fn(inner_acc, previous_num) {
          let new_num = run_operation(previous_num, btn)
          case old_new_thing |> set.contains(new_num) {
            True -> inner_acc
            False -> inner_acc |> set.insert(new_num)
          }
        },
      )
    })
  // io.println("previous, new, new new: ")
  // previously_reached
  // |> set.to_list
  // |> list.map(int.to_string)
  // |> string.join(", ")
  // |> io.println
  // newly_reached
  // |> set.to_list
  // |> list.map(int.to_string)
  // |> string.join(", ")
  // |> io.println
  // new_new_thing
  // |> set.to_list
  // |> list.map(int.to_string)
  // |> string.join(", ")
  // |> io.println
  // process.sleep(1000)
  case set.is_empty(new_new_thing) {
    True -> old_new_thing |> set.to_list |> int.sum
    False -> {
      try_pushing_btns(new: new_new_thing, previous: old_new_thing, btns:)
    }
  }
}

fn run_operation(previous: Int, btn: Ops) -> Int {
  let new_num = case btn {
    Append(num:) -> { previous * 10 } + num
    Multiply(num:) -> previous * num
    Divide(num:) -> previous / num
    Replace(each:, with:) ->
      previous |> int.to_string |> string.replace(each:, with:) |> parse_int_ok
    Octal -> previous |> int.to_base8 |> parse_int_ok
    // technically could parse backspace as divide I guess but will want this for viz later
    Backspace -> previous / 10
  }
  case new_num > 9999 {
    True -> previous
    False -> new_num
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
