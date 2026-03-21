set_model <- new_generic("set_model", "x", function(x, model, ...) {
  s7::s7_dispatch()
})

method(set_model, Client) <- function(x, model, ...) {
  x@model <- model
  x
}
