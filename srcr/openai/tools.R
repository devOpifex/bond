S7::method(tool_call, list(OpenAI, OpenAIResponseToolCall)) <- function(
  x,
  tool
) {
  t <- tool_get(x, tool)
  called <- .tool_call(t@handler, tool@arguments)
  res <- OpenAIResponseToolCalled(tool, called)
  add(x, res)
  return(res)
}

S7::method(tool_call, list(OpenAI, OpenAIResponseToolCalls)) <- function(
  x,
  tool
) {
  lapply(tool@calls, \(t) {
    tool_call(x, t)
  })
}

S7::method(tool_get, list(OpenAI, OpenAIResponseToolCall)) <- function(
  x,
  tool
) {
  tool_get(x, tool@name)
}

S7::method(
  tool_call_reject,
  list(OpenAI, OpenAIResponseToolCall)
) <- function(
  x,
  tool,
  content = "User rejected the tool call"
) {
  t <- tool_get(x, tool)
  res <- OpenAIResponseToolRejected(tool, content)
  add(x, res)
  invisible(res)
}
