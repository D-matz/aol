import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import lustre/attribute as a
import lustre/element/html as h
import restart_animation
import shared

pub const sln =
  shared.DayStuff(
    parse_a:,
    parse_b:,
    new_problem_and_tick_a:,
    new_problem_and_tick_b:,
    solve_a:,
    solve_b: solve_a,
  )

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

pub fn parse_a(input: String) {
  input
  |> string.trim
  |> string.to_graphemes
  |> list.map(to_letter)
  |> result.all
  |> result.replace_error("invalid input")
}

pub fn parse_b(input: String) {
  input |> parse_a |> result.map(rearrange_chars) |> result.flatten
}

fn new_problem_and_tick_a(input) {
  restart_animation.restart(anim_a)
  new_problem_and_tick(input)
}

fn new_problem_and_tick_b(input) {
  restart_animation.restart(anim_b)
  new_problem_and_tick(input)
}

fn new_problem_and_tick(input) {
  let tick_duration_ms = 10_000 / int.max(list.length(input) * 5, 5)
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

fn solve_a(problem: Problem) {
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

pub const anim_a = "2a"

pub const anim_b = "2b"

pub fn viz_a(problem) {
  viz(problem, anim_a)
}

pub fn viz_b(problem) {
  viz(problem, anim_b)
}

fn viz(problem: Option(Problem), animation_id: String) {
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
              animation: slideRight " <> int.to_string(
            problem.tick_duration_ms * 12,
          ) <> "ms linear infinite;
            }
            @keyframes slideRight {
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
