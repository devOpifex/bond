Anthropic <- S7::new_class(
  "Anthropic",
  parent = Client
)

new_anthropic <- function() {
  Anthropic() |>
    set_version("2023-06-01") |>
    set_model("claude-opus-4-6") |>
    set_base_url("https://api.anthropic.com") |>
    set_api_key(Sys.getenv("ANTHROPIC_API_KEY"))
}

S7::method(stream, Anthropic) <- function(x, callback = NULL) {
  payload <- list(
    model = x@model,
    messages = x@messages,
    max_tokens = 256L,
    stream = TRUE
  )

  async_req <- coro::async_generator(\(req) {
    con <- httr2::req_perform_connection(req)
    on.exit(close(con))

    while (!httr2::resp_stream_is_complete(con)) {
      data <- httr2::resp_stream_sse(con)
      if (!length(data) || !length(data$type)) {
        next
      }
      coro::yield(data)
    }
  })

  req <- httr2::request(file.path(x@base_url, "v1", "messages")) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "x-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(payload)

  if (!length(callback)) {
    return(async_req(req))
  }

  if (!is.function(callback)) {
    stop("callback must be a function")
  }

  if (!length(formalArgs(callback)) < 1L) {
    stop("callback must take at least one argument")
  }

  con <- httr2::req_perform_connection(req)
  on.exit(close(con))

  while (!httr2::resp_stream_is_complete(con)) {
    data <- httr2::resp_stream_sse(con)
    if (!length(data) || !length(data$type)) {
      next
    }
    callback(data)
  }
}
