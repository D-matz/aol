import lustre
import lustre/effect
import lustre/element
import lustre/element/html as h
import sln1
import sln2

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn init(_) {
  let model = Model(sln1.init(), sln2.init())
  #(model, effect.none())
}

type Model {
  Model(s1: sln1.Model, s2: sln2.Model)
}

type Message {
  Sln1(sln1.Message)
  Sln2(sln2.Message)
}

fn update(model: Model, message: Message) -> #(Model, effect.Effect(Message)) {
  case message {
    Sln1(message) -> {
      let #(s1, s1_eff) = sln1.update(model.s1, message)
      let model = Model(..model, s1:)
      let effect = effect.map(s1_eff, Sln1)
      #(model, effect)
    }
    Sln2(message) -> {
      let #(s2, s2_eff) = sln2.update(model.s2, message)
      let model = Model(..model, s2:)
      let effect = effect.map(s2_eff, Sln2)
      #(model, effect)
    }
  }
}

fn view(model: Model) {
  h.main([], [
    sln1.view(model.s1) |> element.map(Sln1),
    sln2.view(model.s2) |> element.map(Sln2),
  ])
}
