S7::method(send_async, Anthropic) <- function(x, message, ...) {
  .async_lock(x)

  # start from a resolved promise so that an error while building the
  # request rejects the promise rather than throwing with the lock held
  promises::promise_resolve(NULL) |>
    promises::then(\(value) .anthropic_send_async(x)) |>
    promises::finally(\() .async_unlock(x))
}

# Unlocked: used by send_async() and, on every turn, by run_async().
.anthropic_send_async <- function(x) {
  .anthropic_request(x) |>
    httr2::req_perform_promise() |>
    promises::then(\(resp) .anthropic_parse(x, resp))
}
