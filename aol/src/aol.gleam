import gleam/option.{type Option, None, Some}
import gleam/string
import lustre
import lustre/attribute as a
import lustre/effect
import lustre/element
import lustre/element/html as h
import lustre/event
import paint/canvas
import restart_animation
import sln1
import sln2
import sln3
import tick

pub fn main() {
  canvas.define_web_component()
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn init(_) {
  let model =
    Model(
      init_day(sln1.example),
      init_day(sln2.example),
      init_day(sln3.example),
    )
  #(model, effect.none())
}

type Model {
  Model(
    day_1: Day(sln1.Problem1, sln1.Problem1),
    day_2: Day(sln2.Problem, sln2.Problem),
    day_3: Day(sln3.ProblemA, sln3.ProblemB),
  )
}

type Day(model_a, model_b) {
  Day(
    input: String,
    help_text: Result(String, String),
    part_a: StuffFor(model_a),
    part_b: StuffFor(model_b),
  )
}

type StuffFor(problem_model) {
  StuffFor(
    problem: Option(problem_model),
    answer: Option(String),
    on_tick_index: Int,
  )
}

fn init_day(example: String) {
  Day(
    input: example,
    help_text: Ok("paste input here"),
    part_a: StuffFor(problem: None, answer: None, on_tick_index: 0),
    part_b: StuffFor(problem: None, answer: None, on_tick_index: 0),
  )
}

type Message {
  Day1(ProblemMessage)
  Day2(ProblemMessage)
  Day3(ProblemMessage)
}

type ProblemMessage {
  UserInputProblem(String)
  UserClickProblem(Part)
  SolveProblem(part: Part, tick: TimerTick)
}

pub type TimerTick {
  TimerTick(millisec: Int, index: Int)
}

pub type Part {
  A
  B
}

fn update(model: Model, message: Message) -> #(Model, effect.Effect(Message)) {
  case message {
    Day1(message) ->
      case message {
        UserInputProblem(input) -> {
          let #(day_1, effect) =
            user_input_problem(
              model.day_1,
              sln1.parse,
              input,
              sln1.solve_a,
              Day1,
              sln1.new_problem_and_tick,
            )
          let model = Model(..model, day_1:)
          #(model, effect)
        }
        UserClickProblem(part) ->
          case sln1.parse(model.day_1.input) {
            Ok(parsed) -> {
              let #(day, effect) = case part {
                A ->
                  start_solving_a(
                    model.day_1,
                    parsed,
                    sln1.solve_a,
                    Day1,
                    sln1.new_problem_and_tick,
                  )
                B ->
                  start_solving_b(
                    model.day_1,
                    parsed,
                    sln1.solve_b,
                    Day1,
                    sln1.new_problem_and_tick,
                  )
              }
              let model =
                Model(
                  ..model,
                  day_1: Day(..day, help_text: Ok("paste input here")),
                )
              #(model, effect)
            }
            Error(err) -> {
              let model =
                Model(..model, day_1: Day(..model.day_1, help_text: Error(err)))
              #(model, effect.none())
            }
          }

        SolveProblem(part:, tick:) -> {
          let #(day_1, effect) = case part {
            A -> aol_solve_a(model.day_1, tick, sln1.solve_a, Day1)
            B -> aol_solve_b(model.day_1, tick, sln1.solve_b, Day1)
          }
          let model = Model(..model, day_1:)
          #(model, effect)
        }
      }
    Day2(message) ->
      case message {
        UserInputProblem(input) -> {
          // yucky day 2 specific css idk
          restart_animation.restart(sln2.anim_a)
          restart_animation.restart(sln2.anim_b)
          let #(day_2, effect) =
            user_input_problem(
              model.day_2,
              sln2.parse_a,
              input,
              sln2.solve,
              Day2,
              sln2.new_problem_and_tick,
            )
          let model = Model(..model, day_2:)
          #(model, effect)
        }
        UserClickProblem(part) ->
          case part {
            A ->
              case sln2.parse_a(model.day_2.input) {
                Ok(parsed) -> {
                  restart_animation.restart(sln2.anim_a)
                  let #(day, effect) =
                    start_solving_a(
                      model.day_2,
                      parsed,
                      sln2.solve,
                      Day2,
                      sln2.new_problem_and_tick,
                    )

                  let model =
                    Model(
                      ..model,
                      day_2: Day(..day, help_text: Ok("paste input here")),
                    )
                  #(model, effect)
                }
                Error(err) -> {
                  let model =
                    Model(
                      ..model,
                      day_2: Day(..model.day_2, help_text: Error(err)),
                    )
                  #(model, effect.none())
                }
              }
            B ->
              case sln2.parse_b(model.day_2.input) {
                Ok(parsed) -> {
                  restart_animation.restart(sln2.anim_b)
                  let #(day, effect) =
                    start_solving_b(
                      model.day_2,
                      parsed,
                      sln2.solve,
                      Day2,
                      sln2.new_problem_and_tick,
                    )

                  let model =
                    Model(
                      ..model,
                      day_2: Day(..day, help_text: Ok("paste input here")),
                    )
                  #(model, effect)
                }
                Error(err) -> {
                  let model =
                    Model(
                      ..model,
                      day_2: Day(..model.day_2, help_text: Error(err)),
                    )
                  #(model, effect.none())
                }
              }
          }
        SolveProblem(part:, tick:) -> {
          let #(day_2, effect) = case part {
            A -> aol_solve_a(model.day_2, tick, sln2.solve, Day2)
            B -> aol_solve_b(model.day_2, tick, sln2.solve, Day2)
          }
          let model = Model(..model, day_2:)
          #(model, effect)
        }
      }
    Day3(message) ->
      case message {
        UserInputProblem(input) -> {
          let #(day_3, effect) =
            user_input_problem(
              model.day_3,
              sln3.parse,
              input,
              sln3.solve_a,
              Day3,
              sln3.new_problem_and_tick_a,
            )
          let model = Model(..model, day_3:)
          #(model, effect)
        }
        UserClickProblem(part) ->
          case part {
            A ->
              case sln3.parse(model.day_3.input) {
                Ok(parsed) -> {
                  let #(day, effect) =
                    start_solving_a(
                      model.day_3,
                      parsed,
                      sln3.solve_a,
                      Day3,
                      sln3.new_problem_and_tick_a,
                    )
                  let model =
                    Model(
                      ..model,
                      day_3: Day(..day, help_text: Ok("paste input here")),
                    )
                  #(model, effect)
                }
                Error(err) -> {
                  let model =
                    Model(
                      ..model,
                      day_3: Day(..model.day_3, help_text: Error(err)),
                    )
                  #(model, effect.none())
                }
              }
            B ->
              case sln3.parse_b(model.day_3.input) {
                Ok(parsed) -> {
                  let #(day, effect) =
                    start_solving_b(
                      model.day_3,
                      parsed,
                      sln3.solve_b,
                      Day3,
                      sln3.new_problem_and_tick_b,
                    )
                  let model =
                    Model(
                      ..model,
                      day_3: Day(..day, help_text: Ok("paste input here")),
                    )
                  #(model, effect)
                }
                Error(err) -> {
                  let model =
                    Model(
                      ..model,
                      day_3: Day(..model.day_3, help_text: Error(err)),
                    )
                  #(model, effect.none())
                }
              }
          }

        SolveProblem(part:, tick:) -> {
          let #(day_3, effect) = case part {
            A -> aol_solve_a(model.day_3, tick, sln3.solve_a, Day3)
            B -> aol_solve_b(model.day_3, tick, sln3.solve_b, Day3)
          }
          let model = Model(..model, day_3:)
          #(model, effect)
        }
      }
  }
}

