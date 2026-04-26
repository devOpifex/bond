#' Anthropic Batch Response
#'
#' An S7 class representing a batch response from the Anthropic API,
#' inheriting from [BatchResponse].
#'
#' @param id The ID of the batch.
#' @param custom_id The custom ID of the batch.
#' @param message The message of the batch.
#' @param archived_at The archived at date of the batch.
#' @param cancel_initiated_at The cancel initiated at date of the batch.
#' @param created_at The created at date of the batch.
#' @param ended_at The ended at date of the batch.
#' @param expires_at The expires at date of the batch.
#' @param processing_status The processing status of the batch.
#' @param request_counts The request counts of the batch.
#' @param results_url The results URL of the batch.
#' @param type The type of the batch.
#'
#' @name AnthropicBatchResponse
#'
#' @export
AnthropicBatchResponse <- S7::new_class(
  "AnthropicBatchResponse",
  package = "bond",
  parent = BatchResponse,
  properties = list(
    id = S7::class_character,
    archived_at = S7::class_character,
    cancel_initiated_at = S7::class_character,
    created_at = S7::class_character,
    ended_at = S7::class_character,
    expires_at = S7::class_character,
    processing_status = S7::class_character,
    request_counts = S7::class_list,
    results_url = S7::class_character,
    type = S7::class_character
  )
)

#' @rdname AnthropicBatchResponse
#' @export
AnthropicBatchStreamSucceeded <- S7::new_class(
  "AnthropicBatchStreamSucceeded",
  package = "bond",
  parent = BatchStreamResponse,
  properties = list(
    custom_id = S7::class_character,
    message = S7::class_list
  )
)

#' @rdname AnthropicBatchResponse
#' @export
AnthropicBatchStreamErrored <- S7::new_class(
  "AnthropicBatchStreamErrored",
  package = "bond",
  parent = BatchStreamResponse,
  properties = list(
    custom_id = S7::class_character,
    message = S7::class_list
  )
)

#' @rdname AnthropicBatchResponse
#' @export
AnthropicBatchStreamCancelled <- S7::new_class(
  "AnthropicBatchStreamCancelled",
  package = "bond",
  parent = BatchStreamResponse,
  properties = list(
    custom_id = S7::class_character
  )
)

#' @rdname AnthropicBatchResponse
#' @export
AnthropicBatchStreamExpired <- S7::new_class(
  "AnthropicBatchStreamExpired",
  package = "bond",
  parent = BatchStreamResponse,
  properties = list(
    custom_id = S7::class_character
  )
)

is_anthropic_batch_succeeded <- function(x) {
  S7::S7_inherits(x, "AnthropicBatchStreamSucceeded")
}

is_anthropic_batch_errored <- function(x) {
  S7::S7_inherits(x, "AnthropicBatchStreamErrored")
}

is_anthropic_batch_cancelled <- function(x) {
  S7::S7_inherits(x, "AnthropicBatchStreamCancelled")
}

is_anthropic_batch_expired <- function(x) {
  S7::S7_inherits(x, "AnthropicBatchStreamExpired")
}

S7::method(batch_send, Anthropic) <- function(x, ...) {
  requests <- lapply(list(x, ...), \(client) {
    list(
      custom_id = client@custom_id,
      params = serialise(client, client)
    )
  })
  payload <- list(requests = requests)

  resp <- httr2::request(file.path(x@base_url, "v1", "messages", "batches")) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "x-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_body_json(payload) |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)

  AnthropicBatchResponse(
    id = parsed$id %||% character(),
    archived_at = parsed$archived_at %||% character(),
    cancel_initiated_at = parsed$cancel_initiated_at %||% character(),
    created_at = parsed$created_at %||% character(),
    ended_at = parsed$ended_at %||% character(),
    expires_at = parsed$expires_at %||% character(),
    processing_status = parsed$processing_status %||% character(),
    request_counts = parsed$request_counts %||% list(),
    results_url = parsed$results_url %||% character(),
    type = parsed$type %||% character()
  )
}

S7::method(batch_get, list(Anthropic, S7::class_character)) <- function(
  x,
  batch,
  ...
) {
  resp <- httr2::request(file.path(
    x@base_url,
    "v1",
    "messages",
    "batches",
    batch
  )) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "x-api-key" = x@api_key
    ) |>
    httr2::req_method("GET") |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)

  AnthropicBatchResponse(
    id = parsed$id %||% character(),
    archived_at = parsed$archived_at %||% character(),
    cancel_initiated_at = parsed$cancel_initiated_at %||% character(),
    created_at = parsed$created_at %||% character(),
    ended_at = parsed$ended_at %||% character(),
    expires_at = parsed$expires_at %||% character(),
    processing_status = parsed$processing_status %||% character(),
    request_counts = parsed$request_counts %||% list(),
    results_url = parsed$results_url %||% character(),
    type = parsed$type %||% character()
  )
}

S7::method(batch_get, list(Anthropic, AnthropicBatchResponse)) <- function(
  x,
  batch,
  ...
) {
  resp <- httr2::request(file.path(
    x@base_url,
    "v1",
    "messages",
    "batches",
    batch@id
  )) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "x-api-key" = x@api_key
    ) |>
    httr2::req_method("GET") |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)

  AnthropicBatchResponse(
    id = parsed$id %||% character(),
    archived_at = parsed$archived_at %||% character(),
    cancel_initiated_at = parsed$cancel_initiated_at %||% character(),
    created_at = parsed$created_at %||% character(),
    ended_at = parsed$ended_at %||% character(),
    expires_at = parsed$expires_at %||% character(),
    processing_status = parsed$processing_status %||% character(),
    request_counts = parsed$request_counts %||% list(),
    results_url = parsed$results_url %||% character(),
    type = parsed$type %||% character()
  )
}

