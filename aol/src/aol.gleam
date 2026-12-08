import gleam/option.{None, Some}
import gleam/string
import lustre
import lustre/attribute as a
import lustre/effect
import lustre/element
import lustre/element/html as h
import lustre/event
import paint/canvas
import shared
import sln1
import sln2
import sln3
import sln4
import sln5
import sln5_custom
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
      init_day(sln4.example),
      init_day(sln5.example),
      sln5_custom.new(),
    )
  #(model, effect.none())
}

type Model {
  Model(
    day_1: shared.Day(sln1.Problem1, sln1.Problem1),
    day_2: shared.Day(sln2.Problem, sln2.Problem),
    day_3: shared.Day(sln3.ProblemA, sln3.ProblemB),
    day_4: shared.Day(sln4.Problem, sln4.Problem),
    day_5: shared.Day(sln5.ProblemA, sln5.ProblemB),
    day_5_bonus: sln5_custom.Model,
  )
}

type Message {
  Day1(ProblemMessage)
  Day2(ProblemMessage)
  Day3(ProblemMessage)
  Day4(ProblemMessage)
  Day5(ProblemMessage)
  Day5Bonus(sln5_custom.Message)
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
      update_day(
        day_stuff: sln1.sln,
        model:,
        message:,
        day: model.day_1,
        day_msg: Day1,
        update_day: fn(model, day_1) { Model(..model, day_1:) },
      )
    Day2(message) ->
      update_day(
        day_stuff: sln2.sln,
        model:,
        message:,
        day: model.day_2,
        day_msg: Day2,
        update_day: fn(model, day_2) { Model(..model, day_2:) },
      )
    Day3(message) ->
      update_day(
        day_stuff: sln3.sln,
        model:,
        message:,
        day: model.day_3,
        day_msg: Day3,
        update_day: fn(model, day_3) { Model(..model, day_3:) },
      )
    Day4(message) ->
      update_day(
        day_stuff: sln4.sln,
        model:,
        message:,
        day: model.day_4,
        day_msg: Day4,
        update_day: fn(model, day_4) { Model(..model, day_4:) },
      )
    Day5(message) ->
      update_day(
        day_stuff: sln5.sln,
        model:,
        message:,
        day: model.day_5,
        day_msg: Day5,
        update_day: fn(model, day_5) { Model(..model, day_5:) },
      )
    Day5Bonus(message) -> {
      let day_5_bonus = sln5_custom.update(model.day_5_bonus, message)
      let model = Model(..model, day_5_bonus:)
      #(model, effect.none())
    }
  }
}

