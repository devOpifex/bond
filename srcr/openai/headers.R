S7::method(headers, OpenAI) <- function(x, req, ...) {
  default <- list(
    "content-type" = "application/json",
    "Authorization" = paste("Bearer", x@api_key)
  )
  req <- httr2::req_headers(req, !!!default)

  if (length(x@headers)) {
    req <- httr2::req_headers(req, !!!x@headers)
  }

  req
}
