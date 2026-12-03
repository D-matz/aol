import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import lustre/attribute as a
import lustre/element/html as h
import restart_animation

fn to_letter(s: String) {
  case s {
    "r" -> Ok(R)
    "o" -> Ok(O)
    "y" -> Ok(Y)
    "g" -> Ok(G)
    "b" -> Ok(Bl)
    "v" -> Ok(V)
    _ -> Error(Nil)
  }
}

fn to_color(l: Letter) {
  case l {
    R -> "🟥"
    O -> "🟧"
    Y -> "🟨"
    G -> "🟩"
    Bl -> "🟦"
    V -> "🟪"
  }
}

pub type Letter {
  R
  O
  Y
  G
  Bl
  V
}

pub type Problem {
  Problem(
    travel_to: List(Letter),
    total_distance: Int,
    curr_letter: Letter,
    tick_duration_ms: Int,
  )
}

pub fn parse(input: String) {
  input
  |> string.trim
  |> string.to_graphemes
  |> list.map(to_letter)
  |> result.all
  |> result.replace_error("invalid input")
}

pub fn new_problem_and_tick(input) {
  let tick_duration_ms = 10_000 / int.max(list.length(input), 5)
  #(
    Some(Problem(
      travel_to: input,
      total_distance: 0,
      curr_letter: O,
      tick_duration_ms:,
    )),
    tick_duration_ms,
  )
}

// fn start_solving_a(
//   model: Model,
//   letters: List(Letter),
// ) -> #(Model, effect.Effect(Message)) {
//   let tick_ms = 10_000 / int.max(list.length(letters) * 5, 5)
//   let model =
//     Model(
//       ..model,
//       tick_duration_ms: tick_ms,
//       a_on_tick_index: model.a_on_tick_index + 1,
//       problem_a: Some(Problem(
//         travel_to: letters,
//         total_distance: 0,
//         curr_letter: O,
//       )),
//     )
//   restart_animation.restart("2a")

//   solvea(model, TimerTick(tick_ms, model.a_on_tick_index))
// }

// fn start_solving_b(
//   model: Model,
//   letters: List(Letter),
// ) -> #(Model, effect.Effect(Message)) {
//   let tick_ms = 10_000 / int.max(list.length(letters) * 5, 5)
//   let letters = case letters {
//     [] -> Ok([])
//     _ -> rearrange_chars(letters)
//   }
//   case letters {
//     Ok(letters) -> {
//       let model =
//         Model(
//           ..model,
//           tick_duration_ms: tick_ms,
//           b_on_tick_index: model.b_on_tick_index + 1,
//           problem_b: Some(Problem(
//             travel_to: letters,
//             total_distance: 0,
//             curr_letter: O,
//           )),
//         )
//       restart_animation.restart("2b")

//       solveb(model, TimerTick(tick_ms, model.b_on_tick_index))
//     }
//     Error(err) -> {
//       // pretty sure no input could get here
//       let model = Model(..model, help_text: Error(err))
//       #(model, effect.none())
//     }
//   }
// }

// fn solvea(model: Model, tick: TimerTick) {
//   case model.a_on_tick_index == tick.index {
//     False -> #(model, effect.none())
//     True ->
//       case model.problem_a {
//         None -> #(model, effect.none())
//         Some(letters) -> {
//           case actual_sln(letters) {
//             Continue(problem_a) -> {
//               let model = Model(..model, problem_a: Some(problem_a))
//               let next_tick =
//                 tick.delay(after: tick.millisec, run: SolveProblem(A, tick))
//               #(model, next_tick)
//             }
//             Done(answer) -> {
//               let model = Model(..model, answer_a: Some(answer))
//               #(model, effect.none())
//             }
//           }
//         }
//       }
//   }
// }

// exact same as a...just duplicated for b
// fn solveb(model: Model, tick: TimerTick) {
//   case model.b_on_tick_index == tick.index {
//     False -> #(model, effect.none())
//     True ->
//       case model.problem_b {
//         None -> #(model, effect.none())
//         Some(letters) -> {
//           case actual_sln(letters) {
//             Continue(problem_b) -> {
//               let model = Model(..model, problem_b: Some(problem_b))
//               let next_tick =
//                 tick.delay(after: tick.millisec, run: SolveProblem(B, tick))
//               #(model, next_tick)
//             }
//             Done(answer) -> {
//               let model = Model(..model, answer_b: Some(answer))
//               #(model, effect.none())
//             }
//           }
//         }
//       }
//   }
// }

pub fn solve(problem: Problem) {
  case problem.travel_to {
    [] -> {
      Ok("answer: " <> int.to_string(problem.total_distance))
    }
    [to_letter, ..to_rest] -> {
      let travel_to = case to_letter == problem.curr_letter {
        True -> to_rest
        False -> problem.travel_to
      }
      let curr_letter = case problem.curr_letter {
        R -> O
        O -> Y
        Y -> G
        G -> Bl
        Bl -> V
        V -> R
      }
      let total_distance = problem.total_distance + 1
      Error(Problem(
        travel_to:,
        total_distance:,
        curr_letter:,
        tick_duration_ms: problem.tick_duration_ms,
      ))
    }
  }
}

