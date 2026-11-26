#' BatchResponse
#'
#' A S7 class representing a batch response.
#'
#' @export
BatchResponse := S7::new_class(
  package = "bond"
)

#' Batch Stream Response
#'
#' A S7 class representing a batch stream response.
#'
#' @export
BatchStreamResponse := S7::new_class(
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
batch_send := S7::new_generic("x")

#' @rdname batch
#' @export
batch_get := S7::new_generic(c("x", "batch"))

#' @rdname batch
#' @export
batch_list := S7::new_generic("x")

#' @rdname batch
#' @export
batch_cancel := S7::new_generic(c("x", "batch"))

#' @rdname batch
#' @export
batch_delete := S7::new_generic(c("x", "batch"))

#' @rdname batch
#' @export
batch_results_stream := S7::new_generic(c("x", "batch"))
