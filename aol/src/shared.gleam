import gleam/option.{type Option}

pub type DayStuff(parsed_a, parsed_b, problem_a, problem_b) {
  DayStuff(
    parse_a: fn(String) -> Result(parsed_a, String),
    parse_b: fn(String) -> Result(parsed_b, String),
    new_problem_and_tick_a: fn(parsed_a) -> #(Option(problem_a), Int),
    new_problem_and_tick_b: fn(parsed_b) -> #(Option(problem_b), Int),
    solve_a: fn(problem_a) -> Result(String, problem_a),
    solve_b: fn(problem_b) -> Result(String, problem_b),
  )
}

pub type Day(problem_a, problem_b) {
  Day(
    input: String,
    help_text: Result(String, String),
    part_a: StuffFor(problem_a),
    part_b: StuffFor(problem_b),
  )
}

pub type StuffFor(problem_model) {
  StuffFor(
    problem: Option(problem_model),
    answer: Option(String),
    on_tick_index: Int,
  )
}
