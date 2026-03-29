#' Set Max Tokens
#'
#' Set the maximum number of tokens for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Additional arguments.
#'
#' @export
set_max_tokens <- S7::new_generic("set_max_tokens", "x")

S7::method(set_max_tokens, Client) <- function(x, n) {
  x@max_tokens <- n
  invisible(x)
}
