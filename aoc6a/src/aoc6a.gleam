import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string

pub fn main() {
  let connections =
    input
    |> string.split("\n")
    |> list.fold(from: dict.new(), with: fn(acc, line) {
      let assert Ok(#(num, rest)) = line |> string.split_once("-")
      let to = rest |> string.split(",")
      let connect = case dict.get(acc, num) {
        Error(_) -> to
        Ok(have) -> to |> list.append(have)
      }
      let acc = acc |> dict.insert(num, connect)
      list.fold(from: acc, over: to, with: fn(inner_acc, num_to) {
        let connect = case dict.get(inner_acc, num_to) {
          Error(_) -> [num]
          Ok(have) -> [num, ..have]
        }
        inner_acc |> dict.insert(num_to, connect)
      })
    })
  let assert Ok(corner) =
    dict.fold(from: Error(Nil), over: connections, with: fn(acc, key, value) {
      case acc {
        Ok(key) -> Ok(key)
        Error(_) ->
          case value {
            [_, _] -> Ok(key)
            _ -> Error(Nil)
          }
      }
    })
  // put corner down at 0,0 
  // then place its two children at 0,1 and 1,0
  // then only one guy can live at 1,1 which leaves 0,1 with one remaining child at 0,2, and same for 1,0 child at 2,0
  // then only one guy can live at 1,2 and at 2,1 and only one remaining for 3,0 and same for 0,3
  // and so on
  // well since we want center, can just alternate 2 and 3 and only go halfway accross?

  let assert Ok(num_iterations) =
    { connections |> dict.to_list |> list.length } |> int.square_root
  let num_iterations = float.round(num_iterations) / 2
  echo num_iterations
  echo corner
  let assert Ok([key1, key2]) = connections |> dict.get(corner)
  let assert Ok(key1_to) = connections |> dict.get(key1)
  let assert [a, b] =
    key1_to
    |> list.filter(fn(n) { n != corner })
  let key1 = Possible(was: key1, touches_a: a, touches_b: b)
  let assert Ok(key2_to) = connections |> dict.get(key2)
  let assert [a, b] =
    key2_to
    |> list.filter(fn(n) { n != corner })
  let key2 = Possible(was: key2, touches_a: a, touches_b: b)
  echo two_points_to_overlap_and_its_next_two(
    with: connections,
    from_1: key1,
    from_2: key2,
    on: num_iterations,
  )
}

type Possible {
  Possible(was: String, touches_a: String, touches_b: String)
}

fn two_points_to_overlap_and_its_next_two(
  with connections: Dict(String, List(String)),
  from_1 old_key1: Possible,
  from_2 old_key2: Possible,
  on iteration: Int,
) {
  echo iteration
  let overlap = case
    old_key1.touches_a == old_key2.touches_a
    || old_key1.touches_a == old_key2.touches_b
  {
    True -> old_key1.touches_a
    // could also not have it but assuming we do
    False -> old_key1.touches_b
  }
  let iteration = iteration - 1
  case iteration {
    0 -> overlap
    _ -> {
      let assert Ok(overlap_goes_to) = connections |> dict.get(overlap)
      let assert [next_key1_to, next_key2_to] =
        overlap_goes_to
        |> list.filter(fn(n) { n != old_key1.was && n != old_key2.was })
      let assert Ok(next_key1_touches) = connections |> dict.get(next_key1_to)
      let assert [a, b] =
        next_key1_touches
        |> list.filter(fn(n) {
          n != overlap
          && n != old_key1.touches_a
          && n != old_key1.touches_b
          && n != old_key2.touches_a
          && n != old_key2.touches_b
        })
      let next_key1_to = Possible(next_key1_to, a, b)
      let assert Ok(next_key2_touches) = connections |> dict.get(next_key2_to)
      let assert [a, b] =
        next_key2_touches
        |> list.filter(fn(n) {
          n != overlap
          && n != old_key1.touches_a
          && n != old_key1.touches_b
          && n != old_key2.touches_a
          && n != old_key2.touches_b
        })
      let next_key2_to = Possible(next_key2_to, a, b)
      two_points_to_overlap_and_its_next_two(
        with: connections,
        from_1: next_key1_to,
        from_2: next_key2_to,
        on: iteration,
      )
    }
  }
}

//   echo "hello"
//   echo corner

//   let assert Ok([key1, key2]) = connections |> dict.get(corner)
//   let connections =
//     connections
//     |> dict.map_values(with: fn(_key, values) {
//       // list.filter(values, fn(v) { v != corner && v != key1 && v != key2 })
//       list.filter(values, fn(v) { v != corner })
//     })
//     |> dict.delete(corner)
//   next_three_and_two(connections, key1, key2)
// }

// fn next_three_and_two(connections, last_key_1, last_key_2) {
//   echo "hi 1"
//   let #(new_key_center, connections) =
//     find_three(connections, last_key_1, last_key_2)
//   echo "hi 2"
//   let #(new_key_1, new_key_2, connections) =
//     find_two(connections, new_key_center)
//   next_three_and_two(connections, new_key_1, new_key_2)
// }

// fn find_three(connections, last_key_1, last_key_2) {
//   echo "a 1"
//   let new_key_center =
//     find_connected_to_both(connections, last_key_1, last_key_2)
//   echo "a 2"
//   let connections =
//     connections
//     |> dict.map_values(with: fn(_key, values) {
//       list.filter(values, fn(v) { v != new_key_center })
//     })
//   // |> dict.delete(new_key_center)
//   let new_key_other_1 = find_remaining_connection(connections, last_key_1)
//   let new_key_other_2 = find_remaining_connection(connections, last_key_2)
//   let connections =
//     connections
//     |> dict.map_values(with: fn(_key, values) {
//       list.filter(values, fn(v) { v != new_key_other_1 && v != new_key_other_2 })
//     })
//     |> dict.delete(new_key_other_1)
//     |> dict.delete(new_key_other_2)
//   #(new_key_center, connections)
// }

// fn find_remaining_connection(connections, key) {
//   let assert Ok([remaining]) = connections |> dict.get(key)
//   remaining
// }

// fn find_two(connections, previous_center) {
//   let assert Ok([new_key_1, new_key_2]) =
//     connections |> dict.get(previous_center)
//   let connections =
//     connections
//     |> dict.map_values(with: fn(_key, values) {
//       list.filter(values, fn(v) { v != new_key_1 && v != new_key_2 })
//     })
//   #(new_key_1, new_key_2, connections)
// }

// fn find_connected_to_both(connections, key1, key2) {
//   echo #(key1, key2)
//   let assert [to_both] =
//     connections
//     |> dict.to_list
//     |> list.filter(fn(item) {
//       item.1 |> list.contains(key1) && item.1 |> list.contains(key2)
//     })
//   to_both.0
// }

// const input =
//   "7-8
// 6-9,8
// 1-4,6
// 5-7,6,2
// 9-2,4
// 3-1
// 8-3"

const input = todo
