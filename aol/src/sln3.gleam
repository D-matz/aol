import gleam/float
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
import shared

pub const sln =
  shared.DayStuff(
    parse_a:,
    parse_b:,
    solve_a:,
    solve_b:,
    new_problem_and_tick_a:,
    new_problem_and_tick_b:,
  )

pub type Point {
  Point(x: Int, y: Int)
}

pub type ProblemA {
  ProblemA(
    // don't actually need to do 2x int.range just to go over each tree as start xdd
    possible_starting_trees: List(Point),
    trees_xy: Set(Point),
    square_counter: Int,
    try_square_size: Int,
    max_x: Int,
    max_y: Int,
    // just to show last square that worked in viz
    last: Option(GoodSquare),
    canvas_size: Int,
  )
}

pub type GoodSquare {
  GoodSquare(
    top_left: Point,
    top_right: Point,
    bottom_right: Point,
    bottom_left: Point,
  )
}

pub type ProblemB {
  ProblemB(
    // don't actually need to do 2x int.range just to go over each tree as start xdd
    possible_starting_trees: List(Point),
    trees_xy: Set(Point),
    square_counter: Int,
    // for b we try all possible opposite corners below/right of start tree
    try_opposite: Option(Point),
    max_x: Int,
    max_y: Int,
    // just to show last square that worked in viz
    last_good: Option(SquareB),
    last_any: Option(SquareB),
    canvas_size: Int,
  )
}

pub type SquareB {
  SquareB(
    top_left: Point,
    top_right: Point,
    bottom_right: Point,
    bottom_left: Point,
  )
}

pub fn new_problem_and_tick_a(stuff_idk) {
  // maybe parse should return a new Problem but whatever
  let #(possible_starting_trees, trees_xy, max_x, max_y) = stuff_idk
  #(
    Some(ProblemA(
      possible_starting_trees:,
      try_square_size: 0,
      square_counter: 0,
      trees_xy:,
      max_x:,
      max_y:,
      last: None,
      canvas_size: { int.max(max_x, max_y) * 3 } + 150,
    )),
    int.min(625_000 / { max_x * max_x * max_y * max_y }, 1000),
  )
}

pub fn new_problem_and_tick_b(
  stuff_idk: #(List(Point), Set(Point), Int, Int),
) -> #(Option(ProblemB), Int) {
  let #(possible_starting_trees, trees_xy, max_x, max_y) = stuff_idk
  #(
    Some(ProblemB(
      possible_starting_trees:,
      trees_xy:,
      square_counter: 0,
      try_opposite: None,
      max_x:,
      max_y:,
      last_good: None,
      last_any: None,
      canvas_size: { int.max(max_x, max_y) * 3 } + 150,
    )),
    int.min(625_000 / { max_x * max_x * max_y * max_y }, 1000),
  )
}

pub fn solve_a(problem: ProblemA) {
  case problem.possible_starting_trees {
    [] -> {
      Ok("answer: " <> int.to_string(problem.square_counter) <> " tree squares")
    }
    [top_left, ..rest] -> {
      let try_square_size = problem.try_square_size + 1
      let bottom_right =
        Point(top_left.x + try_square_size, top_left.y + try_square_size)
      case bottom_right.x < problem.max_x && bottom_right.y < problem.max_y {
        False ->
          // reached end of input size
          // not going to tick again, just go to next tree and start trying from there
          solve_a(
            ProblemA(
              ..problem,
              possible_starting_trees: rest,
              try_square_size: 0,
            ),
          )
        True -> {
          let #(square_counter, last) = case
            problem.trees_xy
            |> set.contains(Point(bottom_right.x, bottom_right.y))
            && problem.trees_xy
            |> set.contains(Point(top_left.x, bottom_right.y))
            && problem.trees_xy
            |> set.contains(Point(bottom_right.x, top_left.y))
          {
            True -> #(
              problem.square_counter + 1,
              Some(GoodSquare(
                top_left:,
                top_right: Point(bottom_right.x, top_left.y),
                bottom_right: Point(bottom_right.x, bottom_right.y),
                bottom_left: Point(top_left.x, bottom_right.y),
              )),
            )
            False -> #(problem.square_counter, problem.last)
          }
          Error(ProblemA(..problem, square_counter:, try_square_size:, last:))
        }
      }
    }
  }
}

