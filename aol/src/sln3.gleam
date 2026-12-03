import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/set.{type Set}
import gleam/string
import lustre/attribute as a
import lustre/element
import lustre/element/html as h
import paint
import paint/encode

pub type PointA {
  PointA(x: Int, y: Int)
}

pub type Problem {
  Problem(
    // don't actually need to do 2x int.range just to go over each tree as start xdd
    possible_starting_trees: List(PointA),
    trees_xy: Set(PointA),
    square_counter: Int,
    try_square_size: Int,
    max_x: Int,
    max_y: Int,
  )
}

pub fn new_problem_and_tick_a(stuff_idk) {
  // maybe parse should return a new Problem but whatever
  let #(possible_starting_trees, trees_xy, max_x, max_y) = stuff_idk
  #(
    Some(Problem(
      possible_starting_trees:,
      try_square_size: 0,
      square_counter: 0,
      trees_xy:,
      max_x:,
      max_y:,
    )),
    10_000 / int.max(max_x * max_y, 5),
  )
}

pub fn new_problem_and_tick_b(stuff_idk) {
  todo
}

pub fn solve_a(problem: Problem) {
  case problem.possible_starting_trees {
    [] -> {
      Ok("answer: " <> int.to_string(problem.square_counter) <> " tree squares")
    }
    [top_left, ..rest] -> {
      let try_square_size = problem.try_square_size + 1
      let bottom_right =
        PointA(top_left.x + try_square_size, top_left.y + try_square_size)
      case bottom_right.x < problem.max_x && bottom_right.y < problem.max_y {
        False ->
          // reached end of input size
          // not going to tick again, just go to next tree and start trying from there
          solve_a(
            Problem(
              ..problem,
              possible_starting_trees: rest,
              try_square_size: 0,
            ),
          )
        True -> {
          let square_counter = case
            problem.trees_xy
            |> set.contains(PointA(bottom_right.x, bottom_right.y))
            && problem.trees_xy
            |> set.contains(PointA(top_left.x, bottom_right.y))
            && problem.trees_xy
            |> set.contains(PointA(bottom_right.x, top_left.y))
          {
            True -> problem.square_counter + 1
            False -> problem.square_counter
          }
          Error(Problem(..problem, square_counter:, try_square_size:))
        }
      }
    }
  }
}

pub fn solve_b(problem) {
  todo
}

pub fn viz_a(problem: Option(Problem)) {
  case problem {
    None -> element.none()
    Some(problem) -> {
      h.div([], [
        h.p([], [
          h.text("squares found " <> int.to_string(problem.square_counter)),
        ]),
        draw_forest(problem),
      ])
    }
  }
}

fn draw_forest(problem: Problem) -> element.Element(a) {
  problem.trees_xy
  |> set.to_list
  |> list.map(fn(tree) {
    echo tree
    paint.text("🌳", 10)
    |> paint.translate_x(position(tree.x))
    |> paint.translate_y(position(tree.y))
  })
  |> paint.combine
  |> wish_they_provide_to_lustre_idc_abt_standards
}

fn position(p) {
  int.to_float({ p * 15 } + 30)
}

fn wish_they_provide_to_lustre_idc_abt_standards(picture) {
  // https://github.com/adelhult/paint/blob/main/demos/with_lustre/src/with_lustre.gleam
  element.element(
    "paint-canvas",
    [a.attribute("picture", encode.to_string(picture))],
    [],
  )
}

pub fn viz_b(problem) {
  h.text("todo")
}

pub const example =
  "#.#.#
.....
#.#.#
.....
#.#.#"

pub fn parse(input: String) {
  let input =
    input
    |> string.trim
    |> string.split("\n")
    |> list.filter(fn(s) { s != "" })
    |> list.map(string.to_graphemes)

  let max_y = list.length(input)
  case input {
    [] -> Error("can't be empty")
    [first_row, ..] -> {
      let max_x = list.length(first_row)
      let all_trees =
        input
        |> list.index_fold(from: Ok([]), with: fn(outer, row, colnum) {
          row
          |> list.index_fold(from: outer, with: fn(inner, spot, rownum) {
            case inner {
              Ok(inner) ->
                case spot {
                  "#" -> Ok([PointA(x: rownum, y: colnum), ..inner])
                  "." -> Ok(inner)
                  _ -> Error("# or . only")
                }
              Error(err) -> Error(err)
            }
          })
        })
      case all_trees {
        Error(err) -> Error(err)
        Ok(all_trees) -> {
          let all_trees = list.reverse(all_trees)
          let trees_xy =
            input
            |> list.index_fold(
              from: set.new(),
              with: fn(outer_tree_acc, row, colnum) {
                row
                |> list.index_fold(
                  from: outer_tree_acc,
                  with: fn(inner_tree_acc, spot, rownum) {
                    case spot {
                      "#" ->
                        inner_tree_acc
                        |> set.insert(PointA(x: rownum, y: colnum))
                      "." -> inner_tree_acc
                      _ -> panic as "idk checked list already whatever"
                    }
                  },
                )
              },
            )
          Ok(#(all_trees, trees_xy, max_x, max_y))
        }
      }
    }
  }
}
