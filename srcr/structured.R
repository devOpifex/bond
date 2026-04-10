#' Set Structured Output
#'
#' Set the structured output for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param schema The schema to use.
#' @param ... Additional arguments.
#'
#' @export
set_structured_output <- S7::new_generic(
  "set_structured_output",
  c("x", "schema")
)
