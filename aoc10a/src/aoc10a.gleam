import gleam/bytes_tree
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

pub fn main() {
  do_10a(input)
  |> list.map(solve_robots)
  |> count
  |> echo
}

pub fn do_10a(in){
  in
  |> string.split("\n\n")
  |> list.map(fn(region) {
    region
    |> string.split("\n")
    |> list.index_fold(from: dict.new(), with: fn(outer_acc, row, y) {
      row
      |> string.to_graphemes
      |> list.index_fold(from: outer_acc, with: fn(inner_acc, char, x) {
        let char = case char {
          "#" -> Obstructed
          "." -> Path(None)
          "@" -> Robot
          "S" -> Path(Some(0))
          _ -> panic
        }
        inner_acc |> dict.insert(Point(x, y), char)
      })
    })
  })
}

fn solve_robots(grid: Dict(Point, Square)) {
  let solved = solve_a(grid)
  dict.fold(from: 0, over: grid, with: fn(acc, xy, square) {
    case square {
      Robot -> {
        let assert Ok(Path(Some(dist))) = solved |> dict.get(xy)
        acc + dist
      }
      _ -> acc
    }
  })
}

fn solve_a(grid: Dict(Point, Square)) -> Dict(Point, Square) {
  let starting =
    grid
    |> dict.keys
    |> list.filter(fn(k) { grid |> dict.get(k) == Ok(Path(Some(0))) })
  solve(grid, starting)
}

fn solve(grid: Dict(Point, Square), explore: List(Point)) {
  //echo explore
  case explore {
    [] -> grid
    [first_explore, ..rest_explore] -> {
      let assert Ok(Path(Some(curr_dist))) = grid |> dict.get(first_explore)
      let adjs = [
        Point(first_explore.x + 1, first_explore.y),
        Point(first_explore.x - 1, first_explore.y),
        Point(first_explore.x, first_explore.y + 1),
        Point(first_explore.x, first_explore.y - 1),
      ]
      let #(grid, explore) =
        list.fold(from: #(grid, rest_explore), over: adjs, with: fn(acc, adj) {
          case acc.0 |> dict.get(adj) {
            Error(_) -> acc
            Ok(pt) -> {
              let new_path_dist = case pt {
                Obstructed -> Error(Nil)
                Path(dist) ->
                  case dist {
                    Some(have_dist) ->
                      case have_dist > curr_dist + 1 {
                        True -> Ok(curr_dist + 1)
                        False -> Error(Nil)
                      }
                    None -> Ok(curr_dist + 1)
                  }
                Robot -> Ok(curr_dist + 1)
              }
              case new_path_dist {
                Error(_) -> acc
                Ok(new_path) -> {
                  let new_grid = acc.0 |> dict.insert(adj, Path(Some(new_path)))
                  let new_explore = [adj, ..acc.1]
                  #(new_grid, new_explore)
                }
              }
            }
          }
        })
      solve(grid, explore)
    }
  }
}

fn count(values) {
  list.fold(from: 1, over: values, with: fn(acc, v) { acc * v })
}

pub type Square {
  Obstructed
  Path(Option(Int))
  Robot
}

pub type Point {
  Point(x: Int, y: Int)
}

const input =
  "###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################"
