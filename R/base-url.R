set_base_url <- new_generic("set_base_url", "x", function(x, url, ...) {
  s7::s7_dispatch()
})

method(set_base_url, Client) <- function(x, url, ...) {
  x@base_url <- url
}
