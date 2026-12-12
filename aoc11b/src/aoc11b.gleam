import gleam/erlang/process
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/set
import gleam/string

pub fn main() {
  // acc = 3937 - acc
  // 2389,2390,2393 + 2380,2383,2384
  // acc = 4773 - acc if acc > 2385
  // 2380,2383,2384
  // acc = acc + 1 if acc > 2380
  // 2380,2381,2384,2385
  // acc = 4765 - acc if acc < 2382
  // 2384,2385
  // acc = acc + -1 if acc < 2384
  // 2384,2385
  // acc = 4769 - acc if acc < 2385
  // 2385
  // acc = acc + -359
  // 2026

  // #([2026], Line(None, Add(719)))
  // #([1307], Line(None, SubtractFrom(2962)))
  // #([1655], Line(Some(Condition(Lt, 1655)), Add(1)))
  // #([1654, 1655], Line(Some(Condition(Gt, 1655)), Add(-2)))
  // #([1654, 1655, 1656, 1657], Line(None, Add(634)))
  // #([1020, 1021, 1022, 1023], Line(None, SubtractFrom(1368)))
  // #([345, 346, 347, 348], Line(None, Add(-187)))
  // #([532, 533, 534, 535], Line(None, SubtractFrom(1918)))
  // #([1383, 1384, 1385, 1386], Line(Some(Condition(Gt, 1386)), SubtractFrom(2773)))
  // see kind of doubles here - because 2773 - 1390 = 1383, 2773 - 1387 = 1386, so 1387,1388,1389,1390 also valid range to get to previous
  // #([1383, 1384, 1385, 1386, 1387, 1388, 1389, 1390], Line(None, Add(-80)))
  // #([1463, 1464, 1465, 1466, 1467, 1468, 1469, 1470], Line(Some(Condition(Gt, 1470)), SubtractFrom(2941)))

  // ok so goal 1655, instruction acc + 1 if acc < 1655, can be
  // acc = 1655 -> 1655
  // acc = 1654 -> 1654 + 1 = 1655
  //
  // I mean if it is an instruction without condition, easily just map [n numbers] -> [n numbers, each + x]
  // if there is condition, can be 2 ways to get to eg 1655 there
  // can also be only 1 way or 0 depending on condition
  // 
  // so there are too many nums to store all in set
  // need to instead keep track of min,max ranges
  // 
  // then if no condition, obviously just map + whatever on each min/max
  // if there is condition?
  // a) if condition says < goal num or > goal num then preexisting acc at that value works
  // b) if (add or subtract) (goal - curr or curr - goal) allowed by condition, then that works as well
  // 
  // so then say [1383, 1384, 1385, 1386], Line(Some(Condition(Gt, 1386)), SubtractFrom(2773)))
  //
  // well anything <= 1386 you can get just from that starting acc
  // this could be between min/max too eg if it was Condition(Gt, 1384)
  // so ok anything in the range but outside acc condition, that is one (potentially empty) range
  // 
  // the other range from the actual operation
  // 2773 minus acc has to become 1383 -> ok 1390
  // and 2773 - acc = 1836 -> acc = 1387
  // so now range from 1387 to 1390
  // 
  // ok cool. now we have some ranges, each a min/max, they overlap or maybe be empty, need to go over ranges and clean up before next loop

  let parsed =
    input_b |> string.split("\n") |> list.map(parse_line) |> list.reverse
  // well at each spot we know what can work, so pretty clearly need to go reverse
  list.fold(from: [Range(2026, 2026)], over: parsed, with: fn(outer_acc, line) {
    // echo #(count_ranges(outer_acc), outer_acc, line)
    // process.sleep(100)
    // echo list.length(outer_acc)
    echo #(count_ranges(outer_acc))
    case count_ranges(outer_acc) {
      781_656_186 -> {
        echo "a\na\na\na\na\na\na\na\n"
        echo #(line, outer_acc)
      }
      _ -> #(line, outer_acc)
    }
    case line.condition {
      None ->
        list.map(outer_acc, fn(old_range) { op_to_range(old_range, line.op) })
      Some(condition) ->
        list.fold(from: [], over: outer_acc, with: fn(inner_acc, old_range) {
          // echo "hello"
          // echo old_range
          // so here say acc has to be < 123
          // if range was [100, 200] now should be [100, 122]
          // if range was [100, 120] now still [100, 120]
          // if range was [300, 400] now [300, 122] (empty)
          // point is new max is min of old max and value acc must be less than 

          let range_already_acc_no_operation = case condition.compare {
            order.Lt ->
              Range(
                min: int.max(old_range.min, condition.vs),
                max: old_range.max,
              )
            order.Gt ->
              Range(
                min: old_range.min,
                max: int.min(old_range.max, condition.vs),
              )
            order.Eq -> panic
          }
          // echo #(
          //   "range_already_acc_no_operation",
          //   range_already_acc_no_operation,
          // )

          let inner_acc = case
            range_already_acc_no_operation.max
            < range_already_acc_no_operation.min
          {
            True -> inner_acc
            False -> [range_already_acc_no_operation, ..inner_acc]
          }

          // this potential previous acc uses operation
          // as opposed to before where we need range to be banned by condition,
          // now we need previous range allowed by condition
          let range_using_op = old_range |> op_to_range(line.op)
          let range_using_op = case condition.compare {
            order.Lt ->
              Range(
                min: range_using_op.min,
                max: int.min(range_using_op.max, condition.vs - 1),
              )
            order.Gt ->
              Range(
                min: int.max(range_using_op.min, condition.vs + 1),
                max: range_using_op.max,
              )
            // should prolly be custom type without eq
            order.Eq -> panic
          }
          // echo #("range_using_op", range_using_op)
          // echo #(
          //   "range_using_op",
          //   range_using_op,
          //   "range_already_acc_no_operation",
          //   range_already_acc_no_operation,
          // )
          case range_using_op.max < range_using_op.min {
            True -> inner_acc
            False -> [range_using_op, ..inner_acc]
          }
        })
        |> cleanup_overlaps
    }
  })
  // |> echo
  |> count_ranges
  |> echo
  // |> set.to_list
  // |> echo
  // |> list.length
  // |> echo
}

