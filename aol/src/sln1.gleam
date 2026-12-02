import gerbil/axis
import gerbil/chart
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import lustre/attribute as a
import lustre/effect
import lustre/element
import shared
import tick

pub fn init() {
  Model(
    "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76",
    Ok("paste input here"),
    None,
    None,
    0,
    None,
    None,
    0,
  )
}

pub type Model {
  Model(
    input: String,
    help_text: Result(String, String),
    problem1a: Option(Problem1),
    answer1a: Option(String),
    a_on_tick_index: Int,
    problem1b: Option(Problem1),
    answer1b: Option(String),
    b_on_tick_index: Int,
  )
}

pub type Problem1 {
  Problem1(from: List(Int), into: Dict(Int, Int))
}

pub type Message {
  UserInputProblem1(String)
  UserClickProblem1(Part)
  SolveProblem1(part: Part, tick: TimerTick)
}

pub type TimerTick {
  TimerTick(millisec: Int, index: Int)
}

pub type Part {
  A
  B
}

pub fn update(model: Model, message: Message) {
  case message {
    UserInputProblem1(input) -> {
      let model =
        Model(
          ..model,
          input:,
          answer1a: None,
          problem1a: None,
          // adding tick index twice maybe but whatever and need to ignore old ticks
            a_on_tick_index: model.a_on_tick_index + 1,
          answer1b: None,
          b_on_tick_index: model.b_on_tick_index + 1,
          problem1b: None,
        )
      parse_input(model, start_solving_1a)
    }
    SolveProblem1(A, tick) -> solve1a(model, tick)
    SolveProblem1(B, tick) -> solve1b(model, tick)
    UserClickProblem1(A) -> parse_input(model, start_solving_1a)
    UserClickProblem1(B) -> parse_input(model, start_solving_1b)
  }
}

fn parse_input(model: Model, start) {
  case
    model.input
    |> string.trim
    |> string.split("\n")
    |> list.filter(fn(s) { s != "" })
    |> list.map(int.parse)
    |> result.all
  {
    Ok(nums) -> {
      let model = Model(..model, help_text: Ok("paste input here"))
      start(model, nums)
    }
    Error(_) -> {
      let model = Model(..model, help_text: Error("invalid input"))
      #(model, effect.none())
    }
  }
}

fn start_solving_1a(
  model: Model,
  nums: List(Int),
) -> #(Model, effect.Effect(Message)) {
  let tick_ms = 10_000 / int.max(list.length(nums), 5)
  let model =
    Model(
      ..model,
      a_on_tick_index: model.a_on_tick_index + 1,
      problem1a: Some(Problem1(from: nums, into: dict.new())),
    )
  solve1a(model, TimerTick(tick_ms, model.a_on_tick_index))
}

fn start_solving_1b(
  model: Model,
  nums: List(Int),
) -> #(Model, effect.Effect(Message)) {
  let tick_ms = 10_000 / int.max(list.length(nums), 5)
  let model =
    Model(
      ..model,
      b_on_tick_index: model.b_on_tick_index + 1,
      problem1b: Some(Problem1(from: nums, into: dict.new())),
    )
  solve1b(model, TimerTick(tick_ms, model.b_on_tick_index))
}

fn solve1a(model: Model, tick: TimerTick) {
  case model.a_on_tick_index == tick.index {
    False -> #(model, effect.none())
    True ->
      case model.problem1a {
        None -> #(model, effect.none())
        Some(nums) -> {
          case nums.from {
            [] -> {
              let num_counts =
                nums.into
                |> dict.to_list
                |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
                |> list.reverse
              //only difference
              let answer = case num_counts {
                [a, b, c, ..] ->
                  "answer: "
                  <> int.to_string(a.0)
                  <> " * "
                  <> int.to_string(b.0)
                  <> " * "
                  <> int.to_string(c.0)
                  <> " = "
                  <> int.to_string(a.0 * b.0 * c.0)

                _ -> "need at least 3 unique ids"
              }
              let model = Model(..model, answer1a: Some(answer))
              #(model, effect.none())
            }
            [num, ..rest] -> {
              let into = case nums.into |> dict.get(num) {
                Ok(count) -> nums.into |> dict.insert(num, count + 1)
                Error(_) -> nums.into |> dict.insert(num, 1)
              }
              let model = Model(..model, problem1a: Some(Problem1(rest, into:)))
              let next_tick =
                tick.delay(after: tick.millisec, run: SolveProblem1(A, tick))
              #(model, next_tick)
            }
          }
        }
      }
  }
}

