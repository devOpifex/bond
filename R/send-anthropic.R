S7::method(send, Anthropic) <- function(x, message, ...) {
  payload <- serialise(x)

  req <- httr2::request(
    file.path(
      x@base_url,
      "v1",
      "messages"
    )
  ) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(payload)

  resp <- httr2::req_perform(req)

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  resp |>
    httr2::resp_body_json()
}
