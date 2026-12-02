import gleam/dict
import gleam/io
import gleam/list
import gleam/string

pub fn main() {
  let chars = input |> string.to_graphemes |> list.map(to_letter)
  // once on a char the longest distance is always to next of that same char
  // so we sort into runs eg vvvvvvvvvvvvvvv
  // after running out of it, longest distance is to char 1 before it/5 after
  // only question is which first, well the longest to start with so r > o > y etc that we have
  // as per yesterday discussion there is no list.frequencies...
  // each run = 6
  // going to next char depends distance between chars
  // want to sort backwards eg RRRVVVBBBYYOO
  // could probably count distance more cleverly but already have old answer to reuse
  let letter_counts = freq(chars)
  let order = case letter_counts |> get_first([R, O, Y, G, B, V]) {
    R -> [R, V, B, G, Y, O]
    O -> [O, R, V, B, G, Y]
    Y -> [Y, O, R, V, B, G]
    G -> [G, Y, O, R, V, B]
    B -> [B, G, Y, O, R, V]
    V -> [V, B, G, Y, O, R]
  }
  let rearranged =
    list.map(order, fn(char) {
      let num = case dict.get(letter_counts, char) {
        Ok(n) -> n
        Error(_) -> 0
      }
      list.repeat(char, num)
    })
    |> list.flatten
    |> echo
  echo go_to_next(currently: R, travel: rearranged, total: 0)
}

fn get_first(items, find) {
  case find {
    [] -> panic
    [first, ..rest] ->
      case dict.get(items, first) {
        Ok(_) -> first
        Error(_) -> get_first(items, rest)
      }
  }
}

fn freq(items) {
  freq_loop(items, dict.new())
}

fn freq_loop(items, counts) {
  case items {
    [] -> counts
    [first, ..rest] -> {
      let count = case dict.get(counts, first) {
        Ok(count) -> count + 1
        Error(_) -> 1
      }
      let counts = dict.insert(counts, first, count)
      freq_loop(rest, counts)
    }
  }
}

type Letter {
  R
  O
  Y
  G
  B
  V
}

fn to_letter(s: String) {
  case s {
    "r" -> R
    "o" -> O
    "y" -> Y
    "g" -> G
    "b" -> B
    "v" -> V
    _ -> panic
  }
}

// const input = "vrvbvg"

// const input = "groovyyoyo"

// const input = "roygbvroygbvroygbv"

fn go_to_next(
  currently on: Letter,
  travel to: List(Letter),
  total distance: Int,
) {
  case to {
    [] -> distance
    [next, ..rest] -> {
      let move = case on, next {
        R, R -> 6
        R, O -> 1
        R, Y -> 2
        R, G -> 3
        R, B -> 4
        R, V -> 5
        O, R -> 5
        O, O -> 6
        O, Y -> 1
        O, G -> 2
        O, B -> 3
        O, V -> 4
        Y, R -> 4
        Y, O -> 5
        Y, Y -> 6
        Y, G -> 1
        Y, B -> 2
        Y, V -> 3
        G, R -> 3
        G, O -> 4
        G, Y -> 5
        G, G -> 6
        G, B -> 1
        G, V -> 2
        B, R -> 2
        B, O -> 3
        B, Y -> 4
        B, G -> 5
        B, B -> 6
        B, V -> 1
        V, R -> 1
        V, O -> 2
        V, Y -> 3
        V, G -> 4
        V, B -> 5
        V, V -> 6
      }
      go_to_next(currently: next, travel: rest, total: distance + move)
    }
  }
}

const input =
  "ogogbrrrbgovgrorgbvvgrrgvbbgggrrgvorrvorvvgoggrbbovgrgvobgboooovbvrgoogvbbvgrrrrbovoorgbovrbvvrbvrorbboovbgrggogrbovbgvrrrrobvovvrvgrvvgbgbggggvbgvbrggoorbvrbvrvgrvoggvbggorbbgroborvrovrvvorvrgogvorgobgggoogggvggrorvbgrvrorgggbvvgbrvbbgoorbvrovvorrorboboooggooovvorborggbboobrroobvbbvvorgggrogrorgovbvbvvroborbrboororbvrgoborvgovorrgvvvgororrbrovbbrvvrbrgoggvvrvvbrbrggrrgvvobggrggvgrororoggbvrbororvgvvovvvvvrrrgvovbvrgbgrggvovogbvgvgrbrorbgogrorrgvbggbgrvgbrgggobggrggrrrgvbobvvrgobgvgobbgrgrrbvbovrorbbvbobvvoboogovvgrobbborovogbggobvrvvgrvogooorrbvrgrorrbvgbgvvbrbrrrrvgvbbovvrbborrrbgrgovrggrvovrvrggvoovboovbvvrbvgrgggovvogrborrvogogbooggvrbbrrovgvgrgogrgbbrvrrrovgvobbvrorrgrvrrovvrvvogbgbgvbroovogobgvrgoggggrbrgrbovobvvgvgborvovbvbbbvoroboobgogorrrbvrvgrvgrvvgvogvogvrgvvgrrorvogvgvgrggrrggvrvvvrvggrrborgrogoroorgrborbooggbrvoorobbvboogrvrvbvobogobbvvgorrvgvvogboroovrbogrvovroggbrbbooroovggvvgroorvgrgboogogorobrggvbgvbvoorbbrvrbvrvgvgrbgvbbovbgvggbrogvgbgbrbovorgvggggrgvvvvrrvroovgvvoogorrgoovoroorrrboogvrobvggorvogrggogoovorvvbbvgrvgrbbrovoororrvvbobvgbvgoogogorbbobgvbbb"
