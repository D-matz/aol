import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import lustre/attribute as a
import lustre/element
import lustre/element/html as h
import shared

pub const sln =
  shared.DayStuff(
    parse_a:,
    parse_b:,
    new_problem_and_tick_a:,
    new_problem_and_tick_b:,
    solve_a: solve,
    solve_b: solve,
  )

pub type Problem {
  Problem(
    repeat_len_sum: Int,
    line: List(Line),
    try_repeat_len: Int,
    // does tick duration need to be part of problem? could probably go in day instead
    tick_duration_ms: Int,
    previous_answer: Option(Answer),
  )
}

pub type Answer {
  Answer(line: Line, repeat_len: Int)
}

pub type Line {
  Line(line: Dict(Int, Letter), size: Int)
}

pub type Letter {
  R
  O
  Y
  G
  B
  V
  Any
}

fn new_problem_and_tick_a(input) {
  new_problem_and_tick(input)
}

fn new_problem_and_tick_b(input) {
  new_problem_and_tick(input)
}

fn new_problem_and_tick(input: List(Line)) {
  let num_letters = int.sum(list.map(input, fn(line) { line.size }))
  // could just record num letters xd
  let tick_duration_ms = int.min(30_000 / num_letters, 2000)
  // echo num_letters
  // echo tick_duration_ms
  // why is problem optional again?
  #(
    Some(Problem(
      repeat_len_sum: 0,
      line: input,
      tick_duration_ms:,
      try_repeat_len: 0,
      previous_answer: None,
    )),
    tick_duration_ms,
  )
}

fn parse_a(input) {
  input
  |> string.trim()
  |> string.split("\n")
  |> list.filter(fn(s) { s != "" })
  |> list.map(fn(line) { line |> string.to_graphemes |> to_line_dict })
  |> result.all
  |> result.replace_error("\"roygbv?\" only")
}

fn parse_b(input) {
  input
  |> string.trim()
  |> string.replace("\n", "")
  |> list.wrap
  |> list.map(fn(line) { line |> string.to_graphemes |> to_line_dict })
  |> result.all
  |> result.replace_error("\"roygbv?\" only")
}

fn to_line_dict(line: List(String)) -> Result(Line, Nil) {
  list.fold(from: Ok(Line(dict.new(), 0)), over: line, with: fn(acc, letter) {
    case acc {
      Ok(acc) ->
        case to_letter(letter) {
          Ok(letter) -> {
            let letters = acc.line |> dict.insert(acc.size, letter)
            let size = acc.size + 1
            Ok(Line(line: letters, size:))
          }
          Error(_) -> Error(Nil)
        }
      Error(_) -> Error(Nil)
    }
  })
}

fn to_letter(s: String) {
  case s {
    "r" -> Ok(R)
    "o" -> Ok(O)
    "y" -> Ok(Y)
    "g" -> Ok(G)
    "b" -> Ok(B)
    "v" -> Ok(V)
    "?" -> Ok(Any)
    _ -> Error(Nil)
  }
}

fn solve(problem: Problem) {
  case problem.line {
    [] ->
      Ok("answer: " <> int.to_string(problem.repeat_len_sum) <> " total tiles")
    [line, ..rest] ->
      Error(case problem.previous_answer {
        Some(_) -> {
          Problem(..problem, previous_answer: None)
        }
        None -> actual_step(problem, line, rest)
      })
  }
}

