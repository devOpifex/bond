S7::method(get_usage_total, Anthropic) <- function(x) {
  init <- list(
    input_tokens = 0,
    output_tokens = 0
  )

  Reduce(
    \(x, y) {
      x$input_tokens <- x$input_tokens + y$input_tokens
      x$output_tokens <- x$output_tokens + y$output_tokens
      x
    },
    get_usage_raw(x),
    init
  )
}
