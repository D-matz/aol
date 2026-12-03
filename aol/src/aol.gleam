import gleam/option.{type Option, None, Some}
import lustre
import lustre/effect
import lustre/element
import lustre/element/html as h
import shared
import sln1
import sln2
import tick

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn init(_) {
  let model = Model(init_day(sln1.example), init_day(sln2.example))
  #(model, effect.none())
}

type Model {
  Model(
    day_1: Day(sln1.Problem1, sln1.Problem1),
    day_2: Day(sln2.Problem, sln2.Problem),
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
          let day_1 =
            Day(
              help_text: model.day_1.help_text,
              input:,
              part_a: StuffFor(
                problem: None,
                answer: None,
                on_tick_index: model.day_1.part_a.on_tick_index + 1,
              ),
              part_b: StuffFor(
                problem: None,
                answer: None,
                on_tick_index: model.day_1.part_b.on_tick_index + 1,
              ),
            )
          case sln1.parse(input) {
            Ok(parsed) -> {
              let model =
                Model(
                  ..model,
                  day_1: Day(..day_1, help_text: Ok("paste input here")),
                )
              start_solving_1a(model, parsed)
            }
            Error(err) -> {
              let model =
                Model(..model, day_1: Day(..day_1, help_text: Error(err)))
              #(model, effect.none())
            }
          }
        }
        UserClickProblem(part) ->
          case sln1.parse(model.day_1.input) {
            Ok(parsed) -> {
              case part {
                A -> start_solving_1a(model, parsed)
                B -> start_solving_1b(model, parsed)
              }
            }
            Error(_) -> {
              let model =
                Model(
                  ..model,
                  day_1: Day(..model.day_1, help_text: Ok("paste input here")),
                )
              #(model, effect.none())
            }
          }
        SolveProblem(part:, tick:) ->
          case part {
            A -> solve1a(model, tick)
            B -> solve1b(model, tick)
          }
      }
    Day2(message) ->
      case message {
        UserInputProblem(input) -> {
          let day_2 =
            Day(
              help_text: model.day_2.help_text,
              input:,
              part_a: StuffFor(
                problem: None,
                answer: None,
                on_tick_index: model.day_2.part_a.on_tick_index + 1,
              ),
              part_b: StuffFor(
                problem: None,
                answer: None,
                on_tick_index: model.day_2.part_b.on_tick_index + 1,
              ),
            )
          case sln2.parse(input) {
            Ok(parsed) -> {
              let model =
                Model(
                  ..model,
                  day_2: Day(..day_2, help_text: Ok("paste input here")),
                )
              start_solving_2a(model, parsed)
            }
            Error(err) -> {
              let model =
                Model(..model, day_2: Day(..day_2, help_text: Error(err)))
              #(model, effect.none())
            }
          }
        }
        UserClickProblem(part) ->
          case sln2.parse(model.day_2.input) {
            Ok(parsed) -> {
              case part {
                A -> start_solving_2a(model, parsed)
                B -> start_solving_2b(model, parsed)
              }
            }
            Error(_) -> {
              let model =
                Model(
                  ..model,
                  day_2: Day(..model.day_2, help_text: Ok("paste input here")),
                )
              #(model, effect.none())
            }
          }
        SolveProblem(part:, tick:) ->
          case part {
            A -> solve2a(model, tick)
            B -> solve2b(model, tick)
          }
      }
  }
}

fn start_solving_2b(
  model: Model,
  letters: List(sln2.Letter),
) -> #(Model, effect.Effect(Message)) {
  let letters = case letters {
    [] -> Ok([])
    _ -> sln2.rearrange_chars(letters)
  }
  case letters {
    Ok(letters) -> {
      let #(problem, tick_duration) = sln2.new_problem_and_tick(letters)
      let day_2 =
        Day(
          ..model.day_2,
          help_text: Ok("paste input here"),
          part_b: StuffFor(
            problem:,
            answer: None,
            on_tick_index: model.day_2.part_b.on_tick_index + 1,
          ),
        )
      let model = Model(..model, day_2:)
      solve2b(model, TimerTick(tick_duration, model.day_2.part_b.on_tick_index))
    }
    Error(err) -> {
      // pretty sure no input could get here
      let model =
        Model(..model, day_2: Day(..model.day_2, help_text: Error(err)))
      #(model, effect.none())
    }
  }
}

fn start_solving_2a(
  model: Model,
  parsed: List(sln2.Letter),
) -> #(Model, effect.Effect(Message)) {
  let #(problem, tick_duration) = sln2.new_problem_and_tick(parsed)
  let day_2 =
    Day(
      ..model.day_2,
      help_text: Ok("paste input here"),
      part_a: StuffFor(
        problem:,
        answer: None,
        on_tick_index: model.day_2.part_a.on_tick_index + 1,
      ),
    )
  let model = Model(..model, day_2:)
  solve2a(model, TimerTick(tick_duration, model.day_2.part_a.on_tick_index))
}

fn start_solving_1b(
  model: Model,
  parsed: List(Int),
) -> #(Model, effect.Effect(Message)) {
  let #(problem, tick_duration) = sln1.new_problem_and_tick(parsed)
  let day_1 =
    Day(
      ..model.day_1,
      help_text: Ok("paste input here"),
      part_b: StuffFor(
        problem:,
        answer: None,
        on_tick_index: model.day_1.part_b.on_tick_index + 1,
      ),
    )
  let model = Model(..model, day_1:)
  solve1b(model, TimerTick(tick_duration, model.day_1.part_b.on_tick_index))
}

