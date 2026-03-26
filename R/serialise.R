serialise <- S7::new_generic("serialise", "x")

S7::method(serialise, S7::class_list) <- function(x, ...) {
  if (!length(x)) {
    return(NULL)
  }

  x |>
    lapply(serialise)
}

S7::method(serialise, S7::class_character) <- function(x, ...) {
  x
}
