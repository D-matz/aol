import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string
import lustre/attribute as a
import lustre/effect
import lustre/element
import lustre/element/html as h
import lustre/event
import shared
import sln5.{type Op, Append, Backspace, Divide, Multiply, Octal, Replace}

pub type Model {
  Model(
    help_text: Result(String, String),
    input: String,
    btns: List(Op),
    microwaving: Int,
    found: Set(Int),
  )
}

pub fn new() {
  Model(
    help_text: Ok("custom microwave for you to manually click"),
    input: "[9] [*9] [/2] [1->9] [oct] [bksp]",
    btns: [
      Append(9),
      Multiply(9),
      Divide(2),
      Replace("1", "9"),
      Octal,
      Backspace,
    ],
    microwaving: 0,
    found: set.new() |> set.insert(0),
  )
}

pub type Message {
  UserTypedInput(String)
  UserClickedBtn(sln5.Op)
  UserClickedNum(Int)
}

pub fn update(model: Model, message: Message) {
  case message {
    UserTypedInput(input) -> {
      let model =
        Model(
          ..model,
          input:,
          found: set.new() |> set.insert(0),
          microwaving: 0,
        )
      case sln5.parse(input) {
        Ok(btns) ->
          Model(
            ..model,
            btns:,
            help_text: Ok("custom microwave for you to manually click"),
          )
        Error(err) -> Model(..model, help_text: Error(err))
      }
    }
    UserClickedBtn(op) -> {
      let num = sln5.run_operation(model.microwaving, op)
      case num > 9999 {
        True -> model
        False ->
          Model(
            ..model,
            microwaving: num,
            found: model.found |> set.insert(num),
          )
      }
    }
    UserClickedNum(microwaving) -> Model(..model, microwaving:)
  }
}

pub fn viz(model: Model) {
  h.div([], [
    h.div(
      [
        a.style(
          "background-image",
          "url(https://correctarity.com/static/microwave.png)",
        ),
        a.style("background-size", "cover"),
        a.style("width", "300px"),
        a.style("height", "220px"),
        a.style("display", "flex"),
        a.style("flex-direction", "row-reverse"),
      ],
      [
        h.div(
          [
            a.style("padding-top", "30px"),
            a.style("width", "95px"),
            a.style("display", "flex"),
            a.style("flex-direction", "column"),
            a.style("align-items", "center"),
          ],
          {
            list.map(model.btns, fn(btn) {
              h.button(
                [
                  a.style("width", "40px"),
                  a.style("font-size", "0.7em"),
                  a.style("padding", "0px"),
                  event.on_click(UserClickedBtn(btn)),
                ],
                [btn |> sln5.btn_to_string |> h.text],
              )
            })
          },
        ),
        h.div(
          [
            a.style("flex", "1"),
            a.style("display", "flex"),
            a.style("align-items", "center"),
            a.style("justify-content", "center"),
          ],
          [
            h.span([a.style("font-size", "4em")], [
              model.microwaving |> int.to_string |> h.text,
            ]),
          ],
        ),
      ],
    ),
    sln5.num_list(
      model.found
      |> set.to_list
      |> list.map(fn(num) {
        h.button([event.on_click(UserClickedNum(num))], [
          num |> int.to_string |> h.text,
        ])
      }),
    ),
  ])
}
