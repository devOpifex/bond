serialise <- S7::new_generic("serialise", "x")

S7::method(serialise, S7::class_list) <- function(x, ...) {
  x |>
    lapply(serialise)
}
