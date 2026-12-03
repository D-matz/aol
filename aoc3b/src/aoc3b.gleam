import gleam/int
import gleam/list
import gleam/set
import gleam/string

const input =
  "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#"

pub fn main() {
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
            "#" -> inner_tree_acc |> set.insert(#(rownum, colnum))
            "." -> inner_tree_acc
            _ -> panic
          }
        },
      )
    })
  // lots of nested folds...

  // start at spot x,y and try x+1,y+1 x+2,y+2 etc

  let have_xy = fn(x, y) { trees_xy |> set.contains(#(x, y)) }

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

        case have_xy(start_x, start_y) {
          False -> inner_square_count
          True -> {
            // want to try each possible square once
            // maybe try every opposite corner below/to right
            // dont want to try any possible duplicate squares
            // maybe only [y+1, max y] and [x, max x] as possible opposite corners

            let num_possible_x = max_x - start_x
            let num_possible_y = max_y - start_y
            let num_possible = int.min(num_possible_x, num_possible_y)
            int.range(
              from: 1,
              to: num_possible,
              with: inner_square_count,
              run: fn(final_square_count_xd, square_size) {
                let have_square =
                  have_xy(start_x, start_y + square_size)
                  && have_xy(start_x + square_size, start_y)
                  && have_xy(start_x + square_size, start_y + square_size)
                //echo #(start_x, start_y)
                case have_square {
                  True -> final_square_count_xd + 1
                  False -> final_square_count_xd
                }
              },
            )
          }
        }
      },
    )
  })
  |> echo
}