const anim_a = "2a"

const anim_b = "2b"

pub fn viz(problem: Option(Problem), animation_id: String) {
  h.div([a.style("display", "inline-block")], case problem {
    None -> []
    Some(problem) -> [
      h.p([], [
        h.text("distance travelled: " <> int.to_string(problem.total_distance)),
      ]),
      h.p([], [
        h.text(
          "waypoints remaining: "
          <> int.to_string(list.length(problem.travel_to)),
        ),
      ]),
      ..case problem.travel_to {
        [] -> [
          h.div([], [
            robot_thought([
              h.span(
                [a.style("width", "1.3em"), a.style("display", "inline-block")],
                [h.text("⚡")],
              ),
              h.span(
                [a.style("width", "1.3em"), a.style("display", "inline-block")],
                [h.text("🐑")],
              ),
            ]),
            h.div([a.style("width", "1.3em")], [h.text("🤖")]),
          ]),
        ]
        _ -> [
          h.style([], "
            .move-right {
              animation: slideLeft " <> int.to_string(
            problem.tick_duration_ms * 12,
          ) <> "ms linear infinite;
            }
            @keyframes slideLeft {
              0% { transform: translateX(0%); }
              100% { transform: translateX(100%); }
            }
          "),
          h.div(
            [
              // id needed for ffi to restart animation
              a.id(animation_id),
              a.class("move-right"),
            ],
            [
              robot_thought(
                problem.travel_to
                |> list.take(3)
                |> list.map(fn(emoji) {
                  h.span(
                    [
                      a.style("width", "1.3em"),
                      a.style("display", "inline-block"),
                    ],
                    [h.text(to_color(emoji))],
                  )
                }),
              ),
              h.div([a.style("width", "1.3em")], [h.text("🤖")]),
            ],
          ),
          h.p(
            [
              a.style("white-space", "nowrap"),
            ],
            list.repeat([R, O, Y, G, Bl, V], 2)
              |> list.flatten
              |> list.map(fn(emoji) {
                h.span(
                  [
                    a.style("width", "1.3em"),
                    a.style("display", "inline-block"),
                  ],
                  [h.text(to_color(emoji))],
                )
              }),
          ),
        ]
      }
    ]
  })
}

fn robot_thought(contents) {
  h.div(
    [
      a.style("position", "relative"),
      a.style("display", "inline-block"),
    ],
    [
      h.span([a.style("font-size", "8em")], [h.text("💭")]),
      h.span(
        [
          a.style("font-size", "1.3em"),
          a.style("position", "absolute"),
          a.style("top", "40%"),
          a.style("left", "0%"),
          a.style("width", "100%"),
          a.style("text-align", "center"),
        ],
        contents,
      ),
    ],
  )
}

// pub fn view(model: Model) -> element.Element(Message) {
//   shared.problem(
//     "Day 2",
//     shared.solve_btn(
//       UserClickProblem(A),
//       "Find travel distance",
//       model.help_text,
//     ),
//     model.answer_a,
//     viz(model.problem_a, model.tick_duration_ms, anim_a),
//     shared.solve_btn(
//       UserClickProblem(B),
//       "Rearrange input to find longest travel distance",
//       model.help_text,
//     ),
//     model.answer_b,
//     viz(model.problem_b, model.tick_duration_ms, anim_b),
//     model.help_text,
//     shared.problem_input(UserInputProblem, model.input),
//   )
// }

pub fn rearrange_chars(letters) {
  let letter_counts = freq(letters)
  case letter_counts |> get_first([R, O, Y, G, Bl, V]) {
    Error(_) ->
      Error(
        "no chars?? dont think this should ever happen, given we dont take empty list and must have roygbv but whatever",
      )
    Ok(first) -> {
      let order = case first {
        R -> [R, V, Bl, G, Y, O]
        O -> [O, R, V, Bl, G, Y]
        Y -> [Y, O, R, V, Bl, G]
        G -> [G, Y, O, R, V, Bl]
        Bl -> [Bl, G, Y, O, R, V]
        V -> [V, Bl, G, Y, O, R]
      }
      let rearranged =
        list.map(order, fn(char) {
          let num = case dict.get(letter_counts, char) {
            Ok(n) -> n
            Error(_) -> 0
          }
          list.repeat(char, num)
        })
        |> list.flatten
      Ok(rearranged)
    }
  }
}

fn freq(items) {
  freq_loop(items, dict.new())
}

fn freq_loop(items, counts) {
  case items {
    [] -> counts
    [first, ..rest] -> {
      let count = case dict.get(counts, first) {
        Ok(count) -> count + 1
        Error(_) -> 1
      }
      let counts = dict.insert(counts, first, count)
      freq_loop(rest, counts)
    }
  }
}

fn get_first(items, find) {
  case find {
    [] -> Error(Nil)
    [first, ..rest] ->
      case dict.get(items, first) {
        Ok(_) -> Ok(first)
        Error(_) -> get_first(items, rest)
      }
  }
}

pub const example = "groovyyoyo"
