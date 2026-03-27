system <- S7::new_generic("system", "x")

S7::method(system, Client) <- function(x, message) {
  x@system <- message
  invisible(x)
}
