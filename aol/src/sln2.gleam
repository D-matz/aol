// import gerbil/axis
// import gerbil/chart
// import gleam/dict.{type Dict}
// import gleam/int
// import gleam/list
// import gleam/option.{type Option, None, Some}
// import gleam/result
// import gleam/string
// import lustre/attribute as a
// import lustre/effect
// import lustre/element
// import shared
// import tick

// fn to_letter(s: String) {
//   case s {
//     "r" -> Ok(R)
//     "o" -> Ok(O)
//     "y" -> Ok(Y)
//     "g" -> Ok(G)
//     "b" -> Ok(Bl)
//     "v" -> Ok(V)
//     _ -> Error(Nil)
//   }
// }

// pub type Letter {
//   R
//   O
//   Y
//   G
//   Bl
//   V
// }

// pub fn init() {
//   Model("vbgyor", Ok("paste input here"), None, None, 0, None, None, 0)
// }

// pub type Model {
//   Model(
//     input: String,
//     help_text: Result(String, String),
//     problem_a: Option(Problem),
//     answer_a: Option(String),
//     a_on_tick_index: Int,
//     problem_b: Option(Problem),
//     answer_b: Option(String),
//     b_on_tick_index: Int,
//   )
// }

// pub type Problem {
//   Problem(travel_over: List(Letter), total_distance: Int)
// }

// pub type Message {
//   UserInputProblem(String)
//   UserClickProblem(Part)
//   SolveProblem(part: Part, tick: TimerTick)
// }

// pub type TimerTick {
//   TimerTick(millisec: Int, index: Int)
// }

// pub type Part {
//   A
//   B
// }

// pub fn update(model: Model, message: Message) {
//   case message {
//     UserInputProblem(input) -> {
//       let model =
//         Model(
//           ..model,
//           input:,
//           answer_a: None,
//           problem_a: None,
//           a_on_tick_index: model.a_on_tick_index + 1,
//           answer_b: None,
//           b_on_tick_index: model.b_on_tick_index + 1,
//           problem_b: None,
//         )
//       parse_input(model, start_solving_a)
//     }
//     SolveProblem(A, tick) -> solvea(model, tick)
//     SolveProblem(B, tick) -> solveb(model, tick)
//     UserClickProblem(A) -> parse_input(model, start_solving_a)
//     UserClickProblem(B) -> parse_input(model, start_solving_b)
//   }
// }

// fn parse_input(model: Model, start) {
//   case
//     model.input
//     |> string.trim
//     |> string.to_graphemes
//     |> list.map(to_letter)
//     |> result.all
//   {
//     Ok(nums) -> {
//       let model = Model(..model, help_text: Ok("paste input here"))
//       start(model, nums)
//     }
//     Error(_) -> {
//       let model = Model(..model, help_text: Error("invalid input"))
//       #(model, effect.none())
//     }
//   }
// }

// fn start_solving_a(
//   model: Model,
//   letters: List(Letter),
// ) -> #(Model, effect.Effect(Message)) {
//   let tick_ms = 10_000 / int.max(list.length(letters), 5)
//   let model =
//     Model(
//       ..model,
//       a_on_tick_index: model.a_on_tick_index + 1,
//       problem_a: Some(Problem(travel_over: letters, total_distance: 0)),
//     )
//   solvea(model, TimerTick(tick_ms, model.a_on_tick_index))
// }

// fn start_solving_b(
//   model: Model,
//   nums: List(Letter),
// ) -> #(Model, effect.Effect(Message)) {
//   let tick_ms = 10_000 / int.max(list.length(nums), 5)
//   let model =
//     Model(..model, b_on_tick_index: model.b_on_tick_index + 1, problem_b: todo)
//   solveb(model, TimerTick(tick_ms, model.b_on_tick_index))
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
//               let model = Model(..model, problem_a:)
//               let next_tick =
//                 tick.delay(after: tick.millisec, run: SolveProblem(A, tick))
//               #(model, next_tick)
//             }
//             Done(problem_a) -> {
//               let model = Model(..model, answer_a:)
//               #(model, effect.none())
//             }
//           }
//         }
//       }
//   }
// }

// fn actual_sln(letters: Problem) {
//   todo
// }

// fn solvea(model: Model, tick: TimerTick) {
//   case model.a_on_tick_index == tick.index {
//     False -> #(model, effect.none())
//     True ->
//       case model.problem_a {
//         None -> #(model, effect.none())
//         Some(nums) -> {
//           case nums.from {
//             [] -> {
//               let num_counts =
//                 nums.into
//                 |> dict.to_list
//                 |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
//                 |> list.reverse
//               //only difference
//               let answer = case num_counts {
//                 [a, b, c, ..] ->
//                   "answer: "
//                   <> int.to_string(a.0)
//                   <> " * "
//                   <> int.to_string(b.0)
//                   <> " * "
//                   <> int.to_string(c.0)
//                   <> " = "
//                   <> int.to_string(a.0 * b.0 * c.0)

//                 _ -> "need at least 3 unique ids"
//               }
//               let model = Model(..model, answer_a: Some(answer))
//               #(model, effect.none())
//             }
//             [num, ..rest] -> {
//               let into = case nums.into |> dict.get(num) {
//                 Ok(count) -> nums.into |> dict.insert(num, count + 1)
//                 Error(_) -> nums.into |> dict.insert(num, 1)
//               }
//               let model = Model(..model, problem_a: Some(Problem(rest, into:)))
//               let next_tick =
//                 tick.delay(after: tick.millisec, run: SolveProblem(A, tick))
//               #(model, next_tick)
//             }
//           }
//         }
//       }
//   }
// }