fn actual_step(problem: Problem, line: Line, rest: List(Line)) -> Problem {
  let try_repeat_len = problem.try_repeat_len + 1
  let problem = Problem(..problem, try_repeat_len:)
  // for could check input.size == try_repeat_len
  // as that will alway work so we dont have to actually try it
  // but try it just to show visually
  let all_repeat_ok =
    int.range(from: 0, to: try_repeat_len, with: True, run: fn(acc, start_at) {
      case acc {
        False -> False
        True -> {
          let vals =
            line.line
            |> get_all(start_at:, add: try_repeat_len)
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
    })
  case all_repeat_ok {
    True -> {
      let repeat_len_sum = problem.repeat_len_sum + try_repeat_len
      let previous_answer = Some(Answer(line, try_repeat_len))
      // previous_answer just to pause a tick to show
      Problem(
        ..problem,
        repeat_len_sum:,
        try_repeat_len: 0,
        line: rest,
        previous_answer:,
      )
    }
    False -> problem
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

pub fn viz_a(problem: Option(Problem)) {
  case problem {
    Some(problem) ->
      h.div([], [
        h.p([], [
          h.text("tile count so far: " <> int.to_string(problem.repeat_len_sum)),
        ]),
        viz(problem),
      ])
    None -> element.none()
  }
}

pub fn viz_b(problem: Option(Problem)) {
  case problem {
    Some(problem) -> viz(problem)
    None -> element.none()
  }
}

fn viz(problem: Problem) {
  case problem.previous_answer {
    Some(previous_answer) ->
      h.div([a.style("overflow", "auto"), a.style("max-width", "80vw")], [
        h.p([a.style("height", "1.5em"), a.style("white-space", "nowrap"),], [
          h.text("line solution: "),
          ..working_repeat(previous_answer.line, previous_answer.repeat_len)
        ]),
        viz_step(previous_answer.line, previous_answer.repeat_len),
      ])
    None ->
      case problem.line {
        [] -> element.none()
        [line, ..] ->
          h.div([a.style("overflow", "auto"), a.style("max-width", "80vw")], [
            h.p([a.style("height", "1.5em"),  a.style("white-space", "nowrap"),], [
              h.text("try repeat len " <> int.to_string(problem.try_repeat_len)),
            ]),
            viz_step(line, problem.try_repeat_len),
          ])
      }
  }
}

fn viz_step(line: Line, try_repeat_len: Int) {
  h.div([], [
    h.div([a.style("white-space", "nowrap")], display_char(line)),
    ..range(from: 0, to: try_repeat_len, run: fn(start_at) {
      h.div([a.style("white-space", "nowrap")], [
        empty(start_at + 1),
        ..list.reverse(display_char_mod_repeat(
          line:,
          on: start_at,
          acc: [],
          mod: try_repeat_len,
        ))
      ])
    })
  ])
}

fn working_repeat(line: Line, repeat_len: Int) -> List(element.Element(a)) {
  range(0, repeat_len, fn(index) {
    let letter =
      find_first_non_questionmark(in: line, at: index, add: repeat_len)
    letter_span(letter)
  })
}

fn find_first_non_questionmark(
  in line: Line,
  at index: Int,
  add repeat_len: Int,
) -> Letter {
  case line.line |> dict.get(index) {
    // R maybe if we go to end of list without finding any non ? char
    Error(_) -> R
    Ok(letter) ->
      case letter {
        Any ->
          find_first_non_questionmark(
            in: line,
            at: index + repeat_len,
            add: repeat_len,
          )
        letter -> letter
      }
  }
}

fn letter_span(letter: Letter) {
  h.span(
    [
      a.style("width", "1.25em"),
      a.style("display", "inline-block"),
      a.style("text-align", "center"),
    ],
    [
      h.text(to_color(letter)),
    ],
  )
}

fn display_char(line: Line) -> List(element.Element(a)) {
  display_char_loop(line, 0, []) |> list.reverse
}

fn display_char_loop(line: Line, index: Int, acc) -> List(element.Element(a)) {
  case line.line |> dict.get(index) {
    Error(_) -> acc
    Ok(letter) -> {
      let acc = [letter_span(letter), ..acc]
      display_char_loop(line, index + 1, acc)
    }
  }
}

fn display_char_mod_repeat(
  line line: Line,
  on index: Int,
  acc acc,
  mod repeat_size: Int,
) -> List(element.Element(a)) {
  case line.line |> dict.get(index) {
    Error(_) -> acc
    Ok(letter) -> {
      let acc = [empty(repeat_size), letter_span(letter), ..acc]
      display_char_mod_repeat(
        line:,
        on: index + repeat_size,
        acc:,
        mod: repeat_size,
      )
    }
  }
}

fn empty(repeat_size) {
  h.span(
    [
      a.style(
        "width",
        float.to_string(1.25 *. int.to_float(repeat_size - 1)) <> "em",
      ),
      a.style("display", "inline-block"),
    ],
    [
      h.text(" "),
    ],
  )
}

fn to_color(l: Letter) {
  case l {
    R -> "🟥"
    O -> "🟧"
    Y -> "🟨"
    G -> "🟩"
    B -> "🟦"
    V -> "🟪"
    Any -> "?"
  }
}

pub const example =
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

fn range(
  from start: Int,
  to stop: Int,
  run num_to_thing: fn(Int) -> a,
) -> List(a) {
  let increment = case start < stop {
    True -> 1
    False -> -1
  }
  range_loop_reversed(start, stop, increment, [], num_to_thing) |> list.reverse
}

fn range_loop_reversed(
  current: Int,
  stop: Int,
  increment: Int,
  acc: List(a),
  num_to_thing: fn(Int) -> a,
) -> List(a) {
  case current == stop {
    True -> acc
    False -> {
      let acc = [num_to_thing(current), ..acc]
      let current = current + increment
      range_loop_reversed(current, stop, increment, acc, num_to_thing)
    }
  }
}
