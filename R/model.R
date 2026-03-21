set_model <- S7::new_generic("set_model", "x")

S7::method(set_model, Client) <- function(x, model, ...) {
  x@model <- model
  x
}
