S7::method(get_usage_total, OpenAI) <- function(x) {
  init <- list(
    prompt_tokens = 0,
    completion_tokens = 0
  )

  Reduce(
    \(x, y) {
      x$prompt_tokens <- x$prompt_tokens + y$prompt_tokens
      x$completion_tokens <- x$completion_tokens + y$completion_tokens
      x
    },
    get_usage_raw(x),
    init
  )
}
