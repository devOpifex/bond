#' Set the System Prompt
#'
#' Set the system prompt for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @return The client, invisibly.
#'
#' @export
set_system <- S7::new_generic("set_system", "x")

S7::method(set_system, Client) <- function(x, message, ...) {
  x@system <- message
  invisible(x)
}
