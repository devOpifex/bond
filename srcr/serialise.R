#' Serialise
#'
#' Serialise an object to a list.
#'
#' @param client A [Client] object.
#' @param x An object.
#' @param ... Passed to methods.
#'
#' @name serialise
#'
#' @export
serialise <- S7::new_generic("serialise", c("client", "x"))

S7::method(serialise, list(S7::class_any, S7::class_list)) <- function(
  client,
  x
) {
  if (!length(x)) {
    return(NULL)
  }

  x |>
    lapply(\(x) serialise(client, x))
}

S7::method(serialise, list(S7::class_any, S7::class_any)) <- function(
  client,
  x
) {
  x
}
