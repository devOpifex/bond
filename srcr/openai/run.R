S7::method(run, OpenAI) <- function(x) {
  if (.tool_choice_forced(x)) {
    .abort_forced_tool_choice()
  }

  r <- send(x)

  if (!S7::S7_inherits(r, OpenAIResponseToolCalls)) {
    return(NULL)
  }

  res <- NULL
  for (call in r@calls) {
    if (!is_openai_response_tool_call(call)) {
      next
    }

    res <- tool_call(x, call)
  }

  last_res <- run(x)

  if (length(last_res)) {
    res <- last_res
  }

  res
}
