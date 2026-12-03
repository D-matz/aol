import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/set.{type Set}
import gleam/string
import gleam_community/colour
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
    // just to show last square that worked in viz
    last: Option(GoodSquare),
  )
}

pub type GoodSquare {
  GoodSquare(
    top_left: PointA,
    top_right: PointA,
    bottom_right: PointA,
    bottom_left: PointA,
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
      last: None,
    )),
    int.min(625_000 / { max_x * max_x * max_y * max_y }, 1000),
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
          let #(square_counter, last) = case
            problem.trees_xy
            |> set.contains(PointA(bottom_right.x, bottom_right.y))
            && problem.trees_xy
            |> set.contains(PointA(top_left.x, bottom_right.y))
            && problem.trees_xy
            |> set.contains(PointA(bottom_right.x, top_left.y))
          {
            True -> #(
              problem.square_counter + 1,
              Some(GoodSquare(
                top_left:,
                top_right: PointA(bottom_right.x, top_left.y),
                bottom_right: PointA(bottom_right.x, bottom_right.y),
                bottom_left: PointA(top_left.x, bottom_right.y),
              )),
            )
            False -> #(problem.square_counter, problem.last)
          }
          Error(Problem(..problem, square_counter:, try_square_size:, last:))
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
  case problem.possible_starting_trees {
    [] -> element.none()
    [top_left, ..] -> {
      let tree_spacing =
        15
        - { { problem.max_x |> int.min(problem.max_y) |> int.min(150) } / 11 }
      let position = fn(p) { int.to_float({ p * tree_spacing } + 15) }
      let top_right = PointA(top_left.x + problem.try_square_size, top_left.y)
      let bottom_right =
        PointA(
          top_left.x + problem.try_square_size,
          top_left.y + problem.try_square_size,
        )
      let bottom_left = PointA(top_left.x, top_left.y + problem.try_square_size)
      let square =
        draw_square(top_left, top_right, bottom_right, bottom_left, position)
        |> paint.stroke(colour.dark_gray, 5.0)
      let forest =
        problem.trees_xy
        |> set.to_list
        |> list.map(fn(tree) {
          paint.text("🌳", 13)
          |> paint.translate_x(position(tree.x))
          |> paint.translate_y(position(tree.y))
        })
        |> paint.combine
        |> paint.concat(square)
      let forest = case problem.last {
        None -> forest
        Some(last) ->
          forest
          |> paint.concat(
            draw_square(
              last.top_left,
              last.top_right,
              last.bottom_right,
              last.bottom_left,
              position,
            )
            |> paint.stroke(colour.red, 5.0),
          )
      }
      forest |> wish_they_provide_to_lustre_idc_abt_standards
    }
  }
}

fn draw_square(
  top_left: PointA,
  top_right: PointA,
  bottom_right: PointA,
  bottom_left: PointA,
  position,
) -> paint.Picture {
  let square =
    [top_right, bottom_right, bottom_left, top_left]
    |> list.map(fn(point: PointA) {
      #(position(point.x) +. 10.0, position(point.y)) |> paint.path_line
    })
  paint.path(#(position(top_left.x) +. 10.0, position(top_left.y)), square)
}

fn wish_they_provide_to_lustre_idc_abt_standards(picture) {
  // https://github.com/adelhult/paint/blob/main/demos/with_lustre/src/with_lustre.gleam
  element.element(
    "paint-canvas",
    [
      a.attribute("picture", encode.to_string(picture)),
      a.width(500),
      a.height(500),
    ],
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
