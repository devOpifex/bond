#' Options
#'
#' Set extra options for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
options <- S7::new_generic("options", "x")

S7::method(options, Client) <- function(x, options) {
  if (!is.list(options)) {
    stop("options must be a list")
  }
  x@options <- options
  invisible(x)
}

#' Set Name
#'
#' Set the name for a client.
#' Used for multi-agent interactions.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_name <- S7::new_generic("set_name", "x")

S7::method(set_name, Client) <- function(x, name) {
  x@name <- name
  invisible(x)
}

#' Set Description
#'
#' Set the description for a client.
#' Used for multi-agent interactions.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_description <- S7::new_generic("set_description", "x")

S7::method(set_description, Client) <- function(x, description) {
  x@description <- description
  invisible(x)
}
