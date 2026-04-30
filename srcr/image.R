is_installed <- function(pkg) {
  requireNamespace(pkg, quietly = TRUE)
}

ensure_installed <- function(pkg) {
  if (is_installed(pkg)) {
    return()
  }

  stop(paste0(pkg, " is not installed"), call. = FALSE)
}

#' Get mime type
#'
#' @param x The file path or the file extension.
#'
#' @return The mime type of the file.
#'
#' @export
get_mime_type <- function(x) {
  if (missing(x)) {
    stop("x is missing")
  }

  extensions <- tolower(tools::file_ext(x))
  if (extensions == "") {
    extensions <- x
  }

  mime <- c(
    "png" = "image/png",
    "jpg" = "image/jpeg",
    "jpeg" = "image/jpeg",
    "gif" = "image/gif",
    "bmp" = "image/bmp",
    "webp" = "image/webp",
    "svg" = "image/svg+xml"
  )

  mime[tolower(extensions)] |> unname()
}

#' Image
#'
#' @description
#' An image.
#'
#' @param data The base64 encoded image data, see [as_base64()].
#' @param mime The mime type of the image, see [get_mime_type()].
#' @param path The path to the image file.
#'
#' @return An object of class [Image].
#'
#' @export
Image <- S7::new_class(
  "Image",
  package = "bond",
  properties = list(
    mime = S7::class_character,
    data = S7::class_character,
    path = S7::class_character
  )
)

#' Read Image
#'
#' A wrapper around [as_base64()] that reads the image from disk.
#'
#' @param img Image path.
#'
#' @return An object of class [Image].
#'
#' @export
read_image <- function(img) {
  if (missing(img)) {
    stop("img is missing")
  }

  as_base64(img)
}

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
  Image(data = data, mime = get_mime_type(x), path = x)
}
