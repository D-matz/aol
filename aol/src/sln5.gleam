import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string
import lustre/attribute as a
import lustre/element
import lustre/element/html as h
import shared

pub const sln =
  shared.DayStuff(
    parse_a: parse,
    parse_b: parse,
    new_problem_and_tick_a:,
    new_problem_and_tick_b:,
    solve_a:,
    solve_b:,
  )

pub type ProblemA {
  ProblemA(
    // num and steps to get there
    have_explored: Dict(Int, Int),
    microwaving: Option(ReachedRecently),
    to_explore: List(ReachedRecently),
    btns: List(Op),
    // to show
    remaining_btns_to_push: List(Op),
    // does tick duration need to be part of problem? could probably go in day instead
    tick_duration_ms: Int,
  )
}

pub type ReachedRecently {
  ReachedRecently(num: Int, steps_to_get_there: Int)
}

pub type Op {
  Append(num: Int)
  Multiply(num: Int)
  Divide(num: Int)
  Replace(each: String, with: String)
  Octal
  Backspace
}

fn new_problem_and_tick_a(btns: List(Op)) {
  let num_ops = list.length(btns)
  let tick_duration_ms = int.min(6000 / num_ops, 2000)
  #(
    Some(ProblemA(
      have_explored: dict.new() |> dict.insert(0, 0),
      microwaving: Some(ReachedRecently(0, 0)),
      to_explore: [],
      btns:,
      remaining_btns_to_push: btns,
      tick_duration_ms:,
    )),
    tick_duration_ms,
  )
}

fn new_problem_and_tick_b(input) {
  todo as "a"
}

fn parse(input) {
  input
  |> string.split(" ")
  |> list.map(fn(btn) {
    let btn = btn |> string.replace("[", "") |> string.replace("]", "")
    case btn {
      "oct" -> Ok(Octal)
      "bksp" -> Ok(Backspace)
      "*" <> n ->
        case int.parse(n) {
          Ok(n) -> Ok(Multiply(n))
          Error(_) -> Error("invalid int " <> n)
        }
      "/" <> n ->
        case int.parse(n) {
          Ok(n) -> Ok(Divide(n))
          Error(_) -> Error("invalid int " <> n)
        }
      _ ->
        case btn |> string.split("->") {
          [n] ->
            case int.parse(n) {
              Ok(n) -> Ok(Append(n))
              Error(_) -> Error("invalid int " <> n)
            }
          [a, b] -> {
            case int.parse(a) {
              Error(_) -> Error("invalid int " <> a)
              Ok(_) ->
                case int.parse(b) {
                  Error(_) -> Error("invalid int " <> b)
                  Ok(_) -> Ok(Replace(each: a, with: b))
                }
            }
          }
          _ -> Error("too many \"->\"")
        }
    }
  })
  |> result.all
  |> echo
}

// show ticks by: each number to explore -> each button
// so if we have a number to explore:
//      if we have a button to explore, try next button on num
//          put into list of buttons if steps < 3
//      if no new btn, go to next number to explore
// if we don't have a number to explore:
//      see if next num in list is worth exploring - ie has not been explored from that num steps or lower
fn solve_a(problem: ProblemA) {
  echo case problem.microwaving {
    Some(microwaving) ->
      Error(case problem.remaining_btns_to_push {
        [] ->
          ProblemA(
            ..problem,
            microwaving: None,
            remaining_btns_to_push: problem.btns,
          )
        [first_btn, ..remaining_btns_to_push] -> {
          let num = run_operation(microwaving.num, first_btn)
          // need to explore is different from have explored
          // because if this guy takes 2 steps to get here,
          // we can add his children to have_explored without actually exploring their children
          // so we need to push buttosn to add to have_explored (assuming fewer steps)
          // but dont always put in to_explore
          let need_to_insert_in_have_explored = case
            problem.have_explored |> dict.get(num)
          {
            Error(_) -> True
            Ok(have_steps_for_num) ->
              microwaving.steps_to_get_there < have_steps_for_num
          }
          let need_to_explore =
            need_to_insert_in_have_explored
            && microwaving.steps_to_get_there != 2
          let to_explore = case need_to_explore {
            False -> problem.to_explore
            True -> {
              let steps_to_get_there = microwaving.steps_to_get_there + 1
              [ReachedRecently(num:, steps_to_get_there:), ..problem.to_explore]
            }
          }
          let have_explored = case need_to_insert_in_have_explored {
            True ->
              problem.have_explored
              |> dict.insert(num, microwaving.steps_to_get_there + 1)
            False -> problem.have_explored
          }
          ProblemA(
            ..problem,
            to_explore:,
            have_explored:,
            remaining_btns_to_push:,
          )
        }
      })
    None ->
      case problem.to_explore {
        [] ->
          Ok(
            "answer: "
            <> problem.have_explored
            |> dict.fold(from: 0, with: fn(acc, k, _v) { acc + k })
            |> int.to_string,
          )
        [first_explore_num, ..to_explore] ->
          Error({
            let microwaving = Some(first_explore_num)
            ProblemA(..problem, to_explore:, microwaving:)
            // // still need to check if this guy is worth exploring
            // // because we 
            //   problem.have_explored |> dict.get(first_explore_num.num)
            // {
            //   Error(_) -> True
            //   Ok(have_steps_for_num) ->
            //     first_explore_num.steps_to_get_there < have_steps_for_num
            // }
            // let have_explored = case need_to_insert_in_have_explored {
            //   True ->
            //     problem.have_explored
            //     |> dict.insert(
            //       first_explore_num.num,
            //       first_explore_num.steps_to_get_there,
            //     )
            //   False -> problem.have_explored
            // }
            // let problem = ProblemA(..problem, have_explored:)
            // let need_to_explore =
            //   need_to_insert_in_have_explored
            //   && first_explore_num.steps_to_get_there != 3
            // case need_to_explore {
            //   False -> problem
            //   True -> {
            //     let microwaving = Some(first_explore_num)
            //     ProblemA(..problem, microwaving:)
            //   }
            // }
          })
      }
  }
}

fn solve_b(x) {
  todo as "b"
}

fn run_operation(previous: Int, btn: Op) -> Int {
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

pub fn viz_a(problem: Option(ProblemA)) {
  case problem {
    None -> element.none()
    Some(problem) ->
      h.div([], [
        h.text("have: "),
        h.div(
          [],
          problem.have_explored
            |> dict.to_list
            |> list.map(fn(n) {
              h.span([], [
                h.text(int.to_string(n.0) <> ","),
              ])
            }),
        ),
        h.p([], [
          case problem.microwaving {
            Some(microwaving) ->
              h.text("microwaving " <> int.to_string(microwaving.num))
            None -> h.text("microwaving none")
          },
        ]),
        h.text("to explore: "),
        h.p([], [
          problem.to_explore
          |> list.map(fn(num) {
            "("
            <> num.num |> int.to_string
            <> ","
            <> int.to_string(num.steps_to_get_there)
            <> ")"
          })
          |> string.join(" ")
          |> h.text,
        ]),
      ])
  }
}

pub fn viz_b(problem) {
  h.text("b todo")
}

pub const example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

pub type ProblemB {
  ProblemB
}
