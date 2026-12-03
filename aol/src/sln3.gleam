// import gerbil/axis
// import gerbil/chart
// import gleam/dict.{type Dict}
// import gleam/int
// import gleam/list
// import gleam/option.{type Option, None, Some}
// import gleam/result
// import gleam/set.{type Set}
// import gleam/string
// import lustre/attribute as a
// import lustre/element
//
// pub type Point {
//   Point(x: Float, y: Float)
// }
//
// pub type Problem {
//   Problem(
//     square_counter: Int,
//     trees_xy: Set(Point),
//     on_x: Int,
//     on_y: Int,
//     max_x: Int,
//     max_y: Int,
//   )
// }
//
// pub fn new_problem_and_tick(input) {
//   #(
//     Some(Problem(from: input, into: dict.new())),
//     10_000 / int.max(list.length(input), 5),
//   )
// }
//
// pub type SolveFor {
//   Highest
//   Lowest
// }
//
// pub fn solve_a(nums) {
//   solve(nums, Highest)
// }
//
// pub fn solve_b(nums) {
//   solve(nums, Lowest)
// }
//
// fn solve(nums: Problem1, part_wants: SolveFor) {
//   case nums.from {
//     [] -> {
//       let num_counts =
//         nums.into
//         |> dict.to_list
//         |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
//
//       // only difference between a and b
//       let num_counts = case part_wants {
//         Highest -> list.reverse(num_counts)
//         Lowest -> num_counts
//       }
//
//       let answer = case num_counts {
//         [a, b, c, ..] ->
//           "answer: "
//           <> int.to_string(a.0)
//           <> " * "
//           <> int.to_string(b.0)
//           <> " * "
//           <> int.to_string(c.0)
//           <> " = "
//           <> int.to_string(a.0 * b.0 * c.0)
//
//         _ -> "need at least 3 unique ids"
//       }
//       Ok(answer)
//     }
//     [num, ..rest] -> {
//       let into = case nums.into |> dict.get(num) {
//         Ok(count) -> nums.into |> dict.insert(num, count + 1)
//         Error(_) -> nums.into |> dict.insert(num, 1)
//       }
//       Error(Problem1(rest, into:))
//     }
//   }
// }
//
// pub fn viz_1a(problem1a: Option(Problem1)) {
//   case problem1a {
//     None -> element.none()
//     Some(problem1a) -> {
//       let count_list: List(#(Int, Int)) =
//         problem1a.into
//         |> dict.to_list
//
//       let most_common_ids = case problem1a.from {
//         [] ->
//           count_list
//           |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
//           |> list.reverse
//           |> list.take(3)
//         _ -> []
//       }
//
//       let highest_count =
//         list.max(count_list, fn(a, b) { int.compare(a.1, b.1) })
//       let max_y = case highest_count {
//         Error(_) -> 10
//         Ok(highest_count) -> int.max(10, highest_count.1)
//       }
//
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
//
// pub fn viz_1b(problem1b: Option(Problem1)) {
//   case problem1b {
//     None -> element.none()
//     Some(problem1b) -> {
//       let count_list: List(#(Int, Int)) =
//         problem1b.into
//         |> dict.to_list
//
//       let least_common_ids = case problem1b.from {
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
//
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
//
// pub const example =
//   "57
// 57
// 55
// 57
// 76
// 78
// 57
// 45
// 43
// 78
// 43
// 76
// 43
// 78
// 57
// 45
// 57
// 76
// 43
// 43
// 76"
//
// pub fn parse(input: String) {
//   input
//   |> string.trim
//   |> string.split("\n")
//   |> list.filter(fn(s) { s != "" })
//   |> list.map(int.parse)
//   |> result.all
//   |> result.replace_error("invalid input")
// }
