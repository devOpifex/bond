S7::method(headers, Anthropic) <- function(x, req, ...) {
  default <- list(
    "anthropic-version" = x@version,
    "content-type" = "application/json",
    "X-api-key" = x@api_key
  )
  req <- httr2::req_headers(req, !!!default)

  if (length(x@headers)) {
    req <- httr2::req_headers(req, !!!x@headers)
  }

  beta <- get_beta(x)
  if (length(beta)) {
    req <- httr2::req_headers(req, "anthropic-beta" = beta)
  }

  req
}