fn count_ranges(ranges: List(Range)) {
  list.fold(from: 0, over: ranges, with: fn(acc, range) {
    acc + 1 + range.max - range.min
  })
}

fn cleanup_overlaps(ranges: List(Range)) -> List(Range) {
  let ranges =
    ranges
    |> list.sort(fn(range_a, range_b) { int.compare(range_a.min, range_b.min) })
  // |> echo

  // range_a min is lower than range_b min, so if range_a max overlaps with range_b then combine them
  // ie can combine range_a with every other range until other.min > range_a.max
  // echo "ok??"
  combine([], ranges)
  // echo combine([], ranges)
}

fn combine(acc: List(Range), uncombined: List(Range)) -> List(Range) {
  // echo #("combine start", acc, uncombined)
  case uncombined {
    [] -> acc
    [first, ..] -> {
      let #(combined, rest) =
        above_loop(uncombined, Range(first.min, first.max))
      let acc = [combined, ..acc]
      combine(acc, rest)
    }
  }
}

fn above_loop(
  check uncombined: List(Range),
  combined acc: Range,
) -> #(Range, List(Range)) {
  //echo #("check", uncombined)
  case uncombined {
    [] -> #(acc, uncombined)
    [maybe_overlap, ..rest] -> {
      // echo #(maybe_overlap, acc, maybe_overlap.min <= acc.max)
      // echo #("remaining:", rest)
      // the -1 not strictly necessary but we can combine [2,5] with [6,12] so why not
      case maybe_overlap.min - 1 <= acc.max {
        // these are separate ranges, none after will combine either (because sorted by min)
        False -> #(acc, uncombined)
        // the old max overlapped with this range's min, so combine them
        True -> {
          // echo #("above loop recurse, acc", acc, "maybe_overlap", maybe_overlap)
          above_loop(check: rest, combined: Range(acc.min, maybe_overlap.max))
        }
      }
    }
  }
}

