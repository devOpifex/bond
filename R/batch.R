#' BatchResponse
#'
#' A S7 class representing a batch response.
#'
#' @export
BatchResponse <- S7::new_class(
  "BatchResponse",
  package = "bond"
)

#' Batch Stream Response
#'
#' A S7 class representing a batch stream response.
#'
#' @export
BatchStreamResponse <- S7::new_class(
  "BatchStreamResponse",
  package = "bond"
)

#' Batch Methods
#'
#' Send a batch to the API.
#'
#' @param x A [Client] object or an object that inherits from [Client].
#' @param batch A [BatchResponse] or [BatchStreamResponse] object.
#' @param ... Additional arguments.
#'
#' @name batch
#'
#' @export
batch_send <- S7::new_generic("batch_send", "x")

#' @rdname batch
#' @export
batch_get <- S7::new_generic("batch_get", c("x", "batch"))

#' @rdname batch
#' @export
batch_list <- S7::new_generic("batch_list", "x")

#' @rdname batch
#' @export
batch_cancel <- S7::new_generic("batch_cancel", c("x", "batch"))

#' @rdname batch
#' @export
batch_delete <- S7::new_generic("batch_delete", c("x", "batch"))

#' @rdname batch
#' @export
batch_results_stream <- S7::new_generic("batch_results_stream", c("x", "batch"))
