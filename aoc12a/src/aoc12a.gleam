import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile

// each room, in terms of edges, may only have one or two entrance/exit points connected
// so when putting expanded rooms together, only need to consider that entrance/exit
// becomes a graph of ok, (x1,y1) -[some dist]-> (x2,y2), standard graph exploration now with fewer points
// how exactly does that entrance/exit work?
// well when you explore point (x1,y1) it goes to (x2,y2)
// that second point (x2,y2) may or may not be bordering other points (x3,y3) (x4,y4)
// it might actually be true, depending on input, that each block only has one path between two adj blocks
// but whatever, not assuming that
// point is when you explore an entrance, you check a number of exits
//  if checking exit borders an adj entrance, add that (+ distance between + 1) to explore queue
//
// the non recursive case of mundane room you could maybe write to use same approach
// and just say each empty . square has path to every other square (with path dist 0)
//
// so the only tricky part is figuring out which entrance/exit line up
// they need to be adjacent obviously
// so need to keep track of x,y and look for x off by one xor y off by one
//
// ok so it goes, we have previous grids which are room name -> entrance to exits
// need to create that again
// so for each room, expand new room out of previous grids, then explore sides of new room
// -> recurse
//
// btw the problem input may only have entrance/exit in middle of each side
// but sank time into general sln at this point anyways whatever

type Grid {
  // entrance -> the exits it can go to
  Grid(entrances: Dict(Point, List(Path)))
}

type Path {
  Path(exit: Point, distance: Int)
}

type Exploring {
  Exploring(costs: Dict(Point, Int), to_explore: List(Point))
}

fn explore(grid: Grid, have: Exploring) {
  case have.to_explore {
    [] -> have.costs
    [curr_explore, ..rest_explore] -> {
      let assert Ok(curr_cost) = have.costs |> dict.get(curr_explore)
      let adjs = [Point(1, 0), Point(-1, 0), Point(0, 1), Point(0, -1)]
      let from = Exploring(costs: have.costs, to_explore: rest_explore)
      let new =
        list.fold(from:, over: adjs, with: fn(outer_acc, adj) {
          let try_adj =
            Point(x: adj.x + curr_explore.x, y: adj.y + curr_explore.y)
          // this tries the 4 adj spots for this exit,
          // but only tries if they have entrance next to this exit
          case grid.entrances |> dict.get(try_adj) {
            Error(_) -> outer_acc
            Ok(paths) -> {
              // echo "have adj a"
              list.fold(from: outer_acc, over: paths, with: fn(inner_acc, path) {
                // echo "have adj b"
                let new_cost = curr_cost + path.distance + 1
                let need_insert = case inner_acc.costs |> dict.get(path.exit) {
                  Ok(old_cost) -> new_cost < old_cost
                  Error(_) -> True
                }
                case need_insert {
                  False -> inner_acc
                  True -> {
                    let costs =
                      inner_acc.costs |> dict.insert(path.exit, new_cost)
                    let to_explore = [path.exit, ..inner_acc.to_explore]
                    Exploring(costs:, to_explore:)
                  }
                }
              })
            }
          }
        })
      explore(grid, new)
    }
  }
}

