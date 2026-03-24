S7::method(record, list(MessageAssisstant, AnthropicResponseText)) <- function(
  x,
  object,
  ...
) {
  m <- MessageAssisstant(
    list(
      type = "text",
      text = object@text
    )
  )

  x <- add(x, m)

  invisible(x)
}

S7::method(record, list(Anthropic, AnthropicResponseText)) <- function(
  x,
  object,
  ...
) {
  m <- list(
    type = "text",
    text = object@text
  )

  ensure_empty_last_assisstant(x)
  x@.env$messages[[length(x@.env$messages)]]@content <- append(
    x@.env$messages[[length(x@.env$messages)]]@content,
    list(m)
  )

  invisible(x)
}

S7::method(
  record,
  list(MessageAssisstant, AnthropicResponseThinking)
) <- function(
  x,
  object,
  ...
) {
  m <- MessageAssisstant(
    list(
      type = "thinking",
      thinking = object@thinking,
      signature = object@signature
    )
  )

  x <- add(x, m)

  invisible(x)
}

S7::method(record, list(Anthropic, AnthropicResponseThinking)) <- function(
  x,
  object,
  ...
) {
  m <- list(
    type = "thinking",
    thinking = object@thinking,
    signature = object@signature
  )

  ensure_empty_last_assisstant(x)
  x@.env$messages[[length(x@.env$messages)]]@content <- append(
    x@.env$messages[[length(x@.env$messages)]]@content,
    list(m)
  )

  invisible(x)
}

S7::method(
  record,
  list(MessageAssisstant, AnthropicResponseToolCall)
) <- function(
  x,
  object,
  ...
) {
  m <- MessageAssisstant(
    list(
      type = "tool_use",
      id = object@id,
      name = object@name,
      input = object@input
    )
  )

  x <- add(x, m)

  invisible(x)
}

S7::method(record, list(Anthropic, AnthropicResponseToolCall)) <- function(
  x,
  object,
  ...
) {
  m <- list(
    type = "tool_use",
    id = object@id,
    name = object@name,
    input = object@input
  )

  ensure_empty_last_assisstant(x)
  x@.env$messages[[length(x@.env$messages)]]@content <- append(
    x@.env$messages[[length(x@.env$messages)]]@content,
    list(m)
  )

  invisible(x)
}

S7::method(record, list(Anthropic, AnthropicResponseToolCalled)) <- function(
  x,
  object,
  ...
) {
  resp <- object@result

  m <- MessageUser(
    list(
      list(
        type = "tool_result",
        tool_use_id = object@call@id,
        content = serialise(resp@content),
        is_error = resp@is_error
      )
    )
  )

  x <- add(x, m)

  invisible(x)
}

ensure_empty_last_assisstant <- function(x) {
  lm <- x@.env$messages[[length(x@.env$messages)]]

  if (lm@role == ASSISSTANT) {
    return(invisible(x))
  }

  add(x, MessageAssisstant(list()))
  invisible(x)
}