fn user_input_problem(
  day: Day(problem_a, problem_b),
  parse,
  input,
  sln_solve_a,
  map_day,
  new_problem_and_tick,
) {
  let day =
    Day(
      ..day,
      input:,
      part_a: StuffFor(
        problem: None,
        answer: None,
        on_tick_index: day.part_a.on_tick_index + 1,
      ),
      part_b: StuffFor(
        problem: None,
        answer: None,
        on_tick_index: day.part_b.on_tick_index + 1,
      ),
    )
  case parse(input) {
    Ok(parsed) -> {
      let day = Day(..day, help_text: Ok("paste input here"))
      start_solving_a(day, parsed, sln_solve_a, map_day, new_problem_and_tick)
    }
    Error(err) -> {
      let day = Day(..day, help_text: Error(err))
      #(day, effect.none())
    }
  }
}

fn start_solving_b(
  day: Day(problem_a, problem_b),
  parsed,
  sln_solve_b,
  map_day,
  new_problem_and_tick,
) -> #(Day(problem_a, problem_b), effect.Effect(Message)) {
  let #(problem, tick_duration) = new_problem_and_tick(parsed)
  let day =
    Day(
      ..day,
      help_text: Ok("paste input here"),
      part_b: StuffFor(
        problem:,
        answer: None,
        on_tick_index: day.part_b.on_tick_index + 1,
      ),
    )
  aol_solve_b(
    day,
    TimerTick(tick_duration, day.part_b.on_tick_index),
    sln_solve_b,
    map_day,
  )
}

fn start_solving_a(
  day: Day(problem_a, problem_b),
  parsed,
  sln_solve_a,
  map_day,
  new_problem_and_tick,
) -> #(Day(problem_a, problem_b), effect.Effect(Message)) {
  let #(problem, tick_duration) = new_problem_and_tick(parsed)
  let day =
    Day(
      ..day,
      help_text: Ok("paste input here"),
      part_a: StuffFor(
        problem:,
        answer: None,
        on_tick_index: day.part_a.on_tick_index + 1,
      ),
    )
  aol_solve_a(
    day,
    TimerTick(tick_duration, day.part_a.on_tick_index),
    sln_solve_a,
    map_day,
  )
}