// give all the entrance -> exits for this room
// ie how you could go from any side to side
fn explore_grid_sides(grid grid: Grid, next_side_len next_side_len: Int) {
  // echo next_side_len
  // grid.entrances
  // |> dict.to_list
  // |> list.map(fn(a) {
  //   "(" <> a.0.x |> int.to_string <> ", " <> a.0.y |> int.to_string <> ")"
  // })
  // |> string.join(" ")
  // |> io.println
  // looking at path entrances and starting at ones on sides
  let explored =
    dict.fold(
      from: dict.new(),
      over: grid.entrances,
      with: fn(sides_start_acc, entrance, paths) {
        case
          entrance.x == 0
          || entrance.x == next_side_len - 1
          || entrance.y == 0
          || entrance.y == next_side_len - 1
        {
          False -> sides_start_acc
          True -> {
            let start_from = entrance
            //
            let start_exploring =
              Exploring(dict.new() |> dict.insert(start_from, 0), [])
            let start_exploring =
              list.fold(from: start_exploring, over: paths, with: fn(acc, path) {
                let costs = acc.costs |> dict.insert(path.exit, path.distance)
                let to_explore = [path.exit, ..acc.to_explore]
                Exploring(costs:, to_explore:)
              })
            // get all costs starting from this point
            // and keep costs to points on sides of square
            let explored =
              explore(grid, start_exploring)
              |> dict.delete(start_from)
              |> dict.filter(keeping: fn(point, _cost) {
                point.x == 0
                || point.x == next_side_len - 1
                || point.y == 0
                || point.y == next_side_len - 1
              })
              // explored gives costs to each point but we only care about paths to outside of square
              |> dict.to_list
              |> list.map(fn(path) { Path(exit: path.0, distance: path.1) })
            // echo #("start from", start_from, "found", explored)
            case explored {
              [] -> sides_start_acc
              _ -> sides_start_acc |> dict.insert(start_from, explored)
            }
          }
        }
      },
    )
  Grid(explored)
}

fn expand_grid(
  grid grid: Recursive,
  previous_grids previous_grids: Dict(String, Grid),
  square_side_len square_side_len: Int,
  expanded_side_len expanded_side_len: Int,
) {
  let new_all_paths =
    dict.fold(
      over: grid.grid,
      from: dict.new(),
      with: fn(overall_grid_acc, square_xy, square_name) {
        let expanded_start_x = square_xy.x * expanded_side_len
        let expanded_start_y = square_xy.y * expanded_side_len
        let assert Ok(paths) = previous_grids |> dict.get(square_name)
        dict.fold(
          from: overall_grid_acc,
          over: paths.entrances,
          with: fn(all_paths, entrance_xy, path_to) {
            let enter_x = expanded_start_x + entrance_xy.x
            let enter_y = expanded_start_y + entrance_xy.y
            let enter = Point(x: enter_x, y: enter_y)
            let exits =
              path_to
              |> list.map(fn(to) {
                let exit =
                  Point(
                    expanded_start_x + to.exit.x,
                    expanded_start_y + to.exit.y,
                  )
                Path(exit:, distance: to.distance)
              })
            all_paths |> dict.insert(enter, exits)
          },
        )
      },
    )
  // echo new_all_paths |> dict.filter(keeping: fn(_k, v){
  //   v != []
  // })
  explore_grid_sides(Grid(new_all_paths), expanded_side_len * square_side_len)
}

fn expand_grids_n(
  recursive_rooms recursive_rooms: Dict(String, Recursive),
  // previous = rooms one size below this iteration
  previous_grids previous_grids: Dict(String, Grid),
  iteration iteration: Int,
  square_side_len square_side_len: Int,
  expanded_side_len expanded_side_len: Int,
) {
  // echo iteration
  case iteration {
    0 -> previous_grids
    _ -> {
      let iteration = iteration - 1
      let expanded_side_len = expanded_side_len * square_side_len
      let new_rooms =
        recursive_rooms
        |> dict.map_values(with: fn(room_name, room_square) {
          let assert Ok(prev) = previous_grids |> dict.get(room_name)
          echo #(
            iteration,
            room_name,
            dict.size(prev.entrances),
            prev.entrances
              |> dict.fold(from: 0, with: fn(acc, k, v) { acc + list.length(v) }),
          )
          let expanded =
            expand_grid(
              grid: room_square,
              previous_grids:,
              square_side_len:,
              expanded_side_len:,
            )
          // echo #(
          //   room_name,
          //   expanded.entrances
          //     |> dict.filter(keeping: fn(_k, v) { v != [] }),
          // )
          expanded
        })
      expand_grids_n(
        recursive_rooms:,
        previous_grids: new_rooms,
        iteration:,
        square_side_len:,
        expanded_side_len:,
      )
    }
  }
}

