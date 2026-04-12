get_usage_raw <- S7::new_generic("get_usage_raw", "x")

S7::method(get_usage_raw, Client) <- function(x) {
  x@.env$usage
}

get_usage_total <- S7::new_generic("get_usage_total", "x")
