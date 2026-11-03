S7::method(send, OpenAI) <- function(x, message, ...) {
  resp <- .openai_request(x) |>
    httr2::req_perform()

  .openai_parse(x, resp)
}

# Build the request for the current state of the client.
# Shared by send() and send_async().
.openai_request <- function(x) {
  payload <- serialise(x, x)

  httr2::request(
    file.path(
      x@base_url,
      "v1",
      "chat",
      "completions"
    )
  ) |>
    httr2::req_headers(
      "content-type" = "application/json",
      "Authorization" = paste("Bearer", x@api_key)
    ) |>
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
.openai_parse <- function(x, resp) {
  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- resp |>
    httr2::resp_body_json()

  x@.env$usage <- append(x@.env$usage, list(parsed$usage))

  choice <- parsed$choices[[1]]$message

  # this is super painful:
  # the OpenAI API is as insuferable as Sam Altman
  # why does the history need to be massaged like this?
  if (is.character(choice$content)) {
    m <- MessageAssistant(choice$content)
    add(x, m)

    r <- OpenAIResponseText(
      content = choice$content,
      reasoning_content = choice$reasoning_content
    )
    return(r)
  }

  if (length((choice$tool_calls))) {
    add(x, list(choice))

    r <- choice$tool_calls |>
      lapply(\(tool_call) {
        OpenAIResponseToolCall(
          id = tool_call$id,
          name = tool_call[["function"]]$name,
          arguments = yyjsonr::read_json_str(tool_call[["function"]]$arguments)
        )
      })

    return(OpenAIResponseToolCalls(calls = r))
  }

  choice
}
