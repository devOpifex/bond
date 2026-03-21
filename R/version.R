set_version <- new_generic("set_version", "x", function(x, version, ...) {
  s7::s7_dispatch()
})

method(set_version, Client) <- function(x, version, ...) {
  x@version <- version
}
