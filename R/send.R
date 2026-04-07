#' Send
#'
#' Send a message to the client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
send <- S7::new_generic("send", "x")
