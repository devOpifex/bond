S7::method(add, list(OpenAI, OpenAIResponseToolCalled)) <- function(
  x,
  object,
  ...
) {
  resp <- object@result

  m <- MessageTool(
    tool_call_id = object@call@id,
    content = serialise(x, resp@content)
  )

  x <- add(x, m)

  invisible(x)
}

S7::method(add, list(OpenAI, OpenAIResponseToolRejected)) <- function(
  x,
  object,
  ...
) {
  m <- MessageTool(
    tool_call_id = object@call@id,
    content = serialise(x, object@content)
  )

  x <- add(x, m)

  invisible(x)
}