fn start_solving_1a(model: Model, parsed) -> #(Model, effect.Effect(Message)) {
  let #(problem, tick_duration) = sln1.new_problem_and_tick(parsed)
  let day_1 =
    Day(
      ..model.day_1,
      help_text: Ok("paste input here"),
      part_a: StuffFor(
        problem:,
        answer: None,
        on_tick_index: model.day_1.part_a.on_tick_index + 1,
      ),
    )
  let model = Model(..model, day_1:)
  solve1a(model, TimerTick(tick_duration, model.day_1.part_a.on_tick_index))
}

fn solve2b(model: Model, tick: TimerTick) -> #(Model, effect.Effect(Message)) {
  case model.day_2.part_b.on_tick_index == tick.index {
    False -> #(model, effect.none())
    True ->
      case model.day_2.part_b.problem {
        None -> #(model, effect.none())
        Some(problem) -> {
          case sln2.solve(problem) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_b = StuffFor(..model.day_2.part_b, answer:)
              let day_2 = Day(..model.day_2, part_b:)
              let model = Model(..model, day_2:)
              #(model, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_b = StuffFor(..model.day_2.part_b, problem:)
              let day_2 = Day(..model.day_2, part_b:)
              let model = Model(..model, day_2:)
              let next_tick =
                tick.delay(
                  after: tick.millisec,
                  run: Day2(SolveProblem(B, tick)),
                )
              #(model, next_tick)
            }
          }
        }
      }
  }
}

fn solve2a(model: Model, tick: TimerTick) -> #(Model, effect.Effect(Message)) {
  case model.day_2.part_a.on_tick_index == tick.index {
    False -> #(model, effect.none())
    True ->
      case model.day_2.part_a.problem {
        None -> #(model, effect.none())
        Some(problem) -> {
          case sln2.solve(problem) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_a = StuffFor(..model.day_2.part_a, answer:)
              let day_2 = Day(..model.day_2, part_a:)
              let model = Model(..model, day_2:)
              #(model, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_a = StuffFor(..model.day_2.part_a, problem:)
              let day_2 = Day(..model.day_2, part_a:)
              let model = Model(..model, day_2:)
              let next_tick =
                tick.delay(
                  after: tick.millisec,
                  run: Day2(SolveProblem(A, tick)),
                )
              #(model, next_tick)
            }
          }
        }
      }
  }
}

fn solve1b(model: Model, tick: TimerTick) -> #(Model, effect.Effect(Message)) {
  case model.day_1.part_b.on_tick_index == tick.index {
    False -> #(model, effect.none())
    True ->
      case model.day_1.part_b.problem {
        None -> #(model, effect.none())
        Some(problem) -> {
          case sln1.solve(problem, sln1.Lowest) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_b = StuffFor(..model.day_1.part_b, answer:)
              let day_1 = Day(..model.day_1, part_b:)
              let model = Model(..model, day_1:)
              #(model, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_b = StuffFor(..model.day_1.part_b, problem:)
              let day_1 = Day(..model.day_1, part_b:)
              let model = Model(..model, day_1:)
              let next_tick =
                tick.delay(
                  after: tick.millisec,
                  run: Day1(SolveProblem(B, tick)),
                )
              #(model, next_tick)
            }
          }
        }
      }
  }
}

fn solve1a(model: Model, tick: TimerTick) -> #(Model, effect.Effect(Message)) {
  case model.day_1.part_a.on_tick_index == tick.index {
    False -> #(model, effect.none())
    True ->
      case model.day_1.part_a.problem {
        None -> #(model, effect.none())
        Some(problem) -> {
          case sln1.solve(problem, sln1.Highest) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_a = StuffFor(..model.day_1.part_a, answer:)
              let day_1 = Day(..model.day_1, part_a:)
              let model = Model(..model, day_1:)
              #(model, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_a = StuffFor(..model.day_1.part_a, problem:)
              let day_1 = Day(..model.day_1, part_a:)
              let model = Model(..model, day_1:)
              let next_tick =
                tick.delay(
                  after: tick.millisec,
                  run: Day1(SolveProblem(A, tick)),
                )
              #(model, next_tick)
            }
          }
        }
      }
  }
}

fn view(model: Model) {
  h.main([], [
    shared.problem(
      "Day 1",
      shared.solve_btn(
        Day1(UserClickProblem(A)),
        "Most common IDs",
        model.day_1.help_text,
      ),
      model.day_1.part_a.answer,
      sln1.viz_1a(model.day_1.part_a.problem),
      shared.solve_btn(
        Day1(UserClickProblem(B)),
        "Least common IDs",
        model.day_1.help_text,
      ),
      model.day_1.part_b.answer,
      sln1.viz_1b(model.day_1.part_b.problem),
      model.day_1.help_text,
      shared.problem_input(
        fn(s) { Day1(UserInputProblem(s)) },
        model.day_1.input,
      ),
    ),
    shared.problem(
      "Day 2",
      shared.solve_btn(
        Day2(UserClickProblem(A)),
        "Find travel distance",
        model.day_2.help_text,
      ),
      model.day_2.part_a.answer,
      sln2.viz(model.day_2.part_a.problem, "2a"),
      shared.solve_btn(
        Day2(UserClickProblem(B)),
        "Rearrange input to find longest travel distance",
        model.day_2.help_text,
      ),
      model.day_2.part_b.answer,
      sln2.viz(model.day_2.part_b.problem, "2b"),
      model.day_2.help_text,
      shared.problem_input(
        fn(s) { Day2(UserInputProblem(s)) },
        model.day_2.input,
      ),
    ),
  ])
}
