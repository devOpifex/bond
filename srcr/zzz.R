#' @importFrom S7 :=
NULL

.onLoad <- function(...) {
  S7::methods_register()
}
