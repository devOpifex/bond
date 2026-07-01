AnthropicSkillCreate <- S7::new_class(
  "AnthropicSkillCreate",
  parent = SkillCreate,
  package = "bond",
  properties = list(
    title = S7::class_character
  )
)

S7::method(send, Anthropic) <- function(
  x,
  message,
  ...
) {
  payload <- serialise(x, message)

  req <- httr2::request(
    file.path(
      x@base_url,
      "v1",
      "skills"
    )
  ) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_retry(
      max_tries = x@retry_max,
      backoff = \(resp) {
        x@retry_backoff
      }
    ) |>
    httr2::req_body_json(payload)

  beta <- get_beta(x)
  if (length(beta)) {
    req <- httr2::req_headers(req, "anthropic-beta" = beta)
  }

  resp <- httr2::req_perform(req)

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- resp |>
    httr2::resp_body_json()

  parsed
}
