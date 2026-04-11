S7::method(serialise, Anthropic) <- function(x, ...) {
  obj <- list(
    model = x@model,
    messages = serialise(x@.env$messages),
    max_tokens = x@max_tokens
  )

  if (length(x@thinking)) {
    obj$thinking <- serialise(x@thinking)
  }

  if (length(x@output_config)) {
    obj$output_config <- serialise(x@output_config)
  }

  if (length(x@tools)) {
    obj$tools <- serialise(x@tools)
  }

  if (length(x@system)) {
    obj$system <- x@system
  }

  if (length(x@options)) {
    obj <- append(obj, x@options)
  }

  if (length(x@tool_choice)) {
    obj$tool_choice <- x@tool_choice
  }

  if (length(x@cache_control)) {
    obj$cache_control <- x@cache_control
  }

  obj
}