fn op_to_range(old_range: Range, op: Operation) {
  case op {
    Add(num:) -> Range(old_range.min - num, old_range.max - num)
    SubtractFrom(num:) -> Range(num - old_range.max, num - old_range.min)
  }
}

type Range {
  Range(min: Int, max: Int)
}

type Line {
  Line(condition: Option(Condition), op: Operation)
}

type Condition {
  Condition(compare: order.Order, vs: Int)
}

type Operation {
  Add(num: Int)
  SubtractFrom(num: Int)
}

fn parse_line(line) {
  let assert "acc = " <> rest = line
  let #(cmd, condition) = case rest |> string.split_once(" if acc ") {
    Ok(#(cmd, cond)) -> {
      let cond = case cond {
        "> " <> num -> #(order.Gt, num)
        "< " <> num -> #(order.Lt, num)
        _ -> panic
      }
      let assert Ok(num) = int.parse(cond.1)
      #(cmd, Some(Condition(cond.0, num)))
    }
    Error(_) -> #(rest, None)
  }
  let op = case cmd {
    "acc + " <> num -> {
      let assert Ok(num) = int.parse(num)
      Add(num)
    }
    _ -> {
      let assert Ok(#(num, _)) = rest |> string.split_once(" - ")
      let assert Ok(num) = int.parse(num)
      SubtractFrom(num)
    }
  }
  Line(condition:, op:)
}

const input =
  "acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359"

const input_b =
  "acc = acc + 954353850
