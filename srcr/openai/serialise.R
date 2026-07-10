S7::method(serialise, list(OpenAI, OpenAI)) <- function(client, x, ...) {
  obj <- list(
    model = x@model,
    messages = serialise(client, x@.env$messages),
    max_completion_tokens = x@max_tokens
  )

  # this is fucking annoying but I'm not sure how else to do without
  # having to rewrite `serialise` to also accept Client #pain
  if (length(x@tools)) {
    obj$tools <- serialise(client, x@tools) |>
      lapply(\(tool) {
        tool$parameters <- tool$input_schema
        tool$input_schema <- NULL

        list(
          type = "function",
          "function" = tool
        )
      })
  }

  if (length(x@tool_choice)) {
    obj$tool_choice <- x@tool_choice
  }

  if (length(x@output_config)) {
    obj$response_format <- x@output_config
  }

  if (length(x@system)) {
    obj$messages <- append(
      list(list(role = "system", content = x@system)),
      obj$messages
    )
  }

  if (length(x@options)) {
    obj <- append(obj, x@options)
  }

  obj
}

S7::method(serialise, list(OpenAI, Image)) <- function(client, x) {
  list(
    type = "input_image",
    image_url = sprintf("data:%s;base64,%s", x@mime, x@data)
  )
}
