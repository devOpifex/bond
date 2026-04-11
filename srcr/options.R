#' Options
#'
#' Set extra options for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param options A list of options.
#' @param ... Passed to methods.
#'
#' @export
set_options <- S7::new_generic("set_options", c("x", "options"))

S7::method(set_options, list(Client, S7::class_list)) <- function(x, options) {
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

#' Set Cache Control
#'
#' Set the cache control for a client.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_cache_control <- S7::new_generic("set_cache_control", "x")

#' Set Output Config
#'
#' Set the output config options for a client to obtain structured output.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Additional arguments to pass to `options` (internal list).
#'
#' @export
set_output_config <- S7::new_generic("set_output_config", "x")
