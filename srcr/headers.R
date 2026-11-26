headers := S7::new_generic(
  "x",
  function(x, req, ...) {
    S7::S7_dispatch()
  }
)
