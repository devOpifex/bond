S7::method(set_cache_control, Anthropic) <- function(
  x,
  type = "ephemeral",
  ...
) {
  x@cache_control <- list(type = type, ...)
  invisible(x)
}
