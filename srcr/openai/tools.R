S7::method(tool_choice, OpenAI) <- function(
  x,
  method = c("auto", "none", "required", "function"),
  name = NULL,
  ...
) {
  method <- match.arg(method)

  if (identical(method, "function") && !length(name)) {
    stop("`name` is required when `method` is \"function\"", call. = FALSE)
  }

  if (!identical(method, "function") && length(name)) {
    stop("`name` is only valid when `method` is \"function\"", call. = FALSE)
  }

  if (identical(method, "function")) {
    x@tool_choice <- list(type = "function", "function" = list(name = name))
    return(invisible(x))
  }

  x@tool_choice <- method
  invisible(x)
}

S7::method(.tool_choice_forced, OpenAI) <- function(x) {
  identical(x@tool_choice, "required") ||
    (is.list(x@tool_choice) && identical(x@tool_choice$type, "function"))
}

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
