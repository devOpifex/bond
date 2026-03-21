set_version <- S7::new_generic("set_version", "x")

S7::method(set_version, Client) <- function(x, version, ...) {
  x@version <- version
  x
}