pub fn solve_b(problem: ProblemB) {
  case problem.possible_starting_trees {
    [] -> {
      Ok("answer: " <> int.to_string(problem.square_counter) <> " tree squares")
    }
    [top_left, ..rest] -> {
      // when we first start trying this top left, need to start
      // could have made this not option and looked ahead one maybe instead idk
      let try_opposite = case problem.try_opposite {
        Some(try_opposite) -> try_opposite
        // pretty sure the +1 works and would get duplicate squares without it
        // eg in this but idk
        // #.#.#
        // .....
        // #.#.#
        // .....
        // #.#.#
        None -> Point(x: top_left.x, y: top_left.y + 1)
      }
      let try_opposite_x = try_opposite.x + 1
      let try_opposite = case try_opposite.x < problem.max_x {
        True -> Ok(Point(try_opposite_x, try_opposite.y))
        False -> {
          let try_opposite_y = try_opposite.y + 1
          case try_opposite_y < problem.max_y {
            True -> Ok(Point(top_left.x, try_opposite_y))
            False -> Error(Nil)
          }
        }
      }
      case try_opposite {
        Error(Nil) ->
          // reached end of input size
          // not going to tick again, just go to next tree and start trying from there
          solve_b(
            ProblemB(
              ..problem,
              possible_starting_trees: rest,
              try_opposite: None,
            ),
          )
        Ok(try_opposite) -> {
          let problem = ProblemB(..problem, try_opposite: Some(try_opposite))
          case other_two_corners(top_left, try_opposite) {
            // if not a whole number skip this point, recurse and try next for this tree
            Error(_) -> solve_b(problem)
            Ok(#(bottom_left, top_right)) -> {
              // these are off the forest square and impossible,
              // let's just skip showing them
              // I think also could say once top right y < 0 can go on to next row or something clever, but trickier
              case
                bottom_left.x < 0
                || bottom_left.y >= problem.max_y
                || top_right.y < 0
                || top_right.x > problem.max_x
                || try_opposite.x > problem.max_x
                || try_opposite.y >= problem.max_y
              {
                True -> solve_b(problem)
                False -> {
                  let try_square =
                    SquareB(
                      top_left:,
                      top_right:,
                      bottom_right: try_opposite,
                      bottom_left:,
                    )
                  let problem = ProblemB(..problem, last_any: Some(try_square))
                  Error(
                    case
                      problem.trees_xy |> set.contains(try_opposite)
                      && problem.trees_xy |> set.contains(bottom_left)
                      && problem.trees_xy |> set.contains(top_right)
                    {
                      True ->
                        ProblemB(
                          ..problem,
                          square_counter: problem.square_counter + 1,
                          last_good: Some(try_square),
                        )
                      False -> problem
                    },
                  )
                }
              }
            }
          }
        }
      }
    }
  }
}

type PointF {
  PointF(x: Float, y: Float)
}

