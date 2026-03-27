S7::method(tool_choice, Anthropic) <- function(x, method) {
  if (missing(method)) {
    stop("Missing method")
  }
  x@tool_choice <- method
  invisible(x)
}
