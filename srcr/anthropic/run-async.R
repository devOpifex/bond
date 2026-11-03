S7::method(run_async, Anthropic) <- function(x) {
  if (.tool_choice_forced(x)) {
    .abort_forced_tool_choice()
  }

  .async_lock(x)

  promises::promise_resolve(NULL) |>
    promises::then(\(value) .anthropic_run_async(x)) |>
    promises::finally(\() .async_unlock(x))
}

# One turn: send, call the tools it asks for, add their results in call
# order, then recurse. Resolves once a turn makes no tool call.
.anthropic_run_async <- function(x) {
  .anthropic_send_async(x) |>
    promises::then(\(m) {
      calls <- Filter(is_anthropic_response_tool_call, m@content)

      if (!length(calls)) {
        return(NULL)
      }

      pending <- lapply(calls, \(call) {
        t <- tool_get(x, call)
        .tool_call_async(t@handler, call@input)
      })

      promises::promise_all(.list = pending) |>
        promises::then(\(called) .anthropic_run_async_next(x, calls, called))
    })
}

.anthropic_run_async_next <- function(x, calls, called) {
  res <- NULL
  for (i in seq_along(calls)) {
    res <- AnthropicResponseToolCalled(calls[[i]], called[[i]])
    add(x, res)
  }

  .anthropic_run_async(x) |>
    promises::then(\(last_res) {
      if (length(last_res)) {
        return(last_res)
      }

      res
    })
}
