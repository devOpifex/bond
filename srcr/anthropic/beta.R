#' Retrieve the beta headers
#'
#' Retrieve the beta headers for the client.
#'
#' @param x The client.
#' @param ... Passed to methods.
#'
#' @return A character vector of the beta headers.
#'
#' @export
get_beta <- S7::new_generic("get_beta", "x")

S7::method(get_beta, Anthropic) <- function(x) {
  x@beta[x@beta != ""]
}
