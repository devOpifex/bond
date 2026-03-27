options <- S7::new_generic("options", "x")

S7::method(options, Client) <- function(x, options) {
  if (!is.list(options)) {
    stop("options must be a list")
  }
  x@options <- options
  invisible(x)
}
