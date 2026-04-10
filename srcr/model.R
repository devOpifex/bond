#' Set Model
#'
#' Set the model for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_model <- S7::new_generic("set_model", "x")

S7::method(set_model, Client) <- function(x, model, ...) {
  x@model <- model
  invisible(x)
}
