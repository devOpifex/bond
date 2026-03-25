set_id <- S7::new_generic("set_id", "x")

S7::method(set_id, Anthropic) <- function(x, id) {
  x@custom_id <- id
  invisible(x)
}
