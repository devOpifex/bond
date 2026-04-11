S7::method(set_system, Anthropic) <- function(x, message, ...) {
  x@system <- list(type = "text", text = message, ...)
  invisible(x)
}
