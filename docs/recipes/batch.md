# Batch

Submit several requests in one call and stream the results back.

Each request is a whole client tagged with `set_id()`, which is how you match
results to requests afterwards. Anthropic only. See the
[batch guide](/guides/batch.md).

> Source: [`recipes/batch.R`](https://github.com/devOpifex/bond/blob/master/recipes/batch.R)

```r
library(bond)

# Create requests
req1 <- Anthropic() |>
  set_id("req-1") |>
  add(MessageUser("What is the capital of France?"))

req2 <- Anthropic() |>
  set_id("req-2") |>
  add(MessageUser("What is the capital of Germany?"))

# Submit batch
response <- batch_send(req1, req2)

cat("Response:\n")
print(response)

# Check status
status <- batch_get(req1, response)

cat("Status:\n")
print(status)

canceled <- batch_get(req1, response)

cat("Cancelled:\n")
print(canceled)

lst <- batch_list(req1)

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

