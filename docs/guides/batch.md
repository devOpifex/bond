# Batch

Batching submits several requests in one call and retrieves the results
asynchronously. It is currently supported on Anthropic. Each request must
carry a unique id (`set_id()`) so results can be matched back to it. Results
arrive as a stream consumed with [coro](https://github.com/r-lib/coro), the
same pattern used in the [streaming guide](stream.md).

## Submit

Build one client per request, tag each with `set_id()`, and submit them
together with `batch_send()`.

```r
library(bond)

req1 <- Anthropic() |>
  set_id("req-1") |>
  add(MessageUser("What is the capital of France?"))

req2 <- Anthropic() |>
  set_id("req-2") |>
  add(MessageUser("What is the capital of Germany?"))

response <- batch_send(req1, req2)

cat("Response:\n")
print(response)
```

## Inspect

`batch_get()` retrieves the current status of a single batch (referenced by
the response from `batch_send()`). `batch_list()` returns every batch
recorded against the client.

```r
status <- batch_get(req1, response)

cat("Status:\n")
print(status)

lst <- batch_list(req1)
```

## Stream results

`batch_results_stream()` opens an asynchronous stream over the results of a
batch. Drive the stream inside a `coro::async` coroutine and pump the event
loop with `later::run_now()` until everything has been delivered. Each
emitted message is one of the batch result types (succeeded, errored,
cancelled, or expired).

```r
s <- batch_results_stream(req1, lst[[3]])

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    print(msg)
  }
})

p(s)

while (!later::loop_empty()) {
  later::run_now()
}
```
