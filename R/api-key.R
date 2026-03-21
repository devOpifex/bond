set_api_key <- new_generic("set_api_key", "x", function(x, key, ...) {
  s7::s7_dispatch()
})

method(set_api_key, Client) <- function(x, key, ...) {
  x@api_key <- key
}
