S7::method(add, list(MessageAssistant, AnthropicResponseText)) <- function(
  x,
  object,
  ...
) {
  m <- MessageAssistant(
    list(
      type = "text",
      text = object@text
    )
  )

  x <- add(x, m)

  invisible(x)
}

S7::method(add, list(Anthropic, AnthropicResponseText)) <- function(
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
  add,
  list(MessageAssistant, AnthropicResponseThinking)
) <- function(
  x,
  object,
  ...
) {
  m <- MessageAssistant(
    list(
      type = "thinking",
      thinking = object@thinking,
      signature = object@signature
    )
  )

  x <- add(x, m)

  invisible(x)
}

S7::method(add, list(Anthropic, AnthropicResponseThinking)) <- function(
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
  add,
  list(MessageAssistant, AnthropicResponseToolCall)
) <- function(
  x,
  object,
  ...
) {
  m <- MessageAssistant(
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

S7::method(add, list(Anthropic, AnthropicResponseToolCall)) <- function(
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

S7::method(add, list(Anthropic, AnthropicResponseToolCalled)) <- function(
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

S7::method(add, list(Anthropic, AnthropicResponseToolRejected)) <- function(
  x,
  object,
  ...
) {
  m <- MessageUser(
    list(
      list(
        type = "tool_result",
        tool_use_id = object@call@id,
        content = serialise(object@content),
        is_error = TRUE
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

  add(x, MessageAssistant(list()))
  invisible(x)
}

S7::method(add, list(Anthropic, Anthropic)) <- function(x, object, ...) {
  t <- Tool(
    name = object@name,
    description = object@description,
    schema = Schema(
      type = "object",
      properties = list(
        Property(
          name = "message",
          type = "string",
          description = "The message to send to the agent."
        )
      ),
      required = list("message")
    ),
    handler = \(message) {
      add(object, MessageUser(message))

      resp <- tryCatch(send(object), error = \(e) e)

      if (inherits(resp, "error")) {
        return(ResponseItemText(resp$message))
      }

      resp@content |>
        serialise() |>
        yyjsonr::write_json_str() |>
        ResponseItemText()
    }
  )

  x@tools <- append(x@tools, t)
  invisible(x)
}
