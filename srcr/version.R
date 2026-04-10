#' Set Version
#'
#' Set the version of the API.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param ... Passed to methods.
#'
#' @export
set_version <- S7::new_generic("set_version", "x")

S7::method(set_version, Client) <- function(x, version) {
  x@version <- version
  invisible(x)
}
