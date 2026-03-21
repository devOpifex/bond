set_base_url <- S7::new_generic("set_base_url", "x")

S7::method(set_base_url, Client) <- function(x, url, ...) {
  x@base_url <- url
  x
}
