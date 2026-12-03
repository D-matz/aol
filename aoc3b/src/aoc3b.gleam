import gleam/int
import gleam/list
import gleam/set
import gleam/string
import gleam/time/duration
import gleam/time/timestamp

const input =
  "#.#.#
.....
#.#.#
.....
#.#.#"

type Point {
  Point(x: Float, y: Float)
}

pub fn main() {
  let time_start = timestamp.system_time()

  // if you want to index into array use dict (problem last year...)
  // ah but instead of dict tree/empty can just do set
  let parsed = input |> string.split("\n") |> list.map(string.to_graphemes)
  let max_y = list.length(parsed)
  let assert [first_row, ..] = parsed
  let max_x = list.length(first_row)
  let trees_xy =
    parsed
    |> list.index_fold(from: set.new(), with: fn(outer_tree_acc, row, rownum) {
      row
      |> list.index_fold(
        from: outer_tree_acc,
        with: fn(inner_tree_acc, spot, colnum) {
          case spot {
            "#" -> inner_tree_acc |> set.insert(point(rownum, colnum))
            "." -> inner_tree_acc
            _ -> panic
          }
        },
      )
    })
  let time_parsed = timestamp.system_time()

  // lots of nested folds...

  // start at spot x,y and try x+1,y+1 x+2,y+2 etc

  // int range reducer takes acc first then index
  // normally wouldnt be confusing but it is if you have int acc!
  // in general i like range_map more imo that should be in stdlib
  // but here we need accumulator state from index_fold and int_range with counter
  int.range(from: 0, to: max_x, with: 0, run: fn(outer_square_count, start_x) {
    int.range(
      from: 0,
      to: max_y,
      with: outer_square_count,
      run: fn(inner_square_count, start_y) {
        //echo #(start_x, start_y)

        let start = point(start_x, start_y)
        case trees_xy |> set.contains(start) {
          False -> inner_square_count
          True -> {
            // want to try each possible square once
            // maybe try every opposite corner below/to right
            // dont want to try any possible duplicate squares
            // maybe only [y+1, max y] and [x, max x] as possible opposite corners
            // say you have (x + a, y + b) as opposite corner
            // well square means side lengths equal
            // then other two corners are ?????
            // well how do you know it's a square
            // 4 right angles and equal side lengths...
            // can kind of make a cross inside the square, midpoint of (x,y) and (opposite x, opposite y)
            // so then from ((x + opp)/2, (y + opp)/2) go out at right angles?
            // like ok (2,3) and (502,83)
            // -> midpoint is 252,43
            // distance to midpoint was 250 x, 40 y
            // need to go up/down by 250, left/right by 40
            // so (252 + 40, 43 - 250) and (252 - 40, 43 + 250)
            // ok and this is square? (2,3) (292, -207) (212, 293) (502,83)
            // ok so formula, x_diff = (x - opp_x) /2, y_diff = (y - opp_y) /2
            // center = (x1 + x_diff, y1 + y_diff)
            // right/upper = (center_x + y_diff, center_y - x_diff)
            // left/lower = (center_x - y_diff, center_y + x_diff)
            // https://playground.gleam.run/#N4IgbgpgTgzglgewHYgFwEYA0IDGyAuES+aIADgK4BGABAGZI0C2AhnEgBQCUNwAOoxoQcACwQ0E+EdAD6+AO4IZeKEmgwOABQTt8HAEyYaAZi5HtujgFYADIZoAOU1wE0aAOTgAbAQF8BAvgAnmQQNBbEvK7hOsQcAB6oNACSxEZBSan4Lkj+SAIMElKyCkoqarAc+AhkMl4QdPhJEfhGVJLVTDJQcADmIk0xujz8gvX4NPEyACZwdHQ0ALy8NO34nd19AwB08TQAtDTVtfWNuzS+NAD0NPrR4zRBM3MLy8CrHQhdPf3420EHI41OoNP4Ay43O5jCATHBEQhQJZDOLHEFnPYAakmz3mRlRpzBNCxT1m8xybgePwGMgoZFCiOWLQ4cOI0HOxJxdCMLIR/0BU1JdHJNAeBLqCHk0CRTJ5bL2hxJL258LZAKxApewoAxBwxV4JdAjFT8DS6dAcnkQL4gA=
            // maybe also need float
            // ok so which opposite x and y? just dont want to repeat squares
            // yeah I think [y+1, max y] and [x, max x] and any opposite corners you would have gotten on equal y you will get with equal x and the point that would have been opposite is just a corner

            int.range(
              from: start_x,
              to: max_x,
              with: inner_square_count,
              run: fn(opp_outer_square_count, opposite_x) {
                int.range(
                  from: start_y + 1,
                  to: max_y,
                  with: opp_outer_square_count,
                  run: fn(opp_inner_square_count, opposite_y) {
                    case
                      have_square(
                        trees_xy,
                        start,
                        point(opposite_x, opposite_y),
                      )
                    {
                      True -> opp_inner_square_count + 1
                      False -> opp_inner_square_count
                    }
                  },
                )
              },
            )
            // let num_possible_x = max_x - start_x
            // let num_possible_y = max_y - start_y
            // let num_possible = int.min(num_possible_x, num_possible_y)
            // int.range(
            //   from: 1,
            //   to: num_possible,
            //   with: inner_square_count,
            //   run: fn(final_square_count_xd, square_size) {
            //     let have_square =
            //       have_xy(start_x, start_y + square_size)
            //       && have_xy(start_x + square_size, start_y)
            //       && have_xy(start_x + square_size, start_y + square_size)
            //     //echo #(start_x, start_y)
            //     case have_square {
            //       True -> final_square_count_xd + 1
            //       False -> final_square_count_xd
            //     }
            //   },
            // )
          }
        }
      },
    )
  })
  |> echo
  let time_done = timestamp.system_time()
  echo timestamp.difference(time_start, time_parsed) |> duration.to_milliseconds
  echo timestamp.difference(time_parsed, time_done) |> duration.to_milliseconds
  echo timestamp.difference(time_start, time_done) |> duration.to_milliseconds
}

fn have_square(
  trees_xy: set.Set(Point),
  start: Point,
  opposite: Point,
) -> Bool {
  case trees_xy |> set.contains(opposite) {
    False -> False
    True -> {
      let #(left_lower, right_upper) = other_two_corners(start, opposite)
      trees_xy |> set.contains(left_lower)
      && trees_xy |> set.contains(right_upper)
      // let ret = trees_xy |> set.contains(left_lower)
      // && trees_xy |> set.contains(right_upper)
      // case ret {
      //   True -> {
      //     echo #(start, left_lower, right_upper, opposite)
      //     Nil
      //   }
      //   False -> Nil
      // }
      // ret
    }
  }
}

fn other_two_corners(top_left: Point, bottom_right: Point) {
  let x_diff = { bottom_right.x -. top_left.x } /. 2.0
  let y_diff = { bottom_right.y -. top_left.y } /. 2.0
  let center = Point(top_left.x +. x_diff, top_left.y +. y_diff)
  let right_upper = Point(center.x +. y_diff, center.y -. x_diff)
  let left_lower = Point(center.x -. y_diff, center.y +. x_diff)
  #(left_lower, right_upper)
}

fn point(x: Int, y: Int) {
  Point(x: int.to_float(x), y: int.to_float(y))
}