// fn solveb(model: Model, tick: TimerTick) {
//   case model.b_on_tick_index == tick.index {
//     False -> #(model, effect.none())
//     True ->
//       case model.problem_b {
//         None -> #(model, effect.none())
//         Some(nums) -> {
//           case nums.from {
//             [] -> {
//               let num_counts =
//                 nums.into
//                 |> dict.to_list
//                 |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
//               let answer = case num_counts {
//                 [a, b, c, ..] ->
//                   "answer: "
//                   <> int.to_string(a.0)
//                   <> " * "
//                   <> int.to_string(b.0)
//                   <> " * "
//                   <> int.to_string(c.0)
//                   <> " = "
//                   <> int.to_string(a.0 * b.0 * c.0)

//                 _ -> "need at least 3 unique ids"
//               }
//               let model = Model(..model, answer_b: Some(answer))
//               #(model, effect.none())
//             }
//             [num, ..rest] -> {
//               let into = case nums.into |> dict.get(num) {
//                 Ok(count) -> nums.into |> dict.insert(num, count + 1)
//                 Error(_) -> nums.into |> dict.insert(num, 1)
//               }
//               let model = Model(..model, problem_b: Some(Problem(rest, into:)))
//               let next_tick =
//                 tick.delay(after: tick.millisec, run: SolveProblem(B, tick))
//               #(model, next_tick)
//             }
//           }
//         }
//       }
//   }
// }

// pub fn viz_1a(problem_a: Option(Problem)) {
//   case problem_a {
//     None -> element.none()
//     Some(problem_a) -> {
//       let count_list: List(#(Int, Int)) =
//         problem_a.into
//         |> dict.to_list

//       let most_common_ids = case problem_a.from {
//         [] ->
//           count_list
//           |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
//           |> list.reverse
//           |> list.take(3)
//         _ -> []
//       }

//       let highest_count =
//         list.max(count_list, fn(a, b) { int.compare(a.1, b.1) })
//       let max_y = case highest_count {
//         Error(_) -> 10
//         Ok(highest_count) -> int.max(10, highest_count.1)
//       }

//       let num_counts =
//         count_list
//         |> list.map(fn(num_count) {
//           chart.bar(
//             category: int.to_string(num_count.0),
//             start: 0,
//             end: num_count.1,
//             attributes: [
//               case most_common_ids |> list.contains(num_count) {
//                 True -> a.style("fill", "blue")
//                 False -> a.none()
//               },
//             ],
//           )
//         })
//       // since we dont want ticks if above a certain number of ids,
//       // dont need to keep counting whole list.length
//       // I have not benchmarked if this is faster or not,
//       // but in the spirit of christmas, I like how it looks like a hill you could sled down
//       let x_axis = case count_list {
//         []
//         | [_]
//         | [_, _]
//         | [_, _, _]
//         | [_, _, _, _]
//         | [_, _, _, _, _]
//         | [_, _, _, _, _, _]
//         | [_, _, _, _, _, _, _]
//         | [_, _, _, _, _, _, _, _]
//         | [_, _, _, _, _, _, _, _, _] ->
//           axis.categorical() |> axis.show_labels(fn(label) { label })
//         _ -> axis.categorical()
//       }
//       chart.new(x: x_axis, y: axis.int() |> axis.max(max_y))
//       |> chart.add(chart.vertical_bars([], num_counts))
//       |> chart.to_svg
//     }
//   }
// }

// pub fn viz_1b(problem_b: Option(Problem)) {
//   case problem_b {
//     None -> element.none()
//     Some(problem_b) -> {
//       let count_list: List(#(Int, Int)) =
//         problem_b.into
//         |> dict.to_list

//       let least_common_ids = case problem_b.from {
//         [] ->
//           count_list
//           |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
//           |> list.take(3)
//         _ -> []
//       }
//       let highest_count =
//         list.max(count_list, fn(a, b) { int.compare(a.1, b.1) })
//       let max_y = case highest_count {
//         Error(_) -> 10
//         Ok(highest_count) -> int.max(10, highest_count.1)
//       }

//       let num_counts =
//         count_list
//         |> list.map(fn(num_count) {
//           chart.bar(
//             category: int.to_string(num_count.0),
//             start: 0,
//             end: num_count.1,
//             attributes: [
//               case least_common_ids |> list.contains(num_count) {
//                 True -> a.style("fill", "blue")
//                 False -> a.none()
//               },
//             ],
//           )
//         })
//       let x_axis = case count_list {
//         []
//         | [_]
//         | [_, _]
//         | [_, _, _]
//         | [_, _, _, _]
//         | [_, _, _, _, _]
//         | [_, _, _, _, _, _]
//         | [_, _, _, _, _, _, _]
//         | [_, _, _, _, _, _, _, _]
//         | [_, _, _, _, _, _, _, _, _] ->
//           axis.categorical() |> axis.show_labels(fn(label) { label })
//         _ -> axis.categorical()
//       }
//       chart.new(x: x_axis, y: axis.int() |> axis.max(max_y))
//       |> chart.add(chart.vertical_bars([], num_counts))
//       |> chart.to_svg
//     }
//   }
// }

// pub fn view(model: Model) -> element.Element(Message) {
//   shared.problem(
//     "Day 1",
//     shared.solve_btn(UserClickProblem(A), "Most common IDs", model.help_text),
//     model.answer_a,
//     viz_1a(model.problem_a),
//     shared.solve_btn(UserClickProblem(B), "Least common IDs", model.help_text),
//     model.answer_b,
//     viz_1b(model.problem_b),
//     model.help_text,
//     shared.problem_input(UserInputProblem, model.input),
//   )
// }