S7::method(batch_list, Anthropic) <- function(x) {
  resp <- httr2::request(file.path(
    x@base_url,
    "v1",
    "messages",
    "batches"
  )) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "x-api-key" = x@api_key
    ) |>
    httr2::req_method("GET") |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)
  parsed$data <- parsed$data |>
    lapply(function(x) {
      AnthropicBatchResponse(
        id = x$id %||% character(),
        archived_at = x$archived_at %||% character(),
        cancel_initiated_at = x$cancel_initiated_at %||% character(),
        created_at = x$created_at %||% character(),
        ended_at = x$ended_at %||% character(),
        expires_at = x$expires_at %||% character(),
        processing_status = x$processing_status %||% character(),
        request_counts = x$request_counts %||% list(),
        results_url = x$results_url %||% character(),
        type = x$type %||% character()
      )
    })
}

S7::method(batch_cancel, list(Anthropic, AnthropicBatchResponse)) <- function(
  x,
  batch,
  ...
) {
  resp <- httr2::request(file.path(
    x@base_url,
    "v1",
    "messages",
    "batches",
    batch@id,
    "cancel"
  )) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "x-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)

  AnthropicBatchResponse(
    id = parsed$id %||% character(),
    archived_at = parsed$archived_at %||% character(),
    cancel_initiated_at = parsed$cancel_initiated_at %||% character(),
    created_at = parsed$created_at %||% character(),
    ended_at = parsed$ended_at %||% character(),
    expires_at = parsed$expires_at %||% character(),
    processing_status = parsed$processing_status %||% character(),
    request_counts = parsed$request_counts %||% list(),
    results_url = parsed$results_url %||% character(),
    type = parsed$type %||% character()
  )
}

S7::method(batch_cancel, list(Anthropic, S7::class_character)) <- function(
  x,
  batch,
  ...
) {
  resp <- httr2::request(file.path(
    x@base_url,
    "v1",
    "messages",
    "batches",
    batch,
    "cancel"
  )) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "content-type" = "application/json",
      "x-api-key" = x@api_key
    ) |>
    httr2::req_method("POST") |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)

  AnthropicBatchResponse(
    id = parsed$id %||% character(),
    archived_at = parsed$archived_at %||% character(),
    cancel_initiated_at = parsed$cancel_initiated_at %||% character(),
    created_at = parsed$created_at %||% character(),
    ended_at = parsed$ended_at %||% character(),
    expires_at = parsed$expires_at %||% character(),
    processing_status = parsed$processing_status %||% character(),
    request_counts = parsed$request_counts %||% list(),
    results_url = parsed$results_url %||% character(),
    type = parsed$type %||% character()
  )
}

S7::method(batch_delete, list(Anthropic, AnthropicBatchResponse)) <- function(
  x,
  batch,
  ...
) {
  resp <- httr2::request(
    file.path(
      x@base_url,
      "v1",
      "messages",
      "batches",
      batch@id
    )
  ) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("DELETE") |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)

  AnthropicBatchResponse(
    id = parsed$id %||% character(),
    type = parsed$type %||% character()
  )
}

S7::method(batch_delete, list(Anthropic, S7::class_character)) <- function(
  x,
  batch,
  ...
) {
  resp <- httr2::request(file.path(
    x@base_url,
    "v1",
    "messages",
    "batches",
    batch
  )) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("DELETE") |>
    httr2::req_perform()

  if (httr2::resp_is_error(resp)) {
    stop(httr2::resp_status(resp))
  }

  parsed <- httr2::resp_body_json(resp)

  AnthropicBatchResponse(
    id = parsed$id %||% character(),
    type = parsed$type %||% character()
  )
}

S7::method(
  batch_results_stream,
  list(Anthropic, AnthropicBatchResponse)
) <- function(
  x,
  batch,
  ...
) {
  async_req <- coro::async_generator(\(req) {
    con <- httr2::req_perform_connection(req)
    on.exit(close(con))

    while (!httr2::resp_stream_is_complete(con)) {
      line <- httr2::resp_stream_lines(con, lines = 1, warn = FALSE)

      if (!length(line) || !nzchar(line)) {
        next
      }

      obj <- NULL
      parsed <- yyjsonr::read_json_str(line)

      if (parsed$result$type == "succeeded") {
        obj <- AnthropicBatchStreamSucceeded(
          custom_id = parsed$custom_id,
          message = parsed$result$message
        )
      }

      if (parsed$result$type == "errored") {
        obj <- AnthropicBatchStreamErrored(
          custom_id = parsed$custom_id,
          message = parsed$result$message
        )
      }

      if (parsed$result$type == "cancelled") {
        obj <- AnthropicBatchStreamCancelled(
          custom_id = parsed$custom_id
        )
      }

      if (parsed$result$type == "expired") {
        obj <- AnthropicBatchStreamExpired(
          custom_id = parsed$custom_id
        )
      }

      coro::yield(obj)
    }
  })

  req <- httr2::request(file.path(
    x@base_url,
    "v1",
    "messages",
    "batches",
    batch@id,
    "results"
  )) |>
    httr2::req_headers(
      "anthropic-version" = x@version,
      "X-api-key" = x@api_key
    ) |>
    httr2::req_method("GET")

  async_req(req)
}
