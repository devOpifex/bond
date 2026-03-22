set_max_tokens <- S7::new_generic("set_max_tokens", "x")

S7::method(set_max_tokens, Client) <- function(x, n, ...) {
  x@max_tokens <- n
  invisible(x)
}
