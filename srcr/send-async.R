#' Send Asynchronously
#'
#' Send a message to the client without blocking. The non-blocking
#' counterpart of [send()].
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @details
#' Returns immediately. The request is performed on the `later` event loop, in
#' the current R process, and the response is parsed and added to the history
#' once it arrives. Shiny and plumber run the event loop for you; in a script,
#' run it yourself, e.g. with `later::run_now()`.
#'
#' A client can have only one request in flight: calling `send_async()` (or
#' [run_async()]) again before the promise resolves is an error, as both
#' requests would be built from, and append to, the same history.
#'
#' Requires the promises package.
#'
#' @return A promise that resolves to the same value [send()] returns.
#'
#' @export
send_async <- S7::new_generic("send_async", "x")

# One in-flight async request per client: a second one would serialise the
# same history and both would append to it.
.async_lock <- function(x) {
  ensure_installed("promises")

  if (isTRUE(x@.env$pending)) {
    stop(
      "A request is already in flight on this client.\n",
      "Wait for its promise to resolve before sending another.",
      call. = FALSE
    )
  }

  x@.env$pending <- TRUE
  invisible(x)
}

.async_unlock <- function(x) {
  x@.env$pending <- FALSE
  invisible(x)
}
