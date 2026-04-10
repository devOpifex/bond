#' Set the API Key
#'
#' Set the API key for the client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_api_key <- S7::new_generic("set_api_key", "x")

S7::method(set_api_key, Client) <- function(x, key, ...) {
  x@api_key <- key
  invisible(x)
}
