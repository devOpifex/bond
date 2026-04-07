#' Set Unique Identifier
#'
#' Set the unique identifier for the client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_id <- S7::new_generic("set_id", "x")

S7::method(set_id, Anthropic) <- function(x, id) {
  x@custom_id <- id
  invisible(x)
}