fn solve1b(model: Model, tick: TimerTick) {
  case model.b_on_tick_index == tick.index {
    False -> #(model, effect.none())
    True ->
      case model.problem1b {
        None -> #(model, effect.none())
        Some(nums) -> {
          case nums.from {
            [] -> {
              let num_counts =
                nums.into
                |> dict.to_list
                |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
              let answer = case num_counts {
                [a, b, c, ..] ->
                  "answer: "
                  <> int.to_string(a.0)
                  <> " * "
                  <> int.to_string(b.0)
                  <> " * "
                  <> int.to_string(c.0)
                  <> " = "
                  <> int.to_string(a.0 * b.0 * c.0)

                _ -> "need at least 3 unique ids"
              }
              let model = Model(..model, answer1b: Some(answer))
              #(model, effect.none())
            }
            [num, ..rest] -> {
              let into = case nums.into |> dict.get(num) {
                Ok(count) -> nums.into |> dict.insert(num, count + 1)
                Error(_) -> nums.into |> dict.insert(num, 1)
              }
              let model = Model(..model, problem1b: Some(Problem1(rest, into:)))
              let next_tick =
                tick.delay(after: tick.millisec, run: SolveProblem1(B, tick))
              #(model, next_tick)
            }
          }
        }
      }
  }
}

pub fn viz_1a(problem1a: Option(Problem1)) {
  case problem1a {
    None -> element.none()
    Some(problem1a) -> {
      let count_list: List(#(Int, Int)) =
        problem1a.into
        |> dict.to_list

      let most_common_ids = case problem1a.from {
        [] ->
          count_list
          |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
          |> list.reverse
          |> list.take(3)
        _ -> []
      }

      let highest_count =
        list.max(count_list, fn(a, b) { int.compare(a.1, b.1) })
      let max_y = case highest_count {
        Error(_) -> 10
        Ok(highest_count) -> int.max(10, highest_count.1)
      }

      let num_counts =
        count_list
        |> list.map(fn(num_count) {
          chart.bar(
            category: int.to_string(num_count.0),
            start: 0,
            end: num_count.1,
            attributes: [
              case most_common_ids |> list.contains(num_count) {
                True -> a.style("fill", "blue")
                False -> a.none()
              },
            ],
          )
        })
      // since we dont want ticks if above a certain number of ids,
      // dont need to keep counting whole list.length
      // I have not benchmarked if this is faster or not,
      // but in the spirit of christmas, I like how it looks like a hill you could sled down
      let x_axis = case count_list {
        []
        | [_]
        | [_, _]
        | [_, _, _]
        | [_, _, _, _]
        | [_, _, _, _, _]
        | [_, _, _, _, _, _]
        | [_, _, _, _, _, _, _]
        | [_, _, _, _, _, _, _, _]
        | [_, _, _, _, _, _, _, _, _] ->
          axis.categorical() |> axis.show_labels(fn(label) { label })
        _ -> axis.categorical()
      }
      chart.new(x: x_axis, y: axis.int() |> axis.max(max_y))
      |> chart.add(chart.vertical_bars([], num_counts))
      |> chart.to_svg
    }
  }
}

pub fn viz_1b(problem1b: Option(Problem1)) {
  case problem1b {
    None -> element.none()
    Some(problem1b) -> {
      let count_list: List(#(Int, Int)) =
        problem1b.into
        |> dict.to_list

      let least_common_ids = case problem1b.from {
        [] ->
          count_list
          |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
          |> list.take(3)
        _ -> []
      }
      let highest_count =
        list.max(count_list, fn(a, b) { int.compare(a.1, b.1) })
      let max_y = case highest_count {
        Error(_) -> 10
        Ok(highest_count) -> int.max(10, highest_count.1)
      }

      let num_counts =
        count_list
        |> list.map(fn(num_count) {
          chart.bar(
            category: int.to_string(num_count.0),
            start: 0,
            end: num_count.1,
            attributes: [
              case least_common_ids |> list.contains(num_count) {
                True -> a.style("fill", "blue")
                False -> a.none()
              },
            ],
          )
        })
      let x_axis = case count_list {
        []
        | [_]
        | [_, _]
        | [_, _, _]
        | [_, _, _, _]
        | [_, _, _, _, _]
        | [_, _, _, _, _, _]
        | [_, _, _, _, _, _, _]
        | [_, _, _, _, _, _, _, _]
        | [_, _, _, _, _, _, _, _, _] ->
          axis.categorical() |> axis.show_labels(fn(label) { label })
        _ -> axis.categorical()
      }
      chart.new(x: x_axis, y: axis.int() |> axis.max(max_y))
      |> chart.add(chart.vertical_bars([], num_counts))
      |> chart.to_svg
    }
  }
}

pub fn view(model: Model) -> element.Element(Message) {
  shared.problem(
    "Day 1",
    shared.solve_btn(UserClickProblem1(A), "Most common IDs", model.help_text),
    model.answer1a,
    viz_1a(model.problem1a),
    shared.solve_btn(UserClickProblem1(B), "Least common IDs", model.help_text),
    model.answer1b,
    viz_1b(model.problem1b),
    model.help_text,
    shared.problem_input(UserInputProblem1, model.input),
  )
}
