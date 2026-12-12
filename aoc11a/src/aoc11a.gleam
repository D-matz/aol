import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/string

pub fn main() {
  let parsed = input |> string.split("\n") |> list.map(parse_line)
  // echo parsed
  list.fold(from: 2026, over: parsed, with: fn(acc, line) {
    echo #(line, acc)
    let run = case line.condition {
      None -> True
      Some(condition) -> int.compare(acc, condition.vs) == condition.compare
    }
    case run {
      True ->
        case line.op {
          Add(num:) -> acc + num
          SubtractFrom(num:) -> num - acc
        }
      False -> acc
    }
  })
  |> echo
}

type Line {
  Line(condition: Option(Condition), op: Operation)
}

type Condition {
  Condition(compare: order.Order, vs: Int)
}

type Operation {
  Add(num: Int)
  SubtractFrom(num: Int)
}

fn parse_line(line) {
  let assert "acc = " <> rest = line
  let #(cmd, condition) = case rest |> string.split_once(" if acc ") {
    Ok(#(cmd, cond)) -> {
      let cond = case cond {
        "> " <> num -> #(order.Gt, num)
        "< " <> num -> #(order.Lt, num)
        _ -> panic
      }
      let assert Ok(num) = int.parse(cond.1)
      #(cmd, Some(Condition(cond.0, num)))
    }
    Error(_) -> #(rest, None)
  }
  let op = case cmd {
    "acc + " <> num -> {
      let assert Ok(num) = int.parse(num)
      Add(num)
    }
    _ -> {
      let assert Ok(#(num, _)) = rest |> string.split_once(" - ")
      let assert Ok(num) = int.parse(num)
      SubtractFrom(num)
    }
  }
  Line(condition:, op:)
}

const input =
  "acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359"