fn view(model: Model) {
  h.main([], [
    problem(
      "Day 5",
      solve_btn(
        Day5(UserClickProblem(A)),
        "Numbers reachable in 3 button presses",
        model.day_5.help_text,
      ),
      model.day_5.part_a.answer,
      sln5.viz_a(model.day_5.part_a.problem),
      solve_btn(
        Day5(UserClickProblem(B)),
        "Reachable numbers <= 9999",
        model.day_5.help_text,
      ),
      model.day_5.part_b.answer,
      sln5.viz_b(model.day_5.part_b.problem),
      model.day_5.help_text,
      problem_input(fn(s) { Day5(UserInputProblem(s)) }, model.day_5.input),
    ),
    h.div([a.style("min-height", "450px")], [
      h.h3([], [
        h.a([a.id("5-bonus"), a.href("#5-bonus")], [h.text("bonus microwave")]),
      ]),
      h.div([], [
        case model.day_5_bonus.help_text {
          Ok(help_text) -> h.text(help_text)
          // might make this red later
          Error(help_text) -> h.text(help_text)
        },
      ]),
      h.div([a.style("display", "flex"), a.style("flex-wrap", "wrap")], [
        problem_input(
          fn(s) { Day5Bonus(sln5_custom.UserTypedInput(s)) },
          model.day_5_bonus.input,
        ),
        one_problem(
          element.none(),
          None,
          sln5_custom.viz(model.day_5_bonus) |> element.map(Day5Bonus),
        ),
      ]),
    ]),
    problem(
      "Day 4",
      solve_btn(
        Day4(UserClickProblem(A)),
        "Total tiles needed for repeats",
        model.day_4.help_text,
      ),
      model.day_4.part_a.answer,
      sln4.viz_a(model.day_4.part_a.problem),
      solve_btn(
        Day4(UserClickProblem(B)),
        "Total tiles needed for repeat as one string",
        model.day_4.help_text,
      ),
      model.day_4.part_b.answer,
      sln4.viz_b(model.day_4.part_b.problem),
      model.day_4.help_text,
      problem_input(fn(s) { Day4(UserInputProblem(s)) }, model.day_4.input),
    ),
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

// -----------------------------nothing below here is day specific--------------------------------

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
      a.style("min-height", "285px"),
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

fn init_day(example: String) {
  shared.Day(
    input: example,
    help_text: Ok("paste input here"),
    part_a: shared.StuffFor(problem: None, answer: None, on_tick_index: 0),
    part_b: shared.StuffFor(problem: None, answer: None, on_tick_index: 0),
  )
}

fn update_day(
  day_stuff day_stuff: shared.DayStuff(a, b, c, d),
  model model,
  message msg,
  day day,
  day_msg curr_day_msg,
  update_day update_model,
) {
  case msg {
    UserInputProblem(input) -> {
      let #(day, effect) =
        user_input_problem(
          day,
          day_stuff.parse_a,
          input,
          day_stuff.solve_a,
          curr_day_msg,
          day_stuff.new_problem_and_tick_a,
        )
      let model = update_model(model, day)
      #(model, effect)
    }
    UserClickProblem(part) ->
      case part {
        A ->
          case day_stuff.parse_a(day.input) {
            Ok(parsed) -> {
              let #(day, effect) =
                start_solving_a(
                  day,
                  parsed,
                  day_stuff.solve_a,
                  curr_day_msg,
                  day_stuff.new_problem_and_tick_a,
                )
              let day = shared.Day(..day, help_text: Ok("paste input here"))
              let model = update_model(model, day)
              #(model, effect)
            }
            Error(err) -> {
              let day = shared.Day(..day, help_text: Error(err))
              let model = update_model(model, day)
              #(model, effect.none())
            }
          }
        B ->
          case day_stuff.parse_b(day.input) {
            Ok(parsed) -> {
              let #(day, effect) =
                start_solving_b(
                  day,
                  parsed,
                  day_stuff.solve_b,
                  curr_day_msg,
                  day_stuff.new_problem_and_tick_b,
                )
              let day = shared.Day(..day, help_text: Ok("paste input here"))
              let model = update_model(model, day)
              #(model, effect)
            }
            Error(err) -> {
              let day = shared.Day(..day, help_text: Error(err))
              let model = update_model(model, day)
              #(model, effect.none())
            }
          }
      }

    SolveProblem(part:, tick:) -> {
      let #(day, effect) = case part {
        A -> aol_solve_a(day, tick, day_stuff.solve_a, curr_day_msg)
        B -> aol_solve_b(day, tick, day_stuff.solve_b, curr_day_msg)
      }
      let model = update_model(model, day)
      #(model, effect)
    }
  }
}

fn user_input_problem(
  day: shared.Day(problem_a, problem_b),
  parse,
  input,
  sln_solve_a,
  map_day,
  new_problem_and_tick,
) {
  let day =
    shared.Day(
      ..day,
      input:,
      part_a: shared.StuffFor(
        problem: None,
        answer: None,
        on_tick_index: day.part_a.on_tick_index + 1,
      ),
      part_b: shared.StuffFor(
        problem: None,
        answer: None,
        on_tick_index: day.part_b.on_tick_index + 1,
      ),
    )
  case parse(input) {
    Ok(parsed) -> {
      let day = shared.Day(..day, help_text: Ok("paste input here"))
      start_solving_a(day, parsed, sln_solve_a, map_day, new_problem_and_tick)
    }
    Error(err) -> {
      let day = shared.Day(..day, help_text: Error(err))
      #(day, effect.none())
    }
  }
}

fn start_solving_b(
  day: shared.Day(problem_a, problem_b),
  parsed,
  sln_solve_b,
  map_day,
  new_problem_and_tick,
) -> #(shared.Day(problem_a, problem_b), effect.Effect(Message)) {
  let #(problem, tick_duration) = new_problem_and_tick(parsed)
  let day =
    shared.Day(
      ..day,
      help_text: Ok("paste input here"),
      part_b: shared.StuffFor(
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
  day: shared.Day(problem_a, problem_b),
  parsed,
  sln_solve_a,
  map_day,
  new_problem_and_tick,
) -> #(shared.Day(problem_a, problem_b), effect.Effect(Message)) {
  let #(problem, tick_duration) = new_problem_and_tick(parsed)
  let day =
    shared.Day(
      ..day,
      help_text: Ok("paste input here"),
      part_a: shared.StuffFor(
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
  day: shared.Day(problem_a, problem_b),
  tick: TimerTick,
  sln_solve_a,
  map_day,
) -> #(shared.Day(problem_a, problem_b), effect.Effect(Message)) {
  case day.part_a.on_tick_index == tick.index {
    False -> #(day, effect.none())
    True ->
      case day.part_a.problem {
        None -> #(day, effect.none())
        Some(problem) -> {
          case sln_solve_a(problem) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_a = shared.StuffFor(..day.part_a, answer:)
              let day = shared.Day(..day, part_a:)
              #(day, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_a = shared.StuffFor(..day.part_a, problem:)
              let day = shared.Day(..day, part_a:)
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
  day: shared.Day(problem_a, problem_b),
  tick: TimerTick,
  sln_solve_b,
  map_day,
) -> #(shared.Day(problem_a, problem_b), effect.Effect(Message)) {
  case day.part_b.on_tick_index == tick.index {
    False -> #(day, effect.none())
    True ->
      case day.part_b.problem {
        None -> #(day, effect.none())
        Some(problem) -> {
          case sln_solve_b(problem) {
            Ok(answer) -> {
              let answer = Some(answer)
              let part_b = shared.StuffFor(..day.part_b, answer:)
              let day = shared.Day(..day, part_b:)
              #(day, effect.none())
            }
            Error(problem) -> {
              let problem = Some(problem)
              let part_b = shared.StuffFor(..day.part_b, problem:)
              let day = shared.Day(..day, part_b:)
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
