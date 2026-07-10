S7::method(tool_choice, Anthropic) <- function(
  x,
  method = c("auto", "any", "tool", "none"),
  name = NULL,
  disable_parallel_tool_use = NULL,
  ...
) {
  method <- match.arg(method)

  if (identical(method, "tool") && !length(name)) {
    stop("`name` is required when `method` is \"tool\"", call. = FALSE)
  }

  if (!identical(method, "tool") && length(name)) {
    stop("`name` is only valid when `method` is \"tool\"", call. = FALSE)
  }

  if (length(disable_parallel_tool_use) && identical(method, "none")) {
    stop(
      "`disable_parallel_tool_use` is not valid when `method` is \"none\"",
      call. = FALSE
    )
  }

  choice <- list(type = method)

  if (identical(method, "tool")) {
    choice$name <- name
  }

  if (length(disable_parallel_tool_use)) {
    choice$disable_parallel_tool_use <- disable_parallel_tool_use
  }

  x@tool_choice <- choice
  invisible(x)
}

S7::method(.tool_choice_forced, Anthropic) <- function(x) {
  is.list(x@tool_choice) && isTRUE(x@tool_choice$type %in% c("any", "tool"))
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