fn other_two_corners(top_left: Point, bottom_right: Point) {
  let x_diff =
    { int.to_float(bottom_right.x) -. int.to_float(top_left.x) } /. 2.0
  let y_diff =
    { int.to_float(bottom_right.y) -. int.to_float(top_left.y) } /. 2.0
  let center_x = int.to_float(top_left.x) +. x_diff
  let center_y = int.to_float(top_left.y) +. y_diff
  let right_upper = PointF(center_x +. y_diff, center_y -. x_diff)
  let left_lower = PointF(center_x -. y_diff, center_y +. x_diff)
  case whole_num_point(right_upper) {
    Ok(right_upper) ->
      case whole_num_point(left_lower) {
        Ok(left_lower) -> Ok(#(left_lower, right_upper))
        Error(_) -> Error(Nil)
      }
    Error(_) -> Error(Nil)
  }
}

fn whole_num_point(pt: PointF) {
  let rounded_x = pt.x |> float.round
  let rounded_y = pt.y |> float.round
  case
    float.loosely_equals(pt.x, int.to_float(rounded_x), 0.000000001)
    && float.loosely_equals(pt.y, int.to_float(rounded_y), 0.000000001)
  {
    True -> Ok(Point(rounded_x, rounded_y))
    False -> Error(Nil)
  }
}

pub fn viz_a(problem: Option(ProblemA)) {
  case problem {
    None -> element.none()
    Some(problem) -> {
      h.div([], [
        h.p([], [
          h.text("squares found: " <> int.to_string(problem.square_counter)),
        ]),
        draw_forest(problem),
      ])
    }
  }
}

fn draw_forest(problem: ProblemA) -> element.Element(a) {
  case problem.possible_starting_trees {
    [] -> element.none()
    [top_left, ..] -> {
      let tree_spacing =
        15
        - { { problem.max_x |> int.min(problem.max_y) |> int.min(150) } / 11 }
      let position = fn(p) { int.to_float({ p * tree_spacing } + 15) }
      let top_right = Point(top_left.x + problem.try_square_size, top_left.y)
      let bottom_right =
        Point(
          top_left.x + problem.try_square_size,
          top_left.y + problem.try_square_size,
        )
      let bottom_left = Point(top_left.x, top_left.y + problem.try_square_size)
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
      forest
      |> wish_they_provide_to_lustre_idc_abt_standards(problem.canvas_size)
    }
  }
}

fn draw_square(
  top_left: Point,
  top_right: Point,
  bottom_right: Point,
  bottom_left: Point,
  position,
) -> paint.Picture {
  let square =
    [top_right, bottom_right, bottom_left, top_left]
    |> list.map(fn(point: Point) {
      #(position(point.x) +. 10.0, position(point.y)) |> paint.path_line
    })
  paint.path(#(position(top_left.x) +. 10.0, position(top_left.y)), square)
}

fn wish_they_provide_to_lustre_idc_abt_standards(picture, canvas_size) {
  // https://github.com/adelhult/paint/blob/main/demos/with_lustre/src/with_lustre.gleam
  element.element(
    "paint-canvas",
    [
      a.attribute("picture", encode.to_string(picture)),
      a.width(canvas_size),
      a.height(canvas_size),
    ],
    [],
  )
}

pub fn viz_b(problem: Option(ProblemB)) {
  case problem {
    None -> element.none()
    Some(problem) -> {
      h.div([], [
        h.p([], [
          h.text("squares found: " <> int.to_string(problem.square_counter)),
        ]),
        draw_forest_b(problem),
      ])
    }
  }
}

fn draw_forest_b(problem: ProblemB) -> element.Element(a) {
  case problem.possible_starting_trees {
    [] -> element.none()
    [_, ..] -> {
      let tree_spacing =
        15
        - {
          {
            problem.max_x
            |> int.min(problem.max_y)
            |> int.min(150)
          }
          / 11
        }
      let position = fn(p) { int.to_float({ p * tree_spacing } + 15) }
      let forest =
        problem.trees_xy
        |> set.to_list
        |> list.map(fn(tree) {
          paint.text("🌳", 13)
          |> paint.translate_x(position(tree.x))
          |> paint.translate_y(position(tree.y))
        })
        |> paint.combine
      let forest = case problem.last_any {
        None -> forest
        Some(last) ->
          forest
          |> paint.concat(
            draw_square_b(last, position)
            |> paint.stroke(colour.dark_gray, 5.0),
          )
      }
      let forest = case problem.last_good {
        None -> forest
        Some(last) ->
          forest
          |> paint.concat(
            draw_square_b(last, position)
            |> paint.stroke(colour.red, 5.0),
          )
      }
      forest
      |> wish_they_provide_to_lustre_idc_abt_standards(problem.canvas_size)
    }
  }
}

fn draw_square_b(from: SquareB, position) -> paint.Picture {
  let square =
    [
      from.top_right,
      from.bottom_right,
      from.bottom_left,
      from.top_left,
    ]
    |> list.map(fn(point: Point) {
      #(position(point.x) +. 10.0, position(point.y)) |> paint.path_line
    })
  paint.path(
    #(position(from.top_left.x) +. 10.0, position(from.top_left.y)),
    square,
  )
}

pub const example =
  "#.#.#
.....
#.#.#
.....
#.#.#"

pub fn parse_a(input: String) {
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
                  "#" -> Ok([Point(x: rownum, y: colnum), ..inner])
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
                        |> set.insert(Point(x: rownum, y: colnum))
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

pub fn parse_b(input: String) {
  let input =
    input
    |> string.trim
    |> string.split("\n")
    |> list.filter(fn(s) { s != "" })
    |> list.map(string.to_graphemes)

  let max_y = input |> list.length
  case input {
    [] -> Error("can't be empty")
    [first_row, ..] -> {
      let max_x = first_row |> list.length
      // idk why
      let max_x = max_x - 1
      let all_trees =
        input
        |> list.index_fold(from: Ok([]), with: fn(outer, row, colnum) {
          row
          |> list.index_fold(from: outer, with: fn(inner, spot, rownum) {
            case inner {
              Ok(inner) ->
                case spot {
                  "#" -> Ok([Point(x: rownum, y: colnum), ..inner])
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
                        |> set.insert(Point(x: rownum, y: colnum))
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
