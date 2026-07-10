S7::method(run, Anthropic) <- function(x) {
  if (.tool_choice_forced(x)) {
    .abort_forced_tool_choice()
  }

  r <- send(x)

  res <- NULL
  for (content in r@content) {
    if (!is_anthropic_response_tool_call(content)) {
      next
    }

    res <- tool_call(x, content)
    last_res <- run(x)

    if (length(last_res)) {
      res <- last_res
    }
  }

  res
}
