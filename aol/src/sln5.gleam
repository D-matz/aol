import gleam/dict.{type Dict}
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

// b is actually much simpler for this
// because we made a complicated because we care in a about number of steps to element, and wanted to do it in fewer ticks
// whereas for b number of steps to num doesnt matter
pub type ProblemB {
  ProblemB(
    have_explored: Set(Int),
    microwaving: Int,
    to_explore: Set(Int),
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
  let tick_duration_ms = int.min(16_000 / num_ops, 2000)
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

fn new_problem_and_tick_b(btns: List(Op)) {
  let num_ops = list.length(btns)
  let tick_duration_ms = int.min(100 / num_ops, 2000)
  #(
    Some(ProblemB(
      have_explored: set.new(),
      microwaving: 0,
      to_explore: set.new(),
      btns:,
      remaining_btns_to_push: btns,
      tick_duration_ms:,
    )),
    tick_duration_ms,
  )
}

pub fn parse(input) {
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
          })
      }
  }
}

fn solve_b(problem: ProblemB) {
  case problem.remaining_btns_to_push {
    [] ->
      case set.to_list(problem.to_explore) {
        [] ->
          Ok(
            "answer: "
            <> problem.have_explored
            |> set.fold(from: 0, with: int.add)
            |> int.to_string,
          )
        [first_explore, ..rest_explore] ->
          Error(
            ProblemB(
              ..problem,
              remaining_btns_to_push: problem.btns,
              microwaving: first_explore,
              to_explore: set.from_list(rest_explore),
            ),
          )
      }
    [first_btn, ..rest_btn] ->
      Error({
        let num = run_operation(problem.microwaving, first_btn)
        let to_explore = case
          num > 9999 || problem.have_explored |> set.contains(num)
        {
          True -> problem.to_explore
          False -> problem.to_explore |> set.insert(num)
        }
        let have_explored = case num > 9999 {
          True -> problem.have_explored
          False -> problem.have_explored |> set.insert(num)
        }
        let remaining_btns_to_push = rest_btn
        ProblemB(
          ..problem,
          have_explored:,
          remaining_btns_to_push:,
          to_explore:,
        )
      })
  }
}

