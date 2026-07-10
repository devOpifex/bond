# Batch

Batching submits several requests in one call and retrieves the results
asynchronously. It is currently supported on Anthropic. Each request must
carry a unique id (`set_id()`) so results can be matched back to it. Results
arrive as a stream consumed with [coro](https://github.com/r-lib/coro), the
same pattern used in the [streaming guide](/guides/stream.md).

A batch request is a whole client, not a message. Each carries its own model,
system prompt, tools and history, so a single batch can mix configurations
freely. `batch_send(x, ...)` takes the first client as `x` and the rest through
`...`.

!> A client without `set_id()` has an empty `custom_id`, and you will not be
able to tell its result apart from the others. Set one on every request.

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

Both accept either the `AnthropicBatchResponse` object or a plain id string, so
`batch_get(req1, "msgbatch_...")` works too.

Results are only available once `@processing_status` reads `"ended"`. Poll
before streaming:

```r
repeat {
  status <- batch_get(req1, response)
  if (identical(status@processing_status, "ended")) break
  Sys.sleep(30)
}
```

`batch_cancel()` and `batch_delete()` take the same two forms and stop or
remove a batch.

## Stream results

`batch_results_stream()` opens an asynchronous stream over the results of a
batch. Drive the stream inside a `coro::async` coroutine and pump the event
loop with `later::run_now()` until everything has been delivered. Each
emitted message is one of the batch result types (succeeded, errored,
cancelled, or expired).

| Class | `@custom_id` | `@message` |
| --- | --- | --- |
| `AnthropicBatchStreamSucceeded` | yes | the reply |
| `AnthropicBatchStreamErrored` | yes | the error |
| `AnthropicBatchStreamCancelled` | yes | none |
| `AnthropicBatchStreamExpired` | yes | none |

Match `@custom_id` back to the `set_id()` you gave each request. Results do not
arrive in submission order.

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
