set_system <- S7::new_generic("set_system", "x")

S7::method(set_system, Client) <- function(x, message) {
  x@system <- message
  invisible(x)
}
