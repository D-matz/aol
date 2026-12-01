import lustre/effect.{type Effect}

@external(javascript, "./tick_ffi.mjs", "set_timeout")
fn set_timeout(callback: fn() -> Nil, ms: Int) -> Nil

pub fn delay(after millisec: Int, run msg: msg) -> Effect(msg) {
  effect.from(fn(dispatch) { set_timeout(fn() { dispatch(msg) }, millisec) })
}