fn aol_solve_a(
  day: Day(problem_a, problem_b),
  tick: TimerTick,
  sln_solve_a,
  map_day,
) -> #(Day(problem_a, problem_b), effect.Effect(Message)) {
  case day.part_a.on_tick_index == tick.index {
    False -> #(day, effect.none())
    True ->
      case day.part_a.problem {
        None -> #(day, effect.none())
        Some(problem) -> {
          case sln_solve_a(problem) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_a = StuffFor(..day.part_a, answer:)
              let day = Day(..day, part_a:)
              #(day, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_a = StuffFor(..day.part_a, problem:)
              let day = Day(..day, part_a:)
              let next_tick =
                tick.delay(
                  after: tick.millisec,
                  run: map_day(SolveProblem(A, tick)),
                )
              #(day, next_tick)
            }
          }
        }
      }
  }
}

fn aol_solve_b(
  day: Day(problem_a, problem_b),
  tick: TimerTick,
  sln_solve_b,
  map_day,
) -> #(Day(problem_a, problem_b), effect.Effect(Message)) {
  case day.part_b.on_tick_index == tick.index {
    False -> #(day, effect.none())
    True ->
      case day.part_b.problem {
        None -> #(day, effect.none())
        Some(problem) -> {
          case sln_solve_b(problem) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_b = StuffFor(..day.part_b, answer:)
              let day = Day(..day, part_b:)
              #(day, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_b = StuffFor(..day.part_b, problem:)
              let day = Day(..day, part_b:)
              let next_tick =
                tick.delay(
                  after: tick.millisec,
                  run: map_day(SolveProblem(B, tick)),
                )
              #(day, next_tick)
            }
          }
        }
      }
  }
}

fn view(model: Model) {
  h.main([], [
    problem(
      "Day 3",
      solve_btn(
        Day3(UserClickProblem(A)),
        "Count tree squares",
        model.day_3.help_text,
      ),
      model.day_3.part_a.answer,
      sln3.viz_a(model.day_3.part_a.problem),
      solve_btn(
        Day3(UserClickProblem(B)),
        "Count tree squares, including rotated",
        model.day_3.help_text,
      ),
      model.day_3.part_b.answer,
      sln3.viz_b(model.day_3.part_b.problem),
      model.day_3.help_text,
      problem_input(fn(s) { Day3(UserInputProblem(s)) }, model.day_3.input),
    ),
    problem(
      "Day 2",
      solve_btn(
        Day2(UserClickProblem(A)),
        "Find travel distance",
        model.day_2.help_text,
      ),
      model.day_2.part_a.answer,
      sln2.viz_a(model.day_2.part_a.problem),
      solve_btn(
        Day2(UserClickProblem(B)),
        "Rearrange input to find longest travel distance",
        model.day_2.help_text,
      ),
      model.day_2.part_b.answer,
      sln2.viz_b(model.day_2.part_b.problem),
      model.day_2.help_text,
      problem_input(fn(s) { Day2(UserInputProblem(s)) }, model.day_2.input),
    ),
    problem(
      "Day 1",
      solve_btn(
        Day1(UserClickProblem(A)),
        "Most common IDs",
        model.day_1.help_text,
      ),
      model.day_1.part_a.answer,
      sln1.viz_1a(model.day_1.part_a.problem),
      solve_btn(
        Day1(UserClickProblem(B)),
        "Least common IDs",
        model.day_1.help_text,
      ),
      model.day_1.part_b.answer,
      sln1.viz_1b(model.day_1.part_b.problem),
      model.day_1.help_text,
      problem_input(fn(s) { Day1(UserInputProblem(s)) }, model.day_1.input),
    ),
  ])
}

fn problem(
  day,
  button_a,
  answer_a,
  viz_a,
  button_b,
  answer_b,
  viz_b,
  help_text,
  input,
) {
  let day_id = string.replace(day, " ", "-")
  h.div([a.style("min-height", "450px")], [
    h.h3([], [
      h.a([a.id(day_id), a.href("#" <> day_id)], [h.text(day)]),
    ]),
    h.div([], [
      case help_text {
        Ok(help_text) -> h.text(help_text)
        // might make this red later
        Error(help_text) -> h.text(help_text)
      },
    ]),
    h.div([a.style("display", "flex"), a.style("flex-wrap", "wrap")], [
      input,
      one_problem(button_a, answer_a, viz_a),
      one_problem(button_b, answer_b, viz_b),
    ]),
  ])
}

fn one_problem(btn, txt, viz) {
  h.div(
    [
      a.style("width", "500px"),
      a.style("padding", "10px"),
    ],
    [
      h.div([], [
        btn,
        case txt {
          Some(txt) -> h.span([], [h.text(txt)])
          None -> element.none()
        },
      ]),
      viz,
    ],
  )
}

fn problem_input(user_type, user_text) {
  h.textarea(
    [
      event.on_input(user_type),
      a.style("width", "100px"),
      a.style("height", "200px"),
    ],
    user_text,
  )
}

fn solve_btn(user_click, btn_text, help_text) {
  h.button(
    [
      a.disabled(case help_text {
        Ok(_) -> False
        Error(_) -> True
      }),
      a.style("padding", "5px"),
      a.style("margin", "5px"),
      event.on_click(user_click),
    ],
    [h.text(btn_text)],
  )
}
