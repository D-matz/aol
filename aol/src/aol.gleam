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
  let model = Model(init_day(sln1.example), sln2.init())
  #(model, effect.none())
}

type Model {
  Model(day_1: Day(sln1.Problem1, sln1.Problem1), day_2: sln2.Model)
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
    Day2(message) -> todo
  }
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
    // sln2.view(model.day_1) |> element.map(Day2),
  // sln1.view(model.day_2) |> element.map(Day1),
  ])
}
