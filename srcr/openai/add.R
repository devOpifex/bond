S7::method(add, list(OpenAI, OpenAIResponseToolCalled)) <- function(
  x,
  object,
  ...
) {
  resp <- object@result

  m <- MessageTool(
    tool_call_id = object@call@id,
    content = serialise(resp@content)
  )

  x <- add(x, m)

  invisible(x)
}
