S7::method(stream, OpenAI) <- function(x) {
  payload <- serialise(x, x)
  payload$stream <- TRUE

  async_req <- coro::async_generator(\(req) {
    con <- httr2::req_perform_connection(req)
    on.exit(close(con))

    current_block <- NULL
    tool_calls <- list()
    stop_reason <- ""
    message <- MessageAssistant(content = list())

    while (!httr2::resp_stream_is_complete(con)) {
      event <- httr2::resp_stream_sse(con)
      if (!length(event$data)) {
        next
      }

      if (is.character(event$data) && event$data == "[DONE]") {
        next
      }

      data <- yyjsonr::read_json_str(
        event$data,
        opts = list(
          obj_of_arrs_to_df = FALSE,
          arr_of_objs_to_df = FALSE
        )
      )

      choice <- data$choices[[1]]
      delta <- choice$delta

      if (!is.null(choice$finish_reason)) {
        stop_reason <- choice$finish_reason
      }

      # Text content delta
      if (!is.null(delta$content) && nzchar(delta$content)) {
        if (is.null(current_block)) {
          current_block <- OpenAIResponseText(
            content = "",
            reasoning_content = NULL
          )
        }

        current_block@content <- paste0(current_block@content, delta$content)
        coro::yield(OpenAIResponseTextChunk(text = delta$content))
        next
      }

      # Reasoning content delta (e.g., o1-like models)
      if (
        !is.null(delta$reasoning_content) && nzchar(delta$reasoning_content)
      ) {
        if (is.null(current_block)) {
          current_block <- OpenAIResponseText(
            content = "",
            reasoning_content = ""
          )
        }

        current_block@reasoning_content <- paste0(
          current_block@reasoning_content %||% "",
          delta$reasoning_content
        )
        next
      }

      # Tool call deltas
      if (!is.null(delta$tool_calls)) {
        for (tc in delta$tool_calls) {
          idx <- tc$index + 1L # R is 1-indexed

          # First chunk for this tool call: initialize
          if (!is.null(tc$id)) {
            tool_calls[[idx]] <- OpenAIResponseToolCall(
              id = tc$id,
              name = tc[["function"]]$name %||% "",
              arguments = ""
            )
          }

          # Append arguments
          if (!is.null(tc[["function"]]$arguments)) {
            tool_calls[[idx]]@arguments <- paste0(
              tool_calls[[idx]]@arguments,
              tc[["function"]]$arguments
            )
          }

          # Append name if streamed incrementally
          if (!is.null(tc[["function"]]$name) && is.null(tc$id)) {
            tool_calls[[idx]]@name <- paste0(
              tool_calls[[idx]]@name,
              tc[["function"]]$name
            )
          }
        }
        next
      }
    }

    # Emit completed text block
    if (is_openai_response_text(current_block)) {
      m <- MessageAssistant(current_block@content)
      add(x, m)
      coro::yield(current_block)
    }

    # Emit completed tool calls
    if (length(tool_calls)) {
      # Build the raw tool_calls list for history, matching send() format
      raw_tool_calls <- lapply(tool_calls, \(tc) {
        list(
          id = tc@id,
          type = "function",
          `function` = list(
            name = tc@name,
            arguments = tc@arguments
          )
        )
      })
      add(x, list(list(role = "assistant", tool_calls = raw_tool_calls)))

      for (tc in tool_calls) {
        tc@arguments <- yyjsonr::read_json_str(tc@arguments %||% "{}")
        coro::yield(tc)
      }
    }

    coro::yield(OpenAIResponseDone(message, stop_reason))
  })

  req <- httr2::request(file.path(x@base_url, "v1", "chat", "completions")) |>
    httr2::req_headers(
      "content-type" = "application/json",
      "Authorization" = paste("Bearer", x@api_key)
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(payload)

  async_req(req)
}
