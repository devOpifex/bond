S7::method(tool_choice, Anthropic) <- function(x, method) {
  if (missing(method)) {
    stop("Missing method")
  }
  x@tool_choice <- method
  invisible(x)
}

S7::method(tool_call, list(Anthropic, AnthropicResponseToolCall)) <- function(
  x,
  tool
) {
  t <- tool_get(x, tool)
  called <- .tool_call(t@handler, tool@input)
  res <- AnthropicResponseToolCalled(tool, called)
  add(x, res)
  return(res)
}

S7::method(tool_get, list(Anthropic, AnthropicResponseToolCall)) <- function(
  x,
  tool
) {
  tool_get(x, tool@name)
}

S7::method(
  tool_call_reject,
  list(Anthropic, AnthropicResponseToolCall)
) <- function(
  x,
  tool,
  content = "User rejected the tool call"
) {
  t <- tool_get(x, tool)
  res <- AnthropicResponseToolRejected(tool, content)
  add(x, res)
  invisible(res)
}
