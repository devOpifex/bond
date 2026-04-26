#' Stream
#'
#' A S7 generic for streaming.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Additional arguments.
#'
#' @export
stream <- S7::new_generic("stream", "x")

#' Stream Response
#'
#' A S7 class for streaming responses.
#'
#' @export
StreamResponse <- S7::new_class("StreamResponse", package = "bond")

S7::method(serialise, list(Client, StreamResponse)) <- function(client, x) {
  S7::props(x)
}
