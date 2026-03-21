set_api_key <- S7::new_generic("set_api_key", "x")

S7::method(set_api_key, Client) <- function(x, key, ...) {
  x@api_key <- key
  x
}
