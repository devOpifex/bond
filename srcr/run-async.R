#' Run Asynchronously
#'
#' Send messages and handle tool calls without blocking. The non-blocking
#' counterpart of [run()].
#'
#' @param x The [Client] object.
#' @param ... Passed to methods.
#'
#' @details
#' Each turn is a request followed by the tool calls it asks for. The next
#' turn is only sent once every tool result of the current turn is in the
#' history, so the history stays in order.
#'
#' Within a turn, tool handlers may return a promise (e.g. a `mirai::mirai()`)
#' to run concurrently; results are added in the order the model called them,
#' whatever order they finish in. A handler that returns a plain value runs
#' synchronously and blocks the event loop while it does.
#'
#' Like [run()], it errors if a forced [tool_choice()] is set. See
#' [send_async()] for the event loop and the one-request-at-a-time rule.
#'
#' @return A promise that resolves to the same value [run()] returns.
#'
#' @export
run_async <- S7::new_generic(name = "run_async", "x")

# Call a tool handler, returning a promise of a ToolResponse. Handlers may
# return a plain value or a promise; errors, sync or async, become an error
# ToolResponse, as in .tool_call().
.tool_call_async <- function(handler, arguments = list()) {
  result <- tryCatch(do.call(handler, arguments), error = \(e) e)

  if (!promises::is.promising(result)) {
    return(promises::promise_resolve(response_force(result)))
  }

  promises::then(
    result,
    onFulfilled = response_force,
    onRejected = response_force
  )
}
