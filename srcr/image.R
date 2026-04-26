is_installed <- function(pkg) {
  requireNamespace(pkg, quietly = TRUE)
}

ensure_installed <- function(pkg) {
  if (is_installed(pkg)) {
    return()
  }

  stop(paste0(pkg, " is not installed"), call. = FALSE)
}

#' Image
#'
#' @description
#' An image.
#'
#' @param data The base64 encoded image data, see [as_base64()].
#'
#' @return An object of class [Image].
#'
#' @export
Image <- S7::new_class(
  "Image",
  package = "bond",
  properties = list(
    data = S7::class_character
  )
)

#' Convert to base64
#'
#' @param x object to convert
#' @param ... Passed to methods.
#'
#' @return An object of class [Image].
#'
#' @export
as_base64 <- S7::new_generic("as_base64", "x")

S7::method(as_base64, S7::class_character) <- function(x) {
  ensure_installed("base64enc")
  data <- base64enc::base64encode(x)
  Image(data = data)
}
