# Stream openai

Stream tokens as they arrive, on OpenAI.

`stream()` returns a coro generator; consume it in a `coro::async()` coroutine
and pump `later::run_now()` until the loop drains. See
[streaming](/guides/stream.md).

> Source: [`recipes/stream-openai.R`](https://github.com/devOpifex/bond/blob/master/recipes/stream-openai.R)

```r
library(bond)

t <- Tool(
  name = "get_temperature",
  description = "Gets the temperature at a particular place",
  schema = Schema(
    type = "object",
    properties = list(
      Property(
        name = "location",
        type = "string",
        description = "The location to retrieve the temperature for"
      ),
      Property(
        name = "unit",
        type = "string",
        description = "The unit to use, e.g.: celsius"
      )
    ),
    required = list("location")
  ),
  handler = function(location, unit) {
    ResponseItemText(sprintf(
      "Wow so hot at %s: a bajilion %s",
      location,
      unit
    ))
  }
)

chat <- OpenAI() |>
  add(MessageUser(
    "What's the temperature in New York (in celsius)?"
  )) |>
  add(t)

s <- stream(chat)

p <- coro::async(function(stream) {
  repeat {
    msg <- await(stream())
    if (coro::is_exhausted(msg)) {
      break
    }

    if (is_openai_response_text_chunk(msg)) {
      cat(msg@text)
      next
    }

    if (is_openai_response_tool_call(msg)) {
      cat("\n\nTool call:", msg@name, "\n")
      print(msg@arguments)
      res <- tool_call(chat, msg)
      cat("Tool result:\n")
      print(res)
      next
    }

    if (is_openai_response_text(msg)) {
      cat("\n\n--- Complete text ---\n")
      cat(msg@content, "\n")
      next
    }

    if (is_openai_response_done(msg)) {
      cat("\n--- Done (", msg@stop_reason, ") ---\n")
    }
  }
})

result <- p(s)

cat("here\n")

# Drive the event loop until the promise resolves
while (!later::loop_empty()) {
  later::run_now()
}
```

