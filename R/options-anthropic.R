set_thinking <- S7::new_generic("set_thinking", "x")

S7::method(set_thinking, Anthropic) <- function(
  x,
  type = c("adaptive", "enabled", "disabled"),
  display = c("summarized", "omitted"),
  budget_tokens = NULL,
  ...
) {
  opts <- list(
    type = type[1],
    display = display[1],
    ...
  )

  if (length(budget_tokens)) {
    opts$budget_tokens <- budget_tokens
  }

  x@thinking <- opts
  invisible(x)
}

set_output_config <- S7::new_generic("set_output_config", "x")

S7::method(set_output_config, Anthropic) <- function(
  x,
  ...
) {
  opts <- list(
    ...
  )

  x@output_config <- opts
  invisible(x)
}