pub fn run_operation(previous: Int, btn: Op) -> Int {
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

pub fn num_list(elt) {
  h.p(
    [
      a.style("display", "flex"),
      a.style("gap", "3px"),
      a.style("overflow", "auto"),
      a.style("white-space", "nowrap"),
      a.style("height", "50px"),
    ],
    elt,
  )
}

pub fn viz_a(problem: Option(ProblemA)) {
  case problem {
    None -> element.none()
    Some(problem) ->
      h.div([], [
        num_list([
          h.text("to explore:"),
          ..problem.to_explore
          |> list.map(fn(num) {
            span_for_num_steps(num.num, num.steps_to_get_there)
          })
        ]),
        h.div(
          [
            a.style(
              "background-image",
              "url(https://correctarity.com/static/microwave.png)",
            ),
            a.style("background-size", "cover"),
            a.style("width", "300px"),
            a.style("height", "220px"),
            a.style("display", "flex"),
            a.style("flex-direction", "row-reverse"),
          ],
          [
            h.div(
              [
                a.style("padding-top", "30px"),
                a.style("width", "95px"),
                a.style("display", "flex"),
                a.style("flex-direction", "column"),
                a.style("align-items", "center"),
              ],
              {
                let first_btn = case problem.remaining_btns_to_push {
                  [] -> None
                  [first, ..] -> Some(first)
                }
                list.map(problem.btns, fn(btn) {
                  h.button(
                    [
                      a.style("width", "40px"),
                      a.style("font-size", "0.7em"),
                      a.style("padding", "0px"),
                      case first_btn == Some(btn) {
                        True -> a.style("filter", "brightness(0.6)")
                        False -> a.none()
                      },
                    ],
                    [btn |> btn_to_string |> h.text],
                  )
                })
              },
            ),
            h.div(
              [
                a.style("flex", "1"),
                a.style("display", "flex"),
                a.style("align-items", "center"),
                a.style("justify-content", "center"),
              ],
              [
                h.span([a.style("font-size", "4em")], [
                  case problem.microwaving {
                    Some(microwaving) ->
                      span_for_num_steps(
                        microwaving.num,
                        microwaving.steps_to_get_there,
                      )
                    None -> element.none()
                  },
                ]),
              ],
            ),
          ],
        ),
        num_list([
          h.text("have:"),
          ..problem.have_explored
          |> dict.to_list
          |> list.map(fn(n) { span_for_num_steps(n.0, n.1) })
        ]),
        h.p([], [
          h.text("steps required: "),
          color_example("#0000FF", "Blue - 0"),
          h.text("; "),
          color_example("#166534", "Green - 1"),
          h.text("; "),
          color_example("#A66A00", "Brown - 2"),
          h.text("; "),
          color_example("#B91C1C", "Red - 3"),
        ]),
      ])
  }
}

fn color_example(color: String, text: String) -> element.Element(a) {
  h.span([a.style("color", color)], [h.text(text)])
}

fn span_for_num_steps(num: Int, steps_to_get_there: Int) -> element.Element(a) {
  h.span(
    [
      a.style("color", case steps_to_get_there {
        0 -> "#0000FF"
        1 -> "#166534"
        2 -> "#A66A00"
        3 -> "#B91C1C"
        _ -> "black"
      }),
    ],
    [num |> int.to_string |> h.text],
  )
}

pub fn btn_to_string(op: Op) -> String {
  "["
  <> case op {
    Append(num:) -> int.to_string(num)
    Multiply(num:) -> "*" <> int.to_string(num)
    Divide(num:) -> "/" <> int.to_string(num)
    Replace(each:, with:) -> each <> "->" <> with
    Octal -> "oct"
    Backspace -> "bksp"
  }
  <> "]"
}

pub fn viz_b(problem: Option(ProblemB)) {
  case problem {
    None -> element.none()
    Some(problem) ->
      h.div([], [
        num_list([
          h.text(
            [
              "to explore:",
              ..problem.to_explore
              |> set.to_list
              |> list.map(int.to_string)
            ]
            |> string.join(" "),
          ),
        ]),
        h.p([], [
          h.text(
            "left to explore count: "
            <> int.to_string(set.size(problem.to_explore)),
          ),
        ]),
        h.div(
          [
            a.style(
              "background-image",
              "url(https://correctarity.com/static/microwave.png)",
            ),
            a.style("background-size", "cover"),
            a.style("width", "300px"),
            a.style("height", "220px"),
            a.style("display", "flex"),
            a.style("flex-direction", "row-reverse"),
          ],
          [
            h.div(
              [
                a.style("padding-top", "30px"),
                a.style("width", "95px"),
                a.style("display", "flex"),
                a.style("flex-direction", "column"),
                a.style("align-items", "center"),
              ],
              {
                let first_btn = case problem.remaining_btns_to_push {
                  [] -> None
                  [first, ..] -> Some(first)
                }
                list.map(problem.btns, fn(btn) {
                  h.button(
                    [
                      a.style("width", "40px"),
                      a.style("font-size", "0.7em"),
                      a.style("padding", "0px"),
                      case first_btn == Some(btn) {
                        True -> a.style("filter", "brightness(0.6)")
                        False -> a.none()
                      },
                    ],
                    [btn |> btn_to_string |> h.text],
                  )
                })
              },
            ),
            h.div(
              [
                a.style("flex", "1"),
                a.style("display", "flex"),
                a.style("align-items", "center"),
                a.style("justify-content", "center"),
              ],
              [
                h.span([a.style("font-size", "4em")], [
                  problem.microwaving |> int.to_string |> h.text,
                ]),
              ],
            ),
          ],
        ),
        num_list([
          h.text(
            [
              "have:",
              ..problem.have_explored
              |> set.to_list
              |> list.map(int.to_string)
            ]
            |> string.join(" "),
          ),
        ]),
        h.p([], [
          h.text(
            "have count: " <> int.to_string(set.size(problem.have_explored)),
          ),
        ]),
      ])
  }
}

pub const example = "[9] [*9] [/2] [1->9] [oct] [bksp]"
