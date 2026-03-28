options <- S7::new_generic("options", "x")

S7::method(options, Client) <- function(x, options) {
  if (!is.list(options)) {
    stop("options must be a list")
  }
  x@options <- options
  invisible(x)
}

set_name <- S7::new_generic("set_name", "x")

S7::method(set_name, Client) <- function(x, name) {
  x@name <- name
  invisible(x)
}

set_description <- S7::new_generic("set_description", "x")

S7::method(set_description, Client) <- function(x, description) {
  x@description <- description
  invisible(x)
}
