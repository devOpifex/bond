S7::method(run_async, OpenAI) <- function(x) {
  if (.tool_choice_forced(x)) {
    .abort_forced_tool_choice()
  }

  .async_lock(x)

  promises::promise_resolve(NULL) |>
    promises::then(\(value) .openai_run_async(x)) |>
    promises::finally(\() .async_unlock(x))
}

# One turn: send, call the tools it asks for, add their results in call
# order, then recurse. Resolves once a turn makes no tool call.
.openai_run_async <- function(x) {
  .openai_send_async(x) |>
    promises::then(\(r) {
      if (!S7::S7_inherits(r, OpenAIResponseToolCalls)) {
        return(NULL)
      }

      calls <- Filter(is_openai_response_tool_call, r@calls)

      pending <- lapply(calls, \(call) {
        t <- tool_get(x, call)
        .tool_call_async(t@handler, call@arguments)
      })

      promises::promise_all(.list = pending) |>
        promises::then(\(called) .openai_run_async_next(x, calls, called))
    })
}

.openai_run_async_next <- function(x, calls, called) {
  res <- NULL
  for (i in seq_along(calls)) {
    res <- OpenAIResponseToolCalled(calls[[i]], called[[i]])
    add(x, res)
  }

  .openai_run_async(x) |>
    promises::then(\(last_res) {
      if (length(last_res)) {
        return(last_res)
      }

      res
    })
}