pub fn main() {
  let assert Ok(in) = simplifile.read("input_b.txt")
  let rooms =
    in
    |> string.split("\n\n\n")
    |> list.fold(from: dict.new(), with: fn(acc, room) {
      let assert [name, recursive, mundane] = room |> string.split("\n\n")
      let assert [_, name, _] = name |> string.split("\"")
      let mundane =
        mundane
        |> parse_grid(fn(char) {
          case char {
            "." -> Empty
            "#" -> Wall
            _ -> panic
          }
        })
        |> Mundane
      let recursive =
        recursive
        |> parse_grid(fn(char) { char })
        |> Recursive
      acc |> dict.insert(name, Room(mundane:, recursive:))
    })

  let assert Ok(first) = rooms |> dict.to_list |> list.first

  let assert Ok(square_side_len) =
    first.1.mundane.grid
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(b.0.x, a.0.x) })
    |> list.first
  let square_side_len = square_side_len.0.x + 1

  // first previous grid is just mundane grids
  // we reuse normal explore fn but say previous in this case goes from any side to any side with dist 0
  //
  // room name -> Grid
  // where grid in turn is Dict(Point -> Path)
  // and Path is distance, entrance, and exits
  let mundane_previous: Dict(String, Grid) =
    rooms
    |> dict.fold(from: dict.new(), with: fn(rooms_acc, room_name, room) {
      let fake_previous =
        room.mundane.grid
        |> dict.fold(
          from: dict.new(),
          with: fn(single_room_acc, mundane_xy, mundane_val) {
            case mundane_val {
              Wall -> single_room_acc
              // for the fake previous from mundane, just path to itself
              // explore checks adj next to exit
              Empty ->
                single_room_acc
                |> dict.insert(mundane_xy, [Path(mundane_xy, 0)])
            }
          },
        )
      //    echo #(room_name, fake_previous)
      let fake_previous = Grid(fake_previous)
      let paths = explore_grid_sides(fake_previous, square_side_len)
      // echo #(room_name, paths.entrances |> dict.filter(fn(k, v) { v != [] }))
      rooms_acc |> dict.insert(room_name, paths)
    })

  let recursive_rooms =
    rooms
    |> dict.map_values(fn(_name, room) { room.recursive })

  let iteration = 9
  let assert Ok(right_side) =
    int.power(square_side_len, int.to_float(iteration + 1))
  let right_side = float.round(right_side) - 1
  let expanded_8 =
    expand_grids_n(
      recursive_rooms:,
      previous_grids: mundane_previous,
      iteration:,
      square_side_len:,
      expanded_side_len: 1,
    )
  echo expanded_8 |> min_left_to_right(right_side)
}

fn min_left_to_right(rooms: Dict(String, Grid), to_x: Int) {
  let assert Ok(t) = rooms |> dict.get("T")
  dict.fold(
    from: Error(Nil),
    over: t.entrances,
    with: fn(outer_acc, point, paths) {
      case point.x {
        0 ->
          list.fold(from: outer_acc, over: paths, with: fn(inner_acc, path) {
            case path.exit.x == to_x {
              False -> inner_acc
              True ->
                case inner_acc {
                  Error(_) -> Ok(path.distance)
                  Ok(old_distance) -> Ok(int.min(old_distance, path.distance))
                }
            }
          })
        _ -> outer_acc
      }
    },
  )
}

fn parse_grid(lines, point_fn) {
  lines
  |> string.split("\n")
  |> list.map(string.to_graphemes)
  |> list.index_fold(from: dict.new(), with: fn(outer_acc, row, y) {
    list.index_fold(from: outer_acc, over: row, with: fn(inner_acc, char, x) {
      inner_acc |> dict.insert(Point(x:, y:), point_fn(char))
    })
  })
}

type Point {
  Point(x: Int, y: Int)
}

type Square {
  Wall
  Empty
}

type Mundane {
  Mundane(grid: Dict(Point, Square))
}

// dict of string -> Room
type Recursive {
  Recursive(grid: Dict(Point, String))
}

type Room {
  Room(mundane: Mundane, recursive: Recursive)
}