acc = 89856762476180 - acc if acc > 45127825730890
acc = acc + -43109642671147 if acc > 853358903844
acc = -41382636573142 - acc if acc < -20682143738700
acc = acc + 272
acc = acc + 1036359938969 if acc > 822332923581
acc = -19570518576166 - acc
acc = acc + 10931647477969 if acc < -9809656333531
acc = acc + 505914714582 if acc > -5512044531393
acc = acc + -333662937630 if acc < 1596448350314
acc = -8744803522655 - acc if acc < -4350547416941
acc = acc + -669
acc = acc + 595427470727 if acc > -2600454205593
acc = acc + 799
acc = acc + -23942142886 if acc < 870161340721
acc = acc + 3138402159433 if acc < -1217689840271
acc = 724551147148 - acc if acc > 359676818239
acc = acc + -262
acc = acc + 44673186410 if acc > 202115330880
acc = -799285597698 - acc if acc < -396428298634
acc = acc + -251
acc = acc + 22980416513 if acc > -30642194243
acc = 23798534475 - acc
acc = acc + 11
acc = 23798535459 - acc if acc < 12669420533
acc = acc + -18489114026 if acc < 367893383534
acc = acc + 17004653613 if acc > 406007656819
acc = acc + -191
acc = 427535848144 - acc if acc > 214635894106
acc = 209546388565 - acc
acc = acc + 4117458771 if acc > 3494642270
acc = acc + -109615699112 if acc > 106459558808
acc = acc + -829891058 if acc < 43688830718
acc = 103218257552 - acc
acc = acc + -55006832754 if acc > 51504445362
acc = acc + 561
acc = acc + -5759547452 if acc < 32966241326
acc = acc + 652292681 if acc > -6715151787
acc = acc + -18863215 if acc < 10005279530
acc = acc + 1508105939 if acc > 9983419111
acc = 44593413959 - acc if acc > 22370289571
acc = 13158726601 - acc
acc = acc + -266042803 if acc < 1308936373
acc = acc + -470
acc = acc + 1808788447 if acc > -4964888263
acc = 14701472204 - acc if acc > 7357191480
acc = acc + 704
acc = -1854465418 - acc
acc = acc + -1675911384 if acc < 5051704277
acc = acc + 463958221 if acc > 5620832207
acc = acc + 9339396995 if acc < -1528399494
acc = acc + -374833065 if acc < 7031534685
acc = acc + -4861181175 if acc > 2934754957
acc = acc + 302485492 if acc > 1899367064
acc = acc + 41
acc = acc + -446631039 if acc < 3229237356
acc = acc + 159020263 if acc > -2336419450
acc = acc + -267155877 if acc < -1146013365
acc = 582120703 - acc if acc > 293303983
acc = -2264431589 - acc
acc = acc + -988
acc = acc + -44589973 if acc < -1875647717
acc = acc + 435
acc = acc + 1425791626 if acc < -1159342404
acc = acc + 32865667 if acc > -901560844
acc = -850366513 - acc
acc = acc + -46069767 if acc < 4704018
acc = -896436738 - acc
acc = acc + 738398262 if acc < -448846187
acc = acc + 19989035 if acc > -276637022
acc = acc + -698
acc = acc + -20421447 if acc < 316976251
acc = acc + 83220049 if acc > 306207369
acc = -98270659 - acc if acc < -49135329
acc = acc + -170
acc = acc + 40584317 if acc > 311221154
acc = acc + -49639660 if acc < 303483744
acc = 318986848 - acc
acc = acc + -256468659 if acc > 159911260
acc = acc + 25444583 if acc > 77249858
acc = 87962475 - acc if acc > 43981237
acc = acc + 45
acc = acc + -12499395 if acc < -61106292
acc = acc + 8612157 if acc > -616949
acc = -58680952 - acc
acc = acc + 400
acc = acc + 81787534 if acc < -29194786
acc = 23108584 - acc
acc = acc + -40869168 if acc > 11602470
acc = acc + -782552 if acc < 11464521
acc = acc + 20807810 if acc < -9260924
acc = acc + -408
acc = 2264389 - acc
acc = 2264133 - acc if acc > 1132066
acc = acc + 30455 if acc > -5820400
acc = acc + 831
acc = acc + 568174 if acc > -9053571
acc = -7729421 - acc
acc = -7730123 - acc if acc < -3865061
acc = -2134237 - acc if acc < -1067118
acc = acc + 218061 if acc > -823242
acc = acc + 950
acc = acc + 254484 if acc > 599270
acc = 1138297 - acc
acc = acc + -377
acc = 1137689 - acc if acc > 568844
acc = acc + -72060 if acc < 30002
acc = acc + -539
acc = -570693 - acc if acc < -285346
acc = 282959 - acc if acc > 141479
acc = acc + 46375 if acc > 52733
acc = -98422 - acc
acc = acc + -12571 if acc < 155600
acc = -111923 - acc if acc < -55961
acc = 130976 - acc
acc = acc + -893
acc = acc + -6644 if acc < -29285
acc = 122559 - acc if acc > 61279
acc = acc + 5619 if acc > 40877
acc = acc + -64848 if acc > 1935
acc = acc + 32768 if acc < -30717
acc = acc + 16384 if acc < -14333
acc = acc + -373
acc = -12295 - acc
acc = acc + 56
acc = acc + 8192 if acc < -5724
acc = -4020 - acc
acc = acc + -570
acc = -5425 - acc
acc = -4927 - acc if acc > -2464
acc = acc + 493
acc = -7409 - acc
acc = acc + 749
acc = -4977 - acc
acc = acc + 2048 if acc < -2335
acc = acc + -366
acc = -2453 - acc
acc = acc + 1024 if acc < -775
acc = acc + -867
acc = -3078 - acc
acc = acc + 780
acc = -2784 - acc
acc = acc + 512 if acc < -1616
acc = acc + -841
acc = -5127 - acc
acc = acc + 634
acc = -3599 - acc
acc = acc + 256 if acc < -1307
acc = acc + 306
acc = -1142 - acc
acc = acc + 710
acc = acc + -128 if acc > 441
acc = 1489 - acc
acc = acc + 964
acc = 3418 - acc
acc = acc + -404
acc = 2417 - acc
acc = 2957 - acc if acc > 1478
acc = 2893 - acc if acc < 1447
acc = acc + 16 if acc < 1463
acc = 2941 - acc if acc > 1470
acc = acc + -80
acc = 2773 - acc if acc > 1386
acc = 1918 - acc
acc = acc + -187
acc = 1368 - acc
acc = acc + 634
acc = acc + -2 if acc > 1655
acc = acc + 1 if acc < 1655
acc = 2962 - acc
acc = acc + 719"
