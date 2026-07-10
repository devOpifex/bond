#' Token Usage
#'
#' Retrieve the token usage recorded against a client.
#' `get_usage_raw()` returns one entry per API response,
#' `get_usage_total()` aggregates them.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @details Usage is recorded by [send()]. Streaming with [stream()] does not
#'   record usage.
#'
#' @return `get_usage_raw()` returns a list of raw usage records as returned by
#'   the provider. `get_usage_total()` returns a named list of summed token
#'   counts.
#'
#' @name usage
#'
#' @export
get_usage_raw <- S7::new_generic("get_usage_raw", "x")

S7::method(get_usage_raw, Client) <- function(x) {
  x@.env$usage
}

#' @rdname usage
#' @export
get_usage_total <- S7::new_generic("get_usage_total", "x")
