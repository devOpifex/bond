S7::method(send, Anthropic) <- function(x, message, ...) {
  resp <- .anthropic_request(x) |>
    httr2::req_perform()

  .anthropic_parse(x, resp)
}

# Build the request for the current state of the client.
# Shared by send() and send_async().
.anthropic_request <- function(x) {
  payload <- serialise(x, x)

  httr2::request(
    file.path(
      x@base_url,
      "v1",
      "messages"
    )
  ) |>
    headers(x = x) |>
    httr2::req_method("POST") |>
    httr2::req_retry(
      max_tries = x@retry_max,
      backoff = \(resp) {
        x@retry_backoff
      }
    ) |>
    httr2::req_body_json(payload)
}

# Parse a response, add the assistant message to the history and return it.
# Shared by send() and send_async().
.anthropic_parse <- function(x, resp) {
  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- resp |>
    httr2::resp_body_json()

  content <- parsed$content |>
    lapply(\(content) {
      r <- content
      if (content$type == "text") {
        r <- AnthropicResponseText(content$text)
      }

      if (content$type == "tool_use") {
        r <- AnthropicResponseToolCall(
          id = content$id,
          name = content$name,
          input = content$input
        )
      }

      if (content$type == "thinking") {
        r <- AnthropicResponseThinking(
          thinking = content$thinking,
          signature = content$signature
        )
      }

      r
    })

  x@.env$usage <- append(x@.env$usage, list(parsed$usage))

  m <- MessageAssistant(content)
  add(x, m)
  m
}
