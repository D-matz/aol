import gleam/option.{None, Some}
import gleam/string
import lustre/attribute as a
import lustre/element
import lustre/element/html as h
import lustre/event

pub fn problem(
  day,
  button_a,
  answer_a,
  viz_a,
  button_b,
  answer_b,
  viz_b,
  help_text,
  input,
) {
  h.div([a.style("min-height", "450px")], [
    h.h3([], [h.a([a.href(day |> string.replace(" ", "-"))], [h.text(day)])]),
    h.div([], [
      case help_text {
        Ok(help_text) -> h.text(help_text)
        // might make this red later
        Error(help_text) -> h.text(help_text)
      },
    ]),
    h.div([a.style("display", "flex"), a.style("flex-wrap", "wrap")], [
      input,
      one_problem(button_a, answer_a, viz_a),
      one_problem(button_b, answer_b, viz_b),
    ]),
  ])
}

pub fn one_problem(btn, txt, viz) {
  h.div(
    [
      a.style("width", "500px"),
      a.style("padding", "10px"),
    ],
    [
      h.div([], [
        btn,
        case txt {
          Some(txt) -> h.span([], [h.text(txt)])
          None -> element.none()
        },
      ]),
      viz,
    ],
  )
}

pub fn problem_input(user_type, user_text) {
  h.textarea(
    [
      event.on_input(user_type),
      a.style("width", "100px"),
      a.style("height", "200px"),
    ],
    user_text,
  )
}

pub fn solve_btn(user_click, btn_text, help_text) {
  h.button(
    [
      a.disabled(case help_text {
        Ok(_) -> False
        Error(_) -> True
      }),
      a.style("padding", "5px"),
      a.style("margin", "5px"),
      event.on_click(user_click),
    ],
    [h.text(btn_text)],
  )
}
