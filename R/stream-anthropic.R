S7::method(stream, Anthropic) <- function(x) {
  payload <- serialise(x)
  payload$stream <- TRUE

  async_req <- coro::async_generator(\(req) {
    con <- httr2::req_perform_connection(req)
    on.exit(close(con))

    current_block <- NULL
    stop_reason <- ""
    message <- MessageAssisstant(content = list())

    while (!httr2::resp_stream_is_complete(con)) {
      event <- httr2::resp_stream_sse(con)
      if (!length(event$data) || !length(event$type)) {
        next
      }

      data <- yyjsonr::read_json_str(event$data)

      if (event$type == "ping") {
        next
      }

      if (event$type == "content_block_start") {
        if (data$content_block$type == "tool_use") {
          current_block <- AnthropicResponseToolCall(
            id = data$content_block$id,
            name = data$content_block$name,
            input = data$content_block$input
          )
          next
        }

        if (data$content_block$type == "text") {
          current_block <- AnthropicResponseText()
          next
        }

        if (data$content_block$type == "thinking") {
          current_block <- AnthropicResponseThinking()
          next
        }

        next
      }

      if (event$type == "content_block_delta") {
        if (data$delta$type == "text_delta") {
          current_block <- add_text(current_block, data$delta$text)
          coro::yield(AnthropicResponseTextChunk(text = data$delta$text))
        }

        if (data$delta$type == "input_json_delta") {
          current_block <- add_input(current_block, data$delta$partial_json)
        }

        if (data$delta$type == "thinking_delta") {
          current_block <- add_thinking(current_block, data$delta$thinking)
          coro::yield(AnthropicResponseThinkingChunk(
            thinking = data$delta$thinking
          ))
        }

        if (data$delta$type == "signature_delta") {
          current_block@signature <- data$delta$signature
        }

        next
      }

      if (event$type == "error") {
        err <- AnthropicResponseError(
          type = event$error$type,
          message = event$error$message
        )
        coro::yield(err)
        next
      }

      if (event$type == "content_block_stop") {
        if (is_anthropic_response_tool_call(current_block)) {
          current_block@input <- yyjsonr::read_json_str(
            current_block@input %||% "{}"
          )
          record(x, current_block)
          coro::yield(current_block)
          current_block <- NULL
          next
        }

        if (is_anthropic_response_text(current_block)) {
          record(x, current_block)
          coro::yield(current_block)
          current_block <- NULL
          next
        }

        if (is_anthropic_response_thinking(current_block)) {
          record(x, current_block)
          coro::yield(current_block)
          current_block <- NULL
          next
        }

        message@content <- append(message@content, current_block)
        current_block <- NULL
        next
      }

      if (event$type == "message_delta") {
        stop_reason <- data$delta$stop_reason %||% ""
        next
      }
    }

    coro::yield(AnthropicResponseDone(message, stop_reason))
  })

  req <- httr2::request(file.path(x@base_url, "v1", "messages")) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(payload)

  async_req(req)
}
