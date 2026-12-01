import gerbil/axis
import gerbil/chart
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import lustre
import lustre/attribute as a
import lustre/effect
import lustre/element.{type Element}
import lustre/element/html as h
import lustre/event
import tick

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn init(_) {
  let model = Model("", Error("please provide problem input"), None, None, 1000)
  #(model, effect.none())
}

type Model {
  Model(
    input: String,
    help_text: Result(String, String),
    problem1a: Option(Problem1),
    problem1b: Option(Problem1),
    tick_millisec: Int,
  )
}

type Problem1 {
  Problem1(from: List(Int), into: Dict(Int, Int))
}

type Message {
  UserInputProblem1(String)
  SolveProblem1(Part)
}

type Part {
  A
  B
}

fn update(model: Model, message: Message) {
  case message {
    UserInputProblem1(input) ->
      case
        input
        |> string.trim
        |> string.split("\n")
        |> list.map(int.parse)
        |> result.all
      {
        Ok(nums) -> {
          let model =
            Model(
              ..model,
              input:,
              problem1a: Some(Problem1(from: nums, into: dict.new())),
              problem1b: Some(Problem1(from: nums, into: dict.new())),
            )
          solve1a(model)
        }
        Error(_) -> {
          let model = Model(..model, input:, help_text: Error("invalid input"))
          #(model, effect.none())
        }
      }
    SolveProblem1(A) -> solve1a(model)
    SolveProblem1(B) -> todo
  }
}

fn solve1a(model: Model) {
  case model.problem1a {
    None -> #(model, effect.none())
    Some(nums) -> {
      case nums.from {
        [] -> {
          let num_counts =
            nums.into
            |> dict.to_list
            |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
          let help_text = case num_counts {
            [a, b, c, ..] -> Ok("answer: " <> int.to_string(a.0 * b.0 * c.0))
            _ -> Error("need at least 3 unique ids")
          }
          let model = Model(..model, help_text:)
          #(model, effect.none())
        }
        [num, ..rest] -> {
          let into = case nums.into |> dict.get(num) {
            Ok(count) -> nums.into |> dict.insert(num, count + 1)
            Error(_) -> nums.into |> dict.insert(num, 1)
          }
          let model = Model(..model, problem1a: Some(Problem1(rest, into:)))
          let next_tick =
            tick.delay(after: model.tick_millisec, run: SolveProblem1(A))
          #(model, next_tick)
        }
      }
    }
  }
}

fn viz_1a(problem1a: Option(Problem1)) {
  case problem1a {
    None -> element.none()
    Some(problem1a) -> {
      let num_counts =
        problem1a.into
        |> dict.to_list
        |> list.map(fn(num_count) {
          chart.bar(
            category: int.to_string(num_count.0),
            start: 0,
            end: num_count.1,
            attributes: [],
          )
        })
      chart.new(
        x: axis.categorical() |> axis.show_labels(fn(label) { label }),
        y: axis.int(),
      )
      |> chart.add(chart.vertical_bars([], num_counts))
      |> chart.to_svg
    }
  }
}

fn view(model: Model) {
  let disable = case model.help_text {
    Ok(_) -> True
    Error(_) -> False
  }
  h.main([], [
    problem(
      "Day 1",
      solve_btn(SolveProblem1(A), "Most common IDs", disable),
      solve_btn(SolveProblem1(A), "Least common IDs", disable),
      model.help_text,
      problem_input(UserInputProblem1, model.input),
      viz_1a(model.problem1a),
    ),
  ])
}

fn problem(day, button_a, button_b, help_text, input, viz_a) {
  h.div([], [
    h.h3([], [h.text(day)]),
    h.div([], [button_a, button_b]),
    h.div([], [
      case help_text {
        Ok(help_text) -> h.text(help_text)
        // might make this red later
        Error(help_text) -> h.text(help_text)
      },
    ]),
    h.div([a.style("display", "flex")], [
      input,
      h.div(
        [
          a.style("width", "600px"),
          a.style("max-width", "80vw"),
          a.style("padding", "10px"),
        ],
        [viz_a],
      ),
    ]),
  ])
}

fn problem_input(user_type, user_text) {
  h.textarea([event.on_input(user_type), a.rows(15), a.cols(30)], user_text)
}

fn solve_btn(user_click, btn_text, disable) {
  h.button(
    [
      a.disabled(disable),
      a.style("padding", "5px"),
      a.style("margin", "5px"),
      event.on_click(user_click),
    ],
    [h.text(btn_text)],
  )
}
