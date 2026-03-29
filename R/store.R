#' Store and load a Client
#'
#' Store and load a Client object to a file.
#'
#' @param x A Client object.
#' @param ... Additional arguments.
#'
#' @name store
#'
#' @export
store <- S7::new_generic("store", "x")

S7::method(store, Client) <- function(x, file) {
  saveRDS(x, file)
}

#' @rdname store
#' @export
load <- S7::new_generic("load", "x")

S7::method(load, Client) <- function(x, file) {
  x <- readRDS(file)
  invisible(x)
}
