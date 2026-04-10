#' Set the base URL
#'
#' Set the bnase URL of a [Client].
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_base_url <- S7::new_generic("set_base_url", "x")

S7::method(set_base_url, Client) <- function(x, url, ...) {
  x@base_url <- url
  invisible(x)
}
