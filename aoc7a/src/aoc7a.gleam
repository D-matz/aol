import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub fn main() {
  let locations =
    input
    |> string.split("\n")
    |> list.fold(from: dict.new(), with: fn(acc, line) {
      let assert Ok(#(loc, rest)) = line |> string.split_once(" is ")
      let parsed_location = case rest {
        "at " <> rest -> {
          let xy = parse_coords(rest)
          Known(x: xy.0, y: xy.1)
        }
        "between " <> rest -> {
          let assert Ok(#(a, b)) = rest |> string.split_once(" and ")
          Between(location_1: a, location_2: b)
        }
        _ -> {
          let assert Ok(#(pt, from)) = rest |> string.split_once(" from ")
          let xy = parse_coords(pt)
          Offset(by_x: xy.0, by_y: xy.1, from:)
        }
      }
      acc |> dict.insert(loc, parsed_location)
    })
  echo locations
  // want to find SHOVEL
  // ok want to find a point -> what do we need to know for it
  // if known, great
  // if between, need both
  // if offset, need that one
  // can just recurse
  // could probably reuse lcoations but do we need to?
  echo find_point("SHOVEL", locations)
}

fn find_point(find find_location: String, in locations){
  let assert Ok(point) = locations |> dict.get(find_location)
  case point {
    Known(x:, y:) -> #(x, y)
    Offset(from:, by_x:, by_y:) -> {
      let #(x,y) = find_point(from, locations)
      #(x + by_x, y + by_y)
    }
    Between(location_1:, location_2:) -> {
      let #(x1,y1) = find_point(location_1, locations)
      let #(x2,y2) = find_point(location_2, locations)
      let x = {x1 + x2} / 2
      let y = {y1 + y2} / 2
     #(x, y)
    }
  }
}

fn parse_coords(s) {
  let assert Ok(#(x, y)) = s |> string.split_once(",")
  let assert Ok(x) = int.parse(x)
  let assert Ok(y) = int.parse(y)
  #(x, y)
}

pub type Location {
  Known(x: Int, y: Int)
  Offset(from: String, by_x: Int, by_y: Int)
  Between(location_1: String, location_2: String)
}

const input =
  "A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B"
