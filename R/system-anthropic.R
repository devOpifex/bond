S7::method(system, Anthropic) <- function(x, message) {
  x@system <- message
  invisible(x)
}
