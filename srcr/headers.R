headers <- S7::new_generic(
  "headers",
  "x",
  function(x, req, ...) {
    S7::S7_dispatch()
  }
)
