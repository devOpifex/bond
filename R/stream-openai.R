S7::method(stream, OpenAI) <- function(x) {
  payload <- serialise(x)
  payload$stream <- TRUE

  async_req <- coro::async_generator(\(req) {
    con <- httr2::req_perform_connection(req)
    on.exit(close(con))

    current_block <- NULL
    message <- MessageAssisstant(content = list())

    while (!httr2::resp_stream_is_complete(con)) {
      event <- httr2::resp_stream_sse(con)
      print(event)
    }

    coro::yield("DONE")
  })

  req <- httr2::request(file.path(x@base_url, "v1", "chat", "completions")) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "Authorization" = paste("Bearer", x@api_key)
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(payload)

  async_req(req)
}
