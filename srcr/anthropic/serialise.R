S7::method(serialise, list(Anthropic, Anthropic)) <- function(client, x, ...) {
  obj <- list(
    model = x@model,
    messages = serialise(client, x@.env$messages),
    max_tokens = x@max_tokens
  )

  if (length(x@thinking)) {
    obj$thinking <- serialise(client, x@thinking)
  }

  if (length(x@output_config)) {
    obj$output_config <- serialise(client, x@output_config)
  }

  if (length(x@tools)) {
    obj$tools <- serialise(client, x@tools)
  }

  if (length(x@system)) {
    obj$system <- x@system
  }

  if (length(x@options)) {
    obj <- append(obj, x@options)
  }

  if (length(x@tool_choice)) {
    obj$tool_choice <- x@tool_choice
  }

  if (length(x@cache_control)) {
    obj$cache_control <- x@cache_control
  }

  obj
}

S7::method(serialise, list(Anthropic, Image)) <- function(client, x) {
  list(
    type = "image",
    `source` = list(
      type = "base64",
      media_type = x@mime,
      data = x@data
    )
  )
}

S7::method(serialise, list(Anthropic, AnthropicSkillCreate)) <- function(
  client,
  x
) {
  list(
    display_title = x@title,
    file = as.list(x@files)
  )
}
